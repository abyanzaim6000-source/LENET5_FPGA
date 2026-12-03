# LeNet-5 FPGA project handoff

Prepared 3 December 2026 from the repository and the user's board-result notebooks. This document is a transfer record for a new Windows Codex session.

## Immediate objective

Continue the existing INT8 LeNet-5 project on Windows with Vivado and Vitis HLS. The user's current requested feature is to display **separate C1 and C3 FPGA convolution-layer times for each input image**, while retaining the existing predictions, confidence scores, PS time, PL time and 45-image batch workflow on both PYNQ-Z2 and Kria KV260. Place final deployment packages in the project's deployment folder. Do not report Python layer timings as FPGA layer timings.

The current combined accelerator exposes only overall start and done, not timing for C1 and C3. A notebook-only change cannot obtain exact layer durations from that interface. Design and verify instrumentation, update both hardware builds and compatible drivers and notebooks, then test both physical boards. The hardware owner should decide the precise measurement boundary (e.g. layer-call active cycles including its local setup versus MAC-only cycles); report it explicitly. Count real hardware clock cycles with hardware-visible instrumentation, account for counter width, reset, state, clock frequency and wraparound, and verify on each actual synthesized interface. C++ wall-clock calls in HLS are not a hardware timer. Derive time from verified PL clock; don't assume HLS target is actual board clock.

## Git and transfer

- Repository: https://github.com/abyanzaim6000-source/LENET5_FPGA.git
- At audit: branch `master`, HEAD `6b85541357c01e7023ca95cc2a78416d412812c1` (Updated project files), tracking `origin/master` at the same locally known commit. Recent commits: `85c5940` Update project before Windows handoff; `98aab94` Initialize README; `21e9dc3` review deliverables; `a9f8cca` INT8 docs.
- Working tree was clean before this handoff was written. This file itself will be untracked until committed. Run `git status --short --branch` and `git log -5 --oneline --decorate` on Windows; do not assume the remote has not advanced.
- This root currently contains tracked `Models/*.keras`, calibrated NPZ files, two board-package ZIPs, the KV260 XPR and its IP repository, and the Windows evidence bundle. This corrects older AGENTS.md claims that the models are absent or INT8 integration is pending. `weights/`, `venv/`, generated HLS projects, Vivado `*.runs/`, `*.gen/`, and other generated outputs are ignored. Copy any local-only ignored assets explicitly if needed; a Git clone alone will not contain them. Git ignores do not remove already tracked files.
- Preserve current projects and evidence. Use an isolated short build directory, never overwrite validated bit/HWH pairs or uncommitted work. New files in the handoff should be copied along with repository changes. The original board output notebooks are now tracked under `Tested outputs of boards/`.

## System and architecture

The trained Keras ReLU/MaxPool network accepts one 28×28 grayscale digit per invocation and predicts classes 0–9. All digits share one set of trained weights; weights are fixed during inference. Output column j corresponds to digit j.

| Stage | Shape and operation |
| --- | --- |
| Input | 28×28×1 |
| C1 | 5×5 same convolution, 6 channels, ReLU, 28×28×6 |
| S2 | 2×2 max pool, 14×14×6 |
| C3 | 5×5 valid convolution, 16 channels, ReLU, 10×10×16 |
| S4 | 2×2 max pool, 5×5×16 |
| Flatten | 400 entries, HWC row-major ordering |
| C5 | dense 400→120, ReLU |
| F6 | dense 120→84, ReLU |
| Output | dense 84→10, floating-point dequantization and softmax |

The PS runs PYNQ Python, preprocesses the input, loads calibrated shared INT8 weights, INT32 biases and layer scales/multipliers into DDR buffers, writes buffer addresses and scalars via AXI-Lite and starts the IP. The PL accelerator accesses memory via m_axi and returns ten float probabilities. PS selects argmax. On PYNQ-Z2 seven AXI memory masters converge through an interconnect on the PS HP port; the current combined top runs stages sequentially and has no DMA block. Input and weights are copied to local arrays before use. INT8 × INT8 MACs accumulate to INT32; hidden layers use ReLU, a Q31 multiplier and rounding right shift. Output softmax is float. C5 is dense in this implementation.

The C1 implementation has a first-two-input-rows restriction. `deployment/pynq/calibrate_int8.py:prepare_pixels` zeros those rows for both reference and hardware. Image preprocessing crops/centers a single high-contrast image onto a 28×28 canvas; this differs from direct raw MNIST input. Do not remove the rule without verifying/fixing the kernel and recalibrating/retesting.

