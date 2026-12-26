/-
  ArchivalSurvivalInvariants.lean
  ===============================
  Pure core Lean 4 formalization of the discrete-time archival survival and
  half-life model in `src/archival_model.py`.

  Design fidelity:
  - Exact rational probabilities `Prob` in `[0, 1]` with zero floating-point
    approximations, zero Mathlib dependency, zero `sorry`, zero custom `axiom`.
  - Models `effective_annual_takedown_loss`, `effective_annual_loss_probability`,
    `survival_curve`, and redundancy vs. centralized SPOF comparisons.

  Author: Hyeon-Geun Oh (오현근)
  Affiliation: Department of Land Management, College of Humanities and Social Sciences, Cheongju University
  ORCID: https://orcid.org/0009-0007-6327-2520
  License: MIT
-/

namespace ArchivalSurvival

/-- Exact rational probability `num / den` lying in `[0, 1]`. -/
structure Prob where
  num  : Nat
  den  : Nat
  hpos : 0 < den
  hle  : num ≤ den

namespace Prob

/-- Exact weak ordering `p ≤ q` via cross-multiplication. -/
def le (p q : Prob) : Prop := p.num * q.den ≤ q.num * p.den

/-- Exact strict ordering `p < q` via cross-multiplication. -/
def lt (p q : Prob) : Prop := p.num * q.den < q.num * p.den

/-- Zero probability `0 / 1`. -/
def zero : Prob := ⟨0, 1, by omega, by omega⟩

/-- Unit probability `1 / 1`. -/
def one : Prob := ⟨1, 1, by omega, by omega⟩

/-- Complement `1 - p`. -/
def compl (p : Prob) : Prob :=
  ⟨p.den - p.num, p.den, p.hpos, Nat.sub_le p.den p.num⟩

/-- Independent product `p * q`. -/
def mul (p q : Prob) : Prob :=
  ⟨p.num * q.num, p.den * q.den,
   Nat.mul_pos p.hpos q.hpos,
   Nat.mul_le_mul p.hle q.hle⟩

/-- Exact natural power `p ^ n`. -/
def pow (p : Prob) : Nat → Prob
  | 0     => one
  | n + 1 => mul (pow p n) p

theorem le_refl (p : Prob) : le p p := Nat.le_refl _

theorem le_of_lt {p q : Prob} (h : lt p q) : le p q := Nat.le_of_lt h

theorem mul_le_left (p q : Prob) : le (mul p q) p := by
  unfold le mul
  dsimp
  have h1 : p.num * q.num * p.den ≤ p.num * q.den * p.den :=
    Nat.mul_le_mul_right p.den (Nat.mul_le_mul_left p.num q.hle)
  have h2 : p.num * q.den * p.den = p.num * (p.den * q.den) := by
    rw [Nat.mul_assoc, Nat.mul_comm q.den p.den]
  omega

theorem mul_lt_left {p q : Prob} (hp : 0 < p.num) (hq : q.num < q.den) :
    lt (mul p q) p := by
  unfold lt mul
  dsimp
  have h1 : p.num * q.num < p.num * q.den :=
    Nat.mul_lt_mul_of_pos_left hq hp
  have h2 : p.num * q.num * p.den < p.num * q.den * p.den :=
    Nat.mul_lt_mul_of_pos_right h1 p.hpos
  have h3 : p.num * q.den * p.den = p.num * (p.den * q.den) := by
    rw [Nat.mul_assoc, Nat.mul_comm q.den p.den]
  omega

theorem mul_le_mul {p1 p2 q1 q2 : Prob} (hp : le p1 p2) (hq : le q1 q2) :
    le (mul p1 q1) (mul p2 q2) := by
  unfold le mul at *
  dsimp
  have h1 : (p1.num * p2.den) * (q1.num * q2.den) ≤
            (p2.num * p1.den) * (q2.num * q1.den) :=
    Nat.mul_le_mul hp hq
  have hl : (p1.num * p2.den) * (q1.num * q2.den) =
            (p1.num * q1.num) * (p2.den * q2.den) := by
    ac_rfl
  have hr : (p2.num * p1.den) * (q2.num * q1.den) =
            (p2.num * q2.num) * (p1.den * q1.den) := by
    ac_rfl
  omega

