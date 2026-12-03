| Design | Cycles (C1+S2) | Time @100 MHz | Speed-up | First output | LUT | LUTRAM | FF | DSP | BRAM18 | On-chip buffer bits | Requant ops | DSP x cycles | Bit-exact |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Existing arch (RTL model) | 36,754 | 367.54 us | 1.0x | 35,579 | 6,890 | 256 | 2,122 | 14 | 5 | 45,384 | 4,704 | 514,556 | yes |
| Proposed P=1 | 4,886 | 48.86 us | 7.5x | 253 | 3,337 | 90 | 2,809 | 27 | 0 | 2,904 | 1,176 | 131,922 | yes |
| Proposed P=2 | 2,534 | 25.34 us | 14.5x | 166 | 3,586 | 126 | 2,969 | 54 | 0 | 2,904 | 1,176 | 136,836 | yes |
| Proposed P=3 | 1,750 | 17.50 us | 21.0x | 137 | 4,291 | 158 | 3,129 | 81 | 0 | 2,904 | 1,176 | 141,750 | yes |
| Proposed P=6 | 966 | 9.66 us | 38.0x | 108 | 5,023 | 206 | 3,729 | 162 | 0 | 2,904 | 1,176 | 156,492 | yes |