## Main sources and packages

- `src/lenet5_relu.py`, `src/train_relu.py`: deployed topology and Keras training; other 3×3 and tanh/average-pooling models are comparison tracks, not the FPGA model.
- `src/quantization.py`, `integer_layers.py`, `integer_inference.py`, `export_quantized_weights.py`: quantization and integer reference experiments. `src/export_weights.py` loads the tanh model; do not mistake its output for the deployed ReLU model.
- `Models/lenet5_relu.keras`: trained model. `deployment/pynq/lenet5_relu_weights_float32.npz`, `lenet5_int8_calibrated.npz`: exported model weights and board calibration bundle. Calibration uses 512 training examples with seed 42 and input scale 1/127. Preserve calibration and matching weights.
- `hls/lenet5_top_int8/src/lenet5_top_int8.cpp/.h`: combined accelerator and optional resident-weight mode. Layer source pairs are `conv_c1/src/conv_c1_int8_fixedpoint`, `pool/src/pool_s2_int8`, `conv_c3/src/conv_c3_int8_fixedpoint`, `pool_s4/src/pool_s4_int8`, `dense_c5/src/dense_c5_int8_fixedpoint`, `dense_f6/src/dense_f6_int8_fixedpoint`, `dense_output/src/dense_output_int8`. The standalone `dense_output_int8_fixedpoint` experiment is a different source from the deployed output.
- `hls/lenet5_top_int8/tb/`: combined testbench, generated fixture, Python reference generator and feature-map utilities. `run_hls_int8_pynqz2.tcl`, `export_ip.tcl`, `cosim_ip.tcl`: HLS run/export/co-simulation. HLS Tcl uses XC7Z020 and 10 ns; KV260 needs its own correct part/flow.
- `L5_int8_pynqz2/`: INT8 PYNQ-Z2 Vivado project and scripts. `Lenet5_fpga_top/` and `Lenet5_fpga_top_pynqz2/`: earlier float designs. `LeNet5_INT8_KV260/LeNet5_INT8_KV260.xpr`: KV260 Vivado project, part `xck26-sfvc784-2LV-c`, IP repository `ip_repo/lenet5_top_int8_kv260`. Recheck IP provenance and version before modifying. Earlier conversation said KV project was missing; this checkout now contains it.
- `deployment/pynq/`: single-image notebook, fixture, host driver, calibration and README. `deployment/Amal/`: KV260-oriented notebook/driver, samples, validation. Pillow compatibility fix supports old/new Lanczos names.
- `deployment/board_packages/pynq-z2-batch-inference-timing.zip` and `kv260-batch-inference-timing.zip`: existing 45-image batch packages. Five samples each for digits 1–9 (three MNIST handwritten, Arial Bold, Georgia Italic). The user wants both extended. Inspect their actual contents and notebooks before changing them; keep original packages.
- `board/runtime.py`, `native.cpp`, `fixture.py`, `benchmark.py`, `LeNet5.ipynb`: newer optimized PYNQ benchmark path, distinct from the two batch packages. `workflow/` contains isolated Windows build, host evaluation, reporting, research and evidence instructions. `embedded/standalone_inference.c` is an experimental standalone path.
- `LeNet5-PYNQ-Z2-Windows11/` and ZIP: Windows reproduction bundle including SHA256.json, HLS sources, workflow and `Evidence/{archived-overlay,fresh-baseline,fresh-resident,baseline,resident,accuracy}`. `L5_int8_pynqz2.xpr.zip` is a separate Vivado archive. Validate archive provenance and hashes before use.
- `Results/hls_results.md`, `Results/layer_by_layer_verification.md`, `L5_int8_pynqz2/reports/`, `workflow/Project-memory.md`, `workflow/Design-and-evidence.md`, `Docs/`: historical measurements and evidence. `rtl/` contains experimental AXI arbiter work; treat as a separate unfinished track.

## Completed work and evidence

