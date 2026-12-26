import Mathlib.Data.Nat.ModEq
import Mathlib.NumberTheory.Multiplicity
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-!
A finite count of the marked branch at one prime. The step index k tests
precision k + 1. The chart comparison uses the nonzero offset from the mark.
-/

namespace Core.PrimePowerSubdivision

/-- On positive offsets both RH editions use the integer valuation.
Keeping the cast here makes the precision interface independent of the
Mathlib change from padicValNat to natural-number multiplicity. -/
noncomputable abbrev offsetOrder (p n : ℕ) : ℕ := padicValInt p (n : ℤ)


/-- `k = 0` corresponds to modulus `p`; subsequent depths add p-adic digits. -/
def localFlank (p k m : ℕ) : Prop :=
  ¬ p ∣ m ∨ m ≡ p [MOD p ^ (k + 1)]

open Finset

/-- The branch counted at the mark. Units survive at every precision for a
different reason. Keep the offset untruncated, including m < p. -/
def marked (p k m : ℕ) : Prop := p ∣ m ∧ localFlank p k m

theorem marked_iff {p : ℕ} [Fact p.Prime] (k m : ℕ) :
    marked p k m ↔ m = p ∨ k < padicValInt p ((m : ℤ) - p) := by
  have h : marked p k m ↔ p ≡ m [MOD p ^ (k + 1)] := by
    constructor
    · rintro ⟨hd, hu | he⟩
      · exact (hu hd).elim
      · exact he.symm
    · intro he
      have h₁ := he.of_dvd (dvd_pow_self p (Nat.succ_ne_zero k))
      exact ⟨Nat.modEq_zero_iff_dvd.mp
        (h₁.symm.trans (Nat.modEq_zero_iff_dvd.mpr (dvd_refl p))), Or.inr he.symm⟩
  rw [h, Nat.modEq_iff_dvd, Nat.cast_pow, padicValInt_dvd_iff]
  simp only [sub_eq_zero, Nat.cast_inj, Nat.lt_iff_add_one_le]

/-- Number of positive precisions through K that retain a divisible flank. -/
noncomputable def markedDepth (p K m : ℕ) : ℕ := by
  classical
  exact ∑ k ∈ range K, if marked p k m then 1 else 0

/-- A finite depth cap is essential at the self-factor, where the compact
proof uses the convention v_p(0) = 0. -/
theorem depth_eq {p : ℕ} [Fact p.Prime] (K m : ℕ) :
    markedDepth p K m =
      if m = p then K else min K (padicValInt p ((m : ℤ) - p)) := by
  classical
  induction K with
  | zero => simp [markedDepth]
  | succ K ih =>
    unfold markedDepth at *
    rw [sum_range_succ, ih, marked_iff]
    split_ifs <;> omega

