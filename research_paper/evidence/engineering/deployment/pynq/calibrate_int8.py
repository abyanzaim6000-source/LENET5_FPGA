"""Calibrate the existing LeNet-5 INT8 accelerator from a local MNIST archive."""
import argparse
import math
from pathlib import Path

import numpy as np
from numpy.lib.stride_tricks import sliding_window_view


LAYERS = ("c1", "c3", "c5", "f6", "output")
INPUT_SCALE = 1.0 / 127
PIXEL_SHAPE = (28, 28)


def prepare_pixels(images):
    """Use raw grayscale pixels and enforce the existing C1 border requirement."""
    if images.dtype != np.uint8 or images.shape[-2:] != PIXEL_SHAPE:
        raise ValueError("Expected unsigned 8-bit grayscale images of shape (..., 28, 28)")
    pixels = np.rint(images.astype(np.float64) * (127 / 255)).astype(np.int8)
    pixels[..., :2, :] = 0
    return pixels


def accumulate(x, weights, bias, name):
    if name in ("c1", "c3"):
        if name == "c1":
            x = np.pad(x, ((0, 0), (2, 2), (2, 2), (0, 0)))
        window = sliding_window_view(x, (5, 5), axis=(1, 2))
        x = window.transpose(0, 1, 2, 4, 5, 3)
        x = x.reshape(*x.shape[:3], -1)
    weights = weights.reshape(-1, bias.size)
    return x.astype(np.int32) @ weights.astype(np.int32) + bias


def requantize(acc, multiplier, shift):
    rounded = (np.maximum(acc, 0).astype(np.int64) * multiplier +
               (1 << (shift - 1) if shift else 0)) >> shift
    return np.clip(rounded, 0, 127).astype(np.int8)


def after_activation(x, name):
    if name in ("c1", "c3"):
        n, h, w, c = x.shape
        x = x.reshape(n, h // 2, 2, w // 2, 2, c).max(axis=(2, 4))
        if name == "c3":
            x = x.reshape(n, -1)
    return x


def calibrate(weights_file, images):
    x = prepare_pixels(images)[..., None]
    scale = INPUT_SCALE
    bundle = {}
    with np.load(weights_file, allow_pickle=False) as model:
        for name in LAYERS:
            key = name.upper() if name != "output" else "Output"
            weights = model[f"{key}_weights"].astype(np.float64)
            weight_scale = float(np.max(np.abs(weights))) / 127 or 1.0
            weights = np.rint(weights / weight_scale).astype(np.int8)
            bias = np.rint(model[f"{key}_bias"].astype(np.float64) / (scale * weight_scale))
            if np.any(np.abs(bias) > np.iinfo(np.int32).max - 400 * 128**2):
                raise ValueError(f"Accumulator range exceeded for {name}")
            bias = bias.astype(np.int32)
            bundle[f"{name}_weights"] = weights
            bundle[f"{name}_bias"] = bias
            if name == "output":
                bundle["output_x_scale"] = np.float32(scale)
                bundle["output_w_scale"] = np.float32(weight_scale)
                break

            acc = accumulate(x, weights, bias, name)
            acc_scale = scale * weight_scale
            output_scale = int(acc.max()) * acc_scale / 127 if acc.max() > 0 else scale
            mantissa, exponent = math.frexp(acc_scale / output_scale)
            mult = round(mantissa * (1 << 31))
            if mult == 1 << 31:
                mult //= 2
                exponent += 1
            shift = 31 - exponent
            if not 0 <= shift < 63:
                raise ValueError(f"Unsupported requantization shift for {name}: {shift}")
            bundle[f"{name}_requant_mult"] = np.int32(mult)
            bundle[f"{name}_requant_shift"] = np.int8(shift)
            x = after_activation(requantize(acc, mult, shift), name)
            scale = output_scale
    return bundle


def predict(bundle, images):
    x = prepare_pixels(images)[..., None]
    for name in LAYERS:
        acc = accumulate(x, bundle[f"{name}_weights"], bundle[f"{name}_bias"], name)
        if name == "output":
            logits = acc.astype(np.float32) * (bundle["output_x_scale"] * bundle["output_w_scale"])
            exp = np.exp(logits - logits.max(axis=1, keepdims=True))
            return exp / exp.sum(axis=1, keepdims=True)
        x = after_activation(requantize(
            acc, int(bundle[f"{name}_requant_mult"]), int(bundle[f"{name}_requant_shift"])
        ), name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("weights", type=Path)
    parser.add_argument("mnist", type=Path, help="Local Keras mnist.npz")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    rng = np.random.default_rng(42)
    with np.load(args.mnist, allow_pickle=False) as mnist:
        calibration = mnist["x_train"][rng.choice(len(mnist["x_train"]), 512, replace=False)]
        test_images, labels = mnist["x_test"], mnist["y_test"]
    bundle = calibrate(args.weights, calibration)
    predicted = np.concatenate([
        predict(bundle, test_images[start:start + 128]).argmax(axis=1)
        for start in range(0, len(test_images), 128)
    ])
    correct = int(np.count_nonzero(predicted == labels))
    np.savez_compressed(args.output, **bundle)
    print(f"Calibrated on {len(calibration)} training images.")
    print(f"Held-out MNIST accuracy: {correct}/{len(labels)} ({100 * correct / len(labels):.2f}%).")
    print(f"Saved {args.output}")


if __name__ == "__main__":
    main()
