#!/usr/bin/env python3
"""Stress test: random full-frame INT8 image (ink up to every edge), random
INT8 weights/bias, same Q31 requant. Golden = true 'same'-padded conv ->
ReLU -> requant -> 2x2 max-pool (the arithmetic of the project's reference)."""
import numpy as np, os, sys
seed = int(sys.argv[1]) if len(sys.argv) > 1 else 7
rng = np.random.default_rng(seed)
img = rng.integers(0, 128, (28, 28)); w = rng.integers(-128, 128, (5, 5, 6))
b = rng.integers(-3000, 3000, 6); M, S = 1947178031, 40
pad = np.pad(img, 2)
acc = np.array([[[np.sum(pad[r:r+5, c:c+5]*w[:, :, o]) + b[o] for o in range(6)]
                 for c in range(28)] for r in range(28)])
q = np.clip(np.array([(max(int(a), 0)*M + (1 << (S-1))) >> S for a in acc.flat]).reshape(acc.shape), -128, 127)
s2 = q.reshape(14, 2, 14, 2, 6).max(axis=(1, 3))
d = "vectors_random"; os.makedirs(d, exist_ok=True)
h8 = lambda v: f"{int(v) & 0xFF:02x}"; h32 = lambda v: f"{int(v) & 0xFFFFFFFF:08x}"
open(f"{d}/image.hex", "w").write("\n".join(h8(v) for v in img.flat) + "\n")
open(f"{d}/weights.hex", "w").write("\n".join(h8(w[kr, kc, o]) for o in range(6) for kr in range(5) for kc in range(5)) + "\n")
open(f"{d}/bias.hex", "w").write("\n".join(h32(v) for v in b) + "\n")
open(f"{d}/s2_expected.hex", "w").write("\n".join(h8(s2[r, c, o]) for o in range(6) for r in range(14) for c in range(14)) + "\n")
print(f"random vectors (seed {seed}) written to {d}/, acc range [{acc.min()},{acc.max()}]")
