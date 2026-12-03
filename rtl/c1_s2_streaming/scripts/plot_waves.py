#!/usr/bin/env python3
"""Render selected signals of a VCD to PNG. usage: plot_waves.py vcd out.png t0_ns t1_ns title"""
import sys, matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
vcd, out, T0, T1, title = sys.argv[1], sys.argv[2], int(sys.argv[3])*1000, int(sys.argv[4])*1000, sys.argv[5]
MODE = sys.argv[6] if len(sys.argv) > 6 else "stream"
want_base = [("tb_c1s2_baseline.dut", "st"), ("tb_c1s2_baseline.dut", "o"), ("tb_c1s2_baseline.dut", "m"),
             ("tb_c1s2_baseline.dut", "out_c"), ("tb_c1s2_baseline.dut", "out_r"), ("tb_c1s2_baseline", "out_valid")]
want = [("tb_c1s2_stream", "in_valid"), ("tb_c1s2_stream", "in_ready"), ("tb_c1s2_stream.dut", "win_valid"),
        ("tb_c1s2_stream.dut", "phase"), ("tb_c1s2_stream.dut", "step"), ("tb_c1s2_stream", "out_valid"),
        ("tb_c1s2_stream", "out_g"), ("tb_c1s2_stream", "out_data")]
if MODE == "baseline": want = want_base
label = {"st": "FSM state", "o": "channel being computed", "m": "MAC cycle (0-3)", "out_c": "pixel column", "out_r": "pixel row","phase": "phase (channel group)", "step": "window step", "out_g": "out_g (channel)", "out_data": "out_data (S2 INT8)"}
ids, vals, scope, t, hdr = {}, {}, [], 0, True
for ln in open(vcd):
    ln = ln.strip()
    if hdr:
        if ln.startswith("$scope"): scope.append(ln.split()[2])
        elif ln.startswith("$upscope"): scope.pop()
        elif ln.startswith("$var"):
            p = ln.split(); key = (".".join(scope), p[4])
            if key in want and key[1] not in vals: ids.setdefault(p[3], []).append(p[4]); vals[p[4]] = []
        elif ln.startswith("$enddefinitions"): hdr = False
        continue
    if not ln: continue
    if ln[0] == "#": t = int(ln[1:]); continue
    if ln[0] == "b":
        pr = ln[1:].split()
        if len(pr) == 2 and pr[1] in ids:
            for n in ids[pr[1]]: vals[n].append((t, pr[0]))
    elif ln[0] in "01xz" and ln[1:] in ids:
        for n in ids[ln[1:]]: vals[n].append((t, ln[0]))
order = [n for _, n in want if n in vals]
fig, ax = plt.subplots(figsize=(14, 0.62*len(order) + 1.2)); fig.patch.set_facecolor("#fcfcfb"); ax.set_facecolor("#fcfcfb")
for k, n in enumerate(order):
    y0 = (len(order)-1-k)*1.5
    ch = [v for v in vals[n]]; dd = []
    for tv in ch:
        if not dd or dd[-1][1] != tv[1]: dd.append(tv)
    dd.append((T1, None))
    bus = n in ("phase", "out_g", "out_data", "st", "o", "m", "out_c", "out_r")
    for (ta, v), (tb, _) in zip(dd[:-1], dd[1:]):
        a, b = max(ta, T0), min(tb, T1)
        if b <= a: continue
        if bus:
            ax.plot([a, b], [y0+.9]*2, color="#2a78d6", lw=1); ax.plot([a, b], [y0+.1]*2, color="#2a78d6", lw=1)
            ax.plot([a, a], [y0+.1, y0+.9], color="#2a78d6", lw=1)
            if "x" not in v and (b-a) > (T1-T0)/140:
                iv = int(v, 2)
                txt = str(iv & 0xFF)
                if n == "st": txt = {5:"WIN",6:"MAC",7:"SUM",8:"RQ1",9:"RQ2",3:"SHIFT",4:"ROW",1:"LOAD",10:"POOL"}.get(iv, str(iv))
                ax.text((a+b)/2, y0+.5, txt, ha="center", va="center", fontsize=6.5)
        else:
            ax.plot([a, b], [y0+(.9 if v == "1" else .1)]*2, color="#1d8a4a", lw=1.4)
            ax.plot([a, a], [y0+.1, y0+.9], color="#1d8a4a", lw=.5, alpha=.4)
    ax.text(T0-(T1-T0)*.01, y0+.5, label.get(n, n), ha="right", va="center", fontsize=9)
ax.set_xlim(T0, T1); ax.set_ylim(-.3, len(order)*1.5); ax.set_yticks([])
ax.set_xticks(ax.get_xticks()); ax.set_xticklabels([f"{x/1000:.0f}" for x in ax.get_xticks()])
ax.set_xlabel("time (ns) - 10 ns clock (100 MHz)"); ax.set_title(title, loc="left", fontweight="bold")
for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
plt.tight_layout(); plt.savefig(out, dpi=170); print(out)
