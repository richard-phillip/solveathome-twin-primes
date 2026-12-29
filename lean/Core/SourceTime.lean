import Core.ShallowLoss

/-!
# The source word before and after a proposed calibration

There is just one branch y at the clock origin. Its proposed launch
point is advance y n. No predecessor depends on a modulus.
-/
namespace Core.SourceTime

open Core.ForwardPhase Core.SingleScar Core.PostCutControl Core.EchoTest
open Core.PrimePowerSubdivision Core.PhaseLock Core.AngularLimits

/-- Only arbitrarily late ordinary lower primes with dead translate are
used, well clear of the disputed source turn. -/
def tailOn (y : Branch) (N : ℕ) : Prop :=
  ∀ s > N, Nat.Prime s → ¬ Nat.Prime (s+2) → hits y s

/-- Stronger full lower preservation above N. -/
def transmit (y : Branch) (N : ℕ) : Prop :=
  ∀ s > N, Nat.Prime s → hits y s

def clean (y : Branch) (p : ℕ) : Prop := ∀ j : ℕ, y.val (p^j) = 0

theorem deadTranslate (N H u : ℕ) (pos : 0 < H) (unit : u.Coprime H) :
    ∃ s > N, Nat.Prime s ∧ ¬ Nat.Prime (s+2) ∧ s ≡ u [MOD H] := by
  by_cases both : (u+2).Coprime H
  · obtain ⟨s,late,lit,turn,_⟩ := unaryLaunch N H u pos unit both
    exact ⟨s,late,lit.2.1,lit.2.2,turn⟩
  · obtain ⟨s,late,lit,turn⟩ := Nat.forall_exists_prime_gt_and_modEq (N+H) pos.ne' unit
    refine ⟨s,by omega,lit,?_,turn⟩
    intro upper
    have free : ¬ s+2 ∣ H := fun hd =>
      (show ¬ s+2 ≤ H by omega) (Nat.le_of_dvd pos hd)
    exact both ((turn.add_right 2).gcd_eq.symm.trans (upper.coprime_iff_not_dvd.mpr free))

theorem catchesUnit (y : Branch) (N p : ℕ) (hp : Nat.Prime p) (run : tailOn y N) :
    y.val p = 0 := by
  by_contra bad
  have pos := hp.pos
  let Q := p^2
  have qpos : 0 < Q := pow_pos pos _
  let b := Q-y.val Q
  have target : y.val Q + b = Q := Nat.add_sub_of_le (y.lt Q qpos).le
  have tag : p ∣ Q := dvd_pow_self p (by decide : 2 ≠ 0)
  have charge : ¬ p ∣ y.val Q := by
    intro touch
    exact bad ((y.reduce p Q pos qpos tag).symm.trans (Nat.mod_eq_zero_of_dvd touch))
  have primeTo : b.Coprime Q := by
    apply Nat.Coprime.pow_right
    apply Nat.Coprime.symm
    apply hp.coprime_iff_not_dvd.mpr
    intro div
    apply charge
    have h := Nat.dvd_sub tag div
    rwa [show Q-b=y.val Q by omega] at h
  obtain ⟨s,late,lit,off,angle⟩ := deadTranslate N Q b qpos primeTo
  have zero : y.val Q+s ≡ 0 [MOD Q] := by
    have a := angle.add_left (y.val Q)
    rw [target] at a
    exact a.trans (dvd_refl _).modEq_zero_nat
  have badLabel := (run s late lit off p 1 hp).resolve_left
      (not_not.mpr ((zero.dvd_iff tag).mpr (dvd_zero _)))
  have too := Nat.le_of_dvd hp.pos (Nat.modEq_zero_iff_dvd.mp (badLabel.symm.trans zero))
  rw [pow_two] at too
  exact (lt_mul_of_one_lt_right pos hp.one_lt).not_ge too

theorem ordinaryAt (y : Branch) (N p : ℕ) (hp : Nat.Prime p) (run : tailOn y N) :
    hits y p ↔ clean y p := by
  have lawful := catchesUnit y N p hp run
  constructor
  · intro h
    rintro (_|k)
    · rw [pow_zero];exact Nat.lt_one_iff.mp (y.lt 1 (by decide))
    · have same := y.reduce p _ hp.pos (pow_pos hp.pos (k+1))
        (dvd_pow_self p (by omega : k+1 ≠ 0))
      rw [lawful] at same
      have div := dvd_add (Nat.dvd_of_mod_eq_zero same) (dvd_refl p)
      have self := (h p k hp).resolve_left (not_not.mpr div)
      have g := Nat.ModEq.add_right_cancel' p
        (self.trans (show p ≡ 0+p [MOD p^(k+1)] by rw [Nat.zero_add]))
      exact (Nat.mod_eq_of_lt (y.lt _ (pow_pos hp.pos _))).symm.trans
        (Eq.trans g (Nat.zero_mod _))
  · intro w q k hq
    by_cases same : q=p
    · subst q
      rw [w]
      exact Or.inr (by rw [Nat.zero_add])
    have div := dvd_pow_self q (by omega : k+1 ≠ 0)
    have row := y.reduce q _ hq.pos (pow_pos hq.pos (k+1)) div
    rw [catchesUnit _ _ _ hq run] at row
    exact Or.inl (fun pay => same ((Nat.dvd_prime_two_le hp hq.two_le).mp
      ((Nat.dvd_add_right (Nat.dvd_of_mod_eq_zero row)).mp pay)))

theorem fullTail (y : Branch) (N : ℕ) :
    transmit y N ↔
      (∀ p, Nat.Prime p → y.val p = 0) ∧
      (∀ p > N, Nat.Prime p → clean y p) := by
  constructor
  · intro pass
    have iso : tailOn y N := fun s high lit _ => pass s high lit
    exact ⟨fun p hp => catchesUnit _ _ _ hp iso,
      fun p late hp => (ordinaryAt _ _ _ hp iso).mp (pass _ late hp)⟩
  · rintro ⟨first,later⟩ s large hs
    intro p k hp
    by_cases eq : p=s
    · subst p
      rw [later s large hs]
      exact Or.inr (by rw [Nat.zero_add])
    have row := y.reduce p _ hp.pos (pow_pos hp.pos (k+1))
      (dvd_pow_self p (by omega : k+1 ≠ 0))
    rw [first p hp] at row
    exact Or.inl (fun pay => eq ((Nat.dvd_prime_two_le hs hp.two_le).mp
      ((Nat.dvd_add_right (Nat.dvd_of_mod_eq_zero row)).mp pay)))

end Core.SourceTime
