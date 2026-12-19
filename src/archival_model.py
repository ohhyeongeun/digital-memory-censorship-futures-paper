"""Archival survival and half-life modeling under automated enforcement regimes.

This module implements a transparent, illustrative discrete-time model comparing
long-term digital record survival across three governance/storage architectures:
  1. Centralized platform (single point of failure + aggressive automated takedown)
  2. Multi-platform commercial cloud (multiple hosts, correlated takedown registry)
  3. Decentralized open-standard archive (LOCKSS/OAIS-inspired independent nodes)

All parameter values are stylized scenario inputs for futures-studies sensitivity
analysis rather than empirical point estimates of any specific platform.
"""

from __future__ import annotations

from dataclasses import asdict, dataclass
import json
import math
from pathlib import Path
from typing import Dict, List, Sequence

import numpy as np


@dataclass(frozen=True)
class RegimeParams:
    """Parameters governing annual loss and recovery for a preservation regime."""

    name: str
    short_label: str
    replicas: int
    p_fp: float  # annual false-positive automated takedown probability
    p_rot: float  # annual independent node/link/media loss probability
    p_shock: float  # annual correlated platform shutdown / policy-enclosure shock
    appeal_recovery: float  # probability a false-positive takedown is successfully appealed
    takedown_correlation: float  # fraction of takedowns correlated across all replicas [0, 1]
    audit_repair: float  # annual probability a lost replica is repaired from healthy peers


DEFAULT_REGIMES: tuple[RegimeParams, ...] = (
    RegimeParams(
        name="Centralized Platform (SPOF)",
        short_label="Centralized (N=1)",
        replicas=1,
        p_fp=0.04,
        p_rot=0.02,
        p_shock=0.015,
        appeal_recovery=0.35,
        takedown_correlation=1.0,
        audit_repair=0.0,
    ),
    RegimeParams(
        name="Correlated Commercial Multi-Host",
        short_label="Commercial Multi-Host (N=3)",
        replicas=3,
        p_fp=0.04,
        p_rot=0.02,
        p_shock=0.010,
        appeal_recovery=0.35,
        takedown_correlation=0.75,
        audit_repair=0.25,
    ),
    RegimeParams(
        name="Decentralized Open-Standard Archive",
        short_label="Decentralized Open (N=6)",
        replicas=6,
        p_fp=0.01,
        p_rot=0.015,
        p_shock=0.001,
        appeal_recovery=0.80,
        takedown_correlation=0.05,
        audit_repair=0.85,
    ),
)


def _validate_params(params: RegimeParams) -> None:
    if params.replicas < 1:
        raise ValueError("replicas must be >= 1")
    for field_name in (
        "p_fp",
        "p_rot",
        "p_shock",
        "appeal_recovery",
        "takedown_correlation",
        "audit_repair",
    ):
        value = getattr(params, field_name)
        if not 0.0 <= value <= 1.0:
            raise ValueError(f"{field_name} must be in [0, 1], got {value}")


def effective_annual_takedown_loss(params: RegimeParams) -> float:
    """Return unrecovered false-positive takedown probability per year."""
    _validate_params(params)
    return params.p_fp * (1.0 - params.appeal_recovery)


def effective_annual_loss_probability(params: RegimeParams) -> float:
    """Analytical per-year total archival loss probability across all replicas.

    Combines:
      - Correlated total-loss hazards (policy shock or correlated automated takedown)
      - Independent simultaneous loss of all N replicas within a year (mitigated
        by audit repair probability for surviving replicas)
    """
    _validate_params(params)
    q_td = effective_annual_takedown_loss(params)
    correlated_td = q_td * params.takedown_correlation
    independent_td = q_td * (1.0 - params.takedown_correlation)

    p_survive_corr = (1.0 - params.p_shock) * (1.0 - correlated_td)

    # Per-replica independent annual failure probability before repair
    p_node_fail = 1.0 - (1.0 - params.p_rot) * (1.0 - independent_td)
    if params.replicas > 1:
        p_node_fail_eff = p_node_fail * (1.0 - params.audit_repair)
    else:
        p_node_fail_eff = p_node_fail

    p_all_nodes_indep_fail = p_node_fail_eff ** params.replicas
    p_survive = p_survive_corr * (1.0 - p_all_nodes_indep_fail)
    return float(max(0.0, min(1.0, 1.0 - p_survive)))


