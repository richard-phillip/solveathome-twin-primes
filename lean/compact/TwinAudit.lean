import Core.TwinDepth

open Core.PrimePowerSubdivision

#print axioms Core.PrimePowerSubdivision.twinExponent_ne
#print axioms Core.PrimePowerSubdivision.at_most_one
#print axioms Core.PrimePowerSubdivision.twinDepth_eq
#print axioms Core.PrimePowerSubdivision.twin_cost
#print axioms Core.PrimePowerSubdivision.transport_twin_step
#print axioms Core.PrimePowerSubdivision.twinExponent_center
#print axioms Core.PrimePowerSubdivision.orbit_twin_depth
#print axioms Core.PrimePowerSubdivision.twin_telescope
#print axioms Core.PrimePowerSubdivision.telescope_cost
#print axioms Core.PrimePowerSubdivision.transport_orbit_step

#print axioms Core.PrimePowerSubdivision.prec_of_height

-- At 2 both flanks can be marked. The single-cap formula would lose a digit.
example : twinDepth 2 1 4 = 2 ∧ min 1 (padicValInt 2 (twinExponent 2 4)) ≠ 2 := by
  let _ : Fact (Nat.Prime 2) := ⟨by decide⟩
  have h (m : ℕ) (hd : 2 ∣ m) : markedDepth 2 1 m = 1 := by
    have hm : marked 2 0 m := by
      refine ⟨hd, Or.inr ?_⟩
      simp only [pow_one, zero_add]
      exact (Nat.modEq_zero_iff_dvd.mpr hd).trans
        (Nat.modEq_zero_iff_dvd.mpr (dvd_refl 2)).symm
    simp only [markedDepth, Finset.range_one, Finset.sum_singleton, hm, ↓reduceIte]
  constructor
  · rw [twinDepth, h 4 (by decide), h (4 + 2) (by decide)]
  · omega

-- At m = p the depth survives even though the exponent is zero.
example {p : ℕ} [Fact p.Prime] (K : ℕ) :
    K ≤ twinDepth p K p ∧ twinExponent p p = 0 := by
  simp [twinDepth, depth_eq, twinExponent]

-- p = 5, z = 24: the initial product is 575. A cap of 3 sees only
-- one of two orbit gains, while the actual valuation increases to 4.
example : twinDepth 5 3 (5 + (24 ^ (5 ^ 2) - 1)) -
    twinDepth 5 3 (5 + (24 - 1)) = 1 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  rw [twin_telescope (by decide) (by decide) (by decide)]
  simp only [offsetOrder, padicValInt.of_nat]
  have hlo := (padicValNat_dvd_iff_le (p := 5) (n := 2)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mp (by decide)
  have hhi := mt (padicValNat_dvd_iff_le (p := 5) (n := 3)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mpr (by decide)
  omega
#print axioms Core.PrimePowerSubdivision.twin_depth_window
#print axioms Core.PrimePowerSubdivision.twin_cost_window
#print axioms Core.PrimePowerSubdivision.orbit_degree_gap
#print axioms Core.PrimePowerSubdivision.strip_cost
