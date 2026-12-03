#!/usr/bin/env python3
import csv, matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter
SURF, INK, INK2, MUTED, GRID = "#fcfcfb", "#0b0b0b", "#52514e", "#898781", "#e1e0d9"
OLD, NEW = MUTED, "#2a78d6"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "axes.edgecolor": GRID,
    "axes.labelcolor": INK2, "xtick.color": INK2, "ytick.color": INK2, "text.color": INK,
    "figure.facecolor": SURF, "axes.facecolor": SURF, "savefig.facecolor": SURF})
rows = list(csv.DictReader(open("results/summary.csv")))
HLS_CYC = 124991 + 1181        # conv_c1_int8_fixedpoint + pool_s2_int8 (Results/hls_results.md)

def clean(ax, grid_axis="x"):
    for s in ("top", "right"): ax.spines[s].set_visible(False)
    ax.grid(axis=grid_axis, color=GRID, lw=0.8); ax.set_axisbelow(True)
    ax.tick_params(length=0)

# ---- 1. latency ----
labels = ["Existing: HLS IP\n(your csynth report)", "Existing: RTL model"] + [f"Proposed P={r['key'][-1]}" for r in rows[1:]]
vals = [HLS_CYC] + [int(r["cycles"]) for r in rows]
cols = [OLD, OLD] + [NEW]*4
fig, ax = plt.subplots(figsize=(8.6, 4.2))
y = range(len(vals))[::-1]
ax.barh(list(y), vals, color=cols, height=0.62)
ax.set_xscale("log"); ax.set_xlim(500, 400000)
ax.set_yticks(list(y)); ax.set_yticklabels(labels)
for yi, v in zip(y, vals):
    ax.text(v*1.08, yi, f"{v:,} cycles  ({v/100:,.1f} µs)" + (f"  ·  {HLS_CYC/v:.0f}× faster than HLS" if v < 36000 else ""),
            va="center", fontsize=9, color=INK)
ax.xaxis.set_major_formatter(FuncFormatter(lambda v, _: f"{int(v):,}"))
ax.set_xlabel("Clock cycles to produce the full 14×14×6 S2 output (log scale, 100 MHz)")
ax.set_title("C1 + S2 latency: existing vs proposed", loc="left", fontsize=12, fontweight="bold")
clean(ax); fig.tight_layout(); fig.savefig("figures/latency.png", dpi=180); plt.close(fig)

# ---- 2. resources, small multiples (same Yosys flow for all) ----
names = ["Existing"] + [f"P={r['key'][-1]}" for r in rows[1:]]
panels = [("DSP48E1", "dsp", 1), ("Block RAM (18 Kb)", "bram18", 1),
          ("On-chip buffer (kbit)", "mem_bits", 1000), ("LUT (logic)", "lut", 1)]
fig, axs = plt.subplots(1, 4, figsize=(11, 3.4))
for ax, (title, k, div) in zip(axs, panels):
    v = [float(r[k])/div for r in rows]
    ax.bar(range(len(v)), v, color=[OLD] + [NEW]*4, width=0.62)
    for i, x in enumerate(v):
        ax.text(i, x + max(v)*0.02, f"{x:,.1f}" if div > 1 else f"{int(x):,}", ha="center", fontsize=8.5)
    ax.set_xticks(range(len(v))); ax.set_xticklabels(names, fontsize=8.5)
    ax.set_title(title, fontsize=10.5, loc="left"); ax.set_ylim(0, max(max(v)*1.15, 1))
    clean(ax, "y"); ax.set_yticklabels([])
fig.suptitle("Resources after synthesis (Yosys, Xilinx 7-series primitives) - grey = existing, blue = proposed",
             x=0.01, ha="left", fontsize=11, fontweight="bold")
fig.tight_layout(); fig.savefig("figures/resources.png", dpi=180); plt.close(fig)

# ---- 3. design-space trade-off ----
fig, ax = plt.subplots(figsize=(7.2, 4.4))
ax.plot([int(r["dsp"]) for r in rows[1:]], [int(r["cycles"]) for r in rows[1:]], color=NEW, lw=2, zorder=2)
ax.scatter([int(r["dsp"]) for r in rows[1:]], [int(r["cycles"]) for r in rows[1:]], s=70, color=NEW,
           edgecolor=SURF, linewidth=2, zorder=3, label="Proposed (P = 1, 2, 3, 6)")
ax.scatter([int(rows[0]["dsp"])], [int(rows[0]["cycles"])], s=70, color=OLD, edgecolor=SURF, linewidth=2,
           zorder=3, label="Existing (RTL model)")
ax.scatter([11], [HLS_CYC], s=70, marker="D", color=OLD, edgecolor=SURF, linewidth=2, zorder=3,
           label="Existing (HLS report)")
for r in rows[1:]:
    ax.annotate(f"P={r['key'][-1]}", (int(r["dsp"]), int(r["cycles"])), xytext=(7, 6),
                textcoords="offset points", fontsize=9)
ax.set_yscale("log"); ax.set_xlabel("DSP48E1 slices"); ax.set_ylabel("Cycles (log scale)")
ax.yaxis.set_major_formatter(FuncFormatter(lambda v, _: f"{int(v):,}"))
ax.set_title("Design space: speed vs DSP cost", loc="left", fontsize=12, fontweight="bold")
ax.legend(frameon=False, fontsize=9); clean(ax, "both")
fig.tight_layout(); fig.savefig("figures/tradeoff.png", dpi=180); plt.close(fig)
print("figures written")
