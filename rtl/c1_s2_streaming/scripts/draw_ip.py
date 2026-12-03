import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
SURF, INK, INK2, OLDF, OLDE, NEWF, NEWE, MEMF, MEME, HI = "#fcfcfb", "#0b0b0b", "#52514e", "#efeee9", "#898781", "#e6f0fb", "#2a78d6", "#fff3d6", "#b8860b", "#2a78d6"
fig, ax = plt.subplots(figsize=(14, 6.2)); fig.patch.set_facecolor(SURF); ax.set_facecolor(SURF)
ax.set_xlim(0, 140); ax.set_ylim(0, 62); ax.axis("off")
def box(x, y, w, h, t, fc, ec, fs=8.3, lw=1.3, bold=False):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3", fc=fc, ec=ec, lw=lw))
    ax.text(x+w/2, y+h/2, t, ha="center", va="center", fontsize=fs, color=INK, fontweight="bold" if bold else None)
def arr(x1, y1, x2, y2, c="#333"):
    ax.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="-|>", color=c, lw=1.1))
ax.text(1, 60, "lenet5_top_int8_0  -  inside our Vitis HLS IP (all 7 LeNet-5 layers, INT8, PYNQ-Z2 @ 100 MHz)", fontsize=12.5, fontweight="bold", color=INK, va="top")
ax.add_patch(FancyBboxPatch((13, 6), 125, 47, boxstyle="round,pad=0.5", fc="#fafafa", ec="#999", ls="--"))
# AXI ports
ports = ["s_axi_control\n(start, done, M, S)", "m_axi_gmem_img\n(image)", "m_axi_gmem_c1\n(C1 weights)", "m_axi_gmem_c3 / c5\n/ f6 / out", "m_axi_gmem_res\n(result)"]
for k, p in enumerate(ports):
    box(0.5, 44 - k*9, 10.5, 6.5, p, MEMF, MEME, fs=7)
box(15, 21, 10, 26, "Burst-copy\nto local\non-chip\nbuffers\n(image +\nall weights)", OLDF, OLDE, fs=7.8)
for k in range(4): arr(11.3, 47.2 - k*9, 14.8, 40 - k*5)
# layer chain
layers = [("C1\nconv 5×5\n1→6 ch\n28×28×6", "124,991"), ("S2\nmax-pool\n2×2\n14×14×6", "1,181"),
          ("C3\nconv 5×5\n6→16 ch\n10×10×16", "150,401"), ("S4\nmax-pool\n2×2\n5×5×16", "406"),
          ("C5\ndense\n400→120", "25,801"), ("F6\ndense\n120→84", "6,469"), ("Output\ndense 84→10\n+ softmax", "678")]
x = 29
for k, (t, cyc) in enumerate(layers):
    sel = k < 2
    box(x, 26, 12, 16, t, NEWF if sel else OLDF, NEWE if sel else OLDE, fs=8, lw=2.2 if sel else 1.3)
    ax.text(x+6, 23.2, f"{cyc} cyc", ha="center", fontsize=7.5, color=INK2)
    if k < 6:
        arr(x+12.4, 34, x+14.6, 34)
    x += 15
arr(25.3, 34, 28.7, 34)
ax.add_patch(FancyBboxPatch((27.8, 20.8), 29.2, 23.4, boxstyle="round,pad=0.4", fc="none", ec=HI, lw=2.2, ls="-"))
ax.text(42.4, 46.2, "SELECTED BLOCK: C1 + S2", ha="center", fontsize=9.5, color=HI, fontweight="bold")
arr(131.8, 30, 131.8, 12); ax.text(122, 9.5, "class probabilities → m_axi_gmem_res", fontsize=8, color=INK2, ha="center")
ax.text(76, 14, "Layers run one after another; each writes its whole output to an on-chip buffer before the next starts.\n"
        "Whole IP: 344,432 cycles per image (3.44 ms).  Cycle counts under each layer: standalone HLS csynth (Results/hls_results.md).",
        ha="center", fontsize=8.6, color=INK2)
fig.tight_layout(); fig.savefig("figures/ip_internal.png", dpi=180, facecolor=SURF); print("ok")
