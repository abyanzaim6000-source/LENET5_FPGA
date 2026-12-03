---
name: lenet5-benchmark
description: Run and compare PYNQ-Z2 LeNet-5 board benchmarks and trial accuracy against the trained reference.
---

Use the steps under **Run on the PYNQ-Z2** in `workflow/Quickstart.md`. Keep the matched overlay pair for each variant. Start with the fixture, then use one evaluation bundle for both overlays. Keep the independent JSONL files.

Use `workflow/Design-and-evidence.md` for benchmark boundaries. Check per-example disagreements and the ten-error accuracy limit before comparing timing. Keep simulation estimates, routed results and measurements labeled. Feed valid evidence to `workflow/package.py` only after checking its inclusion permissions.