theorem mul_lt_mul_of_pos_left {p q1 q2 : Prob} (hp : 0 < p.num) (hq : lt q1 q2) :
    lt (mul p q1) (mul p q2) := by
  unfold lt mul at *
  dsimp
  have hprod : 0 < p.num * p.den := Nat.mul_pos hp p.hpos
  have h1 : (p.num * p.den) * (q1.num * q2.den) <
            (p.num * p.den) * (q2.num * q1.den) :=
    Nat.mul_lt_mul_of_pos_left hq hprod
  have hl : (p.num * p.den) * (q1.num * q2.den) =
            (p.num * q1.num) * (p.den * q2.den) := by
    ac_rfl
  have hr : (p.num * p.den) * (q2.num * q1.den) =
            (p.num * q2.num) * (p.den * q1.den) := by
    ac_rfl
  omega

theorem compl_antitone {p q : Prob} (h : le p q) : le (compl q) (compl p) := by
  unfold le compl at *
  dsimp
  have h1 : (q.den - q.num) * p.den = q.den * p.den - q.num * p.den :=
    Nat.sub_mul q.den q.num p.den
  have h2 : (p.den - p.num) * q.den = p.den * q.den - p.num * q.den :=
    Nat.sub_mul p.den p.num q.den
  have hcomm : q.den * p.den = p.den * q.den := Nat.mul_comm _ _
  omega

theorem compl_strict_antitone {p q : Prob} (h : lt p q) : lt (compl q) (compl p) := by
  unfold lt compl at *
  dsimp
  have h1 : (q.den - q.num) * p.den = q.den * p.den - q.num * p.den :=
    Nat.sub_mul q.den q.num p.den
  have h2 : (p.den - p.num) * q.den = p.den * q.den - p.num * q.den :=
    Nat.sub_mul p.den p.num q.den
  have hcomm : q.den * p.den = p.den * q.den := Nat.mul_comm _ _
  have hq : q.num * p.den ≤ q.den * p.den := Nat.mul_le_mul_right p.den q.hle
  omega

theorem pow_pos_num {p : Prob} (hp : 0 < p.num) (n : Nat) : 0 < (pow p n).num := by
  induction n with
  | zero => exact Nat.succ_pos 0
  | succ k ih => exact Nat.mul_pos ih hp

theorem pow_antitone_exp (p : Prob) {n m : Nat} (h : n ≤ m) :
    le (pow p m) (pow p n) := by
  induction h with
  | refl => exact le_refl _
  | @step k _ ih =>
    have hstep : le (pow p (k + 1)) (pow p k) := mul_le_left (pow p k) p
    unfold le at hstep ih ⊢
    have h1 : (pow p (k + 1)).num * (pow p k).den * (pow p n).den ≤
              (pow p k).num * (pow p (k + 1)).den * (pow p n).den :=
      Nat.mul_le_mul_right _ hstep
    have h2 : (pow p k).num * (pow p n).den * (pow p (k + 1)).den ≤
              (pow p n).num * (pow p k).den * (pow p (k + 1)).den :=
      Nat.mul_le_mul_right _ ih
    have h3 : (pow p (k + 1)).num * (pow p n).den * (pow p k).den ≤
              (pow p n).num * (pow p (k + 1)).den * (pow p k).den := by
      have ha : (pow p (k + 1)).num * (pow p n).den * (pow p k).den =
                (pow p (k + 1)).num * (pow p k).den * (pow p n).den := by ac_rfl
      have hb : (pow p k).num * (pow p (k + 1)).den * (pow p n).den =
                (pow p k).num * (pow p n).den * (pow p (k + 1)).den := by ac_rfl
      have hc : (pow p n).num * (pow p k).den * (pow p (k + 1)).den =
                (pow p n).num * (pow p (k + 1)).den * (pow p k).den := by ac_rfl
      omega
    exact Nat.le_of_mul_le_mul_right h3 (pow p k).hpos

theorem pow_strict_lt_one_replica {p : Prob} (hp0 : 0 < p.num) (hp1 : p.num < p.den)
    {n : Nat} (hn : 1 < n) : lt (pow p n) p := by
  have h2 : lt (pow p 2) p := by
    have heq : (pow p 1).num = p.num := by simp [pow, mul, one]
    have hdeq : (pow p 1).den = p.den := by simp [pow, mul, one]
    have hlt1 : lt (mul (pow p 1) p) (pow p 1) :=
      mul_lt_left (by omega) hp1
    unfold lt at hlt1 ⊢
    rw [heq, hdeq] at hlt1
    exact hlt1
  have hge : 2 ≤ n := hn
  have hle_n2 : le (pow p n) (pow p 2) := pow_antitone_exp p hge
  unfold lt at h2 ⊢
  unfold le at hle_n2
  have h1 : (pow p n).num * (pow p 2).den * p.den ≤
            (pow p 2).num * (pow p n).den * p.den :=
    Nat.mul_le_mul_right _ hle_n2
  have h3 : (pow p 2).num * p.den * (pow p n).den <
            p.num * (pow p 2).den * (pow p n).den :=
    Nat.mul_lt_mul_of_pos_right h2 (pow p n).hpos
  have ha : (pow p n).num * p.den * (pow p 2).den =
            (pow p n).num * (pow p 2).den * p.den := by ac_rfl
  have hb : (pow p 2).num * (pow p n).den * p.den =
            (pow p 2).num * p.den * (pow p n).den := by ac_rfl
  have hc : p.num * (pow p 2).den * (pow p n).den =
            p.num * (pow p n).den * (pow p 2).den := by ac_rfl
  have hcomb : (pow p n).num * p.den * (pow p 2).den <
               p.num * (pow p n).den * (pow p 2).den := by omega
  exact Nat.lt_of_mul_lt_mul_right hcomb

