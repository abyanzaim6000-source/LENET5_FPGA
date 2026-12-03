# Quantized LeNet-5 on KV260 and PYNQ-Z2

The seven-page guide-review paper is in **manuscript/paper.pdf**. The editable main document is **manuscript/main.tex**. Select it as the main file when importing the entire review package into a LaTeX editor. The separate **latex_source.zip** opens directly at main.tex when uploaded as an Overleaf project.

## Reading the evidence

| File or directory | Purpose |
|---|---|
| results_summary.md | Board results, workflow boundaries, error cases, resources and software-only comparisons |
| evidence/experimental_evidence.pdf | 17 pages of saved outputs and Vivado screenshots, labeled by platform and purpose |
| evidence/notebooks/ and evidence/grids/ | Original executed notebooks and all eighteen byte-exact embedded PNGs |
| evidence/per_image.csv | Ninety recovered image records combining printed timings with labels and displayed confidence from the saved grids |
| evidence/evidence_map.csv | Platform, metric, units, source locator, measurement type and scope |
| evidence/timing_statistics.csv | Statistics derived from the printed millisecond intervals; exact sums from nanoseconds are in evidence_map.csv |
| evidence/records/ and evidence/vivado/ | PYNQ-Z2 routed reports and both boards' implementation screens |
| evidence/engineering/ and evidence/timing_driver/ | Source snapshots supporting the design and timing descriptions |
| evidence/input_images/ | The 45 inputs from the archived batch distribution; original on-board input hashes were not logged |
| audit/technical_audit.md | Architecture, scope, provenance and limitations |
| audit/literature_comparison.csv and audit/reference_verification.csv | Comparison methodology, registered metadata and research-source access |
| audit/submission_checklist.md | Guide review and remaining author/venue decisions |
| audit/validation.txt and audit/sha256sums.txt | Build checks and file integrity |

## Build and verification

From manuscript/, use a TeX distribution containing IEEEtran, amsmath, graphicx, booktabs and url. Run pdflatex main, bibtex main, then pdflatex main twice. The distributed paper.pdf corresponds to the final main.pdf. The two-column class and bibliography style use IEEEtran defaults. The review package is a manuscript and evidence archive. Hardware redeployment also requires the correct board bitstream, matched HWH and timed driver version.

Run `python3 analysis/verify_evidence.py` from the extracted project to check notebook outputs and timing rows without executing the notebooks. To redraw the diagrams and plots, run `python3 analysis/make_figures.py` with NumPy and Matplotlib installed. The original notebook images remain embedded and unchanged.
