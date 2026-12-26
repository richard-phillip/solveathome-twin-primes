import Core.DualOffset
import Mathlib.RingTheory.PowerSeries.Order
import Mathlib.RingTheory.Polynomial.Pochhammer
import Mathlib.Algebra.Polynomial.Roots

/-!
# Can one completed wave generate arbitrarily late clean waves?

The dual coordinate is Z. Its square encodes the offset, and multiplication
commutes with that offset. Work in the forward sector (natural exponents).
"Clean" requires every nonzero coefficient of the output to be a completed
pair. Times at which an output is clean can be as sparse as desired.

This file treats repeated multiplication by one scalar, with no projection
between steps. It does not model a change of chart or a moving mask.
-/

namespace Core.DualReturn

open PowerSeries Finset

variable {K : Type*} [Field K] [CharZero K]

/-- Initial signal X^m F and step X^u (1 + X^d A), in leading-coefficient
normalization. The front moves by u at every step. -/
noncomputable def packet (F A : K⟦X⟧) (m u d t : ℕ) : K⟦X⟧ :=
  X ^ (m + t * u) * (F * (X ^ d * A + 1) ^ t)

def clean (P : K⟦X⟧) : Prop :=
  ∀ n : ℕ, coeff n P ≠ 0 → Nat.Prime n ∧ Nat.Prime (n + 2)

private noncomputable def term (F A : K⟦X⟧) (d j i : ℕ) : Polynomial K :=
  descPochhammer K i * Polynomial.C
    (coeff (j * d) (F * (X ^ d * A) ^ i) / (i.factorial : K))

/-- Output at a fixed offset from the moving front is polynomial in time. -/
noncomputable def response (F A : K⟦X⟧) (d j : ℕ) : Polynomial K :=
  ∑ i ∈ range (j + 1), term F A d j i

theorem response_eval (F A : K⟦X⟧) (m u d j t : ℕ) (hd : 0 < d) :
    coeff (m + t * u + j * d) (packet F A m u d t) = (response F A d j).eval (t : K) := by
  have trunc (i : ℕ) (hi : j < i) : coeff (j * d) (F * (X ^ d * A) ^ i) = 0 := by
    rw [mul_pow, ← pow_mul, mul_left_comm, coeff_X_pow_mul', if_neg]
    exact not_le.mpr (by rw [Nat.mul_comm d i]; exact Nat.mul_lt_mul_of_pos_right hi hd)
  unfold packet response
  rw [Nat.add_comm (m + t * u), coeff_X_pow_mul, add_pow, Finset.mul_sum, map_sum,
    Polynomial.eval_finsetSum]
  let g (i : ℕ) := coeff (j * d) (F * (X ^ d * A) ^ i) * (t.choose i : K)
  calc
    _ = ∑ i ∈ range (t + 1), g i := by
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [one_pow, mul_one, ← mul_assoc, ← map_natCast (PowerSeries.C (R := K)),
        coeff_mul_C]
    _ = ∑ i ∈ range (j + 1), g i := by
      rcases le_total t j with le | le
      · apply Finset.sum_subset (range_mono (Nat.succ_le_succ le))
        intro i _ h
        have hti : t < i := by simp only [mem_range] at h; omega
        simp [g, Nat.choose_eq_zero_of_lt hti]
      · symm
        apply Finset.sum_subset (range_mono (Nat.succ_le_succ le))
        intro i _ h
        have hji : j < i := by simp only [mem_range] at h; omega
        simp [g, trunc i hji]
    _ = _ := by
      apply Finset.sum_congr rfl
      intro i _
      rw [term, Polynomial.eval_mul, Polynomial.eval_C]
      unfold g
      rw [Nat.cast_choose_eq_descPochhammer_div]
      simp only [div_eq_mul_inv]
      ac_rfl

theorem response_degree {F A : K⟦X⟧} (hF : constantCoeff F ≠ 0)
    (hA : constantCoeff A ≠ 0) (d j : ℕ) : (response F A d (j + 1)).natDegree = j + 1 := by
  have top : coeff ((j + 1) * d) (F * (X ^ d * A) ^ (j + 1)) ≠ 0 := by
    rw [mul_pow, ← pow_mul, mul_left_comm, Nat.mul_comm d (j + 1),
        coeff_X_pow_mul', if_pos (le_refl _), Nat.sub_self, coeff_zero_eq_constantCoeff_apply,
        map_mul, map_pow]
    exact mul_ne_zero hF (pow_ne_zero _ hA)
  have high : (term F A d (j + 1) (j + 1)).natDegree = j + 1 := by
    have fac : ((j + 1).factorial : K) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _)
    rw [term, Polynomial.natDegree_mul_C (div_ne_zero top fac),
      descPochhammer_natDegree]
  unfold response
  rw [Finset.sum_range_succ]
  refine (Polynomial.natDegree_add_eq_right_of_natDegree_lt ?_).trans high
  rw [high]
  apply Nat.lt_succ_of_le
  apply Polynomial.natDegree_sum_le_of_forall_le
  intro i hi
  unfold term
  refine (Polynomial.natDegree_mul_le).trans ?_
  rw [descPochhammer_natDegree, Polynomial.natDegree_C, Nat.add_zero]
  exact Nat.le_of_lt_succ (mem_range.mp hi)

