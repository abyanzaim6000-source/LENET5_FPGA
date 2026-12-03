# LeNet-5 reproduction wiki

## Rebuild on Windows 11

Use Vivado and Vitis HLS 2022.2 for the historical baseline and the resident-weight experiment. Install PYNQ-Z2 board files for the TUL board definition and use an AMD installation that includes the XC7Z020. The build creates a fresh work directory because Vivado-generated filenames can exceed Windows path limits. Choose a short writable path if you override it.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File workflow/Build-Pynq.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File workflow/Build-Pynq.ps1 -ResidentWeights
```

Use `-BoardRepo` with the folder containing the extracted `pynq-z2` board definition when Vivado does not find the board. Use `-Vivado` and `-VitisHls` to point at the launchers, or `-HlsOnly` for C simulation and HLS synthesis. After successful IP export, `-BuildRoot <path> -ResumeVivado -BoardRepo <path>` resumes the Vivado steps. A successful full build places `lenet5.bit` and `lenet5.hwh` together in its build root. The input manifest and tool logs identify each run. Keep the two builds in separate output directories. [PYNQ board-file instructions](https://pynq.readthedocs.io/en/v3.1/overlay_design_methodology/board_settings.html).

For a fresh Vivado project, `-GlobalSynthesis` synthesizes the block design in the top-level run. Use the same synthesis mode for each variant in a controlled comparison. [AMD synthesis checkpoint modes](https://docs.amd.com/r/2022.2-English/ug912-vivado-properties/SYNTH_CHECKPOINT_MODE).

After HLS synthesis, run `vitis_hls -f cosim_ip.tcl` from the staged `hls/lenet5_top_int8` directory to run Verilog co-simulation in XSIM.

## Run on the PYNQ-Z2

Use the installed compatible PYNQ board image. Copy the project sources and one matching overlay pair to the board. From the extracted project root on the board, build the C++ library and run the smoke and latency checks. The board needs its native C++ compiler, PYNQ and NumPy.

The archive includes matching overlay pairs in `Evidence/fresh-baseline` and `Evidence/fresh-resident`. Use these two variants for the main comparison. `Evidence/archived-overlay` holds the recovered historical build. Keep each bitstream beside its matching HWH.

```sh
make -C board -f Build.mk
python3 board/benchmark.py Evidence/fresh-baseline/lenet5.bit board/liblenet5_native.so \
  hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h baseline.jsonl \
  --evaluation Evidence/accuracy/evaluation.npz
```

The fixture should predict class 7 with all ten scores within `1e-5` of the reference. Omit `--evaluation` for the fixture and latency checks alone. In JupyterLab, open `board/LeNet5.ipynb` and set the overlay path. Use a fresh results filename for each overlay. On a hardware timeout, reboot before opening another runtime so any outstanding AXI traffic is stopped.

Repeat with `Evidence/fresh-resident/lenet5.bit` and `resident.jsonl`.

## Check accuracy

Generate the evaluation bundle on a host with TensorFlow 2.20.0 and access to the Keras MNIST dataset.

```powershell
python -m pip install tensorflow==2.20.0
python workflow/prepare_evaluation.py Models/lenet5_relu.keras evaluation.npz
```

Alternatively, use NumPy and h5py and pass `--mnist <path-to-mnist.npz>`. The exporter checks the pinned dataset hash. [Keras dataset source and checksum](https://raw.githubusercontent.com/keras-team/keras/master/keras/src/datasets/mnist.py).

Copy the bundle to the board and add `--evaluation /path/to/evaluation.npz` to the benchmark command. Save the JSONL files for both overlays and return them for analysis. The benchmark measures the same 10,000 held-out images and applies the 0.10 percentage-point accuracy floor as a maximum of ten additional errors.

Compare complete reports with `python workflow/compare_board.py baseline.jsonl resident.jsonl`.

Screen the fixed-point numerical path before deploying with `python workflow/simulate_int8.py evaluation.npz`. The host check verifies the repository fixture first and reports paired disagreements and the simulated accuracy delta.

See [design and evidence](Design-and-evidence.md) for measurement boundaries and the MicroBlaze V procedure.
See [research notes](Research.md) for the architecture and optimization candidates.
