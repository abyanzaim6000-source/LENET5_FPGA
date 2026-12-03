# Design and evidence

## Reference and resident weights

The reference HLS kernel copies 61,470 weight bytes and 944 bias bytes into static local arrays on every invocation. Its AXI masters converge on HP0. The resident candidate adds an AXI-Lite `reuse_weights` control. Reset clears the validity flag, and the first call loads parameters. A zero control reloads parameters explicitly. A one control reuses the last successfully loaded weights.

The numerical kernel and trained topology are shared. Each runtime owns its accelerator, buffers and parameters. The host flushes the input buffer before dispatch and invalidates the output buffer before reading it. The native C++ library handles pixel quantization, dispatch, bounded polling, and argmax. Python binds to the library and retains PYNQ responsibility for the overlay, buffer lifetime and cache synchronization.

The HLS testbench checks all recorded intermediate stages, the ten end scores, reuse after the external parameters change, and explicit reload after reuse. Performance claims require board measurements. The candidate C synthesis report describes both control branches. Use the paired board timings to compare steady state.

If reopening the HLS project for export stalls, the recovery helper accepts a generated baseline IP folder, the resident solution's generated `impl` folder, and a fresh output IP folder. It checks that the RTL file sets and existing driver offsets match, stages the resident RTL and driver, and adds the generated cache-control offset. Run the output folder's `refresh_ip.tcl` in Vivado, then use the output as the staged HLS IP for the Vivado rebuild. This procedure is specific to the verified Vitis HLS 2022.2 artifacts. The archive records that provenance for the fresh resident overlay.

## Evidence for the paper

Retain the input manifest, output hashes, build and synthesis logs, placed timing and resources, and complete board JSONL reports. Keep baseline and candidate run IDs in each comparison. The warm fixture timing includes native dispatch, buffer synchronization, copying and prediction return. It excludes overlay load, rendering and file writes. The native batch run submits 32 requests through one C++ call with shared DMA-visible buffers. It reports its own throughput and measures serialized accelerator invocations within a batch.

The held-out dataset supports paired analysis by image index. Report the floating-point result, candidate result, accuracy difference, and disagreement counts. The fixed-point calibration uses only training samples. The archived HLS fixture uses different scale parameters for its single smoke image and serves as a numerical regression check.

Power can be estimated from post-route switching activity using a representative workload. Preserve activity coverage, clock, operating assumptions, and the scope of each estimated value. A modeled power result cannot establish whole-board energy without additional measurements. [AMD power analysis tutorial](https://docs.amd.com/r/2024.2-English/ug997-vivado-power-analysis-optimization-tutorial/Step-8-Incorporating-SAIF-Data-into-Power-Analysis).

## MicroBlaze V standalone inference

MicroBlaze V has been demonstrated on the PYNQ-Z2 with Vivado 2024.2 and Vitis. Start with an RV32 core, local instruction BRAM and MDM V. Verify the selected tool version supports the exact device in the IP catalog, then run a JTAG-loaded LED or UART smoke program. [Published PYNQ-Z2 experiment](https://jics.org.br/ojs/index.php/JICS/article/download/1207/616#page=2).

For inference, attach the soft core to the accelerator's AXI-Lite control and connect the accelerator's memory masters to a region the soft core can also address. The simplest demonstration can use PS-initialized DDR. A PL BRAM experiment needs about 63 KiB of logical accelerator data plus program space, alignment and resource overhead. Set the executable and data placement for the actual shared memory map. Export the XSA, create a Vitis standalone domain, and add `embedded/standalone_inference.c` alongside the generated HLS driver header and the fixture. Define `LENET5_CTRL_BASE` using the XSA address. Confirm the processor clock and reset, memory visibility, and the FPGA timing constraints before downloading the ELF.

The firmware prints `PASS class=7` only after all ten scores pass the fixture check. Record the UART output, bitstream and ELF hashes, memory map and any PS initialization needed. Normal Zynq SD boot begins on Cortex-A9 before configuring the PL. A standalone run after configuration and an autonomous power-on demo are different milestones. [AMD MicroBlaze V design guide](https://docs.amd.com/r/2026.1-English/ug1711-microblaze-v-embedded-design), [AMD Zynq boot flow](https://docs.amd.com/r/en-US/ug821-zynq-7000-swdev/Overview).
