# LeNet-5 project memory

## Decisions

- Optimize the existing trained ReLU and max-pooling LeNet-5 topology and weights. Allow lower-precision representations derived from those weights.
- Use held-out floating-point accuracy as the release reference. Retain candidates that fit, close timing and lose at most 0.10 percentage points. Use the existing INT8 accelerator for hardware performance comparisons.
- Keep qualifying configurations for distinct measured advantages. Use native Windows builds and track physical board validation separately from simulation and implementation estimates.

## Evidence ledger

| Run | Evidence | Observation |
| --- | --- | --- |
| Historical INT8 | Checked-in routed report, Vivado 2022.2 at 100 MHz | 16,927 LUTs, 22,562 FFs, 36 BRAM tiles, 46 DSPs and +0.121 ns setup slack. |
| Baseline reproduction | Vitis HLS 2022.2, XC7Z020, 10 ns target | HLS C simulation passed with class 7, exact intermediate activation outputs, and a maximum probability error of 1.19209e-7. HLS estimated 344,431 cycles. |
| Resident weights | Vitis HLS 2022.2, same part and target | C simulation passed, including reuse and explicit reload. HLS estimated 296,419 to 344,563 cycles across branches. The minimum is approximately 14% below the baseline estimate. |
| Native runtime | Windows C++ build and ctypes test | Fixture extraction, native ABI, busy and timeout handling, NaN rejection, and all uint8 quantization inputs passed. |
| ARM compiler check | Vitis 2022.2 ARM Linux cross-compiler with Cortex-A9 selected | Produced an ELF32 ARM relocatable object. This checks target compilation. |
| Native batch path | Windows C++ test and Cortex-A9 cross-build | Checked the batch ABI, both halves of 64-bit DMA addresses, and the empty, busy and timeout paths. The 32-image board benchmark is ready to verify results and throughput. |
| Held-out accuracy | FP32 NumPy reproduction and fixed-point host simulation | FP32 scored 9,847/10,000 (98.47%). INT8 scored 9,844/10,000 (98.44%), three fewer correct predictions and eight disagreements. The simulated loss of 0.03 percentage points meets the numerical floor. |
| Archived overlay recovery | Matched historical Vivado 2022.2 bitstream and PYNQ HWH under `project_1` | The bit header identifies `7z020clg400`. The HWH exposes the expected baseline INT8 register map. The archived routed report meets timing (+0.121 ns WNS). The recovered pair is available for a board smoke test. |
| Fresh baseline | Vivado 2022.2, global synthesis and routing at 100 MHz | Bitstream generated. Setup slack +0.202366 ns, hold slack +0.016530 ns, 16,586 LUTs, 22,348 FFs, 36 BRAM tiles, 45 DSPs. Vectorless on-chip power estimate 1.676 W, medium confidence. |
| Fresh resident weights | Vivado 2022.2, global synthesis and routing at 100 MHz | Bitstream generated. Setup slack +0.028261 ns, hold slack +0.009635 ns, 16,556 LUTs, 22,674 FFs, 36 BRAM tiles, 45 DSPs. Vectorless on-chip power estimate 1.679 W, medium confidence. |
| Resident RTL co-simulation | Vitis HLS 2022.2 and XSIM | Pass. First load took 364,442 cycles, reuse took 281,854 cycles, and explicit reload took 364,301 cycles. Reuse took 22.7% fewer cycles than the first load in this fixture. |
| Vivado first attempt | Isolated native rebuild | Vivado could not find `tul.com.tw:pynq-z2:part0:1.0`. The official board definition can be passed to the wrapper with `-BoardRepo`. |

The baseline and resident HLS reports estimate 65 BRAM18K and 44 DSPs each. The resident candidate changes the HLS estimates from 39,289 to 39,331 LUTs and from 21,531 to 21,934 FFs. The first export packaged the IP and then hit a Windows delivery error during an additional out-of-context synthesis. The workflow now packages the existing HLS RTL directly and leaves synthesis to the board build.

The resident HLS project stalled when reopening for IP export. The routed resident overlay was built from the resident HLS-generated RTL, verified compatible baseline IP file groups, the generated resident driver, and an added HWH register at offset 240. Vivado refreshed the IP checksums before creating the block design. The recovered package path is reproducible with `recover_resident_ip.py`. The archived, fresh baseline, and fresh resident overlays each have a matched handoff and remain available for board validation.

The workspace already contained changed Vivado files and locally exported IP. Preserve those files and use each isolated build's manifest and tool logs for provenance. Record board image, deployment artifact hashes, raw predictions, sampled latency, and implementation reports when completing the hardware comparison.

The accuracy run used NumPy 2.5.3 and the original model and dataset hashes recorded inside the evaluation bundle. The run's bundle SHA-256 was `ea32836492247b8d91a4cde943e79ce2059fac2511e84d131786abb0331f392a`. Host INT8 simulation matched the HLS fixture with maximum absolute output error `7.040889782317095e-08`.
