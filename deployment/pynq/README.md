# PYNQ-Z2 INT8 bring-up

This test uses the existing combined INT8 accelerator and the archived MNIST
seven. Use the build from `L5_int8_pynqz2` for part `xc7z020clg400-1`.

## Collect the board files

From the same Vivado build, copy `lenet5_int8_wrapper.bit` from
`L5_int8_pynqz2.runs/impl_1/` and `lenet5_int8.hwh` from the block design's
`hw_handoff/` directory under `L5_int8_pynqz2.gen/sources_1/bd/lenet5_int8/`.
Rename the copied handoff to `lenet5_int8_wrapper.hwh`. See the
[build record](../../L5_int8_pynqz2/reports/README.md) for regeneration instructions.

Boot the board from a PYNQ-Z2 microSD image and connect to its Jupyter interface.
Upload these five files into one folder using Jupyter's file browser.

- `lenet5_int8_wrapper.bit`
- `lenet5_int8_wrapper.hwh`
- [`smoke_test.py`](smoke_test.py)
- [`lenet5_int8_smoke_test.ipynb`](lenet5_int8_smoke_test.ipynb)
- [`lenet5_int8_fixture.npz`](lenet5_int8_fixture.npz)

The fixture already contains the digit image, all trained INT8 weights, INT32
biases, quantization constants and ten expected probabilities. The host loads
the fixture into DDR at runtime. The board needs the PYNQ environment and NumPy.
The optional image display in the notebook uses Matplotlib.

## Run

Open the notebook and run its cells in order. Alternatively, run from a board
terminal in the upload directory:

```sh
python3 smoke_test.py lenet5_int8_wrapper.bit lenet5_int8_fixture.npz
```

Expected result is class 7 with probability about 0.9999236 and all ten outputs
within an absolute tolerance of 0.00001. The script reads the runtime register
addresses from the overlay metadata and expects `lenet5_top_int8_0` in that
metadata. A timeout means the host did not see the accelerator finish.

The current HLS C1 skips the first two input rows. They are zero in this fixture.
This test covers the existing build and the known input. New images require
separate validation, including padding and the choice of deployment scales.

## Inference log

The notebook and command-line runner append one JSON object per run to
`inference_runs.jsonl`. Each record identifies the bitstream and fixture and
includes a UTC timestamp and a PASS, FAIL or ERROR status. Completed runs
include the predicted digit, both probability vectors, maximum absolute error
and host-observed start-to-completion time. The time includes polling overhead
and excludes overlay loading and buffer preparation. Runtime errors include a
message. Use the notebook's Run history cell or download the file from Jupyter.

## Run an image with calibrated INT8 parameters

Use [lenet5_int8_inference.ipynb](lenet5_int8_inference.ipynb). Upload the
matching overlay pair, the notebook, `smoke_test.py`, `inference.py`,
`calibrate_int8.py`, `lenet5_int8_calibrated.npz`, and your digit image into
one board folder. The inference notebook uses NumPy and Pillow, and its
display cell uses Matplotlib. Set the image filename in the first code cell.
The input path is for a single high-contrast digit. The PS crops and centers
the digit in a 20 × 20 area on a 28 × 28 canvas, and keeps the first two
pixel rows zero for the current C1 kernel.

The bundle uses a fixed pixel scale of 1/127 and hidden-layer scales fitted
on 512 randomly selected MNIST training images (seed 42). On the separate
10,000-image MNIST test split, the Python INT8 path scored 9,844 correct
(98.44%). This measures the MNIST grayscale input path with the blank-row
rule. The external-photo preprocessing and physical board are separate checks.

The notebook compares ten FPGA probabilities with the INT8 Python reference
for the chosen image and appends to `image_inference_runs.jsonl`. A PASS means
the FPGA agrees with Python. Establishing that the digit was classified
correctly also requires a ground-truth label.

To regenerate the bundle on the development machine:

```sh
python3 deployment/pynq/calibrate_int8.py \
  deployment/pynq/lenet5_relu_weights_float32.npz \
  ~/.keras/datasets/mnist.npz deployment/pynq/lenet5_int8_calibrated.npz
```
