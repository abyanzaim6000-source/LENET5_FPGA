#!/bin/bash
# Yosys synth_xilinx (7-series / Zynq-7020 primitives) + static timing (sta) for every design point.
# Timing uses the 7-series cell delays shipped with Yosys (cells_sim.v specify blocks).
# It covers logic + clock-to-out/setup of the cells, NOT routing: Vivado adds wire delay on top.
cd "$(dirname "$0")/.."
mkdir -p synth/timing
syn() {  # name top params files...
  local name=$1 top=$2 params=$3; shift 3
  yosys -q -l synth/yosys_$name.log -p "read_verilog $*; $params synth_xilinx -family xc7 -top $top -flatten; tee -o synth/stat_$name.txt stat; write_verilog -noattr synth/timing/${name}_net.v" >/dev/null 2>&1
  yosys -p "read_verilog -lib -specify +/xilinx/cells_sim.v; read_verilog synth/timing/${name}_net.v; hierarchy -top $top; sta" \
        > synth/timing/sta_$name.txt 2>&1
  echo "done $name"
}
syn baseline c1s2_baseline "" rtl/baseline/c1s2_baseline.v &
for p in 1 2 3 6; do
  syn stream_p$p c1s2_stream "chparam -set P $p c1s2_stream;" rtl/proposed/*.v rtl/common/requant_q31.v &
done
wait
grep -H "Latest arrival" synth/timing/sta_*.txt
