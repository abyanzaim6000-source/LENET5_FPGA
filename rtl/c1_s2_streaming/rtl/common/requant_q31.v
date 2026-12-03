// ============================================================================
// requant_q31.v  -  ReLU + Q31 fixed-point requantisation (INT32 -> INT8)
// ----------------------------------------------------------------------------
// Bit-exact Verilog version of the project's requantize step
// (conv_c1_int8_fixedpoint.cpp / generate_test_data_int8_fixedpoint.py):
//     y = clamp( (max(acc,0) * M + 2^(S-1)) >> S , -128, 127 )
// M = Q31 mantissa (C1: 1,947,178,031), S = total shift (C1: 40).
// 4-stage pipeline: [two half multiplies] -> [combine] -> [add rounding constant]
//                   -> [shift, saturate].
// The 19x32-bit multiply is split into 19x17 (low half of M) and 19x15 (high
// half of M). Each half fits ONE DSP48E1 (25x18), so no slow DSP cascade.
// The rounding constant 2^(S-1) is registered once (S is a static setting),
// so the long "q_shift -> constant -> 50-bit add -> shift -> compare" chain
// of a single-stage requantiser is broken into short pieces.
// TW-bit tag travels with the data (channel / position bookkeeping).
// ============================================================================
module requant_q31 #(
    parameter AW = 20,     // accumulator width (signed)
    parameter TW = 12      // tag width
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    input  wire [TW-1:0]        in_tag,
    input  wire signed [AW-1:0] acc,
    input  wire [31:0]          q_mult,
    input  wire [5:0]           q_shift,
    output reg                  out_valid,
    output reg  [TW-1:0]        out_tag,
    output reg  [7:0]           out_q
);
    localparam PW = AW - 1 + 32;            // product width (acc >= 0 after ReLU)

    reg  [AW-2+17:0] pl;                 // relu * M[16:0]
    reg  [AW-2+15:0] ph;                 // relu * M[31:17]
    reg  [PW-1:0] prod, sum, half_r;
    reg  [TW-1:0] tag0, tag1, tag2;
    reg           v0, v1, v2;
    wire [AW-2:0] relu    = acc[AW-1] ? {(AW-1){1'b0}} : acc[AW-2:0];
    wire [PW-1:0] shifted = sum >> q_shift;

    always @(posedge clk) begin
        if (!rst_n) begin
            v0 <= 1'b0; v1 <= 1'b0; v2 <= 1'b0; out_valid <= 1'b0;
        end else begin
            v0 <= in_valid; v1 <= v0; v2 <= v1; out_valid <= v2;
        end
        // rounding constant 2^(S-1), registered (S does not change during a run)
        half_r <= (q_shift == 6'd0) ? {PW{1'b0}} : ({{(PW-1){1'b0}},1'b1} << (q_shift - 6'd1));
        // stage 0: ReLU + two half multiplies (one DSP each)
        pl   <= relu * q_mult[16:0];
        ph   <= relu * q_mult[31:17];
        tag0 <= in_tag;
        // stage 1: combine the halves: relu * M = pl + (ph << 17)
        prod <= {{(PW-(AW-1+17)){1'b0}}, pl} + ({{(PW-(AW-1+15)){1'b0}}, ph} << 17);
        tag1 <= tag0;
        // stage 2: add the rounding constant
        sum  <= prod + half_r;
        tag2 <= tag1;
        // stage 3: shift, saturate (result is >= 0)
        out_q   <= (shifted > 127) ? 8'd127 : shifted[7:0];
        out_tag <= tag2;
    end
endmodule
