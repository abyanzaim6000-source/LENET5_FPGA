// ============================================================================
// tb_c1s2_stream.v  -  testbench for the PROPOSED streaming fused C1+S2
// Input : real MNIST test[0] image + real trained C1 INT8 weights
//         (from hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h)
// Check : bit-exact against the project's HLS-verified s2_expected
// ============================================================================
`timescale 1ns/1ps
module tb_c1s2_stream;
    parameter P = 6;                      // lanes: 1, 2, 3 or 6
    parameter [31:0] QM = 32'd1947178031; // C1_REQUANT_MULT
    parameter [5:0]  QS = 6'd40;          // C1_REQUANT_SHIFT
    parameter OUT_FILE = "s2_out_stream.txt";
    localparam G = 6 / P;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;                 // 100 MHz (FCLK_CLK0)
    integer cyc = 0;
    always @(posedge clk) cyc <= cyc + 1;

    reg        w_we = 0, b_we = 0;
    reg [7:0]  w_addr = 0, w_data = 0;
    reg [2:0]  b_addr = 0;
    reg [31:0] b_data = 0;
    reg        streaming = 0;
    integer    pix_i = 0;
    wire       in_valid = streaming && (pix_i < 784);
    wire       in_ready;
    wire [7:0] in_pix;
    wire       out_valid;
    wire [2:0] out_g;
    wire [3:0] out_row, out_col;
    wire [P*8-1:0] out_data;

    c1s2_stream #(.P(P)) dut (
        .clk(clk), .rst_n(rst_n),
        .w_we(w_we), .w_addr(w_addr), .w_data(w_data),
        .b_we(b_we), .b_addr(b_addr), .b_data(b_data),
        .q_mult(QM), .q_shift(QS),
        .in_valid(in_valid), .in_pix(in_pix), .in_ready(in_ready),
        .out_valid(out_valid), .out_g(out_g), .out_row(out_row), .out_col(out_col),
        .out_data(out_data)
    );

    reg [7:0]  img    [0:783];
    reg [7:0]  wts    [0:149];
    reg [31:0] bias   [0:5];
    reg [7:0]  s2_exp [0:1175];
    reg [7:0]  s2     [0:1175];
    integer    errors, fd, n_beats = 0, t_start = 0, t_first = -1, t_last = 0, l, i;

    assign in_pix = img[pix_i];
    always @(posedge clk) if (in_valid && in_ready) pix_i <= pix_i + 1;

    always @(posedge clk) if (out_valid) begin
        if (t_first < 0) t_first = cyc;
        t_last = cyc;
        for (l = 0; l < P; l = l + 1)
            s2[(out_g*P + l)*196 + out_row*14 + out_col] = out_data[l*8 +: 8];
        n_beats = n_beats + 1;
    end

    `include "tb_print.vh"

    initial begin
        $dumpfile("waves_stream.vcd");
        $dumpvars(0, tb_c1s2_stream);
        $readmemh("image.hex", img);
        $readmemh("weights.hex", wts);
        $readmemh("bias.hex", bias);
        $readmemh("s2_expected.hex", s2_exp);
        repeat (3) @(posedge clk);
        rst_n = 1;
        for (i = 0; i < 150; i = i + 1) begin @(negedge clk); w_we = 1; w_addr = i; w_data = wts[i]; end
        for (i = 0; i < 6; i = i + 1)   begin @(negedge clk); w_we = 0; b_we = 1; b_addr = i; b_data = bias[i]; end
        @(negedge clk); b_we = 0;

        @(negedge clk); streaming = 1; t_start = cyc + 1;
        wait (n_beats == 196*G);
        repeat (5) @(posedge clk);

        print_image;
        print_and_check;
        $display("\n==================== PROPOSED: streaming fused C1+S2 (P=%0d) ====================", P);
        $display(" Lanes P = %0d  -> %0d MAC multipliers, each lane time-shares %0d channel(s)", P, 25*P, G);
        $display(" S2 values captured : %0d (expected 1176)", n_beats*P);
        $display(" Cycles, first pixel in -> first S2 out : %0d", t_first - t_start);
        $display(" Cycles, first pixel in -> last  S2 out : %0d   (%0.2f us @ 100 MHz)",
                 t_last - t_start, (t_last - t_start) / 100.0);
        if (errors == 0 && n_beats*P == 1176)
            $display(" RESULT: PASS - all 1176 S2 values bit-exact vs project s2_expected");
        else
            $display(" RESULT: FAIL - %0d mismatches", errors);
        $display("CYCLES_TOTAL=%0d CYCLES_FIRST=%0d", t_last - t_start, t_first - t_start);
        $finish;
    end
    initial begin #20000000; $display("TIMEOUT"); $finish; end
endmodule
