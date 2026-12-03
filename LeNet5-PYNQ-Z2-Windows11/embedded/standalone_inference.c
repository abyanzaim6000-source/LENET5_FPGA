#include <math.h>
#include <stdint.h>

#include "xil_cache.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xlenet5_top_int8_hw.h"
#include "lenet5_top_int8_test_data.h"

#ifndef LENET5_CTRL_BASE
#error "Define LENET5_CTRL_BASE from the accelerator address in the exported XSA"
#endif

#define REG(name) XLENET5_TOP_INT8_CONTROL_ADDR_##name##_DATA

// Own a complete cache line so invalidation cannot discard neighboring data.
static float scores[16] __attribute__((aligned(64)));

static void write_register(unsigned int offset, uint32_t value) {
    Xil_Out32((UINTPTR)LENET5_CTRL_BASE + offset, value);
}

static void put_address(unsigned int offset, const void *data, uint32_t bytes) {
    const uint64_t address = (uintptr_t)data;
    Xil_DCacheFlushRange((UINTPTR)data, bytes);
    write_register(offset, (uint32_t)address);
    write_register(offset + 4, (uint32_t)(address >> 32));
}

static uint32_t float_bits(float number) {
    union {
        float value;
        uint32_t bits;
    } representation = { .value = number };
    return representation.bits;
}

int main(void) {
    const UINTPTR control = (UINTPTR)LENET5_CTRL_BASE;
    if ((Xil_In32(control) & 4u) == 0) {
        xil_printf("FAIL accelerator was not idle\r\n");
        return 1;
    }
    put_address(REG(IMAGE_R), image_data, sizeof(image_data));
    put_address(REG(C1_WEIGHTS), c1_weights_data, sizeof(c1_weights_data));
    put_address(REG(C1_BIAS), c1_bias_data, sizeof(c1_bias_data));
    put_address(REG(C3_WEIGHTS), c3_weights_data, sizeof(c3_weights_data));
    put_address(REG(C3_BIAS), c3_bias_data, sizeof(c3_bias_data));
    put_address(REG(C5_WEIGHTS), c5_weights_data, sizeof(c5_weights_data));
    put_address(REG(C5_BIAS), c5_bias_data, sizeof(c5_bias_data));
    put_address(REG(F6_WEIGHTS), f6_weights_data, sizeof(f6_weights_data));
    put_address(REG(F6_BIAS), f6_bias_data, sizeof(f6_bias_data));
    put_address(REG(OUTPUT_WEIGHTS), output_weights_data, sizeof(output_weights_data));
    put_address(REG(OUTPUT_BIAS), output_bias_data, sizeof(output_bias_data));
    put_address(REG(RESULT), scores, sizeof(scores));
    write_register(REG(C1_REQUANT_MULT), C1_REQUANT_MULT);
    write_register(REG(C1_REQUANT_SHIFT), C1_REQUANT_SHIFT);
    write_register(REG(C3_REQUANT_MULT), C3_REQUANT_MULT);
    write_register(REG(C3_REQUANT_SHIFT), C3_REQUANT_SHIFT);
    write_register(REG(C5_REQUANT_MULT), C5_REQUANT_MULT);
    write_register(REG(C5_REQUANT_SHIFT), C5_REQUANT_SHIFT);
    write_register(REG(F6_REQUANT_MULT), F6_REQUANT_MULT);
    write_register(REG(F6_REQUANT_SHIFT), F6_REQUANT_SHIFT);
    write_register(REG(OUTPUT_X_SCALE), float_bits(OUTPUT_X_SCALE));
    write_register(REG(OUTPUT_W_SCALE), float_bits(OUTPUT_W_SCALE));
#ifdef XLENET5_TOP_INT8_CONTROL_ADDR_REUSE_WEIGHTS_DATA
    write_register(REG(REUSE_WEIGHTS), 0);
#endif
    Xil_Out32(control, 1);
    for (uint32_t remaining = 10000000; remaining != 0; --remaining) {
        if ((Xil_In32(control) & 2u) != 0) {
            Xil_DCacheInvalidateRange((UINTPTR)scores, sizeof(scores));
            int best = 0;
            for (int i = 0; i < 10; ++i) {
                if (!(fabsf(scores[i] - expected_output[i]) < 1e-5f)) {
                    xil_printf("FAIL wrong score at index %d\r\n", i);
                    return 2;
                }
                if (scores[i] > scores[best]) best = i;
            }
            if (best != EXPECTED_CLASS) return 3;
            xil_printf("PASS class=%d\r\n", best);
            return 0;
        }
    }
    xil_printf("FAIL inference timed out\r\n");
    return 4;
}
