"""Check the archived notebook outputs and reconstructed timing data without executing cells."""
import base64
import csv
import hashlib
import json
from pathlib import Path
import statistics

root = Path(__file__).resolve().parents[1]
evidence = root / "evidence"
with (evidence / "per_image.csv").open() as stream:
    observations = list(csv.DictReader(stream))
boards = {"KV260": "lenet5_kv260_batch_time.ipynb", "PYNQ-Z2": "lenet5_pynq_z2_batch.ipynb"}
image_lists = []
for board, name in boards.items():
    notebook = json.loads((evidence / "notebooks" / name).read_text())
    cells = notebook["cells"]
    assert len(cells) == 4
    groups = [o["data"]["image/png"] for o in cells[2]["outputs"] if "image/png" in o.get("data", {})]
    assert len(groups) == 9
    for i, encoded in enumerate(groups, 1):
        assert (evidence / "grids" / f"{board}-group-{i}.png").read_bytes() == base64.b64decode(encoded)
    summary = "".join(cells[2]["outputs"][-1]["text"])
    assert all(t in summary for t in ["Correct labels: 41/45", "FPGA / Python agreement: 45/45", "Inference errors: 0"])
    timing = "".join(cells[3]["outputs"][-1]["text"])
    rows = [r for r in observations if r["platform"] == board]
    assert len(rows) == 45 and sum(r["ground_truth"] == r["predicted"] for r in rows) == 41
    image_lists.append([r["image"] for r in rows])
    for r in rows:
        line = next(t for t in timing.splitlines() if t.startswith(r["image"] + " |"))
        for key in ["ps_start_ns","ps_stop_ns","pl_start_ns","pl_stop_ns","workflow_ms","observed_pl_ms","ps_reference_ms"]:
            assert r[key] in line
        for start,stop,display in [("ps_start_ns","ps_stop_ns","workflow_ms"),("pl_start_ns","pl_stop_ns","observed_pl_ms")]:
            duration = (int(r[stop]) - int(r[start])) / 1e6
            assert abs(duration - float(r[display])) <= 0.000501
    print(board, "45 rows verified; nine original PNGs; mean PL ms", round(statistics.mean(float(r["observed_pl_ms"]) for r in rows),3))
assert image_lists[0] == image_lists[1]
with (evidence / "screenshot_inventory.csv").open() as stream:
    screenshots = list(csv.DictReader(stream))
assert len(screenshots) == 7
for screen in screenshots:
    assert hashlib.sha256((root / screen["file"]).read_bytes()).hexdigest() == screen["sha256"]
print("Paired paths and seven original Vivado screenshot hashes verified.")
