# Algorithmic Enclosure and Digital Memory Loss

**A Design-Fiction Review of Automated Copyright Enforcement, Platform Governance, and Archival Resilience**

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25418442.svg)](https://doi.org/10.5281/zenodo.25418442)
[![License: MIT](https://img.shields.io/badge/Code-MIT-blue.svg)](LICENSE)
[![Paper: CC BY 4.0](https://img.shields.io/badge/Paper%20%26%20Figures-CC--BY--4.0-lightgrey.svg)](LICENSE)

- **Author:** Hyeon-Geun Oh (오현근)
- **Affiliation:** Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea
- **ORCID:** [https://orcid.org/0009-0007-6327-2520](https://orcid.org/0009-0007-6327-2520)
- **Version:** `0.1.0` (Working Paper — `2026-12-19`)
- **Zenodo Release Status:** Archived & Open — [10.5281/zenodo.25418442](https://doi.org/10.5281/zenodo.25418442)

> **Epistemic Framing:** The *Open Mystery Worldview* `이어웜` ("earworm") scenario and the five Tom Scott YouTube videos analyzed in this repository are treated strictly as **speculative cultural artifacts / design-fiction scenarios**, not as literal predictions or empirical claims.

## Key Simulation Findings (50-Year Horizon)

Under stylized baseline assumptions (`src/archival_model.py`, 5,000 Monte Carlo items, seed `42`):

| Preservation Regime | Replicas ($N$) | Takedown Corr. ($\rho$) | Annual Loss ($h$) | Half-Life ($t_{1/2}$) | Year 50 Survival (Analytic / MC) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Centralized Platform (SPOF) | 1 | 1.00 | 0.0598 | **11.24 yr** | 4.58% / 4.66% |
| Correlated Commercial Multi-Host | 3 | 0.75 | 0.0293 | **23.30 yr** | 22.59% / 21.74% |
| Decentralized Open-Standard Archive | 6 | 0.05 | 0.0011 | **629.84 yr** | 94.65% / 94.38% |

Full simulation outputs are saved in [`results/summary_metrics.json`](results/summary_metrics.json), and vector plots are generated locally via `python3 -m src.archival_model`.

## Repository Structure

```text
.
├── CITATION.cff                   # Zenodo-compatible metadata (single SPDX: CC-BY-4.0)
├── LICENSE                        # Dual license notice (MIT code + CC-BY-4.0 paper/figures)
├── PAPER.md                       # Full Markdown working paper
├── README.md                      # This overview
├── pyproject.toml                 # pytest configuration
├── paper/
│   ├── paper.tex                  # LaTeX manuscript (compiles with pdflatex + bibtex)
│   └── references.bib             # 24 verified academic/official + 5 media BibTeX entries
├── results/
│   └── summary_metrics.json       # Reproducible metrics & sensitivity sweep
├── src/
│   ├── __init__.py
│   └── archival_model.py          # Analytical & Monte Carlo archival survival model
├── tests/
│   └── test_archival_model.py     # Unit tests (pytest)
└── submission/
    └── PREPRINT_CHECKLIST.md      # Pre-release & Zenodo gating checklist
```

## Reproducing Simulation, Tests & PDF

```bash
# 1. Regenerate metrics JSON and figures (PDF, PNG, SVG)
python3 -m src.archival_model

# 2. Run unit test suite
pytest -v

# 3. Compile LaTeX manuscript
cd paper
pdflatex paper.tex && bibtex paper && pdflatex paper.tex && pdflatex paper.tex
```

## How to Cite

> Oh, H.-G. (2026). *Algorithmic Enclosure and Digital Memory Loss: A Design-Fiction Review of Automated Copyright Enforcement, Platform Governance, and Archival Resilience* (Version v0.1.0). Zenodo. https://doi.org/10.5281/zenodo.25418442

```bibtex
@software{oh2026digitalmemoryloss,
  author       = {Oh, Hyeon-Geun},
  title        = {Algorithmic Enclosure and Digital Memory Loss: A Design-Fiction Review of Automated Copyright Enforcement, Platform Governance, and Archival Resilience},
  year         = {2026},
  version      = {v0.1.0},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25418442},
  url          = {https://doi.org/10.5281/zenodo.25418442}
}
```

## Licensing

This repository uses a **dual license** (see [`LICENSE`](LICENSE)):
- **Code (`src/`, `tests/`, `pyproject.toml`):** MIT License
- **Paper, documentation, figures & tables (`paper/`, `PAPER.md`, `README.md`, `results/`, `submission/`):** [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/)
- **`CITATION.cff` SPDX license field:** `"CC-BY-4.0"` (single SPDX string for Zenodo compatibility)

## AI-Assistance Disclosure

Generative AI assistance (Gemini, Google) was used to assist with literature discovery verification, LaTeX/Markdown structural drafting, Python simulation scaffolding, unit-test authoring, and repository packaging. The author, Hyeon-Geun Oh (오현근), reviewed and retains full responsibility for all conceptual framing, assumptions, citations, and final scholarly outputs.

## Formal Verification (Lean 4)

Core mathematical invariants of `src/archival_model.py` are formally verified in pure Lean 4 core (`leanprover/lean4:v4.37.1`, zero Mathlib dependency, zero `sorry`, zero custom `axiom`):

- File: [`Formalization/ArchivalSurvivalInvariants.lean`](Formalization/ArchivalSurvivalInvariants.lean)
- Key theorems: unit-interval survival bounds (`survivalCurve_bounded`), `S(0) = 1`, monotonicity in time and hazard (`survivalCurve_antitone_time`, `survivalCurve_antitone_hazard`), takedown appeal and audit repair reductions, weak and strict redundancy dominance over centralized SPOF (`redundancy_increases_annual_survival`, `redundancy_strictly_increases_survival_curve`), and half-life threshold dominance (`redundancy_dominates_half_life`).
- Verify locally: `lean Formalization/ArchivalSurvivalInvariants.lean`

---

**중국어판 / 中文译本:** [PDF](paper/paper.zh.pdf) · [LaTeX](paper/paper.zh.tex) — 내용이 다르면 영어판을 따릅니다. 内容如有出入，以英文版为准。
