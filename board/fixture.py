"""Extract the checked-in HLS smoke vector and its quantized parameters."""

import re
from pathlib import Path

import numpy as np

LAYER_SIZES = {"c1": (150, 6), "c3": (2400, 16), "c5": (48000, 120),
               "f6": (10080, 84), "output": (840, 10)}
NUMBER = re.compile(r"[-+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][-+]?\d+)?")


def load_fixture(header):
    source = Path(header).read_text(encoding="utf-8")

    def array(name, count, dtype):
        match = re.search(rf"\b{name}(?:\[\d+\])+\s*=\s*\{{(.*?)\}};", source, re.S)
        if not match:
            raise ValueError(f"Missing fixture array {name}")
        values = NUMBER.findall(match.group(1))
        if len(values) != count:
            raise ValueError(f"Unexpected length for {name}: {len(values)}")
        return np.array(values, dtype=dtype)

    def value(name, convert):
        match = re.search(rf"^#define\s+{name}\s+({NUMBER.pattern})f?\s*$", source, re.M)
        if not match:
            raise ValueError(f"Missing fixture constant {name}")
        return convert(match.group(1))

    parameters = {}
    for layer, (weights, biases) in LAYER_SIZES.items():
        parameters[f"{layer}_weights"] = array(f"{layer}_weights_data", weights, np.int8)
        parameters[f"{layer}_bias"] = array(f"{layer}_bias_data", biases, np.int32)
    scalars = {
        f"{layer}_{kind}": value(f"{layer}_{kind}".upper(), int)
        for layer in ("c1", "c3", "c5", "f6")
        for kind in ("requant_mult", "requant_shift")
    }
    for name in ("output_x_scale", "output_w_scale"):
        scalars[name] = value(name.upper(), float)
    return (array("image_data", 784, np.int8), parameters, scalars,
            array("expected_output", 10, np.float32), value("EXPECTED_CLASS", int))