1. Keras model training, float32 and INT8/INT4 comparison, export and calibrated integer reference implemented. Host held-out MNIST result: calibrated INT8 9,844/10,000 = 98.44%; workflow evidence records FP32 9,847/10,000 = 98.47%. This is software accuracy, not a board-wide accuracy measurement.
2. Float and INT8 HLS kernels, intermediate verification and combined IP implemented. `Results/hls_results.md` records combined C-sim with exact intermediate outputs and final maximum error 1.19209e-7 on fixture digit 7. HLS synthesis estimated 344,432 cycles at 100 MHz for historical baseline. Standalone experimental `dense_output_int8_fixedpoint` was recorded as awaiting its own real HLS run; the combined build uses `dense_output_int8`.
3. Historical INT8 PYNQ-Z2 implementation built in Vivado 2022.2, 100 MHz, with reported WNS +0.121 ns, LUT 16,927, FF 22,562, BRAM 36 tiles, DSP 46. Reports describe implementation, not a new run performed during this handoff.
4. Newer Windows evidence records a fresh baseline and resident-weight PYNQ-Z2 build, plus resident RTL co-simulation. Fresh baseline WNS +0.202366 ns; resident WNS +0.028261 ns. Resident co-sim first load 364,442, reuse 281,854, reload 364,301 cycles. These are co-simulation evidence, not measured board speedups. Resident mode uses `reuse_weights` and validity/reset rules; baseline and resident interfaces differ. Read `workflow/Project-memory.md` and `Design-and-evidence.md`.
5. User's saved batch notebooks show physical runs on both boards, each 41/45 correct and 45/45 FPGA/Python agreement with zero inference errors. Saved KV260 mean PS workflow 1049.671 ms/image and host-observed PL 6.529 ms/image; sum of 45 PL runs 293.802 ms. PYNQ-Z2 mean PS 135.281 ms/image and PL 6.587 ms/image; one-time overlay load 6087.6 ms. KV260 notebook reloaded overlay per image; PYNQ notebook reused it. These PS times are not an equal-workflow comparison. Saved notebooks are under `Tested outputs of boards/`; inspect embedded outputs and CSV.
6. Previous local notebook simulation used a mock PYNQ driver and passed 45/45 FPGA-reference comparisons, 41/45 labels; it is not a substitute for board testing. The JPG `handwritten_seven.jpg` was classified as 3 by the Python model. A PASS means agreement with the reference, not guaranteed label correctness.

## Timing interpretation and known issues

- PL measurement in existing notebooks is host elapsed time from just before AP_START write to AP_DONE observation. It includes register/polling latency and is not an internal cycle counter. The PS total includes preprocessing, reference inference, setup, PL wait and readback, but excludes image display. Per-image overhead = PS total minus PL interval. Don't add PS total and PL time together.
- On KV260 old inference driver `infer` constructs/downloads an overlay for each image; PYNQ batch uses `load_overlay` session reuse. Standardize the timing boundary before comparing boards. Record one-time overlay load separately. Do not infer hardware speed solely from 1/mean observed time or mix host Python reference and FPGA-only boundaries.
- Existing board image and package versions matter. Match .bit and .hwh from the same build and basename: e.g. KV260 `lenet5_kv260_wrapper.bit` and copy `lenet5_kv260.hwh` as `lenet5_kv260_wrapper.hwh`. PYNQ-Z2 expects its own matching `lenet5_int8_wrapper` pair. Never mix boards.
- `models/` versus tracked `Models/` is case-sensitive on some systems. Windows paths in older project files may reference original user machines; inspect and relocate IP repositories. Keep Windows paths short due to previously observed MAX_PATH generated IP failures.
- The timing work may alter control registers, scheduling and timing closure. Preserve correctness, layer memory layout, cache synchronization, baseline and resident mode semantics, and timeout safety. Verify the PS-side metadata parser and matching overlay after any port/interface change.
- Tool output and board tests may use different sources/builds. Check fingerprints, HWH register map and build logs before claiming that checked-in HLS exactly generated the user's KV260 overlay. Earlier HLS guide ZIP contained PYNQ INT8 source; KV260 source-to-overlay provenance has not been independently verified in this handoff.

## Windows setup and commands

Install/use Vivado and Vitis HLS 2022.2 for reproducibility of recorded PYNQ builds, plus the PYNQ-Z2 TUL board definition and Zynq device support. For KV260 confirm installed tool/device/board support, the board image and project-generated IP version. Clone or copy to a short path such as `C:\L5\LENET5_FPGA`. PowerShell:

```powershell
cd C:\L5\LENET5_FPGA
git status --short --branch
git log -5 --oneline --decorate
Get-Content workflow\Quickstart.md
Get-Content workflow\Project-memory.md
Get-Content workflow\Design-and-evidence.md
```

