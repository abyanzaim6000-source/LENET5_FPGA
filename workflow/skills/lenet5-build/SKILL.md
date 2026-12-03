---
name: lenet5-build
description: Rebuild or compare the PYNQ-Z2 LeNet-5 INT8 HLS and Vivado variants on Windows.
---

Run `workflow/Build-Pynq.ps1` from the project root using a new, short work path. Build the default baseline and the `-ResidentWeights` variant in separate directories. Use `-HlsOnly` to screen arithmetic and HLS changes.

Read `workflow/Quickstart.md` for the tool and board-file arguments. Preserve the run's input hashes, native tool logs and generated artifacts. Compare routed timing and resource reports at the same part and requested clock. Use board timings for any runtime speed claim.