def survival_curve(params: RegimeParams, years: int = 50) -> np.ndarray:
    """Return analytical archival survival probability S(t) for t = 0..years."""
    if years < 0:
        raise ValueError("years must be >= 0")
    h = effective_annual_loss_probability(params)
    t = np.arange(years + 1, dtype=float)
    return (1.0 - h) ** t


def archival_half_life(params: RegimeParams) -> float:
    """Return analytical archival half-life in years (inf if annual loss is zero)."""
    h = effective_annual_loss_probability(params)
    if h == 0.0:
        return math.inf
    if h >= 1.0:
        return 0.0
    return float(math.log(0.5) / math.log(1.0 - h))


def monte_carlo_survival(
    params: RegimeParams,
    years: int = 50,
    n_items: int = 5000,
    seed: int = 42,
) -> np.ndarray:
    """Simulate survival of n_items archival objects with discrete replica counts.

    Each item starts with `params.replicas` intact copies. Each year:
      1. Correlated shock or correlated unrecovered takedown destroys all copies.
      2. Each surviving copy independently fails with probability combining p_rot
         and unrecovered independent takedown loss.
      3. If at least one copy survives and audit_repair > 0, each missing copy is
         restored with probability `params.audit_repair`.
    """
    _validate_params(params)
    if years < 0 or n_items < 1:
        raise ValueError("years must be >= 0 and n_items must be >= 1")

    rng = np.random.default_rng(seed)
    copies = np.full(n_items, params.replicas, dtype=int)
    q_td = effective_annual_takedown_loss(params)
    correlated_td = q_td * params.takedown_correlation
    independent_td = q_td * (1.0 - params.takedown_correlation)
    p_corr_loss = 1.0 - (1.0 - params.p_shock) * (1.0 - correlated_td)
    p_node_fail = 1.0 - (1.0 - params.p_rot) * (1.0 - independent_td)

    survival = np.empty(years + 1, dtype=float)
    survival[0] = 1.0

    for year in range(1, years + 1):
        alive = copies > 0
        if np.any(alive):
            corr_hit = rng.random(n_items) < p_corr_loss
            copies[alive & corr_hit] = 0

        alive = copies > 0
        if np.any(alive):
            losses = rng.binomial(copies[alive], p_node_fail)
            copies[alive] -= losses

        still_alive = copies > 0
        if params.replicas > 1 and params.audit_repair > 0.0 and np.any(still_alive):
            missing = params.replicas - copies[still_alive]
            repaired = rng.binomial(missing, params.audit_repair)
            copies[still_alive] += repaired

        survival[year] = float(np.mean(copies > 0))

    return survival


def sensitivity_sweep_half_life(
    regimes: Sequence[RegimeParams] = DEFAULT_REGIMES,
    p_fp_values: Sequence[float] | None = None,
) -> Dict[str, List[float]]:
    """Compute archival half-life across a range of false-positive takedown rates."""
    if p_fp_values is None:
        p_fp_values = np.linspace(0.005, 0.12, 24).tolist()
    results: Dict[str, List[float]] = {"p_fp": [float(x) for x in p_fp_values]}
    for regime in regimes:
        half_lives: List[float] = []
        for p_fp in p_fp_values:
            mod = RegimeParams(**{**asdict(regime), "p_fp": float(p_fp)})
            half_lives.append(round(archival_half_life(mod), 3))
        results[regime.short_label] = half_lives
    return results


