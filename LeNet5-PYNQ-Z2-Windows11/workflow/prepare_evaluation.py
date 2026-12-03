"""Prepare fixed INT8 parameters and floating-point predictions for the full MNIST test set."""

import argparse
import hashlib
import io
import json
import math
from pathlib import Path
from zipfile import ZipFile

import numpy as np


def scale(values):
    return max(float(np.max(np.abs(values))) / 127, 1e-12)


def multiplier(ratio):
    fraction, exponent = math.frexp(ratio)
    mantissa = round(fraction * (1 << 31))
    if mantissa == 1 << 31:
        mantissa //= 2
        exponent += 1
    shift = 31 - exponent
    if not 0 < mantissa < 1 << 31 or not 0 <= shift < 63:
        raise ValueError(f"Unsupported requantization multiplier: {ratio}")
    return mantissa, shift


NAMES = ("C1", "C3", "C5", "F6", "Output")
MNIST_SHA256 = "731c5ac602752760c8e48fbffcf8c3b850d9dc2a2aedcf2cc48468fc17b673d1"
MODEL_SHA256 = "2c542dbb3dc3861e160bac0e8f79ad6ea338405054de99f1fb8e0ad7bb57a191"


def tensorflow_reference(model_path):
    import tensorflow as tf

    model = tf.keras.models.load_model(model_path, compile=False)
    (training, _), (test, labels) = tf.keras.datasets.mnist.load_data()
    calibration = tf.keras.Model(model.inputs, [model.get_layer(name).output for name in NAMES[:-1]])
    activations = calibration.predict(training[:1024, :, :, None].astype(np.float32) / 255,
                                      batch_size=128, verbose=0)
    predictions = model.predict(test[:, :, :, None].astype(np.float32) / 255, batch_size=128, verbose=0)
    return (test, labels, np.argmax(predictions, axis=1), [scale(a) for a in activations],
            [model.get_layer(name).get_weights() for name in NAMES], f"TensorFlow {tf.__version__}")


def numpy_reference(model_path, mnist_path, model_hash):
    import h5py

    if model_hash != MODEL_SHA256:
        raise ValueError("The NumPy path is specific to the checked-in ReLU LeNet-5 model")
    payload = mnist_path.read_bytes()
    if hashlib.sha256(payload).hexdigest() != MNIST_SHA256:
        raise ValueError("MNIST file does not match the pinned Keras dataset")
    with np.load(io.BytesIO(payload), allow_pickle=False) as dataset:
        training, test, labels = dataset["x_train"], dataset["x_test"], dataset["y_test"]
    with ZipFile(model_path) as model, h5py.File(io.BytesIO(model.read("model.weights.h5")), "r") as weights:
        pairs = {}
        for group in weights["layers"].values():
            variables = group.get("vars")
            if variables is not None and "0" in variables and "1" in variables:
                pairs[variables["0"].shape] = (variables["0"][:], variables["1"][:])
    layers = [pairs[shape] for shape in ((5, 5, 1, 6), (5, 5, 6, 16), (400, 120), (120, 84), (84, 10))]

    def forward(images):
        x = images[:, :, :, None].astype(np.float32) / 255
        active = []
        for i, (weights, bias) in enumerate(layers):
            if i < 2:
                if i == 0:
                    x = np.pad(x, ((0, 0), (2, 2), (2, 2), (0, 0)))
                window = np.lib.stride_tricks.sliding_window_view(x, (5, 5), axis=(1, 2))
                x = window.transpose(0, 1, 2, 4, 5, 3).reshape(*window.shape[:3], -1)
                x = x @ weights.reshape(-1, weights.shape[-1]) + bias
                np.maximum(x, 0, out=x)
                active.append(float(x.max()))
                n, h, w, c = x.shape
                x = x.reshape(n, h // 2, 2, w // 2, 2, c).max(axis=(2, 4))
                if i == 1:
                    x = x.reshape(n, -1)
            else:
                x = x @ weights + bias
                if i != 4:
                    np.maximum(x, 0, out=x)
                    active.append(float(x.max()))
        return x.argmax(axis=1), active

    peaks = np.zeros(4)
    for offset in range(0, 1024, 64):
        _, active = forward(training[offset:offset + 64])
        peaks = np.maximum(peaks, active)
    reference = np.concatenate([forward(test[i:i + 64])[0] for i in range(0, len(test), 64)])
    return test, labels, reference, np.maximum(peaks / 127, 1e-12), layers, f"NumPy {np.__version__}"


def prepare(model_path, destination, mnist=None):
    model_hash = hashlib.sha256(model_path.read_bytes()).hexdigest()
    test, labels, reference, activation_scales, layers, backend = (
        numpy_reference(model_path, mnist, model_hash) if mnist else tensorflow_reference(model_path)
    )
    arrays, scalars = {}, {}
    input_scale = 1 / 127
    for i, (name, (weights, biases)) in enumerate(zip(NAMES, layers)):
        weight_scale = scale(weights)
        combined_scale = weight_scale * input_scale
        quantized_bias = np.rint(biases.astype(np.float64) / combined_scale)
        accumulator_bound = weights.size // len(biases) * 127**2
        if np.max(np.abs(quantized_bias)) + accumulator_bound > np.iinfo(np.int32).max:
            raise ValueError(f"Accumulator could overflow for {name}")
        prefix = name.lower()
        arrays[f"{prefix}_weights"] = np.clip(np.rint(weights / weight_scale), -127, 127).astype(np.int8).ravel()
        arrays[f"{prefix}_bias"] = quantized_bias.astype(np.int32)
        if i < len(activation_scales):
            output_scale = float(activation_scales[i])
            scalars[f"{prefix}_requant_mult"], scalars[f"{prefix}_requant_shift"] = multiplier(combined_scale / output_scale)
            input_scale = output_scale
        else:
            scalars.update(output_x_scale=input_scale, output_w_scale=weight_scale)
    metadata = {
        "calibration": "MNIST training split, first 1024 examples, float activation maxima",
        "model_sha256": model_hash, "mnist_sha256": MNIST_SHA256, "backend": backend,
        "float_correct": int(np.count_nonzero(reference == labels)), "total": len(labels),
    }
    with destination.open("xb") as file:
        np.savez_compressed(file, **arrays, images=test.reshape(-1, 784), labels=labels,
                            reference=reference, scalars=json.dumps(scalars), metadata=json.dumps(metadata))
    print(json.dumps(metadata, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--mnist", type=Path, help="Use NumPy and h5py with the pinned local MNIST NPZ")
    args = parser.parse_args()
    prepare(args.model, args.output, args.mnist)
