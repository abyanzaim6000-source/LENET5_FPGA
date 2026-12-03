"""Run the archived MNIST seven through the combined INT8 IP on PYNQ-Z2."""
import argparse
import json
import re
import struct
import time
from contextlib import ExitStack
from datetime import datetime, timezone
from pathlib import Path

import numpy as np


LAYERS = {"c1": (150, 6), "c3": (2400, 16), "c5": (48000, 120),
          "f6": (10080, 84), "output": (840, 10)}
IP_NAME = "lenet5_top_int8_0"
TIMEOUT_SECONDS = 2


def read_fixture(path):
    path = Path(path)
    if path.suffix == ".npz":
        return read_npz_fixture(path)

    source = path.read_text()

    def array(name, count, dtype):
        match = re.search(rf"\b{name}\s*(?:\[\d+\])+\s*=\s*\{{(.*?)\}};", source, re.S)
        if not match:
            raise ValueError(f"Fixture is missing {name}")
        tokens = match[1].replace("{", "").replace("}", "").split(",")
        values = np.asarray([token.strip().rstrip("f") for token in tokens if token.strip()],
                            dtype=dtype)
        if values.size != count:
            raise ValueError(f"Expected {count} entries for {name}, got {values.size}")
        return values

    def constant(name):
        match = re.search(rf"^#define\s+{name}\s+(\S+)", source, re.M)
        if not match:
            raise ValueError(f"Fixture is missing {name}")
        return match[1].rstrip("f")

    inputs = {"image": array("image_data", 784, np.int8)}
    scalars = {}
    for name, (weights, biases) in LAYERS.items():
        inputs[f"{name}_weights"] = array(f"{name}_weights_data", weights, np.int8)
        inputs[f"{name}_bias"] = array(f"{name}_bias_data", biases, np.int32)
        if name != "output":
            for part in ("mult", "shift"):
                arg = f"{name}_requant_{part}"
                scalars[arg] = int(constant(arg.upper()))
    for name in ("output_x_scale", "output_w_scale"):
        scalars[name] = struct.unpack("<I", struct.pack("<f", float(constant(name.upper()))))[0]
    return inputs, scalars, array("expected_output", 10, np.float32), int(constant("EXPECTED_CLASS"))


def read_npz_fixture(path):
    with np.load(path, allow_pickle=False) as archive:
        def read(name, shape, dtype):
            value = archive[name]
            if value.shape != shape or value.dtype != np.dtype(dtype):
                raise ValueError(f"Invalid shape or dtype for {name} in {path}")
            return value

        inputs = {"image": read("image", (784,), np.int8)}
        scalars = {}
        for name, (weights, biases) in LAYERS.items():
            inputs[f"{name}_weights"] = read(f"{name}_weights", (weights,), np.int8)
            inputs[f"{name}_bias"] = read(f"{name}_bias", (biases,), np.int32)
            if name != "output":
                for part, dtype in (("mult", np.int32), ("shift", np.int8)):
                    arg = f"{name}_requant_{part}"
                    scalars[arg] = int(read(arg, (), dtype))
        for name in ("output_x_scale", "output_w_scale"):
            value = read(name, (), np.float32)
            scalars[name] = struct.unpack("<I", struct.pack("<f", float(value)))[0]
        return (
            inputs, scalars, read("expected_output", (10,), np.float32),
            int(read("expected_class", (), np.int8)),
        )


def read_registers(metadata, pointers, scalars):
    registers = {name.lower(): int(reg["address_offset"])
                 for name, reg in metadata.items()}

    def get(*names):
        for name in names:
            if name in registers:
                return registers[name]
        raise ValueError(f"Missing {names[0]} in the INT8 overlay register map")

    control = get("ctrl", "ap_ctrl")
    if control != 0:
        raise ValueError("Unexpected HLS control register address")

    pointer_registers = {}
    for name in pointers:
        port = "image_r" if name == "image" and "image_r_1" in registers else name
        low = get(f"{port}_1")
        high = get(f"{port}_2")
        if high != low + 4:
            raise ValueError(f"Unexpected address register layout for {port}")
        pointer_registers[name] = (low, high)

    return control, pointer_registers, {name: get(name, f"{name}_r") for name in scalars}


