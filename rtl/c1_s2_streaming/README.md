# C1 + S2 streaming redesign: 30% review architecture assignment

**Block chosen:** the first stage of `lenet5_top_int8_0`: C1 convolution (`conv_c1_int8_fixedpoint`)
followed by S2 max-pooling (`pool_s2_int8`). This covers the `m_axi_gmem_img` and `m_axi_gmem_c1` data paths.

**Change made:** the sequential, frame-buffered HLS design is replaced by a hand-written
**streaming, fused C1+S2 pipeline** with a configurable number of parallel MAC lanes (P).
The C1 results are also max-pooled *before* they are requantized.

## Results
Every run uses the project's own real data: the MNIST test[0] "7" image, the trained C1 INT8
weights, and M = 1,947,178,031, S = 40. Each run is checked against `s2_expected` from
`hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h`, the same reference the HLS C-sim passed.

| Design | Cycles (C1+S2) | @100 MHz | vs HLS | Registers (FF) | LUT | DSP | BRAM18 | Critical path | Buffer bits | Requant ops | Bit-exact |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Existing: HLS IP (project csynth report) | 126,172 | 1,261.7 µs | 1× | 10,047 | 16,494 | 11 | 5 | 7.30 ns (HLS est.) | – | 4,704 | yes (C-sim) |
| Existing: RTL model (this folder) | 36,754 | 367.5 µs | 3.4× | 2,122 | 6,890 | 14 | 5 | 8.19 ns | 45,384 | 4,704 | yes |
| **Proposed P=1** | **4,886** | **48.9 µs** | **26×** | 2,809 | **3,337** | 27 | **0** | **6.71 ns** | **2,904** | **1,176** | yes |
| Proposed P=2 | 2,534 | 25.3 µs | 50× | 2,969 | 3,586 | 54 | 0 | 6.71 ns | 2,904 | 1,176 | yes |
| Proposed P=3 | 1,750 | 17.5 µs | 72× | 3,129 | 4,291 | 81 | 0 | 6.71 ns | 2,904 | 1,176 | yes |
| Proposed P=6 | 966 | 9.7 µs | 131× | 3,729 | 5,023 | 162 | 0 | 6.71 ns | 2,904 | 1,176 | yes |

Critical path = Yosys static timing (`synth/timing/sta_*.txt`) with Xilinx 7-series cell delays, routing not included.
The full table, including LUT and FF counts, is in `results/summary.md`. The HLS row comes from
`Results/hls_results.md`. The RTL rows come from Icarus Verilog simulation and Yosys `synth_xilinx`.
Vivado numbers for the same RTL come from `synth/run_vivado_all.sh`.

## What changed and why
1. **Streaming instead of frame buffering.** The line buffer takes pixels straight from the input stream.
   There is no 28×28 image copy and no 28×28×6 C1 frame buffer. On-chip storage drops from
   45.4 kbit to 2.9 kbit (−94%) and no BRAM is used.
2. **Fused C1 → ReLU → S2.** S2 runs as C1 results are produced, so the first pooled value appears
   after 108–253 cycles instead of about 35,600.
3. **P parallel lanes.** A full 25-MAC window is computed per lane each cycle. Each lane handles 6/P channels
   in turn. P is a single parameter, which makes the speed-versus-DSP trade-off explicit.
4. **Deeper pipelining.** Registered MAC inputs, a 4-stage requantiser with the 19×32 multiply split into two single-DSP halves, and a plain weight multiplexer: critical path 8.19 → 6.71 ns.
5. **Pool before requantize.** Requantization `(relu(acc)·M + 2^(S-1)) >> S` never decreases as `acc` increases, so
   `max(requant(a..d)) = requant(max(a..d))` exactly. Only 1,176 values are requantized instead of 4,704.
6. **On-the-fly zero padding.** `pad_stream` generates the `same`-padding border itself. This also avoids a latent
   bug in the HLS kernel: its line buffer never loads input rows 0 and 1. MNIST's blank top rows hide
   this (see `scripts/check_hls_linebuf.py`).

## Folder layout
```
rtl/common/requant_q31.v        ReLU + Q31 requant (bit-exact with the project's requantize_fixed)
rtl/baseline/c1s2_baseline.v    EXISTING architecture as RTL (8 PE, channel-serial, frame buffers)
rtl/proposed/c1s2_stream.v      PROPOSED top (parameter P = 1, 2, 3, 6)
rtl/proposed/pad_stream.v       zero padding generated on the fly
rtl/proposed/window_gen.v       4 line buffers + 5x5 window
rtl/proposed/conv_mac25.v       25 parallel INT8 MACs, 3-stage adder tree
rtl/proposed/pool_acc.v         streaming 2x2 max-pool on INT32 accumulators
tb/                             testbenches (print the image, all 6 S2 maps, cycles, PASS/FAIL)
vectors/                        real project data (from extract_vectors.py)
vectors_random/                 edge-to-edge random stress test
scripts/                        vector extraction, HLS line-buffer check, charts, summary
synth/                          Yosys + Vivado scripts and reports
vivado/                         create_project.tcl/.bat - builds a Vivado project (see README_VIVADO.md)
figures/, results/              charts, diagrams, waveform, summary tables
```

## How to run
```bash
./run_sim.sh all                       # Icarus: baseline + P=1,2,3,6 with summary table
./run_sim.sh stream 1                  # one design, full printout
VEC=vectors_random ./run_sim.sh all    # stress test with ink up to the image edges
./run_xsim.sh                          # the same simulations in Vivado xsim
vivado -mode batch -source vivado/create_project.tcl   # Vivado GUI project (Windows: vivado\create_project.bat)
synth/run_vivado_all.sh                # Vivado OOC synth + P&R on xc7z020clg400-1, 100 MHz
python3 scripts/extract_vectors.py     # regenerate vectors from the project test-data header
```
