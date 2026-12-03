# KV260 batch inference

The input folder contains five single-digit images for each digit from 1 to 9.
Each group has three handwritten MNIST test images, one bold sans-serif digit,
and one italic serif digit. MNIST filenames record their test split index.

1. Unzip the package. Upload its contents to one folder in the KV260 JupyterLab,
   preserving the `input_images/1` through `input_images/9` folders.
2. Add your KV260 `lenet5_kv260_wrapper.bit` and a copy of `lenet5_kv260.hwh`
   named `lenet5_kv260_wrapper.hwh` in that same folder.
3. Open `lenet5_kv260_batch.ipynb`. Restart the Python 3 kernel and run all
   code cells in order.
4. Read the image grids in the second cell. Each image shows the predicted digit
   and the FPGA softmax probability for that digit. Predictions that differ from
   the folder label appear in red. The summary counts correct labels and compares
   FPGA outputs with the Python INT8 reference separately.

To use your own samples, replace the files in the corresponding digit folder.
Keep five images per folder. Supported extensions are PNG, JPG, JPEG, and BMP.
Use a single digit per image. The classifier uses the same trained MNIST weights
for every image. Printed font styles can be misclassified, and a high confidence
score can still accompany an incorrect prediction.

## Timing results

Run the final cell to print PS and observed PL start and stop timestamps and
write `kv260_batch_timing.csv`. Timestamps use the board's monotonic clock in
nanoseconds. Durations use milliseconds. PS workflow time includes preprocessing,
Python reference inference, FPGA setup and result readback. The PL interval is
measured on the PS from just before AP_START to observing AP_DONE. It includes
polling and register overhead. The PL images/s figure is the reciprocal of the
mean observed PL interval. The PS workflow figure uses the mean per-image
workflow time and excludes rendering. Neither rate measures a streaming pipeline.