theorem pow_mono_base {p q : Prob} (h : le p q) (n : Nat) :
    le (pow p n) (pow q n) := by
  induction n with
  | zero => exact le_refl _
  | succ k ih => exact mul_le_mul ih h

theorem pow_strict_mono_base {p q : Prob} (hp : 0 < p.num) (h : lt p q)
    {n : Nat} (hn : 1 ≤ n) : lt (pow p n) (pow q n) := by
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      unfold lt at h ⊢
      simpa [pow, mul, one] using h
    | succ m =>
      have hkm : 1 ≤ m + 1 := Nat.succ_pos m
      have hlt_k : lt (pow p (m + 1)) (pow q (m + 1)) := ih hkm
      have hle_p : le (pow p (m + 1)) (pow q (m + 1)) := le_of_lt hlt_k
      have h1 : lt (mul (pow p (m + 1)) p) (mul (pow p (m + 1)) q) :=
        mul_lt_mul_of_pos_left (pow_pos_num hp (m + 1)) h
      have h2 : le (mul (pow p (m + 1)) q) (mul (pow q (m + 1)) q) :=
        mul_le_mul hle_p (le_refl q)
      unfold lt at h1 ⊢
      unfold le at h2
      have hstep1 : (mul (pow p (m + 1)) p).num * (mul (pow p (m + 1)) q).den * (mul (pow q (m + 1)) q).den <
                    (mul (pow p (m + 1)) q).num * (mul (pow p (m + 1)) p).den * (mul (pow q (m + 1)) q).den :=
        Nat.mul_lt_mul_of_pos_right h1 (mul (pow q (m + 1)) q).hpos
      have hstep2 : (mul (pow p (m + 1)) q).num * (mul (pow q (m + 1)) q).den * (mul (pow p (m + 1)) p).den ≤
                    (mul (pow q (m + 1)) q).num * (mul (pow p (m + 1)) q).den * (mul (pow p (m + 1)) p).den :=
        Nat.mul_le_mul_right _ h2
      have ha : (mul (pow p (m + 1)) p).num * (mul (pow q (m + 1)) q).den * (mul (pow p (m + 1)) q).den =
                (mul (pow p (m + 1)) p).num * (mul (pow p (m + 1)) q).den * (mul (pow q (m + 1)) q).den := by ac_rfl
      have hb : (mul (pow p (m + 1)) q).num * (mul (pow p (m + 1)) p).den * (mul (pow q (m + 1)) q).den =
                (mul (pow p (m + 1)) q).num * (mul (pow q (m + 1)) q).den * (mul (pow p (m + 1)) p).den := by ac_rfl
      have hc : (mul (pow q (m + 1)) q).num * (mul (pow p (m + 1)) q).den * (mul (pow p (m + 1)) p).den =
                (mul (pow q (m + 1)) q).num * (mul (pow p (m + 1)) p).den * (mul (pow p (m + 1)) q).den := by ac_rfl
      have hcomb : (mul (pow p (m + 1)) p).num * (mul (pow q (m + 1)) q).den * (mul (pow p (m + 1)) q).den <
                   (mul (pow q (m + 1)) q).num * (mul (pow p (m + 1)) p).den * (mul (pow p (m + 1)) q).den := by omega
      exact Nat.lt_of_mul_lt_mul_right hcomb

end Prob

/-! ### Archival Survival Model Definitions (`src/archival_model.py`) -/

/-- Unrecovered false-positive takedown probability per year: `p_fp * (1 - appeal_recovery)`. -/
def effectiveTakedownLoss (p_fp appeal_recovery : Prob) : Prob :=
  Prob.mul p_fp (Prob.compl appeal_recovery)

