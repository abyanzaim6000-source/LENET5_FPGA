"""Build and verify an allowlisted Windows reproduction ZIP."""

import argparse
import hashlib
import json
from pathlib import Path
import zipfile

ROOT = Path(__file__).resolve().parents[1]
LAYERS = ("conv_c1", "conv_c3", "pool", "pool_s4", "dense_c5", "dense_f6", "dense_output", "lenet5_top_int8")


def package(destination, evidence):
    sources = [ROOT / "Models/lenet5_relu.keras"]
    for layer in LAYERS:
        sources += list((ROOT / "hls" / layer / "src").glob("*"))
    for pattern in (
        "hls/lenet5_top_int8/*.tcl", "hls/lenet5_top_int8/tb/*.cpp", "hls/lenet5_top_int8/tb/*.h",
        "L5_int8_pynqz2/*.tcl", "board/*.py", "board/*.cpp", "board/*.ipynb", "board/*.mk",
        "embedded/*.c", "workflow/*.py", "workflow/*.ps1", "workflow/*.md", "workflow/skills/*/SKILL.md",
        "L5_int8_pynqz2/reports/*.rpt", "L5_int8_pynqz2/reports/README.md",
    ):
        sources += list(ROOT.glob(pattern))
    entries = {file.relative_to(ROOT).as_posix(): file for file in sources if file.is_file()}
    for file in evidence:
        name = f"Evidence/{file.parent.name}/{file.name}"
        if name in entries:
            raise ValueError(f"Duplicate evidence name: {name}")
        entries[name] = file
    manifest = {}
    # Build in a fresh file and publish only after checking the complete archive.
    pending = destination.with_suffix(destination.suffix + ".pending")
    if destination.exists():
        raise FileExistsError(destination)
    with zipfile.ZipFile(pending, "x", compression=zipfile.ZIP_DEFLATED) as archive:
        for name, file in sorted(entries.items()):
            blob = file.read_bytes()
            manifest[name] = hashlib.sha256(blob).hexdigest()
            archive.writestr(name, blob)
        archive.writestr("SHA256.json", json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    with zipfile.ZipFile(pending) as archive:
        for name, expected in manifest.items():
            if hashlib.sha256(archive.read(name)).hexdigest() != expected:
                raise RuntimeError(f"Archive member failed verification: {name}")
    pending.rename(destination)
    print(f"Verified {len(manifest)} files in {destination}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--evidence", type=Path, action="append", default=[])
    args = parser.parse_args()
    package(args.output, args.evidence)
