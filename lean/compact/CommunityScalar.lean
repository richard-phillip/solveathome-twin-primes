import New.Congruences.Lifting.SidePoints

/-!
# A fixed linear encoding of both flanks loses the gap-two input

This test uses the actual initial and target submodules. At an odd prime
the difference of the flank multipliers is a unit. Profiles and the map
are fixed while testing the integer. Tests with moving profiles are outside
the equivalence below.
-/

namespace New.Lift.KummerChart.PairingSide

open Period

/-- The input m and m+2 cannot encode selectivity in a single fixed
submodule by taking multiples of a single vector. -/
theorem both_multiples_iff {p : ℕ} [hp : Fact p.Prime] (ho : Odd p)
    {V : Type*} [AddCommGroup V] [Module ℤ_[p] V] (U : Submodule ℤ_[p] V)
    (x : V) (m : ℕ) :
    m • x ∈ U ∧ (m + 2) • x ∈ U ↔ x ∈ U := by
  constructor
  · rintro ⟨h, h'⟩
    have h2 : (2 : ℕ) • x ∈ U := by
      simpa only [add_smul, add_sub_cancel_left] using U.sub_mem h' h
    have hcop : p.Coprime 2 := by
      rw [Nat.Prime.coprime_iff_not_dvd hp.out]
      intro hd
      obtain ⟨r, hr⟩ := ho
      have := hp.out.two_le
      have := Nat.le_of_dvd (by decide : 0 < 2) hd
      omega
    have hu : IsUnit (↑(2 : ℕ) : ℤ_[p]) :=
      PadicInt.isUnit_iff.mpr (PadicInt.norm_natCast_eq_one_iff.mpr hcop)
    obtain ⟨w, hw⟩ := hu
    have hwx : (w : ℤ_[p]) • x ∈ U := by
      rw [hw, Nat.cast_ofNat, two_smul]
      rwa [two_smul] at h2
    have cancel := U.smul_mem ((w⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) hwx
    simpa only [← mul_smul, Units.inv_mul, one_smul] using cancel
  · intro hx
    exact ⟨U.toAddSubmonoid.nsmul_mem hx _, U.toAddSubmonoid.nsmul_mem hx _⟩

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- Even after applying the same additive operator, membership at both
flanks is exactly the test at the original vector. -/
theorem fixed_profile_iff (ho : Odd p) (i : k.Letter) (o : ℕ → ℤ → ℤ)
    (A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc) (x : S.extensionLattice.kisinLoc) (m : ℕ) :
    A (m • x) ∈ S.deepElements i o ∧ A ((m + 2) • x) ∈ S.deepElements i o ↔
      A x ∈ S.deepElements i o := by
  rw [map_nsmul, map_nsmul]
  exact both_multiples_iff ho (S.deepElements i o) (A x) m

end New.Lift.KummerChart.PairingSide
