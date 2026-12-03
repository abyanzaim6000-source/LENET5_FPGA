// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
// Tool Version Limit: 2019.12
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// ==============================================================
`timescale 1ns/1ps
module lenet5_top_int8_control_s_axi
#(parameter
    C_S_AXI_ADDR_WIDTH = 8,
    C_S_AXI_DATA_WIDTH = 32
)(
    input  wire                          ACLK,
    input  wire                          ARESET,
    input  wire                          ACLK_EN,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0] AWADDR,
    input  wire                          AWVALID,
    output wire                          AWREADY,
    input  wire [C_S_AXI_DATA_WIDTH-1:0] WDATA,
    input  wire [C_S_AXI_DATA_WIDTH/8-1:0] WSTRB,
    input  wire                          WVALID,
    output wire                          WREADY,
    output wire [1:0]                    BRESP,
    output wire                          BVALID,
    input  wire                          BREADY,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0] ARADDR,
    input  wire                          ARVALID,
    output wire                          ARREADY,
    output wire [C_S_AXI_DATA_WIDTH-1:0] RDATA,
    output wire [1:0]                    RRESP,
    output wire                          RVALID,
    input  wire                          RREADY,
    output wire                          interrupt,
    output wire [63:0]                   image_r,
    output wire [63:0]                   c1_weights,
    output wire [63:0]                   c1_bias,
    output wire [31:0]                   c1_requant_mult,
    output wire [7:0]                    c1_requant_shift,
    output wire [63:0]                   c3_weights,
    output wire [63:0]                   c3_bias,
    output wire [31:0]                   c3_requant_mult,
    output wire [7:0]                    c3_requant_shift,
    output wire [63:0]                   c5_weights,
    output wire [63:0]                   c5_bias,
    output wire [31:0]                   c5_requant_mult,
    output wire [7:0]                    c5_requant_shift,
    output wire [63:0]                   f6_weights,
    output wire [63:0]                   f6_bias,
    output wire [31:0]                   f6_requant_mult,
    output wire [7:0]                    f6_requant_shift,
    output wire [63:0]                   output_weights,
    output wire [63:0]                   output_bias,
    output wire [31:0]                   output_x_scale,
    output wire [31:0]                   output_w_scale,
    output wire [63:0]                   result,
    output wire                          ap_start,
    input  wire                          ap_done,
    input  wire                          ap_ready,
    input  wire                          ap_idle
);
//------------------------Address Info-------------------
// 0x00 : Control signals
//        bit 0  - ap_start (Read/Write/COH)
//        bit 1  - ap_done (Read/COR)
//        bit 2  - ap_idle (Read)
//        bit 3  - ap_ready (Read/COR)
//        bit 7  - auto_restart (Read/Write)
//        bit 9  - interrupt (Read)
//        others - reserved
// 0x04 : Global Interrupt Enable Register
//        bit 0  - Global Interrupt Enable (Read/Write)
//        others - reserved
// 0x08 : IP Interrupt Enable Register (Read/Write)
//        bit 0 - enable ap_done interrupt (Read/Write)
//        bit 1 - enable ap_ready interrupt (Read/Write)
//        others - reserved
// 0x0c : IP Interrupt Status Register (Read/TOW)
//        bit 0 - ap_done (Read/TOW)
//        bit 1 - ap_ready (Read/TOW)
//        others - reserved
// 0x10 : Data signal of image_r
//        bit 31~0 - image_r[31:0] (Read/Write)
// 0x14 : Data signal of image_r
//        bit 31~0 - image_r[63:32] (Read/Write)
// 0x18 : reserved
// 0x1c : Data signal of c1_weights
//        bit 31~0 - c1_weights[31:0] (Read/Write)
// 0x20 : Data signal of c1_weights
//        bit 31~0 - c1_weights[63:32] (Read/Write)
// 0x24 : reserved
// 0x28 : Data signal of c1_bias
//        bit 31~0 - c1_bias[31:0] (Read/Write)
// 0x2c : Data signal of c1_bias
//        bit 31~0 - c1_bias[63:32] (Read/Write)
// 0x30 : reserved
// 0x34 : Data signal of c1_requant_mult
//        bit 31~0 - c1_requant_mult[31:0] (Read/Write)
// 0x38 : reserved
// 0x3c : Data signal of c1_requant_shift
//        bit 7~0 - c1_requant_shift[7:0] (Read/Write)
//        others  - reserved
// 0x40 : reserved
// 0x44 : Data signal of c3_weights
//        bit 31~0 - c3_weights[31:0] (Read/Write)
// 0x48 : Data signal of c3_weights
//        bit 31~0 - c3_weights[63:32] (Read/Write)
// 0x4c : reserved
// 0x50 : Data signal of c3_bias
//        bit 31~0 - c3_bias[31:0] (Read/Write)
// 0x54 : Data signal of c3_bias
//        bit 31~0 - c3_bias[63:32] (Read/Write)
// 0x58 : reserved
// 0x5c : Data signal of c3_requant_mult
//        bit 31~0 - c3_requant_mult[31:0] (Read/Write)
// 0x60 : reserved
// 0x64 : Data signal of c3_requant_shift
//        bit 7~0 - c3_requant_shift[7:0] (Read/Write)
//        others  - reserved
// 0x68 : reserved
// 0x6c : Data signal of c5_weights
//        bit 31~0 - c5_weights[31:0] (Read/Write)
// 0x70 : Data signal of c5_weights
//        bit 31~0 - c5_weights[63:32] (Read/Write)
// 0x74 : reserved
// 0x78 : Data signal of c5_bias
//        bit 31~0 - c5_bias[31:0] (Read/Write)
// 0x7c : Data signal of c5_bias
//        bit 31~0 - c5_bias[63:32] (Read/Write)
// 0x80 : reserved
// 0x84 : Data signal of c5_requant_mult
//        bit 31~0 - c5_requant_mult[31:0] (Read/Write)
// 0x88 : reserved
// 0x8c : Data signal of c5_requant_shift
//        bit 7~0 - c5_requant_shift[7:0] (Read/Write)
//        others  - reserved
// 0x90 : reserved
// 0x94 : Data signal of f6_weights
//        bit 31~0 - f6_weights[31:0] (Read/Write)
// 0x98 : Data signal of f6_weights
//        bit 31~0 - f6_weights[63:32] (Read/Write)
// 0x9c : reserved
// 0xa0 : Data signal of f6_bias
//        bit 31~0 - f6_bias[31:0] (Read/Write)
// 0xa4 : Data signal of f6_bias
//        bit 31~0 - f6_bias[63:32] (Read/Write)
// 0xa8 : reserved
// 0xac : Data signal of f6_requant_mult
//        bit 31~0 - f6_requant_mult[31:0] (Read/Write)
// 0xb0 : reserved
// 0xb4 : Data signal of f6_requant_shift
//        bit 7~0 - f6_requant_shift[7:0] (Read/Write)
//        others  - reserved
// 0xb8 : reserved
// 0xbc : Data signal of output_weights
//        bit 31~0 - output_weights[31:0] (Read/Write)
// 0xc0 : Data signal of output_weights
//        bit 31~0 - output_weights[63:32] (Read/Write)
// 0xc4 : reserved
// 0xc8 : Data signal of output_bias
//        bit 31~0 - output_bias[31:0] (Read/Write)
// 0xcc : Data signal of output_bias
//        bit 31~0 - output_bias[63:32] (Read/Write)
// 0xd0 : reserved
// 0xd4 : Data signal of output_x_scale
//        bit 31~0 - output_x_scale[31:0] (Read/Write)
// 0xd8 : reserved
// 0xdc : Data signal of output_w_scale
//        bit 31~0 - output_w_scale[31:0] (Read/Write)
// 0xe0 : reserved
// 0xe4 : Data signal of result
//        bit 31~0 - result[31:0] (Read/Write)
// 0xe8 : Data signal of result
//        bit 31~0 - result[63:32] (Read/Write)
// 0xec : reserved
// (SC = Self Clear, COR = Clear on Read, TOW = Toggle on Write, COH = Clear on Handshake)

//------------------------Parameter----------------------
localparam
    ADDR_AP_CTRL                 = 8'h00,
    ADDR_GIE                     = 8'h04,
    ADDR_IER                     = 8'h08,
    ADDR_ISR                     = 8'h0c,
    ADDR_IMAGE_R_DATA_0          = 8'h10,
    ADDR_IMAGE_R_DATA_1          = 8'h14,
    ADDR_IMAGE_R_CTRL            = 8'h18,
    ADDR_C1_WEIGHTS_DATA_0       = 8'h1c,
    ADDR_C1_WEIGHTS_DATA_1       = 8'h20,
    ADDR_C1_WEIGHTS_CTRL         = 8'h24,
    ADDR_C1_BIAS_DATA_0          = 8'h28,
    ADDR_C1_BIAS_DATA_1          = 8'h2c,
    ADDR_C1_BIAS_CTRL            = 8'h30,
    ADDR_C1_REQUANT_MULT_DATA_0  = 8'h34,
    ADDR_C1_REQUANT_MULT_CTRL    = 8'h38,
    ADDR_C1_REQUANT_SHIFT_DATA_0 = 8'h3c,
    ADDR_C1_REQUANT_SHIFT_CTRL   = 8'h40,
    ADDR_C3_WEIGHTS_DATA_0       = 8'h44,
    ADDR_C3_WEIGHTS_DATA_1       = 8'h48,
    ADDR_C3_WEIGHTS_CTRL         = 8'h4c,
    ADDR_C3_BIAS_DATA_0          = 8'h50,
    ADDR_C3_BIAS_DATA_1          = 8'h54,
    ADDR_C3_BIAS_CTRL            = 8'h58,
    ADDR_C3_REQUANT_MULT_DATA_0  = 8'h5c,
    ADDR_C3_REQUANT_MULT_CTRL    = 8'h60,
    ADDR_C3_REQUANT_SHIFT_DATA_0 = 8'h64,
    ADDR_C3_REQUANT_SHIFT_CTRL   = 8'h68,
    ADDR_C5_WEIGHTS_DATA_0       = 8'h6c,
    ADDR_C5_WEIGHTS_DATA_1       = 8'h70,
    ADDR_C5_WEIGHTS_CTRL         = 8'h74,
    ADDR_C5_BIAS_DATA_0          = 8'h78,
    ADDR_C5_BIAS_DATA_1          = 8'h7c,
    ADDR_C5_BIAS_CTRL            = 8'h80,
    ADDR_C5_REQUANT_MULT_DATA_0  = 8'h84,
    ADDR_C5_REQUANT_MULT_CTRL    = 8'h88,
    ADDR_C5_REQUANT_SHIFT_DATA_0 = 8'h8c,
    ADDR_C5_REQUANT_SHIFT_CTRL   = 8'h90,
    ADDR_F6_WEIGHTS_DATA_0       = 8'h94,
    ADDR_F6_WEIGHTS_DATA_1       = 8'h98,
    ADDR_F6_WEIGHTS_CTRL         = 8'h9c,
    ADDR_F6_BIAS_DATA_0          = 8'ha0,
    ADDR_F6_BIAS_DATA_1          = 8'ha4,
    ADDR_F6_BIAS_CTRL            = 8'ha8,
    ADDR_F6_REQUANT_MULT_DATA_0  = 8'hac,
    ADDR_F6_REQUANT_MULT_CTRL    = 8'hb0,
    ADDR_F6_REQUANT_SHIFT_DATA_0 = 8'hb4,
    ADDR_F6_REQUANT_SHIFT_CTRL   = 8'hb8,
    ADDR_OUTPUT_WEIGHTS_DATA_0   = 8'hbc,
    ADDR_OUTPUT_WEIGHTS_DATA_1   = 8'hc0,
    ADDR_OUTPUT_WEIGHTS_CTRL     = 8'hc4,
    ADDR_OUTPUT_BIAS_DATA_0      = 8'hc8,
    ADDR_OUTPUT_BIAS_DATA_1      = 8'hcc,
    ADDR_OUTPUT_BIAS_CTRL        = 8'hd0,
    ADDR_OUTPUT_X_SCALE_DATA_0   = 8'hd4,
    ADDR_OUTPUT_X_SCALE_CTRL     = 8'hd8,
    ADDR_OUTPUT_W_SCALE_DATA_0   = 8'hdc,
    ADDR_OUTPUT_W_SCALE_CTRL     = 8'he0,
    ADDR_RESULT_DATA_0           = 8'he4,
    ADDR_RESULT_DATA_1           = 8'he8,
    ADDR_RESULT_CTRL             = 8'hec,
    WRIDLE                       = 2'd0,
    WRDATA                       = 2'd1,
    WRRESP                       = 2'd2,
    WRRESET                      = 2'd3,
    RDIDLE                       = 2'd0,
    RDDATA                       = 2'd1,
    RDRESET                      = 2'd2,
    ADDR_BITS                = 8;

//------------------------Local signal-------------------
    reg  [1:0]                    wstate = WRRESET;
    reg  [1:0]                    wnext;
    reg  [ADDR_BITS-1:0]          waddr;
    wire [C_S_AXI_DATA_WIDTH-1:0] wmask;
    wire                          aw_hs;
    wire                          w_hs;
    reg  [1:0]                    rstate = RDRESET;
    reg  [1:0]                    rnext;
    reg  [C_S_AXI_DATA_WIDTH-1:0] rdata;
    wire                          ar_hs;
    wire [ADDR_BITS-1:0]          raddr;
    // internal registers
    reg                           int_ap_idle;
    reg                           int_ap_ready = 1'b0;
    wire                          task_ap_ready;
    reg                           int_ap_done = 1'b0;
    wire                          task_ap_done;
    reg                           int_task_ap_done = 1'b0;
    reg                           int_ap_start = 1'b0;
    reg                           int_interrupt = 1'b0;
    reg                           int_auto_restart = 1'b0;
    reg                           auto_restart_status = 1'b0;
    wire                          auto_restart_done;
    reg                           int_gie = 1'b0;
    reg  [1:0]                    int_ier = 2'b0;
    reg  [1:0]                    int_isr = 2'b0;
    reg  [63:0]                   int_image_r = 'b0;
    reg  [63:0]                   int_c1_weights = 'b0;
    reg  [63:0]                   int_c1_bias = 'b0;
    reg  [31:0]                   int_c1_requant_mult = 'b0;
    reg  [7:0]                    int_c1_requant_shift = 'b0;
    reg  [63:0]                   int_c3_weights = 'b0;
    reg  [63:0]                   int_c3_bias = 'b0;
    reg  [31:0]                   int_c3_requant_mult = 'b0;
    reg  [7:0]                    int_c3_requant_shift = 'b0;
    reg  [63:0]                   int_c5_weights = 'b0;
    reg  [63:0]                   int_c5_bias = 'b0;
    reg  [31:0]                   int_c5_requant_mult = 'b0;
    reg  [7:0]                    int_c5_requant_shift = 'b0;
    reg  [63:0]                   int_f6_weights = 'b0;
    reg  [63:0]                   int_f6_bias = 'b0;
    reg  [31:0]                   int_f6_requant_mult = 'b0;
    reg  [7:0]                    int_f6_requant_shift = 'b0;
    reg  [63:0]                   int_output_weights = 'b0;
    reg  [63:0]                   int_output_bias = 'b0;
    reg  [31:0]                   int_output_x_scale = 'b0;
    reg  [31:0]                   int_output_w_scale = 'b0;
    reg  [63:0]                   int_result = 'b0;

//------------------------Instantiation------------------


//------------------------AXI write fsm------------------
assign AWREADY = (wstate == WRIDLE);
assign WREADY  = (wstate == WRDATA);
assign BRESP   = 2'b00;  // OKAY
assign BVALID  = (wstate == WRRESP);
assign wmask   = { {8{WSTRB[3]}}, {8{WSTRB[2]}}, {8{WSTRB[1]}}, {8{WSTRB[0]}} };
assign aw_hs   = AWVALID & AWREADY;
assign w_hs    = WVALID & WREADY;

// wstate
always @(posedge ACLK) begin
    if (ARESET)
        wstate <= WRRESET;
    else if (ACLK_EN)
        wstate <= wnext;
end

// wnext
always @(*) begin
    case (wstate)
        WRIDLE:
            if (AWVALID)
                wnext = WRDATA;
            else
                wnext = WRIDLE;
        WRDATA:
            if (WVALID)
                wnext = WRRESP;
            else
                wnext = WRDATA;
        WRRESP:
            if (BREADY)
                wnext = WRIDLE;
            else
                wnext = WRRESP;
        default:
            wnext = WRIDLE;
    endcase
end

// waddr
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (aw_hs)
            waddr <= AWADDR[ADDR_BITS-1:0];
    end
end

//------------------------AXI read fsm-------------------
assign ARREADY = (rstate == RDIDLE);
assign RDATA   = rdata;
assign RRESP   = 2'b00;  // OKAY
assign RVALID  = (rstate == RDDATA);
assign ar_hs   = ARVALID & ARREADY;
assign raddr   = ARADDR[ADDR_BITS-1:0];

// rstate
always @(posedge ACLK) begin
    if (ARESET)
        rstate <= RDRESET;
    else if (ACLK_EN)
        rstate <= rnext;
end

// rnext
always @(*) begin
    case (rstate)
        RDIDLE:
            if (ARVALID)
                rnext = RDDATA;
            else
                rnext = RDIDLE;
        RDDATA:
            if (RREADY & RVALID)
                rnext = RDIDLE;
            else
                rnext = RDDATA;
        default:
            rnext = RDIDLE;
    endcase
end

// rdata
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (ar_hs) begin
            rdata <= 'b0;
            case (raddr)
                ADDR_AP_CTRL: begin
                    rdata[0] <= int_ap_start;
                    rdata[1] <= int_task_ap_done;
                    rdata[2] <= int_ap_idle;
                    rdata[3] <= int_ap_ready;
                    rdata[7] <= int_auto_restart;
                    rdata[9] <= int_interrupt;
                end
                ADDR_GIE: begin
                    rdata <= int_gie;
                end
                ADDR_IER: begin
                    rdata <= int_ier;
                end
                ADDR_ISR: begin
                    rdata <= int_isr;
                end
                ADDR_IMAGE_R_DATA_0: begin
                    rdata <= int_image_r[31:0];
                end
                ADDR_IMAGE_R_DATA_1: begin
                    rdata <= int_image_r[63:32];
                end
                ADDR_C1_WEIGHTS_DATA_0: begin
                    rdata <= int_c1_weights[31:0];
                end
                ADDR_C1_WEIGHTS_DATA_1: begin
                    rdata <= int_c1_weights[63:32];
                end
                ADDR_C1_BIAS_DATA_0: begin
                    rdata <= int_c1_bias[31:0];
                end
                ADDR_C1_BIAS_DATA_1: begin
                    rdata <= int_c1_bias[63:32];
                end
                ADDR_C1_REQUANT_MULT_DATA_0: begin
                    rdata <= int_c1_requant_mult[31:0];
                end
                ADDR_C1_REQUANT_SHIFT_DATA_0: begin
                    rdata <= int_c1_requant_shift[7:0];
                end
                ADDR_C3_WEIGHTS_DATA_0: begin
                    rdata <= int_c3_weights[31:0];
                end
                ADDR_C3_WEIGHTS_DATA_1: begin
                    rdata <= int_c3_weights[63:32];
                end
                ADDR_C3_BIAS_DATA_0: begin
                    rdata <= int_c3_bias[31:0];
                end
                ADDR_C3_BIAS_DATA_1: begin
                    rdata <= int_c3_bias[63:32];
                end
                ADDR_C3_REQUANT_MULT_DATA_0: begin
                    rdata <= int_c3_requant_mult[31:0];
                end
                ADDR_C3_REQUANT_SHIFT_DATA_0: begin
                    rdata <= int_c3_requant_shift[7:0];
                end
                ADDR_C5_WEIGHTS_DATA_0: begin
                    rdata <= int_c5_weights[31:0];
                end
                ADDR_C5_WEIGHTS_DATA_1: begin
                    rdata <= int_c5_weights[63:32];
                end
                ADDR_C5_BIAS_DATA_0: begin
                    rdata <= int_c5_bias[31:0];
                end
                ADDR_C5_BIAS_DATA_1: begin
                    rdata <= int_c5_bias[63:32];
                end
                ADDR_C5_REQUANT_MULT_DATA_0: begin
                    rdata <= int_c5_requant_mult[31:0];
                end
                ADDR_C5_REQUANT_SHIFT_DATA_0: begin
                    rdata <= int_c5_requant_shift[7:0];
                end
                ADDR_F6_WEIGHTS_DATA_0: begin
                    rdata <= int_f6_weights[31:0];
                end
                ADDR_F6_WEIGHTS_DATA_1: begin
                    rdata <= int_f6_weights[63:32];
                end
                ADDR_F6_BIAS_DATA_0: begin
                    rdata <= int_f6_bias[31:0];
                end
                ADDR_F6_BIAS_DATA_1: begin
                    rdata <= int_f6_bias[63:32];
                end
                ADDR_F6_REQUANT_MULT_DATA_0: begin
                    rdata <= int_f6_requant_mult[31:0];
                end
                ADDR_F6_REQUANT_SHIFT_DATA_0: begin
                    rdata <= int_f6_requant_shift[7:0];
                end
                ADDR_OUTPUT_WEIGHTS_DATA_0: begin
                    rdata <= int_output_weights[31:0];
                end
                ADDR_OUTPUT_WEIGHTS_DATA_1: begin
                    rdata <= int_output_weights[63:32];
                end
                ADDR_OUTPUT_BIAS_DATA_0: begin
                    rdata <= int_output_bias[31:0];
                end
                ADDR_OUTPUT_BIAS_DATA_1: begin
                    rdata <= int_output_bias[63:32];
                end
                ADDR_OUTPUT_X_SCALE_DATA_0: begin
                    rdata <= int_output_x_scale[31:0];
                end
                ADDR_OUTPUT_W_SCALE_DATA_0: begin
                    rdata <= int_output_w_scale[31:0];
                end
                ADDR_RESULT_DATA_0: begin
                    rdata <= int_result[31:0];
                end
                ADDR_RESULT_DATA_1: begin
                    rdata <= int_result[63:32];
                end
            endcase
        end
    end
end


//------------------------Register logic-----------------
assign interrupt         = int_interrupt;
assign ap_start          = int_ap_start;
assign task_ap_done      = (ap_done && !auto_restart_status) || auto_restart_done;
assign task_ap_ready     = ap_ready && !int_auto_restart;
assign auto_restart_done = auto_restart_status && (ap_idle && !int_ap_idle);
assign image_r           = int_image_r;
assign c1_weights        = int_c1_weights;
assign c1_bias           = int_c1_bias;
assign c1_requant_mult   = int_c1_requant_mult;
assign c1_requant_shift  = int_c1_requant_shift;
assign c3_weights        = int_c3_weights;
assign c3_bias           = int_c3_bias;
assign c3_requant_mult   = int_c3_requant_mult;
assign c3_requant_shift  = int_c3_requant_shift;
assign c5_weights        = int_c5_weights;
assign c5_bias           = int_c5_bias;
assign c5_requant_mult   = int_c5_requant_mult;
assign c5_requant_shift  = int_c5_requant_shift;
assign f6_weights        = int_f6_weights;
assign f6_bias           = int_f6_bias;
assign f6_requant_mult   = int_f6_requant_mult;
assign f6_requant_shift  = int_f6_requant_shift;
assign output_weights    = int_output_weights;
assign output_bias       = int_output_bias;
assign output_x_scale    = int_output_x_scale;
assign output_w_scale    = int_output_w_scale;
assign result            = int_result;
// int_interrupt
always @(posedge ACLK) begin
    if (ARESET)
        int_interrupt <= 1'b0;
    else if (ACLK_EN) begin
        if (int_gie && (|int_isr))
            int_interrupt <= 1'b1;
        else
            int_interrupt <= 1'b0;
    end
end

// int_ap_start
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_start <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_AP_CTRL && WSTRB[0] && WDATA[0])
            int_ap_start <= 1'b1;
        else if (ap_ready)
            int_ap_start <= int_auto_restart; // clear on handshake/auto restart
    end
end

// int_ap_done
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_done <= 1'b0;
    else if (ACLK_EN) begin
            int_ap_done <= ap_done;
    end
end

// int_task_ap_done
always @(posedge ACLK) begin
    if (ARESET)
        int_task_ap_done <= 1'b0;
    else if (ACLK_EN) begin
        if (task_ap_done)
            int_task_ap_done <= 1'b1;
        else if (ar_hs && raddr == ADDR_AP_CTRL)
            int_task_ap_done <= 1'b0; // clear on read
    end
end

// int_ap_idle
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_idle <= 1'b0;
    else if (ACLK_EN) begin
            int_ap_idle <= ap_idle;
    end
end

// int_ap_ready
always @(posedge ACLK) begin
    if (ARESET)
        int_ap_ready <= 1'b0;
    else if (ACLK_EN) begin
        if (task_ap_ready)
            int_ap_ready <= 1'b1;
        else if (ar_hs && raddr == ADDR_AP_CTRL)
            int_ap_ready <= 1'b0;
    end
end

// int_auto_restart
always @(posedge ACLK) begin
    if (ARESET)
        int_auto_restart <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_AP_CTRL && WSTRB[0])
            int_auto_restart <=  WDATA[7];
    end
end

// auto_restart_status
always @(posedge ACLK) begin
    if (ARESET)
        auto_restart_status <= 1'b0;
    else if (ACLK_EN) begin
        if (int_auto_restart)
            auto_restart_status <= 1'b1;
        else if (ap_idle)
            auto_restart_status <= 1'b0;
    end
end

// int_gie
always @(posedge ACLK) begin
    if (ARESET)
        int_gie <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_GIE && WSTRB[0])
            int_gie <= WDATA[0];
    end
end

// int_ier
always @(posedge ACLK) begin
    if (ARESET)
        int_ier <= 1'b0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_IER && WSTRB[0])
            int_ier <= WDATA[1:0];
    end
end

// int_isr[0]
always @(posedge ACLK) begin
    if (ARESET)
        int_isr[0] <= 1'b0;
    else if (ACLK_EN) begin
        if (int_ier[0] & ap_done)
            int_isr[0] <= 1'b1;
        else if (w_hs && waddr == ADDR_ISR && WSTRB[0])
            int_isr[0] <= int_isr[0] ^ WDATA[0]; // toggle on write
    end
end

// int_isr[1]
always @(posedge ACLK) begin
    if (ARESET)
        int_isr[1] <= 1'b0;
    else if (ACLK_EN) begin
        if (int_ier[1] & ap_ready)
            int_isr[1] <= 1'b1;
        else if (w_hs && waddr == ADDR_ISR && WSTRB[0])
            int_isr[1] <= int_isr[1] ^ WDATA[1]; // toggle on write
    end
end

// int_image_r[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_image_r[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_IMAGE_R_DATA_0)
            int_image_r[31:0] <= (WDATA[31:0] & wmask) | (int_image_r[31:0] & ~wmask);
    end
end

// int_image_r[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_image_r[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_IMAGE_R_DATA_1)
            int_image_r[63:32] <= (WDATA[31:0] & wmask) | (int_image_r[63:32] & ~wmask);
    end
end

// int_c1_weights[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_weights[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_WEIGHTS_DATA_0)
            int_c1_weights[31:0] <= (WDATA[31:0] & wmask) | (int_c1_weights[31:0] & ~wmask);
    end
end

// int_c1_weights[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_weights[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_WEIGHTS_DATA_1)
            int_c1_weights[63:32] <= (WDATA[31:0] & wmask) | (int_c1_weights[63:32] & ~wmask);
    end
end

// int_c1_bias[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_bias[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_BIAS_DATA_0)
            int_c1_bias[31:0] <= (WDATA[31:0] & wmask) | (int_c1_bias[31:0] & ~wmask);
    end
end

// int_c1_bias[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_bias[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_BIAS_DATA_1)
            int_c1_bias[63:32] <= (WDATA[31:0] & wmask) | (int_c1_bias[63:32] & ~wmask);
    end
end

// int_c1_requant_mult[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_requant_mult[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_REQUANT_MULT_DATA_0)
            int_c1_requant_mult[31:0] <= (WDATA[31:0] & wmask) | (int_c1_requant_mult[31:0] & ~wmask);
    end
end

// int_c1_requant_shift[7:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c1_requant_shift[7:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C1_REQUANT_SHIFT_DATA_0)
            int_c1_requant_shift[7:0] <= (WDATA[31:0] & wmask) | (int_c1_requant_shift[7:0] & ~wmask);
    end
end

// int_c3_weights[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_weights[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_WEIGHTS_DATA_0)
            int_c3_weights[31:0] <= (WDATA[31:0] & wmask) | (int_c3_weights[31:0] & ~wmask);
    end
end

// int_c3_weights[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_weights[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_WEIGHTS_DATA_1)
            int_c3_weights[63:32] <= (WDATA[31:0] & wmask) | (int_c3_weights[63:32] & ~wmask);
    end
end

// int_c3_bias[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_bias[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_BIAS_DATA_0)
            int_c3_bias[31:0] <= (WDATA[31:0] & wmask) | (int_c3_bias[31:0] & ~wmask);
    end
end

// int_c3_bias[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_bias[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_BIAS_DATA_1)
            int_c3_bias[63:32] <= (WDATA[31:0] & wmask) | (int_c3_bias[63:32] & ~wmask);
    end
end

// int_c3_requant_mult[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_requant_mult[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_REQUANT_MULT_DATA_0)
            int_c3_requant_mult[31:0] <= (WDATA[31:0] & wmask) | (int_c3_requant_mult[31:0] & ~wmask);
    end
end

// int_c3_requant_shift[7:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c3_requant_shift[7:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C3_REQUANT_SHIFT_DATA_0)
            int_c3_requant_shift[7:0] <= (WDATA[31:0] & wmask) | (int_c3_requant_shift[7:0] & ~wmask);
    end
end

// int_c5_weights[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_weights[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_WEIGHTS_DATA_0)
            int_c5_weights[31:0] <= (WDATA[31:0] & wmask) | (int_c5_weights[31:0] & ~wmask);
    end
end

// int_c5_weights[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_weights[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_WEIGHTS_DATA_1)
            int_c5_weights[63:32] <= (WDATA[31:0] & wmask) | (int_c5_weights[63:32] & ~wmask);
    end
end

// int_c5_bias[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_bias[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_BIAS_DATA_0)
            int_c5_bias[31:0] <= (WDATA[31:0] & wmask) | (int_c5_bias[31:0] & ~wmask);
    end
end

// int_c5_bias[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_bias[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_BIAS_DATA_1)
            int_c5_bias[63:32] <= (WDATA[31:0] & wmask) | (int_c5_bias[63:32] & ~wmask);
    end
end

// int_c5_requant_mult[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_requant_mult[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_REQUANT_MULT_DATA_0)
            int_c5_requant_mult[31:0] <= (WDATA[31:0] & wmask) | (int_c5_requant_mult[31:0] & ~wmask);
    end
end

// int_c5_requant_shift[7:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_c5_requant_shift[7:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_C5_REQUANT_SHIFT_DATA_0)
            int_c5_requant_shift[7:0] <= (WDATA[31:0] & wmask) | (int_c5_requant_shift[7:0] & ~wmask);
    end
end

// int_f6_weights[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_weights[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_WEIGHTS_DATA_0)
            int_f6_weights[31:0] <= (WDATA[31:0] & wmask) | (int_f6_weights[31:0] & ~wmask);
    end
end

// int_f6_weights[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_weights[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_WEIGHTS_DATA_1)
            int_f6_weights[63:32] <= (WDATA[31:0] & wmask) | (int_f6_weights[63:32] & ~wmask);
    end
end

// int_f6_bias[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_bias[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_BIAS_DATA_0)
            int_f6_bias[31:0] <= (WDATA[31:0] & wmask) | (int_f6_bias[31:0] & ~wmask);
    end
end

// int_f6_bias[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_bias[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_BIAS_DATA_1)
            int_f6_bias[63:32] <= (WDATA[31:0] & wmask) | (int_f6_bias[63:32] & ~wmask);
    end
end

// int_f6_requant_mult[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_requant_mult[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_REQUANT_MULT_DATA_0)
            int_f6_requant_mult[31:0] <= (WDATA[31:0] & wmask) | (int_f6_requant_mult[31:0] & ~wmask);
    end
end

// int_f6_requant_shift[7:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_f6_requant_shift[7:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_F6_REQUANT_SHIFT_DATA_0)
            int_f6_requant_shift[7:0] <= (WDATA[31:0] & wmask) | (int_f6_requant_shift[7:0] & ~wmask);
    end
end

// int_output_weights[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_weights[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_WEIGHTS_DATA_0)
            int_output_weights[31:0] <= (WDATA[31:0] & wmask) | (int_output_weights[31:0] & ~wmask);
    end
end

// int_output_weights[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_weights[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_WEIGHTS_DATA_1)
            int_output_weights[63:32] <= (WDATA[31:0] & wmask) | (int_output_weights[63:32] & ~wmask);
    end
end

// int_output_bias[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_bias[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_BIAS_DATA_0)
            int_output_bias[31:0] <= (WDATA[31:0] & wmask) | (int_output_bias[31:0] & ~wmask);
    end
end

// int_output_bias[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_bias[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_BIAS_DATA_1)
            int_output_bias[63:32] <= (WDATA[31:0] & wmask) | (int_output_bias[63:32] & ~wmask);
    end
end

// int_output_x_scale[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_x_scale[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_X_SCALE_DATA_0)
            int_output_x_scale[31:0] <= (WDATA[31:0] & wmask) | (int_output_x_scale[31:0] & ~wmask);
    end
end

// int_output_w_scale[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_output_w_scale[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_OUTPUT_W_SCALE_DATA_0)
            int_output_w_scale[31:0] <= (WDATA[31:0] & wmask) | (int_output_w_scale[31:0] & ~wmask);
    end
end

// int_result[31:0]
always @(posedge ACLK) begin
    if (ARESET)
        int_result[31:0] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_RESULT_DATA_0)
            int_result[31:0] <= (WDATA[31:0] & wmask) | (int_result[31:0] & ~wmask);
    end
end

// int_result[63:32]
always @(posedge ACLK) begin
    if (ARESET)
        int_result[63:32] <= 0;
    else if (ACLK_EN) begin
        if (w_hs && waddr == ADDR_RESULT_DATA_1)
            int_result[63:32] <= (WDATA[31:0] & wmask) | (int_result[63:32] & ~wmask);
    end
end

//synthesis translate_off
always @(posedge ACLK) begin
    if (ACLK_EN) begin
        if (int_gie & ~int_isr[0] & int_ier[0] & ap_done)
            $display ("// Interrupt Monitor : interrupt for ap_done detected @ \"%0t\"", $time);
        if (int_gie & ~int_isr[1] & int_ier[1] & ap_ready)
            $display ("// Interrupt Monitor : interrupt for ap_ready detected @ \"%0t\"", $time);
    end
end
//synthesis translate_on

//------------------------Memory logic-------------------

endmodule
