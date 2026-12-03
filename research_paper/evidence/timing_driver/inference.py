"""Prepare a new digit image for the calibrated INT8 accelerator."""
from pathlib import Path
import struct
import time

import numpy as np

from calibrate_int8 import LAYERS, predict, prepare_pixels


def load_digit(path):
    from PIL import Image, ImageOps

    with Image.open(path) as source:
        gray = ImageOps.exif_transpose(source).convert("L")
    pixels = np.asarray(gray)
    border = np.concatenate((pixels[0], pixels[-1], pixels[:, 0], pixels[:, -1]))
    if border.mean() > 127:
        gray = ImageOps.invert(gray)
    # Otsu chooses the split that best separates the background and ink.
    hist = np.bincount(np.asarray(gray).ravel(), minlength=256)
    count = np.cumsum(hist, dtype=np.float64)
    total = np.cumsum(hist * np.arange(256), dtype=np.float64)
    by_class = count * (count[-1] - count)
    if not np.any(by_class):
        raise ValueError("Uniform image contains no visible digit")
    numerator = total[-1] * count - total * count[-1]
    score = np.divide(numerator**2, by_class, out=np.zeros(256), where=by_class > 0)
    threshold = int(score.argmax())
    mask = gray.point(lambda value: 255 if value > threshold else 0)
    box = mask.getbbox()
    if box is None:
        raise ValueError("No bright digit found after polarity correction")
    digit = mask.crop(box)
    scale = 20 / max(digit.size)
    size = tuple(max(1, round(length * scale)) for length in digit.size)
    resampling = getattr(Image, "Resampling", Image)
    digit = digit.resize(size, resampling.LANCZOS)
    canvas = Image.new("L", (28, 28))
    canvas.paste(digit, ((28 - digit.width) // 2, (28 - digit.height) // 2))
    return np.asarray(canvas)


def prepare_run(bundle_path, image_path, *, timing=None):
    image_path = Path(image_path)
    if not image_path.is_file():
        raise FileNotFoundError(f"Upload the image {image_path} next to the notebook.")
    pixels = load_digit(image_path)
    return pixels, prepare_grayscale(bundle_path, pixels, timing=timing)


def prepare_grayscale(bundle_path, pixels, *, timing=None):
    bundle_path = Path(bundle_path)
    if not bundle_path.is_file():
        raise FileNotFoundError(f"Upload the calibrated bundle {bundle_path} next to the notebook.")
    with np.load(bundle_path, allow_pickle=False) as archive:
        bundle = dict(archive)
    reference_start_ns = time.monotonic_ns()
    expected = predict(bundle, pixels[None])[0]
    if timing is not None:
        timing["ps_reference_start_ns"] = reference_start_ns
        timing["ps_reference_stop_ns"] = time.monotonic_ns()
        timing["ps_reference_ms"] = (
            timing["ps_reference_stop_ns"] - reference_start_ns
        ) / 1e6
    inputs = {"image": prepare_pixels(pixels).reshape(-1)}
    scalars = {}
    for name in LAYERS:
        for tensor in ("weights", "bias"):
            key = f"{name}_{tensor}"
            inputs[key] = bundle[key].reshape(-1)
        if name != "output":
            for part in ("mult", "shift"):
                key = f"{name}_requant_{part}"
                scalars[key] = int(bundle[key])
    for name in ("output_x_scale", "output_w_scale"):
        scalars[name] = struct.unpack("<I", struct.pack("<f", float(bundle[name])))[0]
    return inputs, scalars, expected, int(expected.argmax())