/-- Per-replica independent annual failure probability before repair:
    `1 - (1 - p_rot) * (1 - independent_td)`. -/
def nodeFailProb (p_rot independent_td : Prob) : Prob :=
  Prob.compl (Prob.mul (Prob.compl p_rot) (Prob.compl independent_td))

/-- Effective per-replica annual failure probability after audit repair. -/
def effectiveNodeFail (p_node_fail audit_repair : Prob) (replicas : Nat) : Prob :=
  if replicas > 1 then Prob.mul p_node_fail (Prob.compl audit_repair) else p_node_fail

/-- Analytical per-year total archival survival probability:
    `p_survive_corr * (1 - p_node_fail_eff ^ replicas)`. -/
def annualSurvivalProb (p_survive_corr p_node_fail_eff : Prob) (replicas : Nat) : Prob :=
  Prob.mul p_survive_corr (Prob.compl (Prob.pow p_node_fail_eff replicas))

/-- Analytical per-year total archival loss probability `h = 1 - p_survive`. -/
def annualLossProb (p_survive_corr p_node_fail_eff : Prob) (replicas : Nat) : Prob :=
  Prob.compl (annualSurvivalProb p_survive_corr p_node_fail_eff replicas)

/-- Analytical archival survival curve `S(t) = (1 - h) ^ t`. -/
def survivalCurve (annual_loss : Prob) (t : Nat) : Prob :=
  Prob.pow (Prob.compl annual_loss) t

/-! ### 1. Bounds & Exponential Survival Monotonicity -/

/-- `S(t)` is always bounded in `[0, 1]`. -/
theorem survivalCurve_bounded (h : Prob) (t : Nat) :
    0 < (survivalCurve h t).den ∧ (survivalCurve h t).num ≤ (survivalCurve h t).den :=
  ⟨(survivalCurve h t).hpos, (survivalCurve h t).hle⟩

/-- At `t = 0`, survival probability is exactly `1`. -/
theorem survivalCurve_zero (h : Prob) :
    (survivalCurve h 0).num = (survivalCurve h 0).den := rfl

/-- Survival probability is weakly decreasing at each yearly step: `S(t + 1) ≤ S(t)`. -/
theorem survivalCurve_step_le (h : Prob) (t : Nat) :
    Prob.le (survivalCurve h (t + 1)) (survivalCurve h t) :=
  Prob.mul_le_left (survivalCurve h t) (Prob.compl h)

/-- Survival probability is antitone over any horizon (including 50 years):
    `t1 ≤ t2 → S(t2) ≤ S(t1)`. -/
theorem survivalCurve_antitone_time (h : Prob) {t1 t2 : Nat} (hle : t1 ≤ t2) :
    Prob.le (survivalCurve h t2) (survivalCurve h t1) :=
  Prob.pow_antitone_exp (Prob.compl h) hle

/-- Higher annual loss probability weakly reduces survival at every year `t`. -/
theorem survivalCurve_antitone_hazard {h1 h2 : Prob} (hle : Prob.le h1 h2) (t : Nat) :
    Prob.le (survivalCurve h2 t) (survivalCurve h1 t) :=
  Prob.pow_mono_base (Prob.compl_antitone hle) t

/-! ### 2. Mitigation & Redundancy Theorems -/

/-- Appeal recovery weakly lowers unrecovered false-positive takedown loss. -/
theorem effectiveTakedownLoss_le_p_fp (p_fp appeal_recovery : Prob) :
    Prob.le (effectiveTakedownLoss p_fp appeal_recovery) p_fp :=
  Prob.mul_le_left p_fp (Prob.compl appeal_recovery)

/-- For redundant archives (`replicas > 1`), audit repair weakly lowers
    per-replica effective failure probability. -/
theorem effectiveNodeFail_repair_le (p_node_fail audit_repair : Prob)
    {replicas : Nat} (hr : replicas > 1) :
    Prob.le (effectiveNodeFail p_node_fail audit_repair replicas) p_node_fail := by
  unfold effectiveNodeFail
  simp [hr]
  exact Prob.mul_le_left p_node_fail (Prob.compl audit_repair)

/-- Redundancy weakly increases annual survival probability under equal correlated
    survival and equal per-node failure probability. -/
theorem redundancy_increases_annual_survival
    (p_survive_corr p_node_fail_eff : Prob) {n m : Nat} (hnm : n ≤ m) :
    Prob.le (annualSurvivalProb p_survive_corr p_node_fail_eff n)
            (annualSurvivalProb p_survive_corr p_node_fail_eff m) :=
  Prob.mul_le_mul (Prob.le_refl p_survive_corr)
    (Prob.compl_antitone (Prob.pow_antitone_exp p_node_fail_eff hnm))