def summarize_regimes(
    regimes: Sequence[RegimeParams] = DEFAULT_REGIMES,
    years: int = 50,
    n_items: int = 5000,
    seed: int = 42,
) -> Dict[str, object]:
    """Generate summary metrics JSON payload for reproducible reporting."""
    summary: Dict[str, object] = {
        "horizon_years": years,
        "monte_carlo_items": n_items,
        "seed": seed,
        "regimes": [],
    }
    regime_list: List[Dict[str, object]] = []
    for idx, regime in enumerate(regimes):
        h = effective_annual_loss_probability(regime)
        hl = archival_half_life(regime)
        s_analytic = survival_curve(regime, years=years)
        s_mc = monte_carlo_survival(regime, years=years, n_items=n_items, seed=seed + idx)
        regime_list.append(
            {
                **asdict(regime),
                "annual_total_loss_prob": round(h, 6),
                "half_life_years": round(hl, 2) if math.isfinite(hl) else None,
                "survival_year_10": round(float(s_analytic[10]), 4),
                "survival_year_25": round(float(s_analytic[25]), 4),
                "survival_year_50": round(float(s_analytic[50]), 4),
                "mc_survival_year_50": round(float(s_mc[50]), 4),
            }
        )
    summary["regimes"] = regime_list
    summary["sensitivity_p_fp_half_life"] = sensitivity_sweep_half_life(regimes)
    return summary


def generate_figures(
    output_dir: Path,
    regimes: Sequence[RegimeParams] = DEFAULT_REGIMES,
    years: int = 50,
    n_items: int = 5000,
    seed: int = 42,
) -> List[Path]:
    """Generate publication-quality survival and sensitivity plots."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    output_dir.mkdir(parents=True, exist_ok=True)
    plt.rcParams.update(
        {
            "font.family": "serif",
            "font.size": 10,
            "axes.titlesize": 11,
            "axes.labelsize": 10,
            "legend.fontsize": 8.5,
            "axes.spines.top": False,
            "axes.spines.right": False,
        }
    )

    colors = ["#b22222", "#d97706", "#1f6f50"]
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.2))

    t = np.arange(years + 1)
    for idx, (regime, color) in enumerate(zip(regimes, colors)):
        s_mc = monte_carlo_survival(regime, years=years, n_items=n_items, seed=seed + idx)
        hl = archival_half_life(regime)
        label = f"{regime.short_label} ($t_{{1/2}}={hl:.1f}$ yr)"
        ax1.plot(t, s_mc * 100.0, color=color, linewidth=2.0, label=label)

    ax1.axhline(50.0, color="#666666", linestyle="--", linewidth=0.9, label="50% half-life threshold")
    ax1.set_title("(a) 50-Year Archival Survival (Monte Carlo)")
    ax1.set_xlabel("Time elapsed (years)")
    ax1.set_ylabel("Surviving records (%)")
    ax1.set_xlim(0, years)
    ax1.set_ylim(0, 105)
    ax1.grid(axis="y", linestyle=":", alpha=0.5)
    ax1.legend(loc="lower left", frameon=True, facecolor="white", framealpha=0.9)

    p_fp_grid = np.linspace(0.005, 0.12, 50)
    for regime, color in zip(regimes, colors):
        hls = [
            archival_half_life(RegimeParams(**{**asdict(regime), "p_fp": float(p)}))
            for p in p_fp_grid
        ]
        ax2.plot(p_fp_grid * 100.0, hls, color=color, linewidth=2.0, label=regime.short_label)

    ax2.set_title("(b) Half-Life Sensitivity to False-Positive Rate")
    ax2.set_xlabel("Annual false-positive takedown rate (%)")
    ax2.set_ylabel("Archival half-life (years)")
    ax2.set_yscale("log")
    ax2.set_xlim(0.5, 12.0)
    ax2.grid(True, which="both", linestyle=":", alpha=0.4)
    ax2.legend(loc="upper right", frameon=True, facecolor="white", framealpha=0.9)

    plt.tight_layout()
    saved: List[Path] = []
    for ext in ("pdf", "png", "svg"):
        path = output_dir / f"archival_survival.{ext}"
        fig.savefig(path, dpi=220, bbox_inches="tight")
        saved.append(path)
    plt.close(fig)
    return saved


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    results_path = repo_root / "results" / "summary_metrics.json"
    results_path.parent.mkdir(parents=True, exist_ok=True)
    summary = summarize_regimes()
    results_path.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    saved_figs = generate_figures(repo_root / "paper" / "figures")
    print(f"Wrote {results_path}")
    for path in saved_figs:
        print(f"Wrote {path}")


if __name__ == "__main__":
    main()
