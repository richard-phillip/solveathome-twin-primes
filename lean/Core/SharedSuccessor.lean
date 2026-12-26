import Core.SharedDegree
import Mathlib.Data.Nat.ChineseRemainder

/-!
# One interval including the unmarked primes

The product degree prices the first jump at every tested prime. At a prime
with zero marked depth its successor may nevertheless have positive cost
above baseline. One extra precision digit chooses both residues at once.
-/

namespace Core.PrimePowerSubdivision

/-- One more digit fixes the valuation exactly, including at depth zero.
At an odd prime the successor has residue 1 or 2. -/
theorem exact_pair_of_digit {p n t : ℕ} [hp : Fact p.Prime] (ho : 2 < p)
    (h : n ≡ p ^ t [MOD p ^ (t + 1)]) :
    0 < n ∧ offsetOrder p n = t ∧ padicValInt p ((n : ℤ) + 1) = 0 := by
  have low : p ^ t ∣ n :=
    Nat.modEq_zero_iff_dvd.mp ((h.of_dvd (pow_dvd_pow p (Nat.le_succ t))).trans
      (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)))
  have high : ¬ p ^ (t + 1) ∣ n := by
    intro hd
    have bad := Nat.modEq_zero_iff_dvd.mp (h.symm.trans (Nat.modEq_zero_iff_dvd.mpr hd))
    exact Nat.not_dvd_of_pos_of_lt (pow_pos hp.out.pos t)
      (pow_lt_pow_right₀ hp.out.one_lt (Nat.lt_succ_self _)) bad
  have hn : n ≠ 0 := fun e ↦ high (e.symm ▸ dvd_zero _)
  refine ⟨Nat.pos_of_ne_zero hn, ?_, ?_⟩
  · have a := (padicValInt_dvd_iff (p := p) t (n : ℤ)).mp (by exact_mod_cast low)
    have b := mt (padicValInt_dvd_iff (p := p) (t + 1) (n : ℤ)).mpr (by exact_mod_cast high)
    unfold offsetOrder
    omega
  · apply padicValInt.eq_zero_of_not_dvd
    intro hd
    have hnat : p ∣ n + 1 := by exact_mod_cast hd
    have hres := (h.of_dvd (dvd_pow_self p (Nat.succ_ne_zero t))).add_right 1
    have bad := Nat.modEq_zero_iff_dvd.mp (hres.symm.trans (Nat.modEq_zero_iff_dvd.mpr hnat))
    by_cases ht : t = 0
    · rw [ht, pow_zero] at bad
      exact Nat.not_dvd_of_pos_of_lt (by decide) ho bad
    · have one := Nat.dvd_sub bad (dvd_pow_self p ht)
      rw [Nat.add_sub_cancel_left] at one
      exact hp.out.ne_one (Nat.dvd_one.mp one)

/-- For every finite set of odd primes encode any depth function in a
single positive starting degree. Every successor charge is the baseline.
The residue choice is finite and supplies no bound on the arithmetic count. -/
theorem common_pair_degree (P : Finset ℕ) (pr : ∀ p ∈ P, Nat.Prime p)
    (odd : ∀ p ∈ P, 2 < p) (f : ℕ → ℕ) (extra : ℕ) :
    ∃ n : ℕ, 0 < n ∧ n ≤ (∏ p ∈ P, p ^ (f p + 1 + extra)) ∧ ∀ p ∈ P,
      offsetOrder p n = f p ∧ padicValInt p ((n : ℤ) + 1) = 0 ∧
        n ≡ p ^ f p [MOD p ^ (f p + 1 + extra)] := by
  by_cases empty : P = ∅
  · subst P
    exact ⟨1, by decide, by simp, by simp⟩
  let s := fun p ↦ p ^ (f p + 1 + extra)
  have nz : ∀ p ∈ P, s p ≠ 0 := fun p hp ↦ pow_ne_zero _ (pr p hp).ne_zero
  have co : Set.Pairwise (↑P : Set ℕ) (fun p q ↦ Nat.Coprime (s p) (s q)) := by
    intro p hp q hq ne
    exact Nat.coprime_pow_primes _ _ (pr p hp) (pr q hq) ne
  let w := Nat.chineseRemainderOfFinset (fun p ↦ p ^ f p) s P nz co
  let n := w.val
  have bound : n < ∏ p ∈ P, s p :=
    Nat.chineseRemainderOfFinset_lt_prod (fun p ↦ p ^ f p) s nz co
  have each : ∀ p ∈ P, 0 < n ∧ offsetOrder p n = f p ∧ padicValInt p ((n : ℤ) + 1) = 0 := by
    intro p hp
    letI : Fact p.Prime := ⟨pr p hp⟩
    exact exact_pair_of_digit (odd p hp)
      ((w.property p hp).of_dvd (pow_dvd_pow p (Nat.le_add_right _ extra)))
  obtain ⟨p, hp⟩ := Finset.nonempty_iff_ne_empty.mpr empty
  exact ⟨n, (each p hp).1, bound.le, fun q hq ↦ ⟨(each q hq).2.1, (each q hq).2.2, w.property q hq⟩⟩

end Core.PrimePowerSubdivision
