"""Unit tests for the archival survival and half-life simulation model."""

import math
import numpy as np
import pytest

from src.archival_model import (
    DEFAULT_REGIMES,
    RegimeParams,
    archival_half_life,
    effective_annual_loss_probability,
    effective_annual_takedown_loss,
    monte_carlo_survival,
    sensitivity_sweep_half_life,
    survival_curve,
)


def test_zero_hazards_yields_infinite_half_life() -> None:
    regime = RegimeParams(
        name="Zero Hazard",
        short_label="Zero",
        replicas=3,
        p_fp=0.0,
        p_rot=0.0,
        p_shock=0.0,
        appeal_recovery=0.5,
        takedown_correlation=0.0,
        audit_repair=0.9,
    )
    assert effective_annual_loss_probability(regime) == 0.0
    assert math.isinf(archival_half_life(regime))
    curve = survival_curve(regime, years=20)
    assert np.allclose(curve, 1.0)


def test_invalid_parameters_raise_value_error() -> None:
    bad_replicas = RegimeParams("Bad", "Bad", 0, 0.01, 0.01, 0.01, 0.5, 0.5, 0.0)
    with pytest.raises(ValueError):
        effective_annual_loss_probability(bad_replicas)

    bad_prob = RegimeParams("Bad", "Bad", 1, 1.2, 0.01, 0.01, 0.5, 0.5, 0.0)
    with pytest.raises(ValueError):
        effective_annual_takedown_loss(bad_prob)


def test_regime_ordering_survival_and_half_life() -> None:
    central, multi, decent = DEFAULT_REGIMES
    hl_central = archival_half_life(central)
    hl_multi = archival_half_life(multi)
    hl_decent = archival_half_life(decent)
    assert hl_central < hl_multi < hl_decent

    s_c = survival_curve(central, years=50)[-1]
    s_m = survival_curve(multi, years=50)[-1]
    s_d = survival_curve(decent, years=50)[-1]
    assert s_c < s_m < s_d


def test_survival_curve_is_monotone_non_increasing() -> None:
    for regime in DEFAULT_REGIMES:
        curve = survival_curve(regime, years=50)
        assert curve[0] == 1.0
        assert np.all(np.diff(curve) <= 1e-12)
        assert np.all((curve >= 0.0) & (curve <= 1.0))


def test_higher_false_positive_rate_reduces_half_life() -> None:
    sweep = sensitivity_sweep_half_life(DEFAULT_REGIMES, p_fp_values=[0.01, 0.04, 0.10])
    for regime in DEFAULT_REGIMES:
        vals = sweep[regime.short_label]
        assert vals[0] > vals[1] > vals[2]


def test_monte_carlo_tracks_single_node_analytical_curve() -> None:
    central = DEFAULT_REGIMES[0]
    mc = monte_carlo_survival(central, years=30, n_items=10000, seed=123)
    analytic = survival_curve(central, years=30)
    assert np.max(np.abs(mc - analytic)) < 0.02


def test_monte_carlo_is_reproducible_for_same_seed() -> None:
    decent = DEFAULT_REGIMES[2]
    run1 = monte_carlo_survival(decent, years=25, n_items=1000, seed=99)
    run2 = monte_carlo_survival(decent, years=25, n_items=1000, seed=99)
    assert np.array_equal(run1, run2)
