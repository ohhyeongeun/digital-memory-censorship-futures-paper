# Algorithmic Enclosure and Digital Memory Loss: A Design-Fiction Review of Automated Copyright Enforcement, Platform Governance, and Archival Resilience

**Author:** Hyeon-Geun Oh (오현근)  
**Affiliation:** Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea  
**ORCID:** https://orcid.org/0009-0007-6327-2520  
**Version:** 0.1.0 (Working Paper — 2026-12-19)  
**License:** CC-BY-4.0 (manuscript & figures); MIT (simulation code)  
**Repository:** https://github.com/ohhyeongeun/digital-memory-censorship-futures-paper

> **Note on Epistemic Framing:** All five YouTube videos by Tom Scott analyzed in this paper and the author's *Open Mystery Worldview* `이어웜` ("earworm") scenario are treated strictly as **speculative cultural artifacts and design-fiction scenarios**—not as literal predictions, empirical reports, or factual claims about existing systems.

---

## Abstract

Automated content-moderation and copyright-enforcement systems have become central infrastructure for governing online cultural memory. Yet public debate frequently oscillates between dismissive minimization of false-positive takedowns and sensationalist claims of inevitable digital erasure. This working paper adopts a futures-studies and design-fiction methodology to examine the speculative *earworm* (`이어웜`) automated copyright-enforcement archival-loss scenario alongside five speculative and satirical YouTube videos by Tom Scott (2012–2018). Treating these media texts as diegetic prototypes rather than forecasts, we map each fictional motif onto verified peer-reviewed scholarship and statutory frameworks spanning algorithmic copyright filtering (Content ID, DMCA notice-and-takedown, EU CDSM Directive Article 17), reference rot and digital-dark-age archival loss, social scoring, privatized oversight, brittle platform automation, and the political economy of the digital afterlife. To move beyond qualitative critique, we present a transparent discrete-time and Monte Carlo archival survival model comparing three preservation regimes across a 50-year horizon. Under stylized baseline assumptions, a centralized single-point-of-failure platform yields an archival half-life of **11.24 years** (50-year survival: **4.58%** analytical, **4.66%** Monte Carlo), a correlated commercial multi-host configuration yields **23.30 years** (**22.59%** analytical, **21.74%** Monte Carlo), and a decentralized open-standard archive modeled on LOCKSS/OAIS design principles achieves a stylized relative half-life benchmark of **629.84 years** (**94.65%** analytical, **94.38%** Monte Carlo)—intended for correlation-sensitivity comparison rather than as an expected real-world calendar lifetime. Sensitivity sweeps show that reducing takedown correlation and embedding independent audit-repair loops contribute far more to long-term memory resilience than naive commercial replication alone.

---

## 1. Introduction

Modern cultural, scientific, and civic records increasingly reside inside privately operated, algorithmically mediated platforms rather than public libraries or open repositories. Legal scholarship and empirical audits have documented how statutory safe-harbor regimes incentivize intermediaries to deploy automated notice-and-takedown pipelines and perceptual fingerprinting tools that systematically favor removal over fair use or contextual nuance (Urban et al., 2016; Perel & Elkin-Koren, 2016; Lester & Pachamanova, 2017; Keller, 2018). Simultaneously, empirical studies of scholarly and legal citations reveal widespread link rot and reference rot over decade-scale horizons (Klein et al., 2014; Zittrain et al., 2014), renewing Terry Kuny's (1998) warning of a potential "digital dark age."

This paper investigates the intersection of **automated copyright enforcement** and **archival loss** through a structured futures-studies lens. Specifically, it formalizes the speculative *earworm* (`이어웜`) scenario developed in the author's *Open Mystery Worldview* notes—a thought experiment in which ubiquitous automated audio/pattern-matching enforcement inadvertently suppresses benign, transformative, or culturally significant recordings until centralized platforms shed historical records by default—and situates it within a five-video speculative/satirical corpus produced by Tom Scott between 2012 and 2018.

## 2. Methodology: Design Fiction as Analytical Instrument

In futures studies, scenario work is oriented toward expanding and stress-testing the space of plausible futures rather than predicting a single outcome (Inayatullah, 2008). Design fiction operationalizes this orientation through *diegetic prototypes* (Kirby, 2010), speculative artifacts (Bleecker, 2009; Dunne & Raby, 2013), and *world building* (Coulton et al., 2017) that expose tacit institutional assumptions by dramatizing their everyday friction.

Accordingly, this paper enforces a strict epistemic boundary:

1. **Cultural Artifacts, Not Forecasts:** Neither the `이어웜` scenario nor Tom Scott's videos are cited as evidence of how any specific technology currently operates or will inevitably evolve.
2. **Paired Verification:** Every motif extracted from the speculative corpus is explicitly contrasted with verified peer-reviewed literature, technical preservation standards, or enacted legislation.
3. **Quantitative Stress-Testing:** The archival-loss mechanism implied by the `이어웜` scenario is translated into an explicit, falsifiable mathematical model with open-source code and unit tests (`src/archival_model.py`, `tests/test_archival_model.py`).

