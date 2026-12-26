import Core.OrbitTone

/-!
# Persistent identification of one time on the dual

The input port has two angular coordinates. At the observation port
feed its response back to a marked clock. The same repeated-root
generator turns a single isolated lower time into a harmonic that is
visible at every finer subdivision. Refinement of a fixed word and
launch of new words are separate operations.
-/

namespace Core.JetWitness

open Polynomial Finset Core.OffsetJet Core.JetAngle Core.OrbitTone Core.RootRing Core.JetTransport

noncomputable section

variable {R : Type*} [Field R] {z : R} {k : ℕ}

theorem undo (f : ℕ → Bit) (k : ℕ) :
    (response f k).comp (rotor Bit) = listen f k := by
  have twice : (rotor Bit).comp (rotor Bit) = X := by
    have ch : (1 : Tape) + 1 = 0 := by
      rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := Tape) (n := 2), CharP.cast_eq_zero _ 2]
    rw [rotor, add_comp, one_comp, X_comp, ← add_assoc, ch, zero_add]
  rw [translated, comp_assoc, twice, comp_X]

theorem single_site (f : ℕ → Bit) (k m : ℕ) :
    response f k = tag 2 m ↔ listen f k = X ^ m := by
  constructor
  · intro eq
    rw [← undo, eq, tag, pow_comp]
    have ch : (1 : Tape) + 1 = 0 := by
      rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := Tape) (n := 2), CharP.cast_eq_zero _ 2]
    rw [rotor, add_comp, one_comp, X_comp, ← add_assoc, ch, zero_add]
  · intro eq
    rw [translated, eq, pow_comp, X_comp, tag]

theorem location {g : Tape} :
    (∃ m : ℕ, g = X ^ m) ↔ ∃! m : ℕ, g.coeff m ≠ 0 := by
  constructor
  · rintro ⟨m, rfl⟩
    refine ⟨m, by simp, fun j hj ↦ ?_⟩
    by_contra ne
    exact hj (by simp [coeff_X_pow, ne])
  · rintro ⟨m, hm, unique⟩
    refine ⟨m, ?_⟩
    have one : ∀ b : Bit, b ≠ 0 → b = 1 := by decide
    ext j
    by_cases eq : j = m
    · rw [eq, coeff_X_pow_self, one _ hm]
    · rw [coeff_X_pow, if_neg eq]
      exact by_contra (fun hit ↦ eq (unique j hit))

theorem room (f : ℕ → Bit) (k : ℕ) :
    (response f k).natDegree < 2 ^ k := by
  have pos : 0 < 2 ^ k := by positivity
  rw [same_order, show (listen f k).natDegree < 2 ^ k ↔
    (listen f k).natDegree ≤ 2 ^ k - 1 by omega, natDegree_le_iff_coeff_eq_zero]
  intro j high
  unfold listen
  rw [Core.OffsetJet.expand]
  simp only [finsetSum_coeff]
  refine sum_eq_zero fun a ha ↦ sum_eq_zero fun b hb ↦ ?_
  have low := mem_range.mp ha
  have highmem := mem_range.mp hb
  by_cases wide : 2 ≤ 2 ^ k
  · rw [tap_value rfl wide low highmem]
    split
    · rw [mul_one, mul_right_comm, ← map_mul, coeff_C_mul_X_pow, if_neg (by omega)]
    · simp
  · have sz : 2 ^ k = 1 := by omega
    have aa : a = 0 := by omega
    have bb : b = 0 := by omega
    rw [show tap (R := Tape) (2 ^ k) a b = 1 by
          rw [sz, aa, bb]; simp [tap, rotor, sq, coeff_mul]]
    rw [mul_one, mul_right_comm, ← map_mul, coeff_C_mul_X_pow, if_neg (by omega)]

/-- A nonzero resolved tone separates a single output, even in a
signal with arbitrary cancellations at the ordinary root. -/
theorem exactly_one (hz : IsPrimitiveRoot z (2 ^ (k + 1))) (f : ℕ → Bit) :
    first z (response f (k + 1)) (k + 1) ≠ 0 ↔
      ∃! j : ℕ, (listen f (k + 1)).coeff j ≠ 0 := by
  rw [resolved hz _ (room _ _), ← location]
  exact exists_congr (single_site f (k + 1))

