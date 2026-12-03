// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
// Tool Version Limit: 2019.12
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// ==============================================================
#ifndef XLENET5_TOP_INT8_H
#define XLENET5_TOP_INT8_H

#ifdef __cplusplus
extern "C" {
#endif

/***************************** Include Files *********************************/
#ifndef __linux__
#include "xil_types.h"
#include "xil_assert.h"
#include "xstatus.h"
#include "xil_io.h"
#else
#include <stdint.h>
#include <assert.h>
#include <dirent.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <stddef.h>
#endif
#include "xlenet5_top_int8_hw.h"

/**************************** Type Definitions ******************************/
#ifdef __linux__
typedef uint8_t u8;
typedef uint16_t u16;
typedef uint32_t u32;
typedef uint64_t u64;
#else
typedef struct {
    u16 DeviceId;
    u64 Control_BaseAddress;
} XLenet5_top_int8_Config;
#endif

typedef struct {
    u64 Control_BaseAddress;
    u32 IsReady;
} XLenet5_top_int8;

typedef u32 word_type;

/***************** Macros (Inline Functions) Definitions *********************/
#ifndef __linux__
#define XLenet5_top_int8_WriteReg(BaseAddress, RegOffset, Data) \
    Xil_Out32((BaseAddress) + (RegOffset), (u32)(Data))
#define XLenet5_top_int8_ReadReg(BaseAddress, RegOffset) \
    Xil_In32((BaseAddress) + (RegOffset))
#else
#define XLenet5_top_int8_WriteReg(BaseAddress, RegOffset, Data) \
    *(volatile u32*)((BaseAddress) + (RegOffset)) = (u32)(Data)
#define XLenet5_top_int8_ReadReg(BaseAddress, RegOffset) \
    *(volatile u32*)((BaseAddress) + (RegOffset))

#define Xil_AssertVoid(expr)    assert(expr)
#define Xil_AssertNonvoid(expr) assert(expr)

#define XST_SUCCESS             0
#define XST_DEVICE_NOT_FOUND    2
#define XST_OPEN_DEVICE_FAILED  3
#define XIL_COMPONENT_IS_READY  1
#endif

/************************** Function Prototypes *****************************/
#ifndef __linux__
int XLenet5_top_int8_Initialize(XLenet5_top_int8 *InstancePtr, u16 DeviceId);
XLenet5_top_int8_Config* XLenet5_top_int8_LookupConfig(u16 DeviceId);
int XLenet5_top_int8_CfgInitialize(XLenet5_top_int8 *InstancePtr, XLenet5_top_int8_Config *ConfigPtr);
#else
int XLenet5_top_int8_Initialize(XLenet5_top_int8 *InstancePtr, const char* InstanceName);
int XLenet5_top_int8_Release(XLenet5_top_int8 *InstancePtr);
#endif

void XLenet5_top_int8_Start(XLenet5_top_int8 *InstancePtr);
u32 XLenet5_top_int8_IsDone(XLenet5_top_int8 *InstancePtr);
u32 XLenet5_top_int8_IsIdle(XLenet5_top_int8 *InstancePtr);
u32 XLenet5_top_int8_IsReady(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_EnableAutoRestart(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_DisableAutoRestart(XLenet5_top_int8 *InstancePtr);

void XLenet5_top_int8_Set_image_r(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_image_r(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c1_weights(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c1_weights(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c1_bias(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c1_bias(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c1_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c1_requant_mult(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c1_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c1_requant_shift(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c3_weights(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c3_weights(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c3_bias(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c3_bias(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c3_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c3_requant_mult(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c3_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c3_requant_shift(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c5_weights(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c5_weights(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c5_bias(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_c5_bias(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c5_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c5_requant_mult(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_c5_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_c5_requant_shift(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_f6_weights(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_f6_weights(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_f6_bias(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_f6_bias(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_f6_requant_mult(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_f6_requant_mult(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_f6_requant_shift(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_f6_requant_shift(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_output_weights(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_output_weights(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_output_bias(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_output_bias(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_output_x_scale(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_output_x_scale(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_output_w_scale(XLenet5_top_int8 *InstancePtr, u32 Data);
u32 XLenet5_top_int8_Get_output_w_scale(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_Set_result(XLenet5_top_int8 *InstancePtr, u64 Data);
u64 XLenet5_top_int8_Get_result(XLenet5_top_int8 *InstancePtr);

void XLenet5_top_int8_InterruptGlobalEnable(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_InterruptGlobalDisable(XLenet5_top_int8 *InstancePtr);
void XLenet5_top_int8_InterruptEnable(XLenet5_top_int8 *InstancePtr, u32 Mask);
void XLenet5_top_int8_InterruptDisable(XLenet5_top_int8 *InstancePtr, u32 Mask);
void XLenet5_top_int8_InterruptClear(XLenet5_top_int8 *InstancePtr, u32 Mask);
u32 XLenet5_top_int8_InterruptGetEnabled(XLenet5_top_int8 *InstancePtr);
u32 XLenet5_top_int8_InterruptGetStatus(XLenet5_top_int8 *InstancePtr);

#ifdef __cplusplus
}
#endif

#endif