## 3. Speculative Corpus Mapped to Peer-Reviewed Scholarship

| Speculative Artifact (Year) | Primary Fictional / Satirical Motif | Grounded Literature & Regulatory Counterpart | Epistemic Distinction |
| :--- | :--- | :--- | :--- |
| *Your New Social Credit Score* (2018) [`WByBm2SwKk8`] | Fictional UK department introducing unified civic social credit scores gating speech and access | Due process in automated scoring (Citron & Pasquale, 2014); empirical study of China's fragmented SCS (Creemers, 2018); EU AI Act risk tiers (EU 2024/1689) | Explicitly labeled *"This video is fiction"*; dramatizes convergence of scoring regimes that in reality remain heterogeneous and legally contested. |
| *Danger: Humans* (2014) [`OcPqk-O-fD4`] | Alien warning framing human persistence and unpredictability as a systemic hazard | Non-anthropocentric risk framing and futures anticipation (Inayatullah, 2008; Dunne & Raby, 2013) | Speculative fable; useful analytically for decentering human-optimal assumptions in automated coordination systems. |
| *Oversight: Thank you for volunteering, citizen.* (2013) [`RIuf1V1FhpY`] | Privatized, crowdsourced civic surveillance ("what happens when you privatise Big Brother") | Surveillance capitalism (Zuboff, 2019); informal platform governance triangle (Gorwa, 2019); content moderation custodianship (Gillespie, 2018) | Satirical commentary; real-world oversight involves complex multi-actor trade-offs rather than a monolithic volunteer panopticon. |
| *iOS 6 Maps: an explanation from Apple (parody)* (2012) [`ZDnFNUqf3hg`] | Parody apology exposing systemic platform data errors and brittle automated map synthesis | Algorithmic opacity and automated moderation failure modes (Gorwa et al., 2020); reference rot and brittle resolvers (Klein et al., 2014; Zittrain et al., 2014) | Parody of an actual 2012 product rollout; illustrates how single-source automated pipelines amplify errors at scale. |
| *Welcome to Life: the singularity, ruined by lawyers* (2012) [`IFe9wiDfb0E`] | Post-upload digital consciousness trapped behind DRM, licensing tiers, and EULA friction | Political economy of the Digital Afterlife Industry (Öhman & Floridi, 2017); copyright filtering mandates (EU 2019/790); intermediary transparency duties (EU 2022/2065) | Speculative fiction inspired by cyberpunk novels; highlights legal/commercial enclosure risks for informational persistence. |
| *Open Mystery Worldview* — `이어웜` ("earworm") scenario | Automated audio/pattern-matching copyright enforcement causing silent cultural-memory attrition | Notice-and-takedown over-blocking (Urban et al., 2016); algorithmic enforcement accountability (Perel & Elkin-Koren, 2016); Content ID false positives (Lester & Pachamanova, 2017); Digital Dark Age & LOCKSS (Kuny, 1998; Rosenthal et al., 2005; ISO 14721:2025) | Design-fiction scenario motivating the quantitative survival model in Section 4. |

## 4. Quantitative Model of Archival Survival and Half-Life

### 4.1 Model Formulation

Let an archival object begin with $N \ge 1$ intact copies across a preservation regime. Each discrete year $t \in \{1, \dots, 50\}$, the object faces:

- **Unrecovered automated false-positive takedown rate:** $q_{\text{td}} = p_{\text{fp}}(1 - r)$, where $p_{\text{fp}} \in [0,1]$ is the annual false-positive trigger rate and $r \in [0,1]$ is the probability of successful appeal/reinstatement.
- **Correlated vs. independent takedowns:** A fraction $\rho \in [0,1]$ of unrecovered takedowns acts simultaneously across all replicas (e.g., via a shared perceptual fingerprint registry or centralized policy edict), while $(1 - \rho) q_{\text{td}}$ acts independently per node.
- **Correlated platform shock** $p_{\text{shock}}$ (company shutdown, licensing sunset, or terms-of-service enclosure).
- **Independent node/link/media loss** $p_{\text{rot}}$ per replica per year.
- **Annual audit repair probability** $q_{\text{repair}}$ restoring missing replicas whenever at least one healthy copy survives (for $N > 1$), reflecting the LOCKSS auditing principle (Rosenthal et al., 2005).

The effective per-year total loss probability is:

$$h = 1 - (1 - p_{\text{shock}})(1 - \rho q_{\text{td}})\left[1 - \bigl(p_{\text{node,eff}}\bigr)^N\right]$$

where $p_{\text{node}} = 1 - (1 - p_{\text{rot}})(1 - (1 - \rho)q_{\text{td}})$ and $p_{\text{node,eff}} = p_{\text{node}}(1 - q_{\text{repair}})$ for $N > 1$ (and $p_{\text{node}}$ for $N=1$). Analytical survival is $S(t) = (1 - h)^t$ and the archival half-life is:

