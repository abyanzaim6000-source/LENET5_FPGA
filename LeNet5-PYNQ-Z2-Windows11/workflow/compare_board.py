"""Compare completed board runs against the same floating-point reference."""

import argparse
import json
from pathlib import Path


def read_run(path):
    with path.open(encoding="utf-8") as source:
        records = [json.loads(line) for line in source]
    setup = next(row for row in records if row["type"] == "setup")
    smoke = next(row for row in records if row["type"] == "smoke")
    benchmark = next(row for row in records if row["type"] == "warm_fixture")
    batch = next((row for row in records if row["type"] == "warm_batch"), None)
    accuracy = next(row for row in records if row["type"] == "accuracy")
    examples = [row for row in records if row["type"] == "example"]
    if smoke["expected"] != smoke["observed"] or not smoke["max_abs_error"] < 1e-5:
        raise ValueError(f"Board smoke test failed in {path}")
    if accuracy["total"] != 10000 or len(examples) != 10000:
        raise ValueError(f"Missing complete held-out evaluation in {path}")
    if [row["index"] for row in examples] != list(range(10000)):
        raise ValueError(f"Unexpected example indices in {path}")
    evaluation_hashes = {value for key, value in setup["artifacts"].items() if Path(key).suffix == ".npz"}
    if len(evaluation_hashes) != 1:
        raise ValueError(f"Expected one evaluation fingerprint in {path}")
    return benchmark, batch, examples, evaluation_hashes.pop()


def compare(paths):
    baseline, _, reference, fingerprint = read_run(paths[0])
    truth = [row["truth"] for row in reference]
    floating = [row["float_reference"] for row in reference]
    correct_float = sum(left == right for left, right in zip(truth, floating))
    reference_hw = [row["prediction"] for row in reference]
    reports = []
    for path in paths:
        warm, batch, rows, current = read_run(path)
        if current != fingerprint or any((row["truth"], row["float_reference"]) != (label, expected)
                                        for row, label, expected in zip(rows, truth, floating)):
            raise ValueError(f"Evaluation input or reference differs in {path}")
        predictions = [row["prediction"] for row in rows]
        correct = sum(left == right for left, right in zip(truth, predictions))
        reports.append({
            "run": str(path), "accuracy_percent": correct / 100,
            "difference_from_float_percentage_points": (correct - correct_float) / 100,
            "passes_accuracy_floor": correct >= correct_float - 10,
            "disagreements_with_float": sum(left != right for left, right in zip(predictions, floating)),
            "disagreements_with_hardware_reference": sum(left != right for left, right in zip(predictions, reference_hw)),
            "samples": len(warm["samples_ns"]), "latency_ns": warm["percentiles_ns"],
            "p50_speedup": baseline["percentiles_ns"]["p50"] / warm["percentiles_ns"]["p50"],
            "serialized_inferences_per_second": warm["inferences_per_second"],
            "native_batch": batch,
        })
    return {"evaluation_sha256": fingerprint, "float_accuracy_percent": correct_float / 100, "runs": reports}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runs", nargs="+", type=Path, help="Hardware reference first")
    args = parser.parse_args()
    print(json.dumps(compare(args.runs), indent=2, allow_nan=False))