The checked-in wrapper uses isolated staging and records evidence. Adjust launcher paths and board repository if installed elsewhere. Build baseline and resident separately; inspect script parameters and logs:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File workflow\Build-Pynq.ps1 -Vivado 'C:\Xilinx\Vivado\2022.2\bin\vivado.bat' -VitisHls 'C:\Xilinx\Vitis_HLS\2022.2\bin\vitis_hls.bat' -BoardRepo 'C:\path\to\board_files' -BuildRoot 'C:\L5\build-baseline' -GlobalSynthesis
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File workflow\Build-Pynq.ps1 -Vivado 'C:\Xilinx\Vivado\2022.2\bin\vivado.bat' -VitisHls 'C:\Xilinx\Vitis_HLS\2022.2\bin\vitis_hls.bat' -BoardRepo 'C:\path\to\board_files' -BuildRoot 'C:\L5\build-resident' -GlobalSynthesis -ResidentWeights
```

Replace board-file path with the installed definition parent. `-HlsOnly` runs C simulation and HLS synthesis; `-ResumeVivado` resumes a staged build after successful export. See `workflow/Quickstart.md` and script for actual arguments before executing. For a direct HLS baseline run:

```powershell
cd C:\L5\LENET5_FPGA\hls\lenet5_top_int8
& 'C:\Xilinx\Vitis_HLS\2022.2\bin\vitis_hls.bat' -f run_hls_int8_pynqz2.tcl
# Optional Verilog co-simulation after synthesis, with matching solution:
& 'C:\Xilinx\Vitis_HLS\2022.2\bin\vitis_hls.bat' -f cosim_ip.tcl
```

The traditional Vivado sequence is `create_project_pynqz2.tcl`, `build_lenet5_bd_pynqz2.tcl`, `prepare_synth_pynqz2.tcl`, `build_bitstream_pynqz2.tcl` in that order, called with `vivado -mode batch -source <script>` from `L5_int8_pynqz2`. Prefer the isolated wrapper for repeatability and path handling. Check HLS IP export and board files first. The KV260 XPR can be opened with `vivado LeNet5_INT8_KV260\LeNet5_INT8_KV260.xpr`; regenerate outputs after verifying target and IP repo. No verified automated KV260 rebuild command was found, so inspect/validate project, IP versions and constraints in Vivado instead of assuming a PYNQ script applies.

For local model checks with Python and a local Keras MNIST archive:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install numpy pillow matplotlib
python deployment\pynq\calibrate_int8.py deployment\pynq\lenet5_relu_weights_float32.npz C:\path\to\mnist.npz C:\L5\calibrated-check.npz
```

The command writes a new calibration bundle; compare its hashes/results before replacing the board bundle. TensorFlow is needed for training/Keras model operations. The user's request did not authorize retraining or changing weights.

## Next engineering steps and acceptance

1. Inventory the exact deployed baseline .bit/.hwh on both boards, source revisions, board images, clock, package files and output logs. Confirm C1/C3 hierarchy survives synthesis and select a reliable instrumentation method. Include timing values in the hardware/AXI interface without confusing resident and baseline registers.
2. Add C1/C3 measurement, ensure stable snapshots for each invocation and clear/reset behavior, and verify cycle boundaries in HLS/RTL simulation, including consecutive invocations, reset/reload and overflow. Validate numerical intermediate and output regressions against existing testbench and 1e-5 final tolerance.
3. Build and route matching instrumented PYNQ-Z2 and KV260 overlays. Check resources, DRC, setup and hold timing, clock configuration and HWH register metadata. Archive logs, manifest, bit/HWH hashes and tool versions. Do not label HLS estimates as board measurements.
4. Extend both existing batch packages, preserving 45 images, display, PS/PL timing and confidence. Read layer counts after completion, convert using verified clock and display C1/C3 per image plus batch summary/CSV. Separate one-time overlay load from per-image workflow and report measurement scope. Validate missing/mismatched overlay and timeout handling.
5. Execute both on physical boards with the same images, reference and consistent setup. Record all 45 predicted labels, per-layer counts, per-layer times, whole-accelerator interval, PS workflow, overlay load and agreement; compare outputs with known labels and reference. Save complete raw reports and package copies under `deployment/`. Board validation and the user's requested feature remain pending until this is done.

The user previously asked to send HLS code to a guide and then explicitly stopped a follow-up message. Do not send email or share files externally without a new explicit instruction.
