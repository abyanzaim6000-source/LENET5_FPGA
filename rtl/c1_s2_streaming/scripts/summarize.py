#!/usr/bin/env python3
"""Collects simulation cycles + Yosys resource counts into results/summary.csv/.md"""
import re, os, csv
os.makedirs("results", exist_ok=True)
designs = [("baseline", "Existing arch (RTL model)"), ("stream_p1", "Proposed P=1"),
           ("stream_p2", "Proposed P=2"), ("stream_p3", "Proposed P=3"), ("stream_p6", "Proposed P=6")]
LUTRAM_W = {"RAM32M": 4, "RAM64M": 4, "RAM32X1S": 1, "RAM64X1S": 1, "RAM128X1S": 2, "RAM128X1D": 4, "RAM64X1D": 2, "SRL16E": 1, "SRLC32E": 1}
# on-chip storage bits (from the RTL structure)
MEMBITS = {"baseline": 784*8 + 4704*8 + 5*32*8 + 25*8,           # image buf + C1 frame + line buf + window
           "stream": 4*32*8 + 25*8}                                # line buffers + window (+ pool rows below)
rows = []
for key, name in designs:
    st = open(f"synth/stat_{key}.txt").read()
    cell = lambda pat: sum(int(n) for c, n in re.findall(r"^\s+(\S+)\s+(\d+)\s*$", st, re.M) if re.fullmatch(pat, c))
    cells = dict((c, int(n)) for c, n in re.findall(r"^\s+(\S+)\s+(\d+)\s*$", st, re.M))
    lut = cell(r"LUT[1-6]")
    ff = cell(r"FD[A-Z]*")
    dsp = cell(r"DSP48E1")
    bram = cell(r"RAMB18E1") + 2*cell(r"RAMB36E1")
    lutram = sum(n*LUTRAM_W.get(c, 0) for c, n in cells.items())
    log = open(f"sim/log_{key}.txt").read()
    tot = int(re.search(r"CYCLES_TOTAL=(\d+)", log).group(1))
    first = int(re.search(r"CYCLES_FIRST=(\d+)", log).group(1))
    ok = "PASS" in re.search(r"RESULT: (\w+)", log).group(1)
    if key == "baseline":
        mb, mac, rq = MEMBITS["baseline"], 8, 4704
    else:
        P = int(key[-1]); G = 6 // P
        mb, mac, rq = MEMBITS["stream"] + 6*14*20, 25*P, 1176
    rows.append(dict(design=name, key=key, cycles=tot, first_out=first, time_us=tot/100,
                     lut=lut, lutram=lutram, ff=ff, dsp=dsp, bram18=bram, mem_bits=mb,
                     macs_per_clk=mac, requant_ops=rq, bitexact=ok, dsp_x_cycles=dsp*tot))
with open("results/summary.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
b = rows[0]
md = ["| Design | Cycles (C1+S2) | Time @100 MHz | Speed-up | First output | LUT | LUTRAM | FF | DSP | BRAM18 | On-chip buffer bits | Requant ops | DSP x cycles | Bit-exact |",
      "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
for r in rows:
    md.append(f"| {r['design']} | {r['cycles']:,} | {r['time_us']:.2f} us | {b['cycles']/r['cycles']:.1f}x | {r['first_out']:,} | {r['lut']:,} | {r['lutram']} | {r['ff']:,} | {r['dsp']} | {r['bram18']} | {r['mem_bits']:,} | {r['requant_ops']:,} | {r['dsp_x_cycles']:,} | {'yes' if r['bitexact'] else 'NO'} |")
open("results/summary.md", "w").write("\n".join(md) + "\n")
print("\n".join(md))
