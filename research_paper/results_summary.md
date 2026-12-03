# Dual-platform results summary

Both boards completed the same 45 named inputs with 41 ground-truth matches, 45 Python-reference passes and zero recorded runtime errors. This batch contains 27 handwritten MNIST test images and 18 typeset digits. It covers labels 1–9. The training model has ten outputs. The notebooks, cells and all 90 individual predictions are indexed in [the evidence map](evidence/evidence_map.csv) and [the per-image data](evidence/per_image.csv).

| Physical batch result | KV260 | PYNQ-Z2 |
|---|---:|---:|
| Correct / tested | 41/45 (91.11%) | 41/45 (91.11%) |
| Handwritten / typeset correct | 25/27 and 16/18 | 25/27 and 16/18 |
| Mean Python reference | 5.529 ms | 14.230 ms |
| Mean host-observed AP_START to AP_DONE | 6.529 ms | 6.587 ms |
| PL observation range | 6.499–6.594 ms | 5.779–6.974 ms |
| Median PL observation | 6.527 ms | 6.898 ms |
| Total PL observation, from timestamp differences | 293.802 ms | 296.412 ms |
| Mean validation workflow | 1049.671 ms | 135.281 ms |
| Total timed workflows, excluding gaps | 47,235.195 ms | 6,087.627 ms |
| Reciprocal workflow mean | 0.95 images/s | 7.39 images/s |
| Reciprocal PL mean | 153.2 images/s | 151.8 images/s |
| Ratio of mean reference to mean observed PL | 0.85 | 2.16 |
| Overlay setup | Inside each archived driver call | 6087.6 ms once, before smoke test and batch |

The PS measured completion by polling. It also timed preprocessing, CPU reference inference, buffer setup, launch and readback within the outer workflow. On PYNQ-Z2 the 6087.6-ms overlay load and the independently derived 6087.627-ms sum of batch workflows are separate quantities that happen to be numerically close. On KV260 the archived driver downloads the overlay on each call. A cross-platform workflow speedup would conflate those policies. Neither run records cycle-accurate PL latency, sustained streaming throughput, hardware-only steady-state application latency, or a paired float32 board benchmark.

| Incorrect input | Ground truth | Both boards predicted | Displayed confidence |
|---|---:|---:|---:|
| 7/mnist_00026.png | 7 | 2 | 81.7% |
| 9/arial_bold.png | 9 | 8 | 67.4% |
| 9/georgia_italic.png | 9 | 4 | 58.4% |
| 9/mnist_00009.png | 9 | 8 | 86.1% |

| Routed design | LUT | FF | BRAM36 equivalents | DSP |
|---|---:|---:|---:|---:|
| KV260 INT8 utilization shown in summary | 19% | 11% | 18% | 5% |
| KV260 available | 117,120 | 234,240 | 144 | 1,248 |
| PYNQ-Z2 INT8 used | 16,927 (31.82%) | 22,562 (21.20%) | 36 (25.71%) | 46 (20.91%) |
| PYNQ-Z2 float32 used | 29,420 (55.30%) | 41,107 (38.63%) | 119.5 (85.36%) | 24 (10.91%) |
| PYNQ-Z2 available | 53,200 | 106,400 | 140 | 220 |

PYNQ-Z2 INT8 meets the 100-MHz routed constraint with +0.121 ns setup and +0.015 ns hold slack. The float32 routed design has +0.033 ns setup and +0.020 ns hold slack. KV260 shows +1.310 ns setup slack and zero failing setup endpoints. Its exact clock constraint, hold result and absolute usage remain unverified. The Vivado medium-confidence on-chip power estimates are 2.977 W for KV260 and 1.682 W for PYNQ-Z2. Both include PS power. Detailed subcategories and temperatures are recorded in the evidence map.

**Independent software and simulation results.** The calibrated integer reference scored 9,844/10,000 on held-out MNIST. The earlier 500-image ReLU simulation gave 98.0% float32 and 98.2% simulated INT8. The integrated HLS C simulation checked all six integer intermediates for one seven with zero mismatches and a maximum final probability error of 1.19209 × 10⁻⁷. The PYNQ-targeted INT8 HLS latency estimate is 344,432 cycles. These results have different workloads and instruments from the hardware batch.
