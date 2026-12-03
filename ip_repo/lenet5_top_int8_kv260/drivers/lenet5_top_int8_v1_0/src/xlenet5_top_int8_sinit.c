// ==============================================================
// Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
// Tool Version Limit: 2019.12
// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// ==============================================================
#ifndef __linux__

#include "xstatus.h"
#include "xparameters.h"
#include "xlenet5_top_int8.h"

extern XLenet5_top_int8_Config XLenet5_top_int8_ConfigTable[];

XLenet5_top_int8_Config *XLenet5_top_int8_LookupConfig(u16 DeviceId) {
	XLenet5_top_int8_Config *ConfigPtr = NULL;

	int Index;

	for (Index = 0; Index < XPAR_XLENET5_TOP_INT8_NUM_INSTANCES; Index++) {
		if (XLenet5_top_int8_ConfigTable[Index].DeviceId == DeviceId) {
			ConfigPtr = &XLenet5_top_int8_ConfigTable[Index];
			break;
		}
	}

	return ConfigPtr;
}

int XLenet5_top_int8_Initialize(XLenet5_top_int8 *InstancePtr, u16 DeviceId) {
	XLenet5_top_int8_Config *ConfigPtr;

	Xil_AssertNonvoid(InstancePtr != NULL);

	ConfigPtr = XLenet5_top_int8_LookupConfig(DeviceId);
	if (ConfigPtr == NULL) {
		InstancePtr->IsReady = 0;
		return (XST_DEVICE_NOT_FOUND);
	}

	return XLenet5_top_int8_CfgInitialize(InstancePtr, ConfigPtr);
}

#endif

