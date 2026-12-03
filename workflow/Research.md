# FPGA inference research notes

## Reference design

The hardware network uses the checked-in ReLU and max-pooling model. A 28 × 28 image passes through a same-padded 5 × 5 convolution with 6 outputs, 2 × 2 max pooling, a valid 5 × 5 convolution with 16 outputs, and another 2 × 2 max pool. The resulting 5 × 5 × 16 activation is flattened in channel-last order. Dense layers have 120, 84 and 10 outputs. Preserve this topology and the learned parameters when comparing candidates.

The repository's historical hardware sends input, five banks of model parameters and results through seven AXI memory masters connected to PS7 HP0. It copies the input and every parameter bank into local storage before invoking the layer kernels sequentially. The output kernel performs its dot products in integer arithmetic and computes softmax in floating point. Vivado 2022.2 placed the historical design at 100 MHz. Use the checked-in routed reports and the archived overlay hashes as evidence for that implementation. The upstream paper used its own architecture and interface choices. [Original methodology](https://doi.org/10.1109/LES.2025.3538159).

## Candidate selection

| Experiment | Reason to test | Evidence needed |
| --- | --- | --- |
| Resident weights | Eliminate the parameter-loading branch on repeated inference with the same weights. | Compare cold and warm calls. Verify reload, reset behavior and routed resource cost. |
| Aligned bursts and fewer AXI masters | The current masters share one PS port and transfer model arrays sequentially. | Compare inferred bursts, alignment, bridge resources, board latency and clock margin. |
| Layer pipelining and fusion | Convolution, requantization and pooling have exploitable locality. A rate-balanced pipeline may overlap stages. | Check exact tensor order and backpressure. Profile FIFO occupancy in RTL co-simulation and measure the resulting stage interval and frame rate. |
| Tunable convolution and dense parallelism | Loop unroll and reuse settings trade compute capacity for memory ports, routing, and resource use. | Vary one setting at a time. Record HLS scheduling, routed slack, individual resource counts and actual board throughput. |
| Per-channel and mixed precision | Lower storage can help when a layer is limited by bandwidth or BRAM. | Calibrate on training data, preserve the learned weights, check signed accumulation and compare paired outputs against the fixed test set. |
| Integer logits and native softmax | For a shared positive output scale, moving the score normalization can reduce PL work. | Check ties, result precision and end-to-end latency. Compare accelerator-only latency separately. |
| Reduced host overhead | A native batch loop can amortize Python calls and cache maintenance while the accelerator still handles one invocation at a time. | Compare full activation-to-result latency and batch throughput with matching transfers and warm-up. |

FINN and hls4ml provide useful examples for stage balance and hardware reuse. This study evaluates comparable ideas within the preserved LeNet-5 topology. Lower-precision packing needs target-specific signed-product tests. [FINN](https://arxiv.org/abs/1612.07119), [hls4ml convolution study](https://arxiv.org/abs/2101.05108), [integer inference](https://openaccess.thecvf.com/content_cvpr_2018/html/Jacob_Quantization_and_Training_CVPR_2018_paper.html), [DSP packing](https://arxiv.org/abs/2203.11028).

The resident-weight design and native batching have source implementations in this bundle. The other rows are research candidates. Select additional work after board evidence identifies the dominant cost. For a dataflow implementation, include multiple transactions in the RTL testbench to expose FIFO and throughput behavior. [AMD dataflow profiling](https://docs.amd.com/r/2024.1-English/ug1399-vitis-hls/Dataflow-Viewer).
