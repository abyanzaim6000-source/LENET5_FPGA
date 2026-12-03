import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
SURF, INK, INK2, OLDF, OLDE, NEWF, NEWE, MEMF, MEME = "#fcfcfb", "#0b0b0b", "#52514e", "#efeee9", "#898781", "#e6f0fb", "#2a78d6", "#fff3d6", "#b8860b"
def canvas(w, h, title, y0=0, y1=50):
    fig, ax = plt.subplots(figsize=(w, h)); fig.patch.set_facecolor(SURF); ax.set_facecolor(SURF)
    ax.set_xlim(0, 100); ax.set_ylim(y0, y1); ax.axis("off")
    ax.text(0.5, y1-1, title, fontsize=13, fontweight="bold", color=INK, va="top")
    return fig, ax
def box(ax, x, y, w, h, t, fc, ec, fs=8.5, bold=False):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35", fc=fc, ec=ec, lw=1.3))
    ax.text(x+w/2, y+h/2, t, ha="center", va="center", fontsize=fs, color=INK, fontweight="bold" if bold else None)
def arr(ax, x1, y1, x2, y2, t="", dy=1.1):
    ax.annotate("", (x2, y2), (x1, y1), arrowprops=dict(arrowstyle="-|>", color="#333", lw=1.2))
    if t: ax.text((x1+x2)/2, (y1+y2)/2+dy, t, ha="center", fontsize=7.5, color=INK2)

# ---------------- existing ----------------
fig, ax = canvas(13, 3.6, "EXISTING  -  conv_c1_int8_fixedpoint  →  pool_s2_int8  (sequential, frame-buffered)", 5, 38)
box(ax, 0.5, 22, 9, 9, "DDR\nimage\n(gmem_img)", MEMF, MEME)
box(ax, 13, 22, 11, 9, "local_input\n28×28 INT8\n(6.3 kbit)", MEMF, MEME)
box(ax, 27, 22, 11, 9, "line buffer\n5×32 + 5×5\nwindow", OLDF, OLDE)
box(ax, 41, 20, 16, 13, "8-PE MAC array\n25 MACs in 4 cycles\n\nchannel 0,1,…,5\none after another", OLDF, OLDE)
box(ax, 60, 22, 11, 9, "ReLU + Q31\nrequant\n(4,704×)", OLDF, OLDE)
box(ax, 74, 22, 11.5, 9, "C1 frame buffer\n28×28×6 INT8\n(37.6 kbit)", MEMF, MEME)
box(ax, 88.5, 22, 10.5, 9, "S2 max-pool\n2nd pass\n→ 14×14×6", OLDF, OLDE)
for a, b in [(9.8, 13), (24.3, 27), (38.3, 41), (57.3, 60), (71.3, 74), (85.8, 88.5)]:
    arr(ax, a, 26.5, b, 26.5)
ax.text(46, 15.5, "①  whole image copied in before any work starts        ②  6 channels computed serially per pixel\n"
        "③  all 4,704 C1 values requantised, stored, then read back by S2      ④  S2 cannot start until C1 is finished",
        ha="center", fontsize=9, color=INK2)
ax.text(46, 8.5, "Measured: HLS csynth 124,991 + 1,181 = 126,172 cycles   |   RTL model 36,754 cycles   |   45.4 kbit on-chip buffering, 5 BRAM18",
        ha="center", fontsize=9.5, color=INK, fontweight="bold")
fig.tight_layout(); fig.savefig("figures/arch_existing.png", dpi=180); plt.close(fig)

# ---------------- proposed ----------------
fig, ax = canvas(13, 6.4, "PROPOSED  -  c1s2_stream: streaming, fused C1 + S2 with P parallel lanes", 0, 52)
box(ax, 0.5, 28, 9, 9, "DDR\nimage\n(gmem_img)\n1 px/clk", MEMF, MEME, fs=8)
box(ax, 12.5, 28, 10, 9, "pad_stream\nzero padding\ngenerated\n(no buffer)", NEWF, NEWE, fs=8)
box(ax, 25.5, 26, 11, 13, "window_gen\n4 line buffers\n(4×32 px)\n+ 5×5 window\nshift register", NEWF, NEWE, fs=8)
ys = [39, 29.5, 17]
for k, y in enumerate(ys):
    lab = ["lane 0", "lane 1", "lane P-1"][k]
    box(ax, 41, y, 14, 7, f"MAC25 ({lab})\nreg → 25 INT8 mult.\n→ adder tree", NEWF, NEWE, fs=7.8)
    box(ax, 58.5, y, 13, 7, "2×2 max-pool\non INT32 acc.\n(half-row buf)", NEWF, NEWE, fs=7.8)
    box(ax, 75, y, 11, 7, "ReLU + Q31\nrequant, 4-stage\n(pooled values\nonly)", NEWF, NEWE, fs=7.8)
    arr(ax, 36.8, 32.5, 40.7, y+3.5); arr(ax, 55.3, y+3.5, 58.2, y+3.5); arr(ax, 71.8, y+3.5, 74.7, y+3.5)
    arr(ax, 86.3, y+3.5, 90, 32.5)
ax.text(48, 25.2, "⋮", fontsize=16, ha="center", color=INK2)
box(ax, 90.3, 27, 9, 11, "S2 out\n14×14×6\nINT8\nstream", MEMF, MEME, fs=8)
arr(ax, 9.8, 32.5, 12.2, 32.5); arr(ax, 22.8, 32.5, 25.2, 32.5)
box(ax, 25.5, 12, 11, 7, "weight banks\nper lane\n(G groups)", NEWF, NEWE, fs=7.8)
arr(ax, 36.8, 15.5, 40.7, 20)
ax.text(48, 8.3, "P lanes × G = 6 channels  (P=1,2,3,6).  A window is held for G = 6/P cycles; each cycle a lane uses the next channel's weight bank.",
        ha="center", fontsize=8.8, color=INK2)
ax.text(48, 4.8, "Pool-before-requantise: requant is monotonic ⇒ max(requant(a..d)) = requant(max(a..d))  →  4× fewer requant ops, bit-exact.",
        ha="center", fontsize=8.8, color=INK2)
ax.text(48, 1.2, "Measured (RTL sim): P=1 4,886 cycles · P=6 966 cycles   |   2.9 kbit buffering, 0 BRAM   |   critical path 6.71 ns (was 8.19)",
        ha="center", fontsize=9.5, color=INK, fontweight="bold")
fig.tight_layout(); fig.savefig("figures/arch_proposed.png", dpi=180); plt.close(fig)
print("ok")
