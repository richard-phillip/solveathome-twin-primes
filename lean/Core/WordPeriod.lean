import Core.ColdControl

/-!
# What one-way comparison of a late rotating word preserves

Use the whole native chart at a common time. The later word need
only be lit whenever the earlier one is lit. The two tests at a
marked row are consequences of the comparison, not a new source.
-/
namespace Core.WordPeriod

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.UnaryRotor Core.SingleSweep
open scoped Classical

/-- An implication, after any amount of discarded history. -/
def passes (R : ℕ → Prop) (a b T : ℕ) : Prop :=
  ∀ t > T, R (a+t) → R (b+t)

/-- One period representative for the relative motion. -/
theorem step {R : ℕ → Prop} {M a b T : ℕ} (pos : 0<M)
    (period : ∀ s t, s ≡ t [MOD M] → R s → R t)
    (tail : passes R a b T) :
    ∃ d, a+d ≡ b [MOD M] ∧ ∀ s, R s → R (s+d) := by
  let A := M*(T+a+1)
  have large : T+a < A := Nat.lt_of_lt_of_le (Nat.lt_succ_self _)
    (Nat.le_mul_of_pos_left _ pos)
  have rest : A ≡ 0 [MOD M] := Nat.modEq_zero_iff_dvd.mpr (dvd_mul_right _ _)
  refine ⟨A-a+b,?_,?_⟩
  · rw [show a+(A-a+b)=A+b by omega]
    simpa using rest.add_right b
  · intro s hot
    have early : a+(A-a+s) ≡ s [MOD M] := by
      rw [show a+(A-a+s)=A+s by omega]
      simpa using rest.add_right s
    have lit := tail (A-a+s) (by omega) (period _ _ early.symm hot)
    rwa [show s+(A-a+b)=b+(A-a+s) by omega]

/-- No inversion of a unit or independent choice of upper contact.
A p-fold step first forces p-divisibility. One step now forces the
entire contact. Only preservation at this row and its iterates is used. -/
theorem track {R : ℕ → Prop} {p k s d : ℕ} (hp : Nat.Prime p)
    (test : ∀ v, R v → localFlank p (k+1) v)
    (contact : s ≡ p [MOD p^(k+2)]) (lit : R s)
    (next : ∀ v, R v → R (v+d)) : p^(k+2) ∣ d := by
  have each (j : ℕ) : R (s+d*j) := by
    induction j with
    | zero => simpa using lit
    | succ j ih => rw [Nat.mul_succ,←Nat.add_assoc];exact next _ ih
  have multiple (j : ℕ) (h : p ∣ d*j) : p^(k+2) ∣ d*j := by
    have base := (contact.dvd_iff (dvd_pow_self p (by omega : k+2≠0))).mpr (dvd_refl _)
    have on := test _ (each j)
    have self := on.resolve_left (not_not.mpr (dvd_add base h))
    have full : s+d*j ≡ s+0 [MOD p^(k+2)] := by
      rw [Nat.add_zero]
      exact self.trans contact.symm
    exact Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_left_cancel' s full)
  have times := multiple p (dvd_mul_left _ _)
  rw [pow_succ] at times
  have once : p ∣ d := (dvd_pow_self p (by omega : k+1≠0)).trans
    ((Nat.mul_dvd_mul_iff_right hp.pos).mp times)
  simpa using multiple 1 (by simpa using once)

theorem flankChange {p k u v : ℕ} (h : u ≡ v [MOD p^(k+1)]) :
    localFlank p k u ↔ localFlank p k v := by
  unfold localFlank
  rw [h.dvd_iff (dvd_pow_self p (by omega : k + 1 ≠ 0))]
  exact or_congr_right ⟨h.symm.trans,h.trans⟩

theorem firstDigit (p v : ℕ) : localFlank p 0 v := by
  by_cases h : p ∣ v
  · right
    rw [pow_one]
    exact (Nat.modEq_zero_iff_dvd.mpr h).trans (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)).symm
  exact Or.inl h

/-- At p itself the lower port claims its original name. No condition
on the ordinary integer p+2 beyond its being a p-unit is needed. -/
theorem oddContact (M p j : ℕ) (pos : 0<M) (hp : Nat.Prime p) (odd : p≠2)
    (div : p^j ∣ M) : ∃ s, gate M s ∧ s ≡ p [MOD p^j] := by
  let z := splice p hp backwardUnit (ofNat p)
  have live : compatiblePair z := by
    intro q k hq
    by_cases e : p=q
    · subst q
      unfold z
      rw [atPrime,
        ofNat_val _ _ (pow_pos hp.pos _)]
      have name := Nat.mod_modEq p (p^(k+1))
      have miss : ¬ p ∣ p+2 := fun h => odd
        ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
          ((Nat.dvd_add_right (dvd_refl p)).mp h))
      exact ⟨Or.inr name,Or.inl (mt ((name.add_right 2).dvd_iff
        (dvd_pow_self p (by omega : k+1≠0))).mp miss)⟩
    · have free := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr e)
      unfold z
      rw [offPrime p hp backwardUnit _ _ (pow_pos hq.pos _) (fun hd => free (hp.dvd_of_dvd_pow hd))]
      exact backward_passes q k hq
  refine ⟨z.val M,nativeProjects _ live _ pos,?_⟩
  have eq := z.reduce _ M (pow_pos hp.pos j) pos div
  unfold z at eq
  rwa [atPrime,ofNat_val _ _ (pow_pos hp.pos j)] at eq

end Core.WordPeriod