def infer(bitstream, fixture, prepared=None):
    ps_start_ns = time.monotonic_ns()
    bitstream = Path(bitstream)
    fixture = Path(fixture)
    inputs, scalars, expected, expected_class = read_fixture(fixture) if prepared is None else prepared
    if not bitstream.is_file() or not bitstream.with_suffix(".hwh").is_file():
        raise FileNotFoundError(
            f"Upload the matching hardware files {bitstream} and "
            f"{bitstream.with_suffix('.hwh')} next to the notebook."
        )
    from pynq import Overlay, allocate

    overlay = Overlay(str(bitstream.resolve()), download=False)
    try:
        metadata = overlay.ip_dict[IP_NAME]["registers"]
        control, pointers, scalar_offsets = read_registers(metadata, [*inputs, "result"], scalars)
    except (KeyError, TypeError, ValueError) as exc:
        raise ValueError(
            f"Incompatible LeNet-5 overlay metadata ({exc}). Check that the KV260 "
            f".bit and .hwh come from the same build and expose {IP_NAME}."
        ) from exc
    overlay.download()
    accelerator = getattr(overlay, IP_NAME)

    with ExitStack() as buffers:
        for name, data in {**inputs, "result": np.full(10, np.nan, dtype=np.float32)}.items():
            buffer = buffers.enter_context(allocate(shape=data.shape, dtype=data.dtype))
            buffer[:] = data
            buffer.sync_to_device()
            low, high = pointers[name]
            address = int(buffer.device_address)
            accelerator.write(low, address & 0xFFFFFFFF)
            accelerator.write(high, address >> 32)
            if name == "result":
                result = buffer

        for name, value in scalars.items():
            accelerator.write(scalar_offsets[name], value)

        accelerator.read(control)  # Clear any stale AP_DONE before starting.
        pl_start_ns = time.monotonic_ns()
        deadline = pl_start_ns / 1e9 + TIMEOUT_SECONDS
        try:
            accelerator.write(control, 1)
            while not (accelerator.read(control) & 2):
                if time.monotonic() >= deadline:
                    raise TimeoutError(
                        "Accelerator did not assert AP_DONE. Check the KV260 "
                        "overlay's clock, reset, and DDR connections before retrying."
                    )
                time.sleep(0.001)
        except BaseException:
            # Reconfigure the fabric before returning active DDR buffers.
            overlay.download()
            raise

        pl_stop_ns = time.monotonic_ns()
        result.sync_from_device()
        probabilities = np.array(result)

    finite = bool(np.isfinite(probabilities).all())
    actual_class = int(np.argmax(probabilities)) if finite else None
    matches = finite and bool(np.allclose(probabilities, expected, rtol=0, atol=1e-5))
    ps_stop_ns = time.monotonic_ns()
    return {
        "predicted_digit": actual_class,
        "expected_digit": expected_class,
        "probabilities": [float(value) if np.isfinite(value) else None for value in probabilities],
        "expected_probabilities": expected.tolist(),
        "max_absolute_error": float(np.max(np.abs(probabilities - expected))) if finite else None,
        "absolute_tolerance": 1e-5,
        "host_start_to_done_ms": (pl_stop_ns - pl_start_ns) / 1e6,
        "ps_driver_start_ns": ps_start_ns,
        "ps_driver_stop_ns": ps_stop_ns,
        "pl_observed_start_ns": pl_start_ns,
        "pl_observed_stop_ns": pl_stop_ns,
        "ps_driver_ms": (ps_stop_ns - ps_start_ns) / 1e6,
        "ps_driver_outside_pl_ms": ((pl_start_ns - ps_start_ns) +
                                    (ps_stop_ns - pl_stop_ns)) / 1e6,
        "status": "PASS" if matches and actual_class == expected_class else "FAIL",
    }


def run(bitstream, fixture, log_path=None, *, prepared=None, image_path=None,
        strict=True):
    record = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "bitstream": str(bitstream),
        "fixture": str(fixture),
    }

    if image_path is not None:
        record["image"] = str(image_path)

    def append_log():
        if log_path is not None:
            with Path(log_path).open("a", encoding="utf-8") as stream:
                stream.write(json.dumps(record, allow_nan=False) + "\n")

    try:
        record.update(infer(bitstream, fixture, prepared))
    except Exception as exc:
        record.update(status="ERROR", error_type=type(exc).__name__, error=str(exc))
        append_log()
        raise

    append_log()
    print("FPGA probabilities:", record["probabilities"])
    print("Expected probabilities:", record["expected_probabilities"])
    print(f"Predicted class: {record['predicted_digit']}, expected: {record['expected_digit']}")
    if record["status"] != "PASS":
        message = (
            "FPGA output failed verification. Max absolute error: "
            f"{record['max_absolute_error']}"
        )
        if strict:
            raise AssertionError(message)
        print(message)
    else:
        print("PASS: all ten FPGA probabilities match the Python INT8 reference.")
    return record


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bitstream", type=Path)
    parser.add_argument("fixture", type=Path)
    parser.add_argument("--log", type=Path, default=Path("inference_runs.jsonl"))
    args = parser.parse_args()
    run(args.bitstream, args.fixture, log_path=args.log)


if __name__ == "__main__":
    main()
