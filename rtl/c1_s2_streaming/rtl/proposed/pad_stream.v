// ============================================================================
// pad_stream.v  -  on-the-fly "same" zero padding (28x28 -> 32x32 stream)
// ----------------------------------------------------------------------------
// Walks the padded 32x32 grid. Border positions produce a 0 without
// consuming input; inner positions consume one image pixel (valid/ready
// handshake). No image buffer is needed - padding is generated, not stored.
// ============================================================================
module pad_stream #(
    parameter H = 28, W = 28, PAD = 2
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       adv_ok,      // downstream can accept a pixel this cycle
    input  wire       in_valid,
    input  wire [7:0] in_pix,
    output wire       in_ready,
    output wire       step,        // one padded pixel is produced this cycle
    output wire [7:0] pix
);
    localparam PH = H + 2*PAD, PWD = W + 2*PAD;
    reg [5:0] r, c;
    wire inner = (r >= PAD) && (r < H + PAD) && (c >= PAD) && (c < W + PAD);

    assign in_ready = adv_ok && inner;
    assign step     = adv_ok && (!inner || in_valid);
    assign pix      = inner ? in_pix : 8'd0;

    always @(posedge clk) begin
        if (!rst_n) begin
            r <= 0; c <= 0;
        end else if (step) begin
            if (c == PWD-1) begin
                c <= 0;
                r <= (r == PH-1) ? 6'd0 : r + 1;
            end else
                c <= c + 1;
        end
    end
endmodule