theorem fixed_response (hz : IsPrimitiveRoot z (2 ^ (k + 1)))
    {f : ℕ → Bit} (live : first z (response f (k + 1)) (k + 1) ≠ 0) :
    ∃ m : ℕ, m < 2 ^ (k + 1) ∧
      ∀ j : ℕ, ∀ ξ : R, IsPrimitiveRoot ξ (2 ^ (j + 1)) →
        ξ ^ m * first ξ (response f (k + 1)) (j + 1) = ξ ^ 2 := by
  obtain ⟨m, eq⟩ := (resolved hz _ (room _ _)).mp live
  have bound := room f (k + 1)
  rw [eq, tag, natDegree_pow, rotor, add_comm (1 : Bit[X]) X, ← C_1,
    natDegree_X_add_C, mul_one] at bound
  refine ⟨m, bound, fun j ξ root ↦ ?_⟩
  rw [eq, phase_law root]

theorem one_completed (hz : IsPrimitiveRoot z (2 ^ (k + 1)))
    {s T : ℕ} (past : T < s) (two : 2 ≤ T) (cut : (s + 2 ^ (k + 1)).sqrt ≤ T) :
    first z (Core.PhaseJet.event s T (k + 1)) (k + 1) ≠ 0 ↔
      ∃! m : ℕ, 2 ≤ m ∧ m + 2 < 2 ^ (k + 1) ∧ Nat.Prime (s + m) ∧ Nat.Prime (s + m + 2) := by
  rw [Core.PhaseJet.event, exactly_one hz]
  simp only [Core.PhaseJet.ray past two (Nat.succ_pos k) cut]

/-- The mark at 11 cancels the mark at 3 through eight digits.
Their residual is invisible at that order. They separate at sixteen. -/
def threePulses : Tape := tag 2 3 + tag 2 5 + tag 2 11

theorem hidden (z : R) : first z threePulses 3 = first z (tag 2 5) 3 := by
  apply same_reading
  have common := (agreement (p := 2) 11 3 3).mpr (by decide)
  have two : (1 : Tape) + 1 = 0 := by
    rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := Tape) (n := 2), CharP.cast_eq_zero _ 2]
  rw [agree, threePulses, show tag 2 3 + tag 2 5 + tag 2 11 - tag 2 5 =
      tag 2 11 - tag 2 3 by
        have dz : tag 2 3 + tag 2 3 = 0 := by
          simpa only [add_mul, one_mul, zero_mul] using
            congrArg (fun r : Tape ↦ r * tag 2 3) two
        linear_combination dz]
  exact common

theorem three_on_tape : response speaker 4 = threePulses := by
  have eq : listen speaker 4 = X ^ 3 + X ^ 5 + X ^ 11 := by
    ext j
    rw [digit speaker (by unfold speaker; decide) (by unfold speaker; decide) (by decide)]
    by_cases t : j < 16
    · interval_cases j <;> norm_num [speaker, coeff_X_pow]
    · rw [if_neg (by omega : ¬ j + 2 < 2 ^ 4)]
      simp [coeff_X_pow, show j ≠ 3 by omega, show j ≠ 5 by omega, show j ≠ 11 by omega]
  rw [translated, eq]
  simp [threePulses, tag, pow_comp]

theorem silent_at_resolution (hz : IsPrimitiveRoot z (2 ^ (3 + 1))) :
    first z threePulses 4 = 0 := by
  rw [← three_on_tape, ← not_ne_iff, exactly_one hz]
  intro onlyOne
  obtain ⟨a, _, unique⟩ := onlyOne
  have three := unique 3 ((decoded (by decide : 0 < 3 + 1) 3).mpr (by decide))
  have five := unique 5 ((decoded (by decide : 0 < 3 + 1) 5).mpr (by decide))
  omega

/-- Refining one successful phase and subsequently enlarging the
underlying signal have different quantifiers. -/
theorem one_then_silent (hz : IsPrimitiveRoot z (2 ^ 3)) {ξ : R}
    (hξ : IsPrimitiveRoot ξ (2 ^ 4)) :
    first z (response speaker 4) 3 ≠ 0 ∧ first ξ (response speaker 4) 4 = 0 := by
  rw [three_on_tape, hidden]
  refine ⟨?_, silent_at_resolution hξ⟩
  have small : (tag 2 5).natDegree < 2 ^ (2 + 1) := by
    rw [tag, rotor, add_comm (1 : Bit[X]) X, ← C_1,
      natDegree_pow, natDegree_X_add_C, mul_one]
    decide
  exact (resolved (k := 2) hz _ small).mpr ⟨5,rfl⟩

end
end Core.JetWitness