/-- A whole fixed family of side frequencies survives all late iterations,
even if the later coefficients of both series have arbitrary signs. -/
theorem side_frequencies {F A : K⟦X⟧} (hF : constantCoeff F ≠ 0)
    (hA : constantCoeff A ≠ 0) {d : ℕ} (hd : 0 < d) (m u len : ℕ) :
    ∃ T : ℕ, ∀ t ≥ T, ∀ j : ℕ, j < len →
      coeff (m + t * u + (j + 1) * d) (packet F A m u d t) ≠ 0 := by
  induction len with
  | zero => exact ⟨0, fun _ _ _ h ↦ by omega⟩
  | succ len ih =>
    obtain ⟨T, hT⟩ := ih
    let P := response F A d (len + 1)
    have hP : P ≠ 0 := by
      intro zero
      have top : P.natDegree = len + 1 := response_degree hF hA d len
      rw [zero, Polynomial.natDegree_zero] at top
      omega
    have fin : {n : ℕ | P.IsRoot (n : K)}.Finite :=
      (Polynomial.finite_setOf_isRoot hP).preimage (Nat.cast_injective (R := K)).injOn
    obtain ⟨L, hL⟩ := fin.bddAbove
    refine ⟨T + L + 1, ?_⟩
    intro t ht j hj
    rcases Nat.lt_or_eq_of_le (Nat.lt_succ_iff.mp hj) with small | equal
    · exact hT t (by omega) j small
    · subst j
      rw [response_eval F A m u d (len + 1) t hd]
      intro zero
      have := hL (show t ∈ {n : ℕ | P.IsRoot (n : K)} from zero)
      omega

/-- A progression of length d+1 starting one displacement above b always
contains a strict multiple of d+1. This modulus need not be prime. -/
theorem forced_composite {b d : ℕ} (hb : 2 ≤ b) (hd : 0 < d) :
    ∃ j : ℕ, j < d + 1 ∧ ¬ Nat.Prime (b + (j + 1) * d) := by
  let j := (b - 1) % (d + 1)
  have small : j < d + 1 := Nat.mod_lt _ (by omega)
  have red : (b - 1) ≡ j [MOD d + 1] := by
    show (b - 1) % (d + 1) = j % (d + 1)
    exact (Nat.mod_eq_of_lt small).symm
  have div : d + 1 ∣ b + (j + 1) * d := by
    have eq := red.add_right 1
    rw [Nat.sub_add_cancel (by omega : 1 ≤ b)] at eq
    apply Nat.modEq_zero_iff_dvd.mp
    apply (eq.add_right ((j + 1) * d)).trans
    apply Nat.modEq_zero_iff_dvd.mpr
    exact ⟨j + 1, by ring⟩
  refine ⟨j, small, Nat.not_prime_of_dvd_of_lt div (by omega) ?_⟩
  have le := Nat.le_mul_of_pos_left d (by omega : 0 < j + 1)
  omega

/-- One fixed, branching scalar multiplier cannot give a pure completed
return at arbitrarily late times. The conclusion permits an arbitrary
nonzero seed at the front and requires no restriction on the visit times. -/
theorem stationary_obstruction {F A : K⟦X⟧} (hF : constantCoeff F ≠ 0)
    (hA : constantCoeff A ≠ 0) {m d : ℕ} (hm : 2 ≤ m) (hd : 0 < d) (u : ℕ) :
    ∃ T : ℕ, ∀ t ≥ T, ∃ n : ℕ, coeff n (packet F A m u d t) ≠ 0 ∧ ¬ Nat.Prime n := by
  obtain ⟨T, hits⟩ := side_frequencies hF hA hd m u (d + 1)
  refine ⟨T, fun t ht ↦ ?_⟩
  obtain ⟨j, hj, bad⟩ := forced_composite (b := m + t * u) (by omega) hd
  exact ⟨_, hits t ht j hj, bad⟩

theorem no_late_clean_powers {F A : K⟦X⟧} (hF : constantCoeff F ≠ 0)
    (hA : constantCoeff A ≠ 0) {m d : ℕ} (hm : 2 ≤ m) (hd : 0 < d) (u : ℕ) :
    ¬ Core.DualOffset.returns (fun t ↦ clean (packet F A m u d t)) := by
  obtain ⟨T, hT⟩ := stationary_obstruction hF hA hm hd u
  intro recur
  obtain ⟨t, ht, pure⟩ := recur T
  obtain ⟨n, hn, bad⟩ := hT t ht.le
  exact bad (pure n hn).1

end Core.DualReturn
