# ============================================================================
# vivado_impl.tcl - out-of-context synth + place + route on the PYNQ-Z2 part
# Usage (from rtl/c1_s2_streaming/):
#   vivado -mode batch -source synth/vivado_impl.tcl -tclargs baseline
#   vivado -mode batch -source synth/vivado_impl.tcl -tclargs stream 1   (P = 1,2,3,6)
# Reports land in synth/vivado/<name>_{util,timing}.rpt
# ============================================================================
set design [lindex $argv 0]
set P      [expr {[llength $argv] > 1 ? [lindex $argv 1] : 1}]
set part   xc7z020clg400-1
file mkdir synth/vivado
read_verilog rtl/common/requant_q31.v
if {$design eq "baseline"} {
    read_verilog rtl/baseline/c1s2_baseline.v
    set top c1s2_baseline; set name baseline; set gen {}
} else {
    read_verilog [glob rtl/proposed/*.v]
    set top c1s2_stream; set name stream_p$P; set gen [list -generic P=$P]
}
read_xdc -mode out_of_context synth/clk.xdc
synth_design -top $top -part $part -mode out_of_context {*}$gen
opt_design
place_design
route_design
report_utilization     -file synth/vivado/${name}_util.rpt
report_timing_summary  -file synth/vivado/${name}_timing.rpt
set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -delay_type max]]
puts "RESULT $name WNS=$wns ns  Fmax~[format %.1f [expr {1000.0/(10.0-$wns)}]] MHz"
