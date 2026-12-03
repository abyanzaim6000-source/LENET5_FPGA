#!/bin/bash
# Runs vivado_impl.tcl for all five design points (needs vivado on PATH)
cd "$(dirname "$0")/.."
vivado -mode batch -nojournal -nolog -source synth/vivado_impl.tcl -tclargs baseline
for p in 1 2 3 6; do
  vivado -mode batch -nojournal -nolog -source synth/vivado_impl.tcl -tclargs stream $p
done
