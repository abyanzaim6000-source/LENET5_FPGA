# Prompt to paste into Claude Code on the Windows laptop (Vivado installed)

Copy everything below the line into Claude Code, started from the repo root (the folder that contains `CLAUDE.md`, `hls/` and `rtl/`).

---

I need Vivado results for a new Verilog design in this repo. Please do the following and do not modify any existing file outside `rtl/c1_s2_streaming/` except the one new results file named in step 5.

**Context.** `rtl/c1_s2_streaming/` contains hand-written Verilog for our 30% review assignment. It holds an RTL model of our existing C1+S2 block (`rtl/baseline/c1s2_baseline.v`, which mirrors `hls/conv_c1/src/conv_c1_int8_fixedpoint.cpp` + `hls/pool/src/pool_s2_int8.cpp`). It also holds a proposed streaming, fused C1+S2 design (`rtl/proposed/c1s2_stream.v`, parameter `P` = 1, 2, 3 or 6). Both were already verified bit-exact in Icarus Verilog against `s2_expected` from `hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h`. Resources so far come only from Yosys. I now need real Vivado numbers on our PYNQ-Z2 part, `xc7z020clg400-1`, at 100 MHz, the same clock as every HLS run in `Results/hls_results.md`.

1. **Pull and check tools.** Run `git pull`. Confirm that `vivado`, `xvlog`, `xelab` and `xsim` are reachable. If they aren't on PATH, find the Vivado install (e.g. `C:\Xilinx\Vivado\<version>\bin` or `C:\AMD\Vivado\<version>\bin`) and use full paths or call `settings64.bat`. Tell me the Vivado version.

2. **Simulate in xsim.** Work in `rtl/c1_s2_streaming/`. Run the same simulations as `run_xsim.sh`: baseline, then `tb_c1s2_stream` with `P=1`, `2`, `3` and `6` via `xelab ... -generic_top "P=<n>"`. The testbenches read `image.hex`, `weights.hex`, `bias.hex` and `s2_expected.hex` from the working directory, so copy `vectors/*.hex` into `sim/` and run from there. `.sh` scripts won't run in cmd.exe, so translate them to a `.bat` or run the commands directly (Git Bash is fine if installed). Save each console log as `sim/xsim_<design>.txt`. Every run must print `RESULT: PASS` and the same `CYCLES_TOTAL` as the Icarus logs in `sim/log_*.txt`. If anything differs, stop and report the difference rather than editing the RTL.

3. **Implement in Vivado.** Run `synth/vivado_impl.tcl` in batch mode, once per design point:
   `vivado -mode batch -nojournal -nolog -source synth/vivado_impl.tcl -tclargs baseline`, then `-tclargs stream 1`, `stream 2`, `stream 3` and `stream 6`.
   This does out-of-context synthesis, place and route with a 10 ns clock (`synth/clk.xdc`), and writes `synth/vivado/<name>_util.rpt` and `<name>_timing.rpt`. If `P=6` fails to place because it needs more than 220 DSPs, record that as the result instead of changing anything.

4. **Extract numbers.** From each report, pull: Slice LUTs (logic and LUTRAM separately), Slice Registers, DSPs, Block RAM tiles (count RAMB18 as 0.5), WNS in ns, and the implied Fmax = 1000 / (10 − WNS) MHz. Build one table covering the 5 design points. Add the Yosys counts from `results/summary.csv` and the cycle counts from the simulations. Also add the existing HLS figures from `Results/hls_results.md`: C1 fixed-point is 124,991 cycles, 11 DSP, 16,124 LUT, 9,889 FF, 5 BRAM, Fmax 136.99 MHz; S2 INT8 is 1,181 cycles, 0 DSP, 370 LUT, 158 FF. Then compute execution time at each design's own Fmax (cycles / Fmax).

5. **Write up.** Put the table and a short paragraph on any differences between Vivado and Yosys in a new file, `Results/c1s2_streaming_rtl_results.md`. Don't edit `Results/hls_results.md`. Also copy the five `*_util.rpt` and `*_timing.rpt` files into `rtl/c1_s2_streaming/synth/vivado/`. They're already there if step 3 ran from that folder.

6. **Commit and push.** Run `git add rtl/c1_s2_streaming Results/c1s2_streaming_rtl_results.md`, then `git commit -m "C1+S2 streaming RTL: Vivado xsim + OOC implementation results (xc7z020clg400-1, 100 MHz)"`, then `git push`.

7. **Build the Vivado project for the demo.** From `rtl/c1_s2_streaming/`, run `vivado -mode batch -source vivado/create_project.tcl`. This creates `vivado/c1s2_proj/c1s2_proj.xpr`. Open it in the Vivado GUI and run **Run Behavioral Simulation** (`sim_1`, P = 1). If `image.hex` isn't found, copy `vectors/*.hex` into `vivado/c1s2_proj/c1s2_proj.sim/sim_1/behav/xsim/` and re-run, then fix `create_project.tcl` so it isn't needed next time. Add `in_valid`, `in_ready`, `dut/phase`, `dut/win_valid`, `out_valid`, `out_g` and `out_data` (radix Unsigned Decimal) to the wave window, zoom to about 14.4–15.0 µs, and save screenshots of the waveform and the Tcl Console PASS output as `rtl/c1_s2_streaming/figures/vivado_waveform_p1.png` and `figures/vivado_console_pass.png`. Don't commit the generated `vivado/c1s2_proj/` folder: add `rtl/c1_s2_streaming/vivado/c1s2_proj/` to `.gitignore`.

Finish with a short summary: the Vivado table, whether all xsim runs passed, and the WNS for each design.
