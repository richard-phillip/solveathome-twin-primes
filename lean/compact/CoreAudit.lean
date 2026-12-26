import Core.MarkedDepth

open Core.PrimePowerSubdivision

#print axioms Core.PrimePowerSubdivision.marked_iff
#print axioms Core.PrimePowerSubdivision.depth_eq
#print axioms Core.PrimePowerSubdivision.depth_offset
#print axioms Core.PrimePowerSubdivision.depth_factorial
#print axioms Core.PrimePowerSubdivision.orbit_depth

#print axioms Core.PrimePowerSubdivision.markedDepth_eq_cost
#print axioms Core.PrimePowerSubdivision.transport_depth_step
#print axioms Core.PrimePowerSubdivision.interval_cost
#print axioms Core.PrimePowerSubdivision.orbit_cost

-- The self-factor survives all K tests.
example {p : ℕ} [Fact p.Prime] (K : ℕ) : markedDepth p K p = K := by
  simp [depth_eq]

-- A proper multiple agrees through two precisions and fails at the third.
example : markedDepth 5 3 30 = 2 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have h : padicValInt 5 ((30 : ℤ) - 5) = 2 := by
    have hlo := (padicValInt_dvd_iff (p := 5) 2 ((30 : ℤ) - 5)).mp (by decide)
    have hhi := mt (padicValInt_dvd_iff (p := 5) 3 ((30 : ℤ) - 5)).mpr (by decide)
    have hne : (30 : ℤ) - 5 ≠ 0 := by decide
    omega
  rw [depth_eq]
  rw [show (↑(30 : ℕ) : ℤ) - ↑(5 : ℕ) = (30 : ℤ) - 5 by decide, h]
  decide

-- At p = 5 the orbit begins at 24, so 24² - 1 = 575 has valuation two.
example : offsetOrder 5 ((24 ^ (5 ^ 2)) ^ 2 - 1) = 4 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  rw [orbit_depth (by decide) (by decide) (by decide)]
  simp only [offsetOrder, padicValInt.of_nat]
  have hlo := (padicValNat_dvd_iff_le (p := 5) (n := 2)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mp (by decide)
  have hhi := mt (padicValNat_dvd_iff_le (p := 5) (n := 3)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mpr (by decide)
  omega
