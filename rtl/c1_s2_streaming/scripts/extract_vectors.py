#!/usr/bin/env python3
"""
extract_vectors.py
Reads the project's own HLS-verified test data
(hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h: real MNIST test[0] image,
real trained C1 INT8 weights, Q31 requant multiplier/shift, and the bit-exact
C1 and S2 expected outputs), re-computes C1+S2 in NumPy to confirm the
arithmetic, and writes $readmemh vector files for the Verilog testbenches.

Usage (from rtl/c1_s2_streaming/): python3 scripts/extract_vectors.py [path-to-lenet5_top_int8_test_data.h]
"""
import re, sys, os
import numpy as np

hdr = sys.argv[1] if len(sys.argv) > 1 else \
    "../../hls/lenet5_top_int8/tb/lenet5_top_int8_test_data.h"
txt = open(hdr).read()

def arr(name, shape, dtype=np.int64):
    m = re.search(r"%s\s*(\[[^=]*\])\s*=\s*\{(.*?)\};" % re.escape(name), txt, re.S)
    vals = [int(v) for v in re.findall(r"-?\d+", m.group(2))]
    a = np.array(vals, dtype=dtype)
    assert a.size == int(np.prod(shape)), (name, a.size, shape)
    return a.reshape(shape)

def define(name):
    return int(re.search(r"#define\s+%s\s+(-?\d+)" % name, txt).group(1))

img  = arr("image_data", (28, 28, 1))[:, :, 0]
w    = arr("c1_weights_data", (5, 5, 1, 6))[:, :, 0, :]      # [kr][kc][o]
b    = arr("c1_bias_data", (6,))
c1e  = arr("c1_expected", (28, 28, 6))
s2e  = arr("s2_expected", (14, 14, 6))
M, S = define("C1_REQUANT_MULT"), define("C1_REQUANT_SHIFT")

def requant(acc):
    acc = np.maximum(acc, 0).astype(object)
    half = (1 << (S - 1)) if S > 0 else 0
    q = np.array([(int(a) * M + half) >> S for a in acc.flat], dtype=np.int64).reshape(acc.shape)
    return np.clip(q, -128, 127)

# C1: 'same' padding (PAD=2), correlation, int32 accumulate + bias
pad = np.pad(img, 2)
acc = np.zeros((28, 28, 6), dtype=np.int64)
for o in range(6):
    for r in range(28):
        for c in range(28):
            acc[r, c, o] = int(np.sum(pad[r:r+5, c:c+5] * w[:, :, o])) + b[o]
c1 = requant(acc)
assert np.array_equal(c1, c1e), "C1 recompute does not match project reference"

# S2: 2x2 max-pool on INT8 (project order) ...
s2 = c1.reshape(14, 2, 14, 2, 6).max(axis=(1, 3))
assert np.array_equal(s2, s2e), "S2 recompute does not match project reference"
# ... and the proposed reorder: max-pool on INT32 accumulators, then requantize
s2_reordered = requant(acc.reshape(14, 2, 14, 2, 6).max(axis=(1, 3)))
assert np.array_equal(s2_reordered, s2e), "pool-before-requant is not exact"

print(f"C1 accumulator range: [{acc.min()}, {acc.max()}]  bias: {list(b)}")
print(f"M={M} S={S}  image range [{img.min()},{img.max()}]")
print("C1 recompute == project c1_expected : OK (4704 values)")
print("S2 recompute == project s2_expected : OK (1176 values)")
print("pool(INT32) -> requant == requant -> pool(INT8) : OK (exact)")

os.makedirs("vectors", exist_ok=True)
h8  = lambda v: f"{int(v) & 0xFF:02x}"
h32 = lambda v: f"{int(v) & 0xFFFFFFFF:08x}"
open("vectors/image.hex", "w").write("\n".join(h8(v) for v in img.flatten()) + "\n")
# weights stored as [o][kr][kc]  -> address o*25 + kr*5 + kc
open("vectors/weights.hex", "w").write(
    "\n".join(h8(w[kr, kc, o]) for o in range(6) for kr in range(5) for kc in range(5)) + "\n")
open("vectors/bias.hex", "w").write("\n".join(h32(v) for v in b) + "\n")
# expected S2 stored channel-major [o][r][c]
open("vectors/s2_expected.hex", "w").write(
    "\n".join(h8(s2e[r, c, o]) for o in range(6) for r in range(14) for c in range(14)) + "\n")
open("vectors/params.txt", "w").write(f"M={M}\nS={S}\n")
print("vectors/ written")
