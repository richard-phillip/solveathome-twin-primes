import Core.DualOffset
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Detect a single future visit with nonconstant harmonics

The input may be a provisional periodic signal. Only the open arc where
the test is positive must be tied to completed observations. Both sides
come from the same signal through the forward shift. A sufficient spectral
condition is kept separate from the still open reason for its sign.
-/

namespace Core.DualArc

open Real Finset Core.DualOffset Core.PrimePowerSubdivision

noncomputable section

private def flux (α θ : ℝ) (j : ℕ) : ℝ :=
  sin (j * α) * cos ((j + 1 : ℝ) * θ) - sin ((j + 1 : ℝ) * α) * cos (j * θ)

private theorem flux_step (α θ : ℝ) (i : ℕ) :
    flux α θ (i + 1) - flux α θ i =
      2 * (cos θ - cos α) * (sin (((i : ℝ) + 1) * α) * cos (((i : ℝ) + 1) * θ)) := by
  simp only [flux, Nat.cast_add, Nat.cast_one]
  have a : sin ((((i : ℝ) + 1) + 1) * α) + sin ((i : ℝ) * α) =
      2 * sin (((i : ℝ) + 1) * α) * cos α := by
    rw [show ((i : ℝ) + 1 + 1) * α = ((i : ℝ) + 1) * α + α by ring,
        show (i : ℝ) * α = ((i : ℝ) + 1) * α - α by ring, Real.sin_add, Real.sin_sub]
    ring
  have b : cos ((((i : ℝ) + 1) + 1) * θ) + cos ((i : ℝ) * θ) =
      2 * cos (((i : ℝ) + 1) * θ) * cos θ := by
    rw [show ((i : ℝ) + 1 + 1) * θ = ((i : ℝ) + 1) * θ + θ by ring,
        show (i : ℝ) * θ = ((i : ℝ) + 1) * θ - θ by ring, Real.cos_add, Real.cos_sub]
    ring
  rw [eq_sub_iff_add_eq.mpr a, eq_sub_iff_add_eq.mpr b]
  ring

/-- The first harmonic is 1 and the last is N. There is no constant term. -/
def window (N : ℕ) (θ : ℝ) : ℝ :=
  ∑ i ∈ range N, sin (((i : ℝ) + 1) * (π / (N + 1 : ℝ))) * cos (((i : ℝ) + 1) * θ)

theorem window_identity (N : ℕ) (θ : ℝ) :
    2 * (cos θ - cos (π / (N + 1 : ℝ))) * window N θ =
      sin (π / (N + 1 : ℝ)) * (1 + cos ((N + 1 : ℝ) * θ)) := by
  let α := π / (N + 1 : ℝ)
  have last : (N + 1 : ℝ) * α = π := by
    unfold α
    field_simp
  have penultimate : (N : ℝ) * α = π - α := by rw [← last]; ring
  change 2 * (cos θ - cos α) * window N θ = sin α * _
  unfold window
  rw [Finset.mul_sum]
  change (∑ i ∈ range N, 2 * (cos θ - cos α) *
    (sin (((i : ℝ) + 1) * α) * cos (((i : ℝ) + 1) * θ))) = _
  simp_rw [← flux_step]
  rw [Finset.sum_range_sub]
  unfold flux
  rw [last, penultimate, Real.sin_pi, Real.sin_pi_sub]
  simp only [Nat.cast_zero, zero_mul, zero_add, one_mul, Real.sin_zero, Real.cos_zero]
  ring

/-- Everywhere off the open arc the kernel has the opposite sign or is zero.
Only its orientation matters. The boundary is handled without division. -/
theorem window_nonpos {N : ℕ} {θ : ℝ}
    (outside : π / (N + 1 : ℝ) ≤ |θ|) (wrapped : |θ| ≤ π) :
    window N θ ≤ 0 := by
  have nonneg : 0 ≤ sin (π / (N + 1 : ℝ)) :=
    Real.sin_nonneg_of_nonneg_of_le_pi (by positivity) (outside.trans wrapped)
  rcases outside.eq_or_lt with eq | lt
  · apply le_of_eq
    rw [← show window N |θ| = window N θ by
      rcases le_total 0 θ with pos | neg
      · rw [abs_of_nonneg pos]
      · simp [window, abs_of_nonpos neg, Real.cos_neg]]
    rw [← eq]
    unfold window
    let α := π / (N + 1 : ℝ)
    let w (i : ℕ) := sin (((i : ℝ) + 1) * α) * cos (((i : ℝ) + 1) * α)
    have neg : (∑ i ∈ range N, w i) = -∑ i ∈ range N, w i := by
      rw [← Finset.sum_neg_distrib, ← Finset.sum_range_reflect w N]
      apply Finset.sum_congr rfl
      intro i hi
      have hi' := Finset.mem_range.mp hi
      have last : (N + 1 : ℝ) * α = π := by unfold α; field_simp
      have reflect : ((↑(N - 1 - i) : ℝ) + 1) * α = π - ((i : ℝ) + 1) * α := by
        rw [← last, Nat.cast_sub (by omega : i ≤ N - 1), Nat.cast_sub (by omega : 1 ≤ N),
          Nat.cast_one]
        ring
      unfold w
      rw [reflect, Real.sin_pi_sub, Real.cos_pi_sub, mul_neg]
    change (∑ i ∈ range N, w i) = 0
    linarith
  · have neg := Real.cos_lt_cos_of_nonneg_of_le_pi (by positivity) wrapped lt
    rw [Real.cos_abs] at neg
    have rhs : 0 ≤ 1 + cos ((N + 1 : ℝ) * θ) := by
      linarith [Real.neg_one_le_cos ((N + 1 : ℝ) * θ)]
    have h := window_identity N θ
    by_contra! positive
    have z : 0 ≤ 2 * (cos θ - cos (π / (N + 1 : ℝ))) * window N θ :=
      h.symm ▸ mul_nonneg nonneg rhs
    exact (not_lt_of_ge z) (mul_neg_of_neg_of_pos (by linarith) positive)

