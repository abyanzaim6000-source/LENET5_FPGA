// ============================================================================
// window_gen.v  -  Line-buffer based K x K sliding-window generator
// ----------------------------------------------------------------------------
// Pixels arrive in raster order (in_valid = 1 when a pixel is present).
// (K-1) line buffers hold previous rows, so each pixel is fetched ONCE.
// win_flat[(r*K + c)*8 +: 8] = window row r (0 = top), column c (0 = left).
// win_valid pulses for one cycle after each step that completes a window.
// ============================================================================
module window_gen #(
    parameter IMG_W = 32,
    parameter IMG_H = 32,
    parameter K     = 5
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire             in_valid,
    input  wire [7:0]       in_pix,
    output reg              win_valid,
    output wire [K*K*8-1:0] win_flat
);
    reg [7:0] lb  [0:(K-1)*IMG_W-1];   // lb[i*IMG_W + col] = row (current-1-i)
    reg [7:0] win [0:K*K-1];
    reg [5:0] col, row;
    integer r, c;

    always @(posedge clk) begin
        if (!rst_n) begin
            col <= 0; row <= 0; win_valid <= 1'b0;
        end else begin
            win_valid <= 1'b0;
            if (in_valid) begin
                for (r = 0; r < K; r = r + 1)
                    for (c = 0; c < K-1; c = c + 1)
                        win[r*K+c] <= win[r*K+c+1];
                for (r = 0; r < K-1; r = r + 1)
                    win[r*K+K-1] <= lb[(K-2-r)*IMG_W + col];
                win[(K-1)*K+K-1] <= in_pix;
                lb[col] <= in_pix;
                for (r = 1; r < K-1; r = r + 1)
                    lb[r*IMG_W + col] <= lb[(r-1)*IMG_W + col];
                win_valid <= (row >= K-1) && (col >= K-1);
                if (col == IMG_W-1) begin
                    col <= 0;
                    row <= (row == IMG_H-1) ? 6'd0 : row + 1;
                end else
                    col <= col + 1;
            end
        end
    end

    genvar g;
    generate
        for (g = 0; g < K*K; g = g + 1) begin : FLAT
            assign win_flat[g*8 +: 8] = win[g];
        end
    endgenerate
endmodule
