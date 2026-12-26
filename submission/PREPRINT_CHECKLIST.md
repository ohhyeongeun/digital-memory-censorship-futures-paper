# Preprint & Release Readiness Checklist

**Status:** Working paper v0.1.0 (GitHub draft published; **Zenodo DOI release NOT yet published**).

- **Author:** Hyeon-Geun Oh (오현근)
- **Affiliation:** Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea
- **ORCID:** https://orcid.org/0009-0007-6327-2520
- **Repository:** https://github.com/ohhyeongeun/digital-memory-censorship-futures-paper

## 1. Metadata & Licensing
- [x] Consistent author name (`Hyeon-Geun Oh` / `오현근`), affiliation, and ORCID across `paper/paper.tex`, `PAPER.md`, `README.md`, and `CITATION.cff`.
- [x] `CITATION.cff` uses single SPDX string `license: "CC-BY-4.0"`, `version: "0.1.0"`, and `date-released: "2026-12-19"`.
- [x] Dual license (`MIT` for code + `CC-BY-4.0` for manuscript and figures) documented in `LICENSE` and `README.md`.
- [ ] Review final title, abstract, and target preprint server (e.g., SocArXiv, OSF Preprints, or Zenodo) before minting a permanent DOI.

## 2. Reproducibility & Verification
- [x] Simulation code (`src/archival_model.py`) runs deterministically with fixed random seeds.
- [x] Unit test suite (`tests/test_archival_model.py`) passes via `pytest -v` (7/7 passed).
- [x] `paper/references.bib` contains 24 verified peer-reviewed/official entries plus 5 verified Tom Scott YouTube media entries (29 total; 0 fabricated citations).
- [x] `paper/paper.tex` compiles cleanly with `pdflatex` + `bibtex` (0 errors, 0 undefined citations).
- [ ] Manually verify author approval of all illustrative scenario parameters before formal submission.

## 3. Research Integrity & AI-Assistance Disclosure
- [x] All five Tom Scott videos and the *Open Mystery Worldview* `이어웜` scenario are explicitly framed as **speculative cultural artifacts / design-fiction scenarios**, not literal predictions or empirical claims.
- [x] Explicit AI-assistance disclosure included across `paper/paper.tex`, `PAPER.md`, `README.md`, and this checklist.

> **AI-Assistance Disclosure:** Generative AI assistance (Gemini, Google) was used to support literature discovery verification, LaTeX/Markdown structural drafting, Python simulation scaffolding, and repository packaging. All theoretical framing, analytical assumptions, bibliographic entries, and final scholarly responsibility remain with the author, Hyeon-Geun Oh (오현근).

## 4. Zenodo Release Gate (Hold Until Approved)
- [ ] **Do NOT** enable/publish a Zenodo GitHub release yet.
- [ ] Confirm all co-author / advisor reviews (if applicable) are complete.
- [ ] Verify compiled PDF visual layout page-by-page before creating Git tag `v0.1.0`.
- [ ] Archive release on Zenodo and record minted DOI in `CITATION.cff` and `README.md`.
