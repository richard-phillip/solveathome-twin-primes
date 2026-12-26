import Core.LocalPair

#print axioms Core.PrimePowerSubdivision.pair_input_dvd
#print axioms Core.PrimePowerSubdivision.successor_unit
#print axioms Core.PrimePowerSubdivision.localPair_covers
#print axioms Core.PrimePowerSubdivision.localPair_cost

open Core.PrimePowerSubdivision

-- A shared input with a composite upper flank passes both price tests.
-- At 3 and 5 the two active degrees differ although the height cap is common.
example (d a : ℕ) :
    (∑ q ∈ localPair 3 a 13, stepCost 3 d q.1 q.2) =
      1 + 2 * stepCost 3 d a 0 ∧
    (∑ q ∈ localPair 5 a 13, stepCost 5 d q.1 q.2) =
      1 + 2 * stepCost 5 d a 0 ∧ ¬ Nat.Prime (13 + 2) := by
  let _ : Fact (Nat.Prime 3) := ⟨by decide⟩
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have val3 : padicValInt 3 (twinExponent 3 13) = 1 := by
    rw [show twinExponent 3 13 = 120 by decide]
    have h₁ := (padicValInt_dvd_iff (p := 3) 1 (120 : ℤ)).mp (by decide)
    have h₂ := mt (padicValInt_dvd_iff (p := 3) 2 (120 : ℤ)).mpr (by decide)
    have ne : (120 : ℤ) ≠ 0 := by decide
    omega
  have val5 : padicValInt 5 (twinExponent 5 13) = 1 := by
    rw [show twinExponent 5 13 = 80 by decide]
    have h₁ := (padicValInt_dvd_iff (p := 5) 1 (80 : ℤ)).mp (by decide)
    have h₂ := mt (padicValInt_dvd_iff (p := 5) 2 (80 : ℤ)).mpr (by decide)
    have ne : (80 : ℤ) ≠ 0 := by decide
    omega
  rw [localPair_cost (p := 3) (K := 2) d a (by decide) (by decide) (by decide) (by decide),
    localPair_cost (p := 5) (K := 2) d a (by decide) (by decide) (by decide) (by decide),
    twinDepth_eq (p := 3) (by decide) (by decide) (by decide), val3,
    twinDepth_eq (p := 5) (by decide) (by decide) (by decide), val5]
  exact ⟨rfl, rfl, by decide⟩