/-- The sampled data are the cosine moments of one lagged product.
Only the input f is supplied. Sites can include unfinished positions. -/
def readout (f θ : ℕ → ℝ) (sites : Finset ℕ) (N d : ℕ) : ℝ :=
  ∑ i ∈ range N, sin (((i : ℝ) + 1) * (π / (N + 1 : ℝ))) *
    ∑ m ∈ sites, pairWith (· * ·) d f m * cos (((i : ℝ) + 1) * θ m)

theorem readout_eq (f θ : ℕ → ℝ) (sites : Finset ℕ) (N d : ℕ) :
    readout f θ sites N d = ∑ m ∈ sites, pairWith (· * ·) d f m * window N (θ m) := by
  unfold readout window
  simp only [Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun m _ ↦ Finset.sum_congr rfl fun i _ ↦ mul_left_comm _ _ _

/-- Only one visit is needed, even in the presence of arbitrary interference
from nonnegative unfinished pairs elsewhere in the period. -/
theorem witness {f θ : ℕ → ℝ} {sites : Finset ℕ} {N d : ℕ}
    (positive : ∀ m, 0 ≤ f m) (rangePhase : ∀ m ∈ sites, |θ m| ≤ π)
    (fires : 0 < readout f θ sites N d) :
    ∃ m ∈ sites, |θ m| < π / (N + 1 : ℝ) ∧ f m ≠ 0 ∧ f (m + d) ≠ 0 := by
  rw [readout_eq] at fires
  by_contra! silence
  refine (not_le.mpr fires) (Finset.sum_nonpos fun m hm ↦ ?_)
  change f m * f (m + d) * _ ≤ 0
  by_cases arc : |θ m| < π / (N + 1 : ℝ)
  · by_cases first : f m = 0
    · rw [first, zero_mul, zero_mul]
    · rw [silence m hm arc first, mul_zero, zero_mul]
  · exact mul_nonpos_of_nonneg_of_nonpos (mul_nonneg (positive _) (positive _))
      (window_nonpos (le_of_not_gt arc) (rangePhase m hm))

/-- One local input for both positions. -/
def channel (T k m : ℕ) : Prop :=
  ∀ p : ℕ, Nat.Prime p → p ≤ T → localFlank p k m

theorem channel_pair (T k m : ℕ) :
    pairWith And 2 (channel T k) m ↔ rectangleOpen T k (m + 2) := by
  simp only [pairWith, channel, shift, rectangleOpen, localTwin, Nat.add_sub_cancel]
  constructor
  · rintro ⟨left, right⟩ p hp ht
    exact ⟨right p hp ht, left p hp ht⟩
  · intro pair
    exact ⟨fun p hp ht ↦ (pair p hp ht).2, fun p hp ht ↦ (pair p hp ht).1⟩

/-- The angular test uses finite input. The association between the open
arc and completed forward heights is an explicit hypothesis at the origin. -/
theorem late_visit {B T k N : ℕ} {f θ : ℕ → ℝ} {sites : Finset ℕ}
    (positive : ∀ m, 0 ≤ f m)
    (live : ∀ m, f m ≠ 0 → channel T k m)
    (rangePhase : ∀ m ∈ sites, |θ m| ≤ π)
    (focused : ∀ m ∈ sites, |θ m| < π / (N + 1 : ℝ) →
      B < m ∧ 3 ≤ m ∧ (m + 2).sqrt ≤ T ∧ m + 2 < 2 ^ (k + 1))
    (fires : 0 < readout f θ sites N 2) :
    ∃ m : ℕ, B < m ∧ Nat.Prime m ∧ Nat.Prime (m + 2) := by
  obtain ⟨m, hm, arc, hl, hu⟩ := witness positive rangePhase fires
  obtain ⟨later, start, width, prec⟩ := focused m hm arc
  have inside := (channel_pair T k m).mp ⟨live _ hl, live _ hu⟩
  have result := (rectangleOpen_iff_twin_of_height (by omega) width prec).mp inside
  rw [Nat.add_sub_cancel] at result
  exact ⟨m, later, result⟩

end
end Core.DualArc
