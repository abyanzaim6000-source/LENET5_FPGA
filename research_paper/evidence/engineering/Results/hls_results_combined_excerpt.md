**Next step**: this is the one still-open individual-layer item — needs its real Vitis HLS C-sim/C-synth run on the PYNQ-Z2-equipped machine. Note the combined top-level network below was already assembled and bitstream-built using the *plain* `dense_output_int8` (not this fixed-point variant), so this run is a refinement, not a blocker for hardware bring-up.


## LeNet-5 Combined Top-Level — INT8 Quantization (new, PYNQ-Z2 target)

New files, `lenet5_top.cpp`/`.h` never touched, same convention as every other INT8 IP in this project: `hls/lenet5_top_int8/src/lenet5_top_int8.cpp`/`.h`, `hls/lenet5_top_int8/tb/generate_test_data_int8.py`/`lenet5_top_int8_test_data.h`/`lenet5_top_int8_tb.cpp`, `hls/lenet5_top_int8/run_hls_int8_pynqz2.tcl` (`xc7z020clg400-1`, same PYNQ-Z2 part as every other INT8 build). Chains the 7 already-proven INT8 IPs (`conv_c1_int8_fixedpoint`, `pool_s2_int8`, `conv_c3_int8_fixedpoint` — LUT-decode architecture, `pool_s4_int8`, `dense_c5_int8_fixedpoint`, `dense_f6_int8_fixedpoint`, `dense_output_int8`) with the exact same structure `lenet5_top.cpp` uses for the float32 IPs: DATAFLOW-free sequential scheduling, one `m_axi` bundle per layer (weights+bias+that layer's own `requant_mult`/`requant_shift` scalars), local burst-copy buffers, literal-dimension forward declarations (each INT8 layer's own header reuses macro names like `IN_H`/`N_IN` for different values, so they can't all be `#include`d into one translation unit — identical reasoning to the float32 top). Every conv/dense layer's `requant_mult`/`requant_shift` (or, for the Output layer, `x_scale`/`w_scale`) is a top-level runtime input, independently derived from that layer's own real activation range — never hardcoded, never reused across layers.

### Python reference built and verified FIRST, chaining a real MNIST image through the full C1→S2→C3→S4→C5→F6→Output int8 pipeline

`generate_test_data_int8.py` duplicates every per-layer generator script's `quantize_multiplier()`/`requantize_fixed()`/accumulator-recovery-assert pattern used throughout this INT8 phase, chained end-to-end from a real MNIST test[0] image and the real trained `Models/lenet5_relu.keras` weights (not synthetic data at any stage). Every intermediate activation (C1, S2, C3, S4, C5, F6 outputs) is captured for the testbench to check bit-exact, in addition to the final softmax reference. Predicted label 7 matches the MNIST true label (confidence 99.99%), consistent with every prior single-layer INT8 testbench that used the same image.

### C-simulation: every intermediate stage bit-exact, final softmax within tolerance

`lenet5_top_int8_tb.cpp` calls each of the 7 INT8 kernels directly (not just through the combined top) to verify every intermediate activation against the Python reference with exact integer equality, then separately calls the actual `lenet5_top_int8()` IP end-to-end and checks its final result against the same tolerance standard `dense_output_int8_tb.cpp` uses (1e-5):

```
C1 stage mismatches: 0 / 4704
S2 stage mismatches: 0 / 1176
C3 stage mismatches: 0 / 1600
S4 stage mismatches: 0 / 400
C5 stage mismatches: 0 / 120
F6 stage mismatches: 0 / 84
HLS predicted class: 7 (Python int8 chain predicted: 7, MNIST true label: 7)
Max abs diff vs. Python reference: 1.19209e-07
TEST PASSED
```

Zero mismatches at every intermediate stage — the combined top's own local buffers/AXI plumbing introduce no discrepancy versus each layer's own already-proven standalone behavior. The final softmax matches to 1.19e-7, an order of magnitude tighter than the 1e-5 threshold and in the same range as this project's other float-finish comparisons (`dense_output_int8_tb.cpp`, the float32 `lenet5_top_tb.cpp`'s 6.55e-11).

### C-synthesis: succeeded, fits the xc7z020 on every metric — no DATAFLOW-removal detour needed

| Metric | float32 (`lenet5_top`, current baseline) | int8 (`lenet5_top_int8`) | Available (`xc7z020clg400-1`) |
|---|---|---|---|
| Latency = Interval | 496,750 cycles (4.967 ms @ 100MHz) | 344,432 cycles (3.444 ms @ 100MHz) | — |
| Estimated Fmax | 103.49 MHz | 136.99 MHz | clears 100MHz target |
| DSP | 24 (11%) | **44 (20%)** | 220 |
| FF | 39,688 (37%) | **21,531 (20%)** | 106,400 |
| BRAM_18K | 232 (82%) | **65 (23%)** | 280 |
| **LUT** | **37,974 (71%)** | **39,289 (73%)** | 53,200 |

`Loop Constraint Status: All loop constraints were NOT satisfied` appears in the log, same as every accumulator-bound INT8 layer's own build (C1, C3, C5, F6's own logs above) — this is the known II-limited MAC recurrence, not a timing violation; Fmax (136.99 MHz) clears the 100MHz target with margin.

