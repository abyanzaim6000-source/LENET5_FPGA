# Running this design in Vivado

The Verilog in `rtl/` is the HDL that Vivado uses. No separate "Vivado code" exists.
This folder only builds a Vivado **project** around those files.

## 1. Build the project (once)
- **Windows:** double-click `vivado/create_project.bat`, or open the *Vivado Tcl Console* and run:
  ```
  cd C:/path/to/Lenet5_FPGA/rtl/c1_s2_streaming
  source vivado/create_project.tcl
  ```
- Then open `vivado/c1s2_proj/c1s2_proj.xpr` in Vivado.

## 2. Simulate (shows the output)
1. In **Flow Navigator**, click **Run Simulation → Run Behavioral Simulation**. This runs `sim_1`, the proposed design with P = 1.
2. The **Tcl Console** prints the input digit "7", all six 14×14 S2 output maps, the cycle count and
   `RESULT: PASS - all 1176 S2 values bit-exact`.
3. For the waveform, add `in_valid`, `in_ready`, `dut/phase`, `dut/win_valid`, `out_valid`, `out_g` and `out_data`.
   Right-click each and choose **Radix → Unsigned Decimal**, then zoom to about 14.4–15.0 µs.
4. **Other P values:** open **Settings → Simulation → Generics/Parameters**, set `P=2`, `3` or `6`, and re-run.
5. **Existing architecture:** in the *Sources* window, right-click **sim_baseline → Make Active**, then run
   the behavioural simulation again.

If the console warns that `image.hex` can't be found, copy `vectors/*.hex` into
`vivado/c1s2_proj/c1s2_proj.sim/sim_1/behav/xsim/` and re-run.

## 3. Synthesize and implement (resources and timing)
1. Click **Run Synthesis**, then **Run Implementation**. Synthesis is out-of-context because this block
   is an IP core, not a whole chip.
2. Open **Report Utilization** to get LUT, FF, DSP and BRAM.
3. Open **Report Timing Summary**: WNS ≥ 0 means the design meets 100 MHz.
4. To compare design points, change the synthesis generic `P` under **Settings → General → Generics**,
   or set the top to `c1s2_baseline` for the existing architecture.
