#!/bin/bash
# Same simulations as run_sim.sh, but with Vivado's xsim (xvlog/xelab/xsim on PATH)
cd "$(dirname "$0")"
mkdir -p sim && cp vectors/*.hex sim/ && cd sim
xvlog -i ../tb ../tb/tb_c1s2_baseline.v ../rtl/baseline/c1s2_baseline.v
xelab tb_c1s2_baseline -s base && xsim base -R | tee xsim_baseline.txt
for p in 1 2 3 6; do
  xvlog -i ../tb ../tb/tb_c1s2_stream.v ../rtl/proposed/*.v ../rtl/common/requant_q31.v
  xelab tb_c1s2_stream -generic_top "P=$p" -s stream_p$p && xsim stream_p$p -R | tee xsim_stream_p$p.txt
done
