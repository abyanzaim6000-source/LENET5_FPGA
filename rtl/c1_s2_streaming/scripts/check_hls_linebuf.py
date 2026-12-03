"""Emulates the exact loop structure of hls/conv_c1/src/conv_c1_int8_fixedpoint.cpp
(line_buf init to 0, per out_r shift rows up, load src_row = out_r + K-1-PAD)
and compares it with a true 'same'-padded convolution."""
import numpy as np
K, PAD, H, W = 5, 2, 28, 28
def hls_conv_acc(img, w):                      # w[kr][kc] single channel
    lb = np.zeros((K, W + 2*PAD), dtype=np.int64)
    out = np.zeros((H, W), dtype=np.int64)
    for out_r in range(H):
        src_row = out_r + K - 1 - PAD
        lb[:K-1] = lb[1:].copy()
        for c in range(W + 2*PAD):
            sc = c - PAD
            lb[K-1, c] = img[src_row, sc] if (0 <= src_row < H and 0 <= sc < W) else 0
        for out_c in range(W):
            out[out_r, out_c] = np.sum(lb[:, out_c:out_c+K] * w)
    return out
def true_conv_acc(img, w):
    p = np.pad(img, PAD)
    return np.array([[np.sum(p[r:r+K, c:c+K]*w) for c in range(W)] for r in range(H)])
rng = np.random.default_rng(0)
w = rng.integers(-128, 128, (K, K))
for name, img in [("MNIST-like (blank top rows)", np.pad(rng.integers(0,128,(24,24)),2)),
                  ("digit touching top edge", rng.integers(0, 128, (H, W)))]:
    d = hls_conv_acc(img, w) != true_conv_acc(img, w)
    rows = sorted(set(np.nonzero(d)[0]))
    print(f"{name:32s}: {d.sum():4d} wrong outputs, in output rows {rows}")
