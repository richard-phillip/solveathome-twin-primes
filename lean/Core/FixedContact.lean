import Core.SilentOrder

/-!
# A single common phase bearing all odd upper self contacts

The address is selected before any conductor or launch is given.
Only a whole-chart ordinary turn is measured. Refinement chooses
another representative of that very same test address.
-/
namespace Core.FixedContact

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open scoped Classical
noncomputable section

def sectionAt (p : ℕ) := if p=2 then backwardUnit else ofNat (p-2)

def beacon : Branch := assemble sectionAt

theorem address (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (k : ℕ) :
    beacon.val (p^k) ≡ p-2 [MOD p^k] := by
  rw [beacon,installed _ _ hp,sectionAt,if_neg odd,ofNat_val _ _ (pow_pos hp.pos _)]
  exact Nat.mod_modEq _ _

theorem upperSelf (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (k : ℕ) :
    beacon.val (p^k)+2 ≡ p [MOD p^k] := by
  have h := (address p hp odd k).add_right 2
  rwa [Nat.sub_add_cancel hp.two_le] at h

theorem freeDigit (p : ℕ) (hp : Nat.Prime p) : ¬ p ∣ beacon.val p := by
  by_cases e : p=2
  · subst p
    have b := installed sectionAt 2 Nat.prime_two 1
    rw [pow_one,sectionAt,if_pos rfl] at b
    unfold beacon
    rw [b]
    exact (by decide : ¬ 2 ∣ 2-1)
  have h := upperSelf _ hp e 1
  rw [pow_one] at h
  intro d
  exact e ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
    ((Nat.dvd_add_right d).mp ((h.dvd_iff (dvd_refl _)).mpr (dvd_refl _))))

theorem unitAll (M : ℕ) (pos : 0<M) : (beacon.val M).Coprime M := by
  apply Nat.coprime_of_dvd
  intro p hp a d
  apply freeDigit p hp
  rw [←beacon.reduce p M hp.pos pos d,Nat.mod_eq_zero_of_dvd a]
  exact dvd_zero _

theorem allowed : compatiblePair beacon := by
  intro p k hp
  by_cases e : p=2
  · subst p
    rw [beacon,installed _ _ Nat.prime_two,sectionAt,if_pos rfl]
    exact backward_passes 2 k hp
  have home := reduceRow beacon hp.pos (pow_pos hp.pos (k+1))
    (dvd_pow_self p (by omega : k+1≠0))
  exact ⟨Or.inl (mt (home.dvd_iff (dvd_refl _)).mp (freeDigit p hp)),
    Or.inr (upperSelf p hp e _)⟩

/-- The two observations are rotations of one and the same Fourier
input, contracted internally. Their common time is ordinary and dark
at the physical upper label. -/
theorem realize (M T : ℕ) [NeZero M] (even : 4∣M) :
    ∃ t>T, Nat.Prime t ∧ ¬Nat.Prime (t+2) ∧ t ≡ beacon.val M [MOD M] ∧
      portRead (turn (head M) ((ofNat 0).val M)) t=1 ∧
      ∀ y : Branch, portRead (turn (head M) (y.val M)) t=1 ↔ gate M (y.val M+beacon.val M) := by
  have pos := NeZero.pos M
  obtain ⟨t,late,prime,dark,label⟩ := deadTranslate T M _ pos (unitAll M pos)
  refine ⟨t,late,prime,dark,label,?_,?_⟩
  · rw [sameContact _ _ even,ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add]
    exact gateDescend M M _ _ (dvd_refl _) label.symm (nativeProjects _ allowed _ pos)
  · intro y
    rw [sameContact _ _ even]
    exact ⟨gateDescend M M _ _ (dvd_refl _) (label.add_left _),
      gateDescend M M _ _ (dvd_refl _) (label.symm.add_left _)⟩

end
end Core.FixedContact