/-- Redundancy strictly increases annual survival probability over centralized SPOF (`N = 1`)
    when `p_survive_corr > 0`, `0 < p_node_fail_eff < 1`, and `N > 1`. -/
theorem redundancy_strictly_increases_annual_survival
    {p_survive_corr p_node_fail_eff : Prob}
    (hcorr : 0 < p_survive_corr.num)
    (hn0 : 0 < p_node_fail_eff.num)
    (hn1 : p_node_fail_eff.num < p_node_fail_eff.den)
    {n : Nat} (hn : 1 < n) :
    Prob.lt (annualSurvivalProb p_survive_corr p_node_fail_eff 1)
            (annualSurvivalProb p_survive_corr p_node_fail_eff n) := by
  unfold annualSurvivalProb
  have hp1_eq : Prob.pow p_node_fail_eff 1 = Prob.mul Prob.one p_node_fail_eff := rfl
  have hlt_pow : Prob.lt (Prob.pow p_node_fail_eff n) (Prob.pow p_node_fail_eff 1) := by
    have h := Prob.pow_strict_lt_one_replica hn0 hn1 hn
    unfold Prob.lt at h ⊢
    simpa [Prob.pow, Prob.mul, Prob.one] using h
  have hlt_compl : Prob.lt (Prob.compl (Prob.pow p_node_fail_eff 1))
                           (Prob.compl (Prob.pow p_node_fail_eff n)) :=
    Prob.compl_strict_antitone hlt_pow
  exact Prob.mul_lt_mul_of_pos_left hcorr hlt_compl

/-- Redundancy strictly increases `t`-year survival probability (`t ≥ 1`) over
    centralized SPOF (`N = 1`) under equal per-node failure rate and positive
    correlated survival. -/
theorem redundancy_strictly_increases_survival_curve
    {p_survive_corr p_node_fail_eff : Prob}
    (hcorr : 0 < p_survive_corr.num)
    (hn0 : 0 < p_node_fail_eff.num)
    (hn1 : p_node_fail_eff.num < p_node_fail_eff.den)
    {n : Nat} (hn : 1 < n)
    {t : Nat} (ht : 1 ≤ t) :
    Prob.lt (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t)
            (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff n) t) := by
  have h1_pos : 0 < (annualSurvivalProb p_survive_corr p_node_fail_eff 1).num := by
    unfold annualSurvivalProb Prob.mul Prob.compl
    dsimp
    apply Nat.mul_pos hcorr
    have hlt : (Prob.pow p_node_fail_eff 1).num < (Prob.pow p_node_fail_eff 1).den := by
      simpa [Prob.pow, Prob.mul, Prob.one] using hn1
    omega
  exact Prob.pow_strict_mono_base h1_pos
    (redundancy_strictly_increases_annual_survival hcorr hn0 hn1 hn) ht

/-- Half-life dominance: for any threshold `θ` (e.g., `θ = 1/2`), whenever the
    centralized SPOF stays at or above `θ` at year `t`, the redundant archive
    also stays at or above `θ` at year `t`. -/
theorem redundancy_dominates_half_life
    {p_survive_corr p_node_fail_eff theta : Prob}
    {n : Nat} (hn : 1 ≤ n) (t : Nat)
    (hspof : Prob.le theta (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t)) :
    Prob.le theta (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff n) t) := by
  have hmono : Prob.le (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t)
                       (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff n) t) :=
    Prob.pow_mono_base (redundancy_increases_annual_survival p_survive_corr p_node_fail_eff hn) t
  unfold Prob.le at hspof hmono ⊢
  let a := theta.num
  let ad := theta.den
  let b := (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t).num
  let bd := (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t).den
  let c := (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff n) t).num
  let cd := (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff n) t).den
  have hbd : 0 < bd := (Prob.pow (annualSurvivalProb p_survive_corr p_node_fail_eff 1) t).hpos
  have h1 : a * bd * cd ≤ b * ad * cd := Nat.mul_le_mul_right cd hspof
  have h2 : b * cd * ad ≤ c * bd * ad := Nat.mul_le_mul_right ad hmono
  have ha : a * cd * bd = a * bd * cd := by ac_rfl
  have hb : b * ad * cd = b * cd * ad := by ac_rfl
  have hc : c * bd * ad = c * ad * bd := by ac_rfl
  have hcomb : a * cd * bd ≤ c * ad * bd := by omega
  exact Nat.le_of_mul_le_mul_right hcomb hbd

end ArchivalSurvival
