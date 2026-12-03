// ============================================================================
// pool_acc.v  -  streaming 2x2 max-pool on the INT32 ACCUMULATORS
// ----------------------------------------------------------------------------
// Key reordering of the proposed design: requant(x) = clamp(round(relu(x)*M
// >> S)) is monotonic non-decreasing, so
//      max(requant(a),requant(b),requant(c),requant(d))
//    = requant(max(a,b,c,d))                      (bit-exact)
// -> pool first, requantize only 1 of every 4 values.
// G channel slots per lane (time-multiplexed channels). Needs one
// half-row buffer per slot, no frame buffer.
// ============================================================================
module pool_acc #(
    parameter W  = 28,
    parameter H  = 28,
    parameter AW = 20,
    parameter G  = 1,          // channel groups handled by this lane
    parameter TW = 3
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    input  wire [TW-1:0]        in_g,       // group index 0..G-1
    input  wire signed [AW-1:0] in_acc,
    output reg                  out_valid,
    output reg  [TW-1:0]        out_g,
    output reg  [3:0]           out_row,
    output reg  [3:0]           out_col,
    output reg  signed [AW-1:0] out_acc
);
    reg signed [AW-1:0] rowbuf [0:G*(W/2)-1];
    reg signed [AW-1:0] hold   [0:G-1];
    reg signed [AW-1:0] hm, rb;
    reg [4:0] c, r;

    always @(posedge clk) begin
        if (!rst_n) begin
            c <= 0; r <= 0; out_valid <= 1'b0;
        end else begin
            out_valid <= 1'b0;
            if (in_valid) begin
                if (c[0] == 1'b0)
                    hold[in_g] <= in_acc;
                else begin
                    hm = (hold[in_g] > in_acc) ? hold[in_g] : in_acc;
                    if (r[0] == 1'b0)
                        rowbuf[in_g*(W/2) + (c>>1)] <= hm;
                    else begin
                        rb = rowbuf[in_g*(W/2) + (c>>1)];
                        out_acc   <= (rb > hm) ? rb : hm;
                        out_valid <= 1'b1;
                        out_g     <= in_g;
                        out_row   <= r >> 1;
                        out_col   <= c >> 1;
                    end
                end
                // position advances after the last channel group of a pixel
                if (in_g == G-1) begin
                    if (c == W-1) begin
                        c <= 0;
                        r <= (r == H-1) ? 5'd0 : r + 1;
                    end else
                        c <= c + 1;
                end
            end
        end
    end
endmodule
