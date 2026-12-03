#!/bin/bash
# Usage: ./run_sim.sh baseline        existing architecture (RTL model of the HLS C1+S2)
#        ./run_sim.sh stream [P]      proposed streaming design, P = 1,2,3,6 (default 6)
#        ./run_sim.sh all             everything, summary table at the end
set -e
cd "$(dirname "$0")"
VEC=${VEC:-vectors}; mkdir -p sim && cp $VEC/*.hex sim/
run_base() {
  iverilog -g2005 -I tb -o sim/base.vvp tb/tb_c1s2_baseline.v rtl/baseline/c1s2_baseline.v
  (cd sim && vvp -n base.vvp | tee log_baseline.txt)
}
run_stream() {
  iverilog -g2005 -I tb -P tb_c1s2_stream.P=$1 -o sim/stream_p$1.vvp tb/tb_c1s2_stream.v \
      rtl/proposed/*.v rtl/common/requant_q31.v
  (cd sim && vvp -n stream_p$1.vvp | tee log_stream_p$1.txt)
}
case "${1:-all}" in
  baseline) run_base ;;
  stream)   run_stream ${2:-6} ;;
  all)
    run_base > /dev/null; for p in 1 2 3 6; do run_stream $p > /dev/null; done
    echo "design            result  first-out  total-cycles"
    for f in baseline stream_p1 stream_p2 stream_p3 stream_p6; do
      r=$(grep -o 'RESULT: [A-Z]*' sim/log_$f.txt | cut -d' ' -f2)
      c=$(grep CYCLES_TOTAL sim/log_$f.txt | sed 's/.*TOTAL=\([0-9]*\) CYCLES_FIRST=\([0-9]*\)/\2 \1/')
      printf "%-17s %-7s %s\n" "$f" "$r" "$c"
    done ;;
esac