/-- Positive offsets below the first omitted power lose no digits to the cap. -/
theorem depth_offset {p : ℕ} [Fact p.Prime] {n K : ℕ} (hn : 0 < n) (h : n < p ^ (K + 1)) :
    markedDepth p K (p + n) = offsetOrder p n := by
  have hv : offsetOrder p n ≤ K := by
    rw [offsetOrder, padicValInt.of_nat]
    by_contra! he
    exact (Nat.not_le.mpr h) (Nat.le_of_dvd hn ((padicValNat_dvd_iff_le hn.ne').mpr he))
  rw [depth_eq]
  simp only [show p + n ≠ p by omega, ↓reduceIte]
  rw [Nat.cast_add, add_sub_cancel_left,
    min_eq_right hv]

/-- Summing over the nonzero offsets 1,...,N recovers the factorial
valuation used in the compact proof. No ramification hypothesis is needed. -/
theorem depth_factorial {p : ℕ} [Fact p.Prime] {N K : ℕ} (hN : N < p ^ (K + 1)) :
    (∑ i ∈ range N, markedDepth p K (p + (i + 1))) = offsetOrder p N.factorial := by
  induction N with
  | zero => simp [offsetOrder]
  | succ n ih =>
    rw [sum_range_succ, ih (by omega), depth_offset (Nat.succ_pos n) hN,
      Nat.factorial_succ]
    simp only [offsetOrder, padicValInt.of_nat]
    rw [padicValNat.mul (Nat.succ_ne_zero n) (Nat.factorial_ne_zero n), add_comm]

/-- For an odd prime, the marked multiplier D(z) = z² - 1 gains exactly
one digit per centered power step. The condition z > 1 excludes zero offset.
This measures the orbit of one input, not loss of candidates in a window. -/
theorem orbit_depth {p z : ℕ} [hp : Fact p.Prime] (hodd : Odd p)
    (hz : 1 < z) (hmark : p ∣ z ^ 2 - 1) (t : ℕ) :
    offsetOrder p ((z ^ (p ^ t)) ^ 2 - 1) = offsetOrder p (z ^ 2 - 1) + t := by
  have hgt : 1 < z ^ 2 := one_lt_pow₀ hz (by decide)
  have hunit : ¬ p ∣ z ^ 2 := by
    intro hd
    have h₁ : p ∣ 1 := by
      have e := Nat.dvd_sub hd hmark
      rwa [Nat.sub_sub_self hgt.le] at e
    exact hp.out.ne_one (Nat.dvd_one.mp h₁)
  rw [pow_right_comm]
  simpa only [offsetOrder, padicValInt.of_nat, one_pow, padicValNat.prime_pow] using
    padicValNat.pow_sub_pow hodd hgt hmark hunit (pow_ne_zero t hp.out.ne_zero)

section CompactCost

/-- Scalar formula from grh-compact, New.Lift.ExponentLattices. The compact
adapter checks the specialization to an actual chart by definition. -/
noncomputable def stepCost (p d a : ℕ) (n : ℤ) : ℕ := padicValInt p n + (d + 3 * a)

variable {p : ℕ} [Fact p.Prime] (d : ℕ)

/-- Remove the constant chart contribution by comparing with exponent zero.
The self-factor has a separate depth rule, so require a nonzero offset. -/
theorem markedDepth_eq_cost (a K m : ℕ) (hne : m ≠ p) :
    markedDepth p K m = min K (stepCost p d a ((m : ℤ) - p) - stepCost p d a 0) := by
  simp [depth_eq, hne, stepCost]

/-- Reindex any depth step with the compact exponent law. The predicate
can retain every chart-specific witness and congruence in the conclusion. -/
theorem transport_depth_step {a K m : ℕ} (hne : m ≠ p)
    (hK : padicValInt p ((m : ℤ) - p) ≤ K)
    {step : ℤ → ℕ → Prop} (realize : ∀ n, n ≠ 0 → step n (stepCost p d a n)) :
    step ((m : ℤ) - p) (markedDepth p K m + stepCost p d a 0) := by
  have hn : (m : ℤ) - p ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hne)
  have he : markedDepth p K m + stepCost p d a 0 = stepCost p d a ((m : ℤ) - p) := by
    simp only [depth_eq, hne, ↓reduceIte, min_eq_right hK, stepCost, padicValInt.zero, zero_add]
  rw [he]
  exact realize _ hn

/-- Positive offsets only. At an unramified chart and a = 0 this is the
factorial sum inside the compact low-jump calculation. -/
theorem interval_cost (a : ℕ) {K N : ℕ} (hN : N < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, stepCost p d a ((i : ℤ) + 1)) =
      offsetOrder p N.factorial + N * stepCost p d a 0 := by
  have step (i : ℕ) (hi : i ∈ Finset.range N) :
      stepCost p d a ((i : ℤ) + 1) = markedDepth p K (p + (i + 1)) + stepCost p d a 0 := by
    rw [depth_offset (Nat.succ_pos i) (lt_of_le_of_lt (Finset.mem_range.mp hi) hN),
      ← Nat.cast_one (R := ℤ), ← Nat.cast_add, stepCost, offsetOrder]
    simp [stepCost]
  rw [Finset.sum_congr rfl step, Finset.sum_add_distrib, depth_factorial hN,
    Finset.sum_const, Finset.card_range, smul_eq_mul]

/-- Along a marked centered-power orbit the two indices contribute
separately. At fixed chart index the gain is t. Moving the chart by b
contributes another 3b, independently of the precision of the flank. -/
theorem orbit_cost {z : ℕ} (hodd : Odd p) (hz : 1 < z) (hmark : p ∣ z ^ 2 - 1)
    (a b t : ℕ) :
    stepCost p d (a + b) (↑((z ^ (p ^ t)) ^ 2 - 1 : ℕ)) =
      stepCost p d a (↑(z ^ 2 - 1 : ℕ)) + t + 3 * b := by
  simp only [stepCost, offsetOrder, orbit_depth hodd hz hmark, Nat.mul_add]
  omega

end CompactCost

end Core.PrimePowerSubdivision
