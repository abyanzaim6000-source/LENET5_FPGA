"""Run labeled LeNet-5 validation from the board's Jupyter kernel."""
import importlib
import json
import platform
import sys
from pathlib import Path

import numpy as np

from inference import prepare_grayscale, prepare_run
from smoke_test import infer


def environment():
    info = {"python": sys.version, "machine": platform.machine(),
            "os": platform.platform()}
    for name in ("pynq", "numpy", "PIL", "matplotlib"):
        try:
            module = importlib.import_module(name)
            info[name] = getattr(module, "__version__", "version unavailable")
        except ImportError as exc:
            info[name] = str(exc)
    board = Path("/proc/device-tree/model")
    if board.is_file():
        info["board_model"] = board.read_bytes().rstrip(b"\0").decode(errors="replace")
    return info


def validate(bitstream, bundle, report_path=Path("kv260_validation.json")):
    report = {"environment": environment(), "bitstream": str(bitstream), "cases": []}
    with np.load("mnist_examples.npz", allow_pickle=False) as examples:
        images, labels, indices = (examples[key] for key in ("images", "labels", "indices"))

    cases = [(f"MNIST test[{index}]", int(label), pixels)
             for pixels, label, index in zip(images, labels, indices)]
    cases.extend((name, label, None) for name, label in
                 (("number_two.jpg", 2), ("handwritten_seven.jpg", 7)))

    for name, label, pixels in cases:
        record = {"image": name, "label": label}
        try:
            if pixels is None:
                _, prepared = prepare_run(bundle, name)
            else:
                prepared = prepare_grayscale(bundle, pixels)
            record.update(infer(bitstream, bundle, prepared))
            record["label_correct"] = record["predicted_digit"] == label
        except Exception as exc:
            record.update(status="ERROR", error_type=type(exc).__name__, error=str(exc))
        report["cases"].append(record)
        Path(report_path).write_text(json.dumps(report, indent=2, allow_nan=False) + "\n")
        print(name, "label", label, "prediction", record.get("predicted_digit"),
              record["status"], record.get("error", ""))

    results = report["cases"]
    report["summary"] = {
        "total": len(results),
        "hardware_agreement": sum(case["status"] == "PASS" for case in results),
        "runtime_errors": sum(case["status"] == "ERROR" for case in results),
        "label_correct": sum(case.get("label_correct", False) for case in results),
    }
    Path(report_path).write_text(json.dumps(report, indent=2, allow_nan=False) + "\n")
    print(report["summary"])
    return report
