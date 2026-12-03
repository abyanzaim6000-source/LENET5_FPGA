// ============================================================================
// c1s2_stream.v  -  PROPOSED architecture: streaming, fused C1 + S2
// ----------------------------------------------------------------------------
//   image px --> pad_stream --> window_gen --+--> lane 0: MAC25 -> pool_acc -> requant --+
//   (1/clk)    (zero pad,      (4 line      +--> lane 1: ...                             +--> S2 out
//               no buffer)      buffers)     +--> lane P-1                                |
//
// * P parallel MAC lanes (P = 1, 2, 3 or 6). Each lane serves G = 6/P output
//   channels by time-multiplexing its weights, so one window is held for G
//   cycles. P trades DSPs for speed - one RTL, four design points.
// * Conv, ReLU, requant and pooling are FUSED in one stream: no 28x28
//   image buffer, no 28x28x6 C1 frame buffer.
// * Pool-before-requantize: max-pool on INT32 accumulators, then requant
//   only the pooled value (4x fewer requant operations, bit-exact).
// ============================================================================
module c1s2_stream #(
    parameter P  = 6,           // parallel lanes (must divide 6)
    parameter AW = 20
)(
    input  wire          clk,
    input  wire          rst_n,
    // weight / bias / scale loading (m_axi_gmem_c1 + s_axi_control)
    input  wire          w_we,
    input  wire [7:0]    w_addr,          // o*25 + kr*5 + kc
    input  wire [7:0]    w_data,
    input  wire          b_we,
    input  wire [2:0]    b_addr,
    input  wire [31:0]   b_data,
    input  wire [31:0]   q_mult,
    input  wire [5:0]    q_shift,
    // image stream (m_axi_gmem_img)
    input  wire          in_valid,
    input  wire [7:0]    in_pix,
    output wire          in_ready,
    // S2 output stream: P channels per beat, channel = out_g*P + lane
    output wire          out_valid,
    output wire [2:0]    out_g,
    output wire [3:0]    out_row,
    output wire [3:0]    out_col,
    output wire [P*8-1:0] out_data
);
    localparam NF = 6, K = 5, G = NF / P;

    // Weights live in per-lane banks (see LANE below): lane l only ever
    // needs channels l, P+l, 2P+l ... so it selects between G banks with a
    // small G:1 mux instead of indexing one shared 150-entry register file.

    // ---------------- scheduler ----------------
    // A valid window is held for G cycles (one per channel group).
    wire        win_valid;
    wire [K*K*8-1:0] win_flat;
    reg  [2:0]  phase;
    wire        computing = win_valid || (phase != 0);
    wire        adv_ok    = !(computing && (phase != G-1));

    always @(posedge clk) begin
        if (!rst_n) phase <= 0;
        else if (computing) phase <= (phase == G-1) ? 3'd0 : phase + 1;
    end

    // ---------------- front end ----------------
    wire       step;
    wire [7:0] ppix;
    pad_stream #(.H(28), .W(28), .PAD(2)) u_pad (
        .clk(clk), .rst_n(rst_n), .adv_ok(adv_ok),
        .in_valid(in_valid), .in_pix(in_pix), .in_ready(in_ready),
        .step(step), .pix(ppix)
    );
    window_gen #(.IMG_W(32), .IMG_H(32), .K(K)) u_win (
        .clk(clk), .rst_n(rst_n), .in_valid(step), .in_pix(ppix),
        .win_valid(win_valid), .win_flat(win_flat)
    );

    // ---------------- P lanes ----------------
    wire [P-1:0] rq_v;

    genvar l;
    generate
        for (l = 0; l < P; l = l + 1) begin : LANE
            // per-lane weight/bias banks: group g holds channel g*P + l
            reg [G*K*K*8-1:0] wl;
            reg [G*32-1:0]    bl;
            integer g, j;
            always @(posedge clk) begin
                for (g = 0; g < G; g = g + 1) begin
                    for (j = 0; j < K*K; j = j + 1)
                        if (w_we && w_addr == (g*P + l)*K*K + j)
                            wl[(g*K*K + j)*8 +: 8] <= w_data;
                    if (b_we && b_addr == g*P + l)
                        bl[g*32 +: 32] <= b_data;
                end
            end
            // G:1 weight/bias select as a plain multiplexer (constant part-selects;
            // no arithmetic on the index, so no multiplier in the select path)
            reg [K*K*8-1:0] w_flat;
            reg [31:0]      bsel;
            integer gg;
            always @* begin
                w_flat = wl[K*K*8-1:0];
                bsel   = bl[31:0];
                for (gg = 1; gg < G; gg = gg + 1)
                    if (phase == gg) begin
                        w_flat = wl[gg*K*K*8 +: K*K*8];
                        bsel   = bl[gg*32 +: 32];
                    end
            end

            wire                 mac_v;
            wire [2:0]           mac_g;
            wire signed [AW-1:0] mac_acc;
            conv_mac25 #(.K(K), .AW(AW), .TW(3)) u_mac (
                .clk(clk), .rst_n(rst_n),
                .in_valid(computing), .in_tag(phase),
                .win_flat(win_flat), .w_flat(w_flat), .bias(bsel[AW-1:0]),
                .out_valid(mac_v), .out_tag(mac_g), .acc(mac_acc)
            );

            wire                 pl_v;
            wire [2:0]           pl_g;
            wire [3:0]           pl_r, pl_c;
            wire signed [AW-1:0] pl_acc;
            pool_acc #(.W(28), .H(28), .AW(AW), .G(G), .TW(3)) u_pool (
                .clk(clk), .rst_n(rst_n),
                .in_valid(mac_v), .in_g(mac_g), .in_acc(mac_acc),
                .out_valid(pl_v), .out_g(pl_g), .out_row(pl_r), .out_col(pl_c),
                .out_acc(pl_acc)
            );

            wire [10:0] rq_tag;
            requant_q31 #(.AW(AW), .TW(11)) u_rq (
                .clk(clk), .rst_n(rst_n),
                .in_valid(pl_v), .in_tag({pl_g, pl_r, pl_c}), .acc(pl_acc),
                .q_mult(q_mult), .q_shift(q_shift),
                .out_valid(rq_v[l]), .out_tag(rq_tag), .out_q(out_data[l*8 +: 8])
            );
            if (l == 0) begin : TAG0
                assign out_g   = rq_tag[10:8];
                assign out_row = rq_tag[7:4];
                assign out_col = rq_tag[3:0];
            end
        end
    endgenerate

    assign out_valid = rq_v[0];
endmodule
