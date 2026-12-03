"""Screen fixed-point arithmetic on the host before running the board gate."""

import argparse
import hashlib
import json
from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "board"))
from fixture import LAYER_SIZES, load_fixture


def accumulators(images, parameters, scales):
    x = images.reshape(-1, 28, 28, 1).astype(np.int32)
    for i, (name, (count, channels)) in enumerate(LAYER_SIZES.items()):
        weights = parameters[f"{name}_weights"].astype(np.int32).reshape(count // channels, channels)
        bias = parameters[f"{name}_bias"]
        if i < 2:
            if i == 0:
                x = np.pad(x, ((0, 0), (2, 2), (2, 2), (0, 0)))
            windows = np.lib.stride_tricks.sliding_window_view(x, (5, 5), axis=(1, 2))
            x = windows.transpose(0, 1, 2, 4, 5, 3).reshape(*windows.shape[:3], -1)
        x = x @ weights + bias
        if name == "output":
            return x
        shift = scales[f"{name}_requant_shift"]
        half = (1 << (shift - 1)) if shift else 0
        product = np.maximum(x, 0).astype(np.int64) * scales[f"{name}_requant_mult"]
        x = np.clip((product + half) >> shift, 0, 127).astype(np.int32)
        if i < 2:
            n, h, w, c = x.shape
            x = x.reshape(n, h // 2, 2, w // 2, 2, c).max(axis=(2, 4))
            if i == 1:
                x = x.reshape(n, -1)
    raise ValueError("Network parameters do not include an output layer")


def evaluate(bundle):
    fixture = ROOT / "hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h"
    image, p, s, expected, label = load_fixture(fixture)
    logits = accumulators(image, p, s)[0].astype(np.float64) * (s["output_x_scale"] * s["output_w_scale"])
    exponent = np.exp(logits - logits.max())
    error = float(np.max(np.abs(exponent / exponent.sum() - expected)))
    if error >= 1e-5 or int(logits.argmax()) != label:
        raise ValueError("INT8 host path disagrees with the HLS fixture")

    with np.load(bundle, allow_pickle=False) as data:
        parameters = {f"{name}_{kind}": data[f"{name}_{kind}"]
                      for name in LAYER_SIZES for kind in ("weights", "bias")}
        scales = json.loads(str(data["scalars"].item()))
        images, labels, reference = data["images"], data["labels"], data["reference"]
        predictions = []
        for i in range(0, len(images), 64):
            pixels = ((images[i:i + 64].astype(np.int32) * 127 + 127) // 255).astype(np.int8)
            predictions.extend(accumulators(pixels, parameters, scales).argmax(axis=1))
        correct = int(np.count_nonzero(predictions == labels))
        baseline = int(np.count_nonzero(reference == labels))
    return {
        "evaluation_bundle_sha256": hashlib.sha256(bundle.read_bytes()).hexdigest(),
        "fixture_max_absolute_error": error, "total": len(labels), "int8_correct": correct,
        "float_correct": baseline, "difference_percentage_points": 100 * (correct - baseline) / len(labels),
        "disagreements": int(np.count_nonzero(predictions != reference)),
        "passes_accuracy_floor": 1000 * (baseline - correct) <= len(labels),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("evaluation", type=Path)
    args = parser.parse_args()
    print(json.dumps(evaluate(args.evaluation), indent=2, allow_nan=False))
