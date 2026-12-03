# Bundled assets

The reproduction bundle includes the project’s checked-in model and fixture, workflow source, and selected build evidence. If `evaluation.npz` is included, it contains the original held-out MNIST pixels in flattened form, the original labels, floating-point predictions and calibration-derived INT8 parameters. The training images used during calibration are a separate input to the exporter.

MNIST is credited to Yann LeCun and Corinna Cortes. The MNIST test images and labels are distributed under [Creative Commons Attribution-ShareAlike 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The checked source is listed in the [Keras MNIST loader](https://raw.githubusercontent.com/keras-team/keras/master/keras/src/datasets/mnist.py).

Install Vivado, Vitis and the PYNQ operating system from their publishers. Obtain the board preset using the [PYNQ board-file instructions](https://pynq.readthedocs.io/en/v3.1/overlay_design_methodology/board_settings.html).
