// ============================================================================
// c1s2_baseline.v  -  EXISTING architecture, re-implemented in Verilog
// ----------------------------------------------------------------------------
// Cycle-level RTL model of the project's current C1 + S2 IP pair:
//   hls/conv_c1/src/conv_c1_int8_fixedpoint.cpp   (C1)
//   hls/pool/src/pool_s2_int8.cpp                  (S2)
// as chained sequentially inside lenet5_top_int8().
//
// Architecture (same as the HLS code):
//   1. Copy the whole 28x28 image into an on-chip buffer (local_input).
//   2. For every output row: shift a 5-row line buffer, load one new
//      padded row (32 px).
//   3. For every output pixel: load the 5x5 window, then for EACH of the
//      6 output channels IN TURN:
//        8 PEs x 4 cycles MAC (25 MACs, PE_COUNT = 8)  -> sum PEs + bias
//        -> ReLU -> Q31 requant (one 32x32 multiplier) -> write INT8
//      into a full 28x28x6 C1 frame buffer (local_output / c1_out).
//   4. Only after C1 has finished, S2 makes a second pass over the frame
//      buffer (4 banks = HLS "cyclic factor=2" partition on both dims)
//      and emits the 14x14x6 max-pooled map.
//
// One deliberate difference from the HLS code: rows 0 and 1 of the image
// are pre-loaded into the line buffer. The HLS kernel never loads them
// (latent bug, masked because MNIST's top rows are blank - see report).
// ============================================================================
module c1s2_baseline #(
    parameter AW = 20
)(
    input  wire        clk,
    input  wire        rst_n,
    // weight / bias / scale loading (m_axi_gmem_c1 + s_axi_control)
    input  wire        w_we,
    input  wire [7:0]  w_addr,        // o*25 + kr*5 + kc
    input  wire [7:0]  w_data,
    input  wire        b_we,
    input  wire [2:0]  b_addr,
    input  wire [31:0] b_data,
    input  wire [31:0] q_mult,
    input  wire [5:0]  q_shift,
    // control
    input  wire        start,
    output reg         done,
    // image stream (m_axi_gmem_img burst)
    input  wire        in_valid,
    input  wire [7:0]  in_pix,
    output wire        in_ready,
    // S2 output stream
    output reg         out_valid,
    output reg  [2:0]  out_ch,
    output reg  [3:0]  out_row,
    output reg  [3:0]  out_col,
    output reg  [7:0]  out_data
);
    localparam H = 28, W = 28, K = 5, PAD = 2, PW_ = 32, NF = 6, PE = 8;

    // ---------------- parameters (register file) ----------------
    reg [7:0]  wmem [0:NF*K*K-1];
    reg [31:0] bmem [0:NF-1];
    always @(posedge clk) begin
        if (w_we) wmem[w_addr] <= w_data;
        if (b_we) bmem[b_addr] <= b_data;
    end

    // ---------------- memories ----------------
    reg [7:0] img_ram [0:H*W-1];            // local_input
    reg [7:0] c1_b0 [0:NF*196-1];           // C1 frame buffer, 4 banks
    reg [7:0] c1_b1 [0:NF*196-1];
    reg [7:0] c1_b2 [0:NF*196-1];
    reg [7:0] c1_b3 [0:NF*196-1];
    reg [7:0] lb   [0:K*PW_-1];             // line buffer (fully partitioned)
    reg [7:0] win  [0:K*K-1];               // 5x5 window
    reg signed [AW-1:0] psum [0:PE-1];

    // ---------------- FSM ----------------
    localparam S_IDLE = 0, S_LOAD = 1, S_SHIFT = 3, S_ROW = 4,
               S_WIN = 5, S_MAC = 6, S_RED = 7, S_RQ1 = 8, S_RQ2 = 9,
               S_POOL = 10, S_DONE = 11;
    reg [3:0]  st;
    reg [9:0]  ld_cnt;
    reg [5:0]  col;           // row-load column counter (0..32, +1 for read latency)
    reg [4:0]  out_r, out_c;
    reg [2:0]  o;
    reg [1:0]  m;
    reg [1:0]  pre;           // pre-load rows 0,1
    reg [10:0] pidx;          // pool index 0..1175
    reg [2:0]  p_o; reg [3:0] p_r, p_c;
    reg        p_rd;          // pool read issued last cycle
    reg [2:0]  p_o_d; reg [3:0] p_r_d, p_c_d;

    reg pend; reg [2:0] pe_o; reg [3:0] pe_r, pe_c;
    reg signed [AW-1:0] acc;
    reg [AW-2+32:0]     prod;

    // row-load read pipeline (img_ram has synchronous read -> BRAM)
    reg  [9:0]  rd_addr;
    reg  [7:0]  rd_data;
    reg         rd_pad_d, rd_en_d;
    reg  [5:0]  rd_col_d;
    reg  [4:0]  load_row;     // image row currently being loaded
    reg         rd_en_d2, rd_pad_d2;
    reg  [5:0]  rd_col_d2;
    always @(posedge clk) begin
        rd_en_d2 <= rst_n & rd_en_d; rd_pad_d2 <= rd_pad_d; rd_col_d2 <= rd_col_d;
    end
    always @(posedge clk) rd_data <= img_ram[rd_addr];

    assign in_ready = (st == S_LOAD);

    // pool bank read
    reg  [10:0] p_addr;
    reg  [7:0]  q0, q1, q2, q3;
    always @(posedge clk) begin
        q0 <= c1_b0[p_addr]; q1 <= c1_b1[p_addr];
        q2 <= c1_b2[p_addr]; q3 <= c1_b3[p_addr];
    end
    wire [7:0] m01 = ($signed(q0) > $signed(q1)) ? q0 : q1;
    wire [7:0] m23 = ($signed(q2) > $signed(q3)) ? q2 : q3;
    wire [7:0] m4  = ($signed(m01) > $signed(m23)) ? m01 : m23;

    // requant arithmetic (single-cycle, as in the HLS kernel)
    wire [AW-2:0]    relu    = acc[AW-1] ? {(AW-1){1'b0}} : acc[AW-2:0];
    wire [AW-2+32:0] half    = (q_shift == 0) ? 0 : ({{(AW-2+32){1'b0}},1'b1} << (q_shift - 1));
    wire [AW-2+32:0] shifted = (prod + half) >> q_shift;
    wire [7:0]       q8      = (shifted > 127) ? 8'd127 : shifted[7:0];

    // C1 write address (bank = row/col parity -> cyclic partition factor 2)
    wire [10:0] c1_addr = o*196 + (out_r>>1)*14 + (out_c>>1);
    wire [1:0]  c1_bank = {out_r[0], out_c[0]};

    integer i, p, idx;
    reg signed [AW-1:0] t;

    always @(posedge clk) begin
        if (!rst_n) begin
            st <= S_IDLE; done <= 1'b0; out_valid <= 1'b0; rd_en_d <= 1'b0; p_rd <= 1'b0;
        end else begin
            out_valid <= 1'b0;
            rd_en_d   <= 1'b0;
            p_rd      <= 1'b0;
            case (st)
            // -------------------------------------------------------------
            S_IDLE: if (start) begin
                done <= 1'b0; ld_cnt <= 0; st <= S_LOAD;
                for (i = 0; i < K*PW_; i = i + 1) lb[i] <= 8'd0;
            end
            // 1. burst-copy image into local_input -------------------------
            S_LOAD: if (in_valid) begin
                img_ram[ld_cnt] <= in_pix;
                if (ld_cnt == H*W-1) begin
                    ld_cnt <= 0; pre <= 0; out_r <= 0; st <= S_SHIFT; load_row <= 0;
                end else ld_cnt <= ld_cnt + 1;
            end
            // 2. line buffer: shift up one row ------------------------------
            S_SHIFT: begin
                for (i = 0; i < (K-1)*PW_; i = i + 1) lb[i] <= lb[i+PW_];
                col <= 0; st <= S_ROW;
            end
            //    load one padded row (32 px) into lb row 4 -------------------
            S_ROW: begin
                if (col < PW_) begin
                    rd_addr  <= load_row*W + (col - PAD);
                    rd_en_d  <= 1'b1;
                    rd_pad_d <= (col < PAD) || (col >= W + PAD) || (load_row >= H);
                    rd_col_d <= col;
                    col      <= col + 1;
                end
                if (rd_en_d2) lb[(K-1)*PW_ + rd_col_d2] <= rd_pad_d2 ? 8'd0 : rd_data;
                if (col == PW_ && !rd_en_d && !rd_en_d2) begin
                    if (pre < 2) begin           // pre-load rows 0 and 1
                        pre <= pre + 1; load_row <= load_row + 1; st <= S_SHIFT;
                    end else begin
                        out_c <= 0; st <= S_WIN;
                    end
                end
            end
            // 3. window load -------------------------------------------------
            S_WIN: begin
                for (i = 0; i < K; i = i + 1)
                    for (p = 0; p < K; p = p + 1)
                        win[i*K+p] <= lb[i*PW_ + out_c + p];
                o <= 0; m <= 0; st <= S_MAC;
                for (p = 0; p < PE; p = p + 1) psum[p] <= 0;
            end
            //    8 PEs x 4 cycles = 25 MACs for channel o ---------------------
            S_MAC: begin
                for (p = 0; p < PE; p = p + 1) begin
                    idx = m*PE + p;
                    if (idx < K*K)
                        psum[p] <= psum[p] + $signed(win[idx]) * $signed(wmem[o*K*K + idx]);
                end
                if (m == 3) st <= S_RED;
                m <= m + 1;
            end
            //    adder tree over the 8 PEs + bias -----------------------------
            S_RED: begin
                t = bmem[o];
                for (p = 0; p < PE; p = p + 1) t = t + psum[p];
                acc <= t; st <= S_RQ1;
            end
            //    ReLU + Q31 multiply --------------------------------------------
            S_RQ1: begin prod <= relu * q_mult; st <= S_RQ2; end
            //    round/shift/saturate, write C1 frame buffer --------------------
            S_RQ2: begin
                case (c1_bank)
                    2'd0: c1_b0[c1_addr] <= q8;
                    2'd1: c1_b1[c1_addr] <= q8;
                    2'd2: c1_b2[c1_addr] <= q8;
                    2'd3: c1_b3[c1_addr] <= q8;
                endcase
                for (p = 0; p < PE; p = p + 1) psum[p] <= 0;
                m <= 0;
                if (o != NF-1) begin
                    o <= o + 1; st <= S_MAC;                     // next channel
                end else if (out_c != W-1) begin
                    out_c <= out_c + 1; st <= S_WIN;             // next pixel
                end else if (out_r != H-1) begin
                    out_r <= out_r + 1; load_row <= load_row + 1; st <= S_SHIFT;  // next row
                end else begin
                    pidx <= 0; p_o <= 0; p_r <= 0; p_c <= 0; st <= S_POOL;        // C1 done
                end
            end
            // 4. S2: second pass over the C1 frame buffer ---------------------
            S_POOL: begin
                if (pidx < NF*196) begin
                    p_addr <= p_o*196 + p_r*14 + p_c;
                    p_rd <= 1'b1; p_o_d <= p_o; p_r_d <= p_r; p_c_d <= p_c;
                    pidx <= pidx + 1;
                    if (p_c == 13) begin
                        p_c <= 0;
                        if (p_r == 13) begin p_r <= 0; p_o <= p_o + 1; end
                        else p_r <= p_r + 1;
                    end else p_c <= p_c + 1;
                end else if (!p_rd && !pend) begin
                    st <= S_DONE;
                end
            end
            S_DONE: begin done <= 1'b1; st <= S_IDLE; end
            endcase

            // pool output stage (1 cycle after BRAM read data is valid)
            if (pend) begin
                out_valid <= 1'b1; out_data <= m4;
                out_ch <= pe_o; out_row <= pe_r; out_col <= pe_c;
            end
        end
    end

    // BRAM read latency alignment for the pool pass
    always @(posedge clk) begin
        if (!rst_n) pend <= 1'b0;
        else begin
            pend <= p_rd;
            pe_o <= p_o_d; pe_r <= p_r_d; pe_c <= p_c_d;
        end
    end
endmodule