$$t_{1/2} = \frac{\ln 0.5}{\ln(1 - h)}.$$

Note that the equation for $h$ is a **closed-form approximation** in which audit repair acts continuously before simultaneous extinction across all $N$ replicas, whereas the Monte Carlo simulation conditions repair strictly on $\ge 1$ surviving copy (causing a small divergence at high failure rates). All parameter values are **stylized scenario inputs** for comparative stress-testing rather than empirical estimates of any specific vendor or platform.

### 4.2 Baseline Results (50-Year Horizon, 5,000 Monte Carlo Items, Seed = 42)

| Preservation Regime | Replicas ($N$) | $p_{\text{fp}}$ | Corr. ($\rho$) | Annual Loss ($h$) | Half-Life ($t_{1/2}$) | Year 10 $S(10)$ | Year 25 $S(25)$ | Year 50 $S(50)$ | MC Year 50 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Centralized Platform (SPOF) | 1 | 0.04 | 1.00 | 0.0598 | **11.24 yr** | 53.98% | 21.41% | 4.58% | 4.66% |
| Correlated Commercial Multi-Host | 3 | 0.04 | 0.75 | 0.0293 | **23.30 yr** | 74.27% | 47.53% | 22.59% | 21.74% |
| Decentralized Open-Standard Archive | 6 | 0.01 | 0.05 | 0.0011 | **629.84 yr** | 98.91% | 97.29% | 94.65% | 94.38% |

### 4.3 Sensitivity to False-Positive Takedown Rates

Sweeping $p_{\text{fp}}$ from $0.5\%$ to $12.0\%$ per year illustrates the structural dominance of governance diversity over raw replica count:

- **Centralized ($N=1$):** half-life falls from **17.97 yr** ($p_{\text{fp}}=0.5\%$) to **5.95 yr** ($p_{\text{fp}}=12.0\%$).
- **Commercial Multi-Host ($N=3$, $\rho=0.75$):** half-life falls from **55.48 yr** to **9.85 yr**—demonstrating that correlated enforcement policies erase most redundancy gains.
- **Decentralized Open ($N=6$, $\rho=0.05$):** stylized half-life benchmark remains between **659.82 yr** and **314.89 yr** across the same range.

## 5. Policy and Archival Governance Implications

1. **Decouple preservation from monetization and enforcement.** Mirroring the OAIS reference model (ISO 14721:2025) and LOCKSS threat model (Rosenthal et al., 2005), cultural memory requires institutions whose failure modes and takedown incentives are independent of commercial content-sharing platforms.
2. **Mandate transparent error accounting and appeal parity.** Under both the EU Digital Services Act (Regulation (EU) 2022/2065) and scholarly critiques of Content ID / Article 17 (EU 2019/790; Perel & Elkin-Koren, 2016; Lester & Pachamanova, 2017), automated filtering requires publicly auditable false-positive rates and meaningful due-process appeals.
3. **Eliminate single-registry monocultures.** As the correlated multi-host simulation shows, multiplying commercial hosts does not confer long-term resilience when every host consults the same opaque blacklist or licensing gatekeeper.

## 6. Limitations

This working paper relies on stylized scenario parameters to isolate structural dynamics rather than empirical measurements of proprietary platform takedown logs (which remain largely opaque to independent researchers; see Perel & Elkin-Koren, 2016; Gorwa et al., 2020). Furthermore, the model treats object value uniformly and omits selective archival curation, jurisdictional variation, and cryptographic migration costs. Any accompanying Lean 4 formalization certifies **internal logical invariants** on the discrete model only and does not imply external empirical validity.

## Conclusion

Reading six fictional works beside the research literature showed that their shared fear, loss through automated enforcement, has documented real counterparts. In the survival model, what separated the regimes was less the number of copies than whether the copies could fail together: half-life was about 11 years on a single platform, 23 years on correlated commercial hosts and 630 years in an independent, audited archive. The last figure measures relative sensitivity and is not a forecast. Calibrating takedown and repair rates with the disclosures now required of platforms is the necessary next step.

## 7. AI-Assistance Disclosure

Generative AI assistance (Gemini, Google) was used during the preparation of this working paper to assist with bibliographic discovery and verification, LaTeX and Markdown structural drafting, Python simulation scaffolding, unit-test generation, and repository packaging. The author, Hyeon-Geun Oh (오현근), retains full responsibility for the conceptual framing, scenario interpretation, analytical assumptions, and verification of all published materials.

In the revision of 26 December 2026, Claude (Anthropic) was used to check the bibliographic records against Crossref, to compile the Lean file (Lean 4.37.1, exit code 0), and to draft the added source notes, keywords and conclusion.

## References

See [`paper/references.bib`](paper/references.bib) for full verified BibTeX records (24 academic/official entries and 5 Tom Scott speculative/satirical YouTube media artifacts; 29 total).
