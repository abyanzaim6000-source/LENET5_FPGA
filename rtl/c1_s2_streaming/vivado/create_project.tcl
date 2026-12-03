# ============================================================================
# create_project.tcl - builds a ready-to-open Vivado project for the
# C1+S2 streaming redesign (PYNQ-Z2 part xc7z020clg400-1, 100 MHz)
#
# From rtl/c1_s2_streaming/ run:
#     vivado -mode batch -source vivado/create_project.tcl
# (or in the Vivado Tcl Console:  cd <path>/rtl/c1_s2_streaming ; source vivado/create_project.tcl)
# Then open  vivado/c1s2_proj/c1s2_proj.xpr  in the Vivado GUI.
#
# What you get:
#   Design sources : rtl/proposed/*.v, rtl/common/requant_q31.v, rtl/baseline/c1s2_baseline.v
#   Top            : c1s2_stream, generic P = 1 (change in Settings > General > Generics)
#   Constraint     : synth/clk.xdc (10 ns clock)
#   Synthesis      : out-of-context (the block is an IP core, not a whole chip - its
#                    ports are not board pins)
#   sim_1          : tb_c1s2_stream   (proposed design, P = 1)  <- default
#   sim_baseline   : tb_c1s2_baseline (existing architecture)
# ============================================================================
set root [file normalize [file join [file dirname [info script]] ..]]
set proj_dir [file join $root vivado c1s2_proj]

create_project c1s2_proj $proj_dir -part xc7z020clg400-1 -force
set_property target_language Verilog [current_project]

# ---------------- design sources ----------------
add_files -norecurse -fileset sources_1 [concat \
    [glob [file join $root rtl proposed *.v]] \
    [file join $root rtl common requant_q31.v] \
    [file join $root rtl baseline c1s2_baseline.v]]
set_property top c1s2_stream [get_filesets sources_1]
set_property generic {P=1} [get_filesets sources_1]

# ---------------- constraints ----------------
add_files -norecurse -fileset constrs_1 [file join $root synth clk.xdc]
set_property -name {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} -value {-mode out_of_context} -objects [get_runs synth_1]

# ---------------- test vectors (real MNIST image + trained C1 weights) ----------------
set hex_files [glob [file join $root vectors *.hex]]

# ---------------- simulation set 1: proposed design ----------------
add_files -norecurse -fileset sim_1 [list \
    [file join $root tb tb_c1s2_stream.v] \
    [file join $root tb tb_print.vh]]
set_property file_type {Verilog Header} [get_files -of_objects [get_filesets sim_1] *tb_print.vh]
add_files -norecurse -fileset sim_1 $hex_files
set_property file_type {Memory File} [get_files -of_objects [get_filesets sim_1] *.hex]
set_property include_dirs [file join $root tb] [get_filesets sim_1]
set_property top tb_c1s2_stream [get_filesets sim_1]
set_property generic {P=1} [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]

# ---------------- simulation set 2: existing architecture ----------------
create_fileset -simset sim_baseline
add_files -norecurse -fileset sim_baseline [list \
    [file join $root tb tb_c1s2_baseline.v] \
    [file join $root tb tb_print.vh]]
set_property file_type {Verilog Header} [get_files -of_objects [get_filesets sim_baseline] *tb_print.vh]
add_files -norecurse -fileset sim_baseline $hex_files
set_property file_type {Memory File} [get_files -of_objects [get_filesets sim_baseline] *.hex]
set_property include_dirs [file join $root tb] [get_filesets sim_baseline]
set_property top tb_c1s2_baseline [get_filesets sim_baseline]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_baseline]

current_fileset -simset [get_filesets sim_1]
update_compile_order -fileset sources_1
puts "\n=== Project created: $proj_dir/c1s2_proj.xpr ==="
puts "Run Simulation -> Run Behavioral Simulation  (Tcl console shows the digit, 6 S2 maps, cycles, PASS)"
puts "Run Synthesis / Run Implementation -> Report Utilization, Report Timing Summary"
