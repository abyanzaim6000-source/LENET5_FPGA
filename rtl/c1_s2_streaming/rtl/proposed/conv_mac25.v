// ============================================================================
// conv_mac25.v  -  25 parallel INT8 x INT8 multipliers + pipelined adder tree
// ----------------------------------------------------------------------------
// Stage 0: input registers (window, weights, bias, tag) - cuts the path
//          from the weight-select mux into the multipliers
// Stage 1: 25 products | Stage 2: 5 row sums | Stage 3: total + bias.
// Throughput 1 window / clock, latency 4 clocks. Tag rides along.
// ============================================================================
module conv_mac25 #(
    parameter K  = 5,
    parameter AW = 20,
    parameter TW = 3
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    input  wire [TW-1:0]        in_tag,
    input  wire [K*K*8-1:0]     win_flat,
    input  wire [K*K*8-1:0]     w_flat,
    input  wire signed [AW-1:0] bias,
    output reg                  out_valid,
    output reg  [TW-1:0]        out_tag,
    output reg  signed [AW-1:0] acc
);
    reg [K*K*8-1:0]     win_r, w_r;
    reg signed [AW-1:0] bias0;
    reg [TW-1:0]        tag0;
    reg                 v0;
    reg signed [15:0]   prod [0:K*K-1];
    reg signed [AW-1:0] psum [0:K-1];
    reg signed [AW-1:0] bias1, bias2;
    reg [TW-1:0]        tag1, tag2;
    reg                 v1, v2;
    reg signed [AW-1:0] t;
    integer i, j;

    always @(posedge clk) begin
        if (!rst_n) begin
            v0 <= 1'b0; v1 <= 1'b0; v2 <= 1'b0; out_valid <= 1'b0;
        end else begin
            v0 <= in_valid; v1 <= v0; v2 <= v1; out_valid <= v2;
        end
        // stage 0: register inputs
        win_r <= win_flat; w_r <= w_flat; bias0 <= bias; tag0 <= in_tag;
        tag1 <= tag0; tag2 <= tag1; out_tag <= tag2;
        bias1 <= bias0; bias2 <= bias1;
        for (i = 0; i < K*K; i = i + 1)
            prod[i] <= $signed(win_r[i*8 +: 8]) * $signed(w_r[i*8 +: 8]);
        for (i = 0; i < K; i = i + 1) begin
            t = 0;
            for (j = 0; j < K; j = j + 1) t = t + prod[i*K+j];
            psum[i] <= t;
        end
        t = bias2;
        for (i = 0; i < K; i = i + 1) t = t + psum[i];
        acc <= t;
    end
endmodule
