# LeNet-5 on Kria KV260

## Before running

1. Unzip the package on your computer. In the KV260's JupyterLab, create a folder and upload the package contents into it.
2. Add the matching KV260 bitstream and hardware handoff from your LeNet-5 Vivado build. Use `lenet5_int8_wrapper.bit` and `lenet5_int8_wrapper.hwh` as the filenames, or change the notebook's `bitstream` value to match the shared basename. The HWH must describe the accelerator instance `lenet5_top_int8_0` and the combined INT8 register interface. If your build provides only an XCLBIN, share its build and metadata before running this bitstream-based notebook.
3. Open `lenet5_int8_inference.ipynb` on the board. Select its Python 3 kernel and use **Kernel → Restart Kernel** to clear previously imported code.

## Run in JupyterLab

1. Run the first code cell with **Shift+Enter**. It prints board and library versions and prepares `number_two.jpg`. The notebook expects PYNQ, NumPy 1.20 or newer, Pillow, and Matplotlib in the board kernel.
2. Run the next two code cells to see the centered image and run it on the FPGA. Check the predicted digit and the agreement status.
3. Run the final cell for the labeled validation. It runs one raw MNIST test image per class plus both JPGs. It writes `kv260_validation.json` after each case. The report includes ground truth, board prediction and probabilities, Python reference probabilities, and maximum absolute error.
4. Download `kv260_validation.json` from the JupyterLab file browser and share it for review. If an earlier cell stops the notebook, share its full output and any traceback. If the hardware pair is still under review, share the HWH and the build's target identifier with the diagnostic output.

A hardware agreement PASS requires ten finite probabilities, an absolute error of at most 0.00001 against Python, and the same predicted digit. Label correctness is counted separately. The Python reference predicts 3 for the bundled photo of a handwritten 7.
