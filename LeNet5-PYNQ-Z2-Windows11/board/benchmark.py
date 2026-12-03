"""Run a repeatable INT8 board smoke test or labeled evaluation."""

import argparse
import hashlib
import json
import platform
import time
from pathlib import Path

import numpy as np

from fixture import LAYER_SIZES, load_fixture
from runtime import Runtime


def run(bitstream, native, header, destination, samples=100, evaluation=None):
    if samples < 1:
        raise ValueError("At least one warm sample is required")
    destination = Path(destination)
    with destination.open("x", encoding="utf-8") as report:
        def save(record):
            json.dump(record, report, allow_nan=False)
            report.write("\n")
            report.flush()

        import pynq
        artifacts = [Path(file) for file in (bitstream, native, header)]
        artifacts.append(Path(bitstream).with_suffix(".hwh"))
        if evaluation:
            artifacts.append(Path(evaluation))
        save({"type": "setup", "host": platform.platform(), "pynq": pynq.__version__,
              "artifacts": {str(file): hashlib.sha256(file.read_bytes()).hexdigest() for file in artifacts}})
        image, parameters, scalars, expected, label = load_fixture(header)
        runtime = Runtime(bitstream, native, parameters, scalars)
        try:
            start = time.perf_counter_ns()
            observed, scores = runtime.predict(image)
            error = float(np.max(np.abs(scores - expected)))
            save({"type": "smoke", "expected": label, "observed": observed, "max_abs_error": error,
                  "first_call_ns": time.perf_counter_ns() - start})
            if observed != label or error >= 1e-5:
                raise RuntimeError("Board output does not match the checked-in HLS fixture")
            durations = np.empty(samples, dtype=np.int64)
            for i in range(samples):
                start = time.perf_counter_ns()
                observed, scores = runtime.predict(image)
                durations[i] = time.perf_counter_ns() - start
                if observed != label:
                    raise RuntimeError(f"Unstable smoke prediction on iteration {i}")
            save({"type": "warm_fixture", "samples_ns": durations.tolist(),
                  "percentiles_ns": dict(zip(("p50", "p95", "p99"), np.percentile(durations, [50, 95, 99]).tolist())),
                  "inferences_per_second": samples * 1e9 / int(durations.sum())})
            batch = np.tile(image, (32, 1))
            runtime.predict_batch(batch)
            batch_times = []
            for i in range(10):
                start = time.perf_counter_ns()
                scores = runtime.predict_batch(batch)
                batch_times.append(time.perf_counter_ns() - start)
                if not np.all(np.abs(scores - expected) < 1e-5):
                    raise RuntimeError(f"Batch {i} did not match the INT8 fixture")
            save({"type": "warm_batch", "batch_size": len(batch), "samples_ns": batch_times,
                  "inferences_per_second": len(batch) * len(batch_times) * 1e9 / sum(batch_times)})
        finally:
            runtime.close()
        if evaluation:
            with np.load(evaluation, allow_pickle=False) as data:
                parameters = {f"{layer}_{kind}": data[f"{layer}_{kind}"]
                              for layer in LAYER_SIZES for kind in ("weights", "bias")}
                scalars = json.loads(str(data["scalars"].item()))
                images, truth, reference = data["images"], data["labels"], data["reference"]
                if images.dtype != np.uint8 or images.shape != (10000, 784) or truth.shape != (10000,) or reference.shape != truth.shape:
                    raise ValueError("Expected a full held-out MNIST evaluation bundle")
                runtime = Runtime(bitstream, native, parameters, scalars)
                try:
                    correct = 0
                    baseline = int(np.count_nonzero(truth == reference))
                    for i, image in enumerate(images):
                        start = time.perf_counter_ns()
                        prediction, scores = runtime.predict(image)
                        elapsed = time.perf_counter_ns() - start
                        correct += prediction == truth[i]
                        save({"type": "example", "index": i, "truth": int(truth[i]),
                              "float_reference": int(reference[i]), "prediction": prediction,
                              "scores": scores.tolist(), "runtime_ns": elapsed})
                    save({"type": "accuracy", "total": len(truth), "correct": correct,
                          "baseline_correct": baseline, "within_accuracy_floor": correct >= baseline - 10})
                finally:
                    runtime.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bitstream", type=Path)
    parser.add_argument("native", type=Path)
    parser.add_argument("header", type=Path)
    parser.add_argument("results", type=Path)
    parser.add_argument("--samples", type=int, default=100)
    parser.add_argument("--evaluation", type=Path)
    args = parser.parse_args()
    run(args.bitstream, args.native, args.header, args.results, args.samples, args.evaluation)
