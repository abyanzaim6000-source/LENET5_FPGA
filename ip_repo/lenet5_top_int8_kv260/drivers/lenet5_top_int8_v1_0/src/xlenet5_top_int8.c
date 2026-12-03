// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
// Tool Version Limit: 2019.12
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// ==============================================================
/***************************** Include Files *********************************/
#include "xlenet5_top_int8.h"

/************************** Function Implementation *************************/
#ifndef __linux__
int XLenet5_top_int8_CfgInitialize(XLenet5_top_int8 *InstancePtr, XLenet5_top_int8_Config *ConfigPtr) {
    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(ConfigPtr != NULL);

    InstancePtr->Control_BaseAddress = ConfigPtr->Control_BaseAddress;
    InstancePtr->IsReady = XIL_COMPONENT_IS_READY;

    return XST_SUCCESS;
}
#endif

void XLenet5_top_int8_Start(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL) & 0x80;
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL, Data | 0x01);
}

u32 XLenet5_top_int8_IsDone(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL);
    return (Data >> 1) & 0x1;
}

u32 XLenet5_top_int8_IsIdle(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL);
    return (Data >> 2) & 0x1;
}

u32 XLenet5_top_int8_IsReady(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL);
    // check ap_start to see if the pcore is ready for next input
    return !(Data & 0x1);
}

void XLenet5_top_int8_EnableAutoRestart(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL, 0x80);
}

void XLenet5_top_int8_DisableAutoRestart(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_AP_CTRL, 0);
}

void XLenet5_top_int8_Set_image_r(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IMAGE_R_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IMAGE_R_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_image_r(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IMAGE_R_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IMAGE_R_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c1_weights(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_WEIGHTS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_WEIGHTS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c1_weights(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_WEIGHTS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_WEIGHTS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c1_bias(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_BIAS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_BIAS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c1_bias(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_BIAS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_BIAS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c1_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_MULT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c1_requant_mult(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_MULT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_c1_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_SHIFT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c1_requant_shift(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C1_REQUANT_SHIFT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_c3_weights(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_WEIGHTS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_WEIGHTS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c3_weights(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_WEIGHTS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_WEIGHTS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c3_bias(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_BIAS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_BIAS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c3_bias(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_BIAS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_BIAS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c3_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_MULT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c3_requant_mult(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_MULT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_c3_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_SHIFT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c3_requant_shift(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C3_REQUANT_SHIFT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_c5_weights(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_WEIGHTS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_WEIGHTS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c5_weights(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_WEIGHTS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_WEIGHTS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c5_bias(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_BIAS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_BIAS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_c5_bias(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_BIAS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_BIAS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_c5_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_MULT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c5_requant_mult(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_MULT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_c5_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_SHIFT_DATA, Data);
}

u32 XLenet5_top_int8_Get_c5_requant_shift(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_C5_REQUANT_SHIFT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_f6_weights(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_WEIGHTS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_WEIGHTS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_f6_weights(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_WEIGHTS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_WEIGHTS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_f6_bias(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_BIAS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_BIAS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_f6_bias(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_BIAS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_BIAS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_f6_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_MULT_DATA, Data);
}

u32 XLenet5_top_int8_Get_f6_requant_mult(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_MULT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_f6_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_SHIFT_DATA, Data);
}

u32 XLenet5_top_int8_Get_f6_requant_shift(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_F6_REQUANT_SHIFT_DATA);
    return Data;
}

void XLenet5_top_int8_Set_output_weights(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_WEIGHTS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_WEIGHTS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_output_weights(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_WEIGHTS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_WEIGHTS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_output_bias(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_BIAS_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_BIAS_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_output_bias(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_BIAS_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_BIAS_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_Set_output_x_scale(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_X_SCALE_DATA, Data);
}

u32 XLenet5_top_int8_Get_output_x_scale(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_X_SCALE_DATA);
    return Data;
}

void XLenet5_top_int8_Set_output_w_scale(XLenet5_top_int8 *InstancePtr, u32 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_W_SCALE_DATA, Data);
}

u32 XLenet5_top_int8_Get_output_w_scale(XLenet5_top_int8 *InstancePtr) {
    u32 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_OUTPUT_W_SCALE_DATA);
    return Data;
}

void XLenet5_top_int8_Set_result(XLenet5_top_int8 *InstancePtr, u64 Data) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_RESULT_DATA, (u32)(Data));
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_RESULT_DATA + 4, (u32)(Data >> 32));
}

u64 XLenet5_top_int8_Get_result(XLenet5_top_int8 *InstancePtr) {
    u64 Data;

    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Data = XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_RESULT_DATA);
    Data += (u64)XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_RESULT_DATA + 4) << 32;
    return Data;
}

void XLenet5_top_int8_InterruptGlobalEnable(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_GIE, 1);
}

void XLenet5_top_int8_InterruptGlobalDisable(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_GIE, 0);
}

void XLenet5_top_int8_InterruptEnable(XLenet5_top_int8 *InstancePtr, u32 Mask) {
    u32 Register;

    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Register =  XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IER);
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IER, Register | Mask);
}

void XLenet5_top_int8_InterruptDisable(XLenet5_top_int8 *InstancePtr, u32 Mask) {
    u32 Register;

    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    Register =  XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IER);
    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IER, Register & (~Mask));
}

void XLenet5_top_int8_InterruptClear(XLenet5_top_int8 *InstancePtr, u32 Mask) {
    Xil_AssertVoid(InstancePtr != NULL);
    Xil_AssertVoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    XLenet5_top_int8_WriteReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_ISR, Mask);
}

u32 XLenet5_top_int8_InterruptGetEnabled(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    return XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_IER);
}

u32 XLenet5_top_int8_InterruptGetStatus(XLenet5_top_int8 *InstancePtr) {
    Xil_AssertNonvoid(InstancePtr != NULL);
    Xil_AssertNonvoid(InstancePtr->IsReady == XIL_COMPONENT_IS_READY);

    return XLenet5_top_int8_ReadReg(InstancePtr->Control_BaseAddress, XLENET5_TOP_INT8_CONTROL_ADDR_ISR);
}

