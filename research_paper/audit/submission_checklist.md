# Guide review and submission checklist

## Completed for guide review

- [x] Both physical platforms appear in the title, abstract, integration section, results, comparison and conclusion.
- [x] Classifier configuration checked against the named Keras model, integrated HLS top, build TCL, calibration code and numerical bundle.
- [x] All 90 board observations indexed; all 18 embedded PNGs extracted byte-for-byte; original notebooks and seven Vivado screenshots retained.
- [x] Source, units, population, timing boundary and measurement category recorded in evidence_map.csv.
- [x] Both boards' timings are shown on common axes within each measurement panel. Overlay policy and the missing exact KV260 clock are disclosed.
- [x] Exact counts and device capacities reported where backed by routed reports. No KV260 counts reverse-engineered from rounded percentages.
- [x] Full-test MNIST software accuracy distinguished from 45-case hardware accuracy. Both correct and incorrect digit examples discussed.
- [x] Crossref metadata checked for the DOI-bearing entries. Repository and manufacturer records checked for non-DOI sources. All references cited in the manuscript.
- [x] Standard IEEEtran conference class and IEEEtran BibTeX style used. Compiled locally with pdfLaTeX and BibTeX, with subsequent passes to resolve references. No margin or font-size overrides.
- [x] AI drafting and figure-preparation disclosure included for author review. The original stored notebook images are identified.
- [x] Visual inspection, cross-reference checks and package verification recorded in validation.txt.

## Author and venue decisions before submission

- [ ] Confirm names, order, affiliation, corresponding author and email. The project-review title page supplies the provisional author order. Confirm the guide's appropriate authorship or acknowledgment with all contributors.
- [ ] Have the board operators verify the deployment filenames, driver revision and timing interpretation against their installations. Supply exact HWH/bit hashes and KV260 reports if stronger claims are desired.
- [ ] Select an IEEE venue and check its current scope, page limit, anonymity, acknowledgments, supplemental-material and AI-disclosure requirements.
- [ ] Review the AI disclosure for accuracy and approve the final scientific claims. Obtain contributor approval and verify permissions for any publicly redistributed screenshots, input images and supplementary material.
- [ ] Run the selected venue's PDF compliance service if required. Add the venue-specific copyright notice, funding information and submission metadata only when applicable.

IEEE guidance: https://conferences.ieeeauthorcenter.ieee.org/author-ethics/guidelines-and-policies/submission-policies/  
IEEE conference template: https://www.ieee.org/conferences/publishing/templates.html
