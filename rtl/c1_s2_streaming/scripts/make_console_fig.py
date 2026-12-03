"""Old vs new simulator console output, side by side (real Icarus Verilog logs)."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
def grab(path, key):
    L = open(path).read().split("\n")
    j = next(k for k, l in enumerate(L) if l.startswith("---- S2 output channel 0"))
    k = next(n for n, l in enumerate(L) if key in l)
    summ = [l for l in L[k+1:k+6] if l and not l.startswith("CYCLES")]
    return L[j:j+15], summ
BG, FG, GRN, YEL, MUT = "#0f1729", "#dbe4f0", "#6fdc8c", "#f2c46d", "#8a9ab3"
fig = plt.figure(figsize=(16.64, 7.4), dpi=150); fig.patch.set_facecolor(BG)
ax = fig.add_axes([0, 0, 1, 1]); ax.axis("off"); ax.set_xlim(0, 1); ax.set_ylim(0, 1)
for x0, title, path, key, cmd in [(0.012, "OLD architecture (RTL model of the HLS C1 + S2)", "sim/log_baseline.txt", "==== EXISTING", "$ ./run_sim.sh baseline"),
                                  (0.51, "NEW architecture (streaming, fused, P = 1)", "sim/log_stream_p1.txt", "==== PROPOSED", "$ ./run_sim.sh stream 1")]:
    s2, summ = grab(path, key)
    ax.text(x0, 0.975, cmd, color=MUT, family="monospace", fontsize=10, va="top")
    ax.text(x0, 0.935, title, color=YEL, family="monospace", fontsize=11, va="top", fontweight="bold")
    y = 0.88
    for l in s2 + [""] + summ:
        col = GRN if "RESULT: PASS" in l else (YEL if l.startswith("----") else FG)
        l = l.replace(" vs project s2_expected", "").replace("8 PE MAC array, 6 channels computed one after another, 28x28x6 C1 frame buffer, then S2 pass", "8 PEs, channels one by one, frame buffer, then S2")
        ax.text(x0, y, l, color=col, family="monospace", fontsize=9.3, va="top", fontweight="bold" if "RESULT" in l else None)
        y -= 0.041
ax.plot([0.495, 0.495], [0.03, 0.97], color="#2c3a55", lw=1)
fig.savefig("figures/sim_console.png", dpi=150, facecolor=BG); print("ok")
