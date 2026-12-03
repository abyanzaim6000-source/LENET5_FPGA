// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
// Tool Version Limit: 2019.12
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// ==============================================================
// control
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

#define XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL               0x00
#define XLENET5_TOP_INT8_CONTROL_ADDR_GIE                   0x04
#define XLENET5_TOP_INT8_CONTROL_ADDR_IER                   0x08
#define XLENET5_TOP_INT8_CONTROL_ADDR_ISR                   0x0c
#define XLENET5_TOP_INT8_CONTROL_ADDR_IMAGE_R_DATA          0x10
#define XLENET5_TOP_INT8_CONTROL_BITS_IMAGE_R_DATA          64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C1_WEIGHTS_DATA       0x1c
#define XLENET5_TOP_INT8_CONTROL_BITS_C1_WEIGHTS_DATA       64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C1_BIAS_DATA          0x28
#define XLENET5_TOP_INT8_CONTROL_BITS_C1_BIAS_DATA          64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_MULT_DATA  0x34
#define XLENET5_TOP_INT8_CONTROL_BITS_C1_REQUANT_MULT_DATA  32
#define XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_SHIFT_DATA 0x3c
#define XLENET5_TOP_INT8_CONTROL_BITS_C1_REQUANT_SHIFT_DATA 8
#define XLENET5_TOP_INT8_CONTROL_ADDR_C3_WEIGHTS_DATA       0x44
#define XLENET5_TOP_INT8_CONTROL_BITS_C3_WEIGHTS_DATA       64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C3_BIAS_DATA          0x50
#define XLENET5_TOP_INT8_CONTROL_BITS_C3_BIAS_DATA          64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_MULT_DATA  0x5c
#define XLENET5_TOP_INT8_CONTROL_BITS_C3_REQUANT_MULT_DATA  32
#define XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_SHIFT_DATA 0x64
#define XLENET5_TOP_INT8_CONTROL_BITS_C3_REQUANT_SHIFT_DATA 8
#define XLENET5_TOP_INT8_CONTROL_ADDR_C5_WEIGHTS_DATA       0x6c
#define XLENET5_TOP_INT8_CONTROL_BITS_C5_WEIGHTS_DATA       64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C5_BIAS_DATA          0x78
#define XLENET5_TOP_INT8_CONTROL_BITS_C5_BIAS_DATA          64
#define XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_MULT_DATA  0x84
#define XLENET5_TOP_INT8_CONTROL_BITS_C5_REQUANT_MULT_DATA  32
#define XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_SHIFT_DATA 0x8c
#define XLENET5_TOP_INT8_CONTROL_BITS_C5_REQUANT_SHIFT_DATA 8
#define XLENET5_TOP_INT8_CONTROL_ADDR_F6_WEIGHTS_DATA       0x94
#define XLENET5_TOP_INT8_CONTROL_BITS_F6_WEIGHTS_DATA       64
#define XLENET5_TOP_INT8_CONTROL_ADDR_F6_BIAS_DATA          0xa0
#define XLENET5_TOP_INT8_CONTROL_BITS_F6_BIAS_DATA          64
#define XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_MULT_DATA  0xac
#define XLENET5_TOP_INT8_CONTROL_BITS_F6_REQUANT_MULT_DATA  32
#define XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_SHIFT_DATA 0xb4
#define XLENET5_TOP_INT8_CONTROL_BITS_F6_REQUANT_SHIFT_DATA 8
#define XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_WEIGHTS_DATA   0xbc
#define XLENET5_TOP_INT8_CONTROL_BITS_OUTPUT_WEIGHTS_DATA   64
#define XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_BIAS_DATA      0xc8
#define XLENET5_TOP_INT8_CONTROL_BITS_OUTPUT_BIAS_DATA      64
#define XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_X_SCALE_DATA   0xd4
#define XLENET5_TOP_INT8_CONTROL_BITS_OUTPUT_X_SCALE_DATA   32
#define XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_W_SCALE_DATA   0xdc
#define XLENET5_TOP_INT8_CONTROL_BITS_OUTPUT_W_SCALE_DATA   32
#define XLENET5_TOP_INT8_CONTROL_ADDR_RESULT_DATA           0xe4
#define XLENET5_TOP_INT8_CONTROL_BITS_RESULT_DATA           64

