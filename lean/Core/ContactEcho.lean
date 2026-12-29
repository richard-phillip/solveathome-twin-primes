import Core.FixedContact

/-!
# Exact calibrated transmission of the one contact phase

Read the source at its own registered origin on old odd prime squares.
Take one further joint sample at the fixed address. These tests on a
cofinal family recover all finite words and their common carries.
-/
namespace Core.ContactEcho

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open scoped Classical
noncomputable section

def oneLight (y : Branch) (M : ℕ) := gate M (y.val M + beacon.val M)

def quietOdd (y : Branch) (M : ℕ) : Prop :=
  ∀ p, Nat.Prime p → p≠2 → p^2 ∣ M → ¬ awake y p

def sampled (y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D∣M ∧ 4∣M ∧ quietOdd y M ∧ oneLight y M

theorem fixedDigit {y : Branch} {M p k : ℕ} (pos : 0<M) (hp : Nat.Prime p)
    (odd : p≠2) (sub : p^(k+2) ∣ M) (rest : quietOdd y M) (hot : oneLight y M) :
    0 ≡ y.val M [MOD p^(k+2)] := by
  have base : p ∣ y.val M := by
    by_contra miss
    exact rest p hp odd ((pow_dvd_pow p (by omega : 2≤k+2)).trans sub)
      (unitAlarm y M p pos hp ((dvd_pow_self _ (by omega : k+2≠0)).trans sub) miss)
  have row := reduceRow beacon (pow_pos hp.pos _) pos sub
  have one := (row.add_right 2).trans (upperSelf p hp odd _)
  have charge : y.val M + beacon.val M+2 ≡ y.val M+p [MOD p^(k+2)] := by
    rw [Nat.add_assoc]
    exact one.add_left _
  have div := dvd_pow_self p (by omega : k+2≠0)
  have cost := (charge.dvd_iff div).mpr (dvd_add base (dvd_refl _))
  have tag := hot.2.2 p (k+1) hp sub
  have own := tag.resolve_left (not_not.mpr cost)
  have law : y.val M+p ≡ 0+p [MOD p^(k+2)] := by
    rw [Nat.zero_add]
    exact charge.symm.trans own
  exact (Nat.ModEq.add_right_cancel' p law).symm

theorem identify (y : Branch) (M : ℕ) (pos : 0<M) :
    (quietOdd y M ∧ oneLight y M) ↔ visible M 0 (y.val M) := by
  constructor
  · rintro ⟨rest,yes⟩
    refine ⟨?_,fun _ _ hp odd sub => fixedDigit pos hp odd sub rest yes⟩
    intro even
    have lit := (nativeProjects beacon allowed M pos).1.1 even
    have read := yes.1.1 even
    exact (Nat.modEq_zero_iff_dvd.mpr (by omega : 2∣y.val M)).symm
  · intro v
    constructor
    · intro p hp odd sub bright
      have eq := (v.2 p 0 hp odd sub).symm
      have posP := pow_pos hp.pos 2
      have same : y.val (p^2) = 0 := (y.reduce _ _ posP pos sub).symm.trans
        (Eq.trans eq (Nat.zero_mod _))
      apply baseRest p hp.two_le
      unfold awake at *
      rw [ofNat_val _ _ posP,Nat.zero_mod,←same]
      exact bright
    have old := nativeProjects beacon allowed M pos
    have transmit := (every v (beacon.val M)).2
    rw [Nat.zero_add] at transmit
    exact transmit.mp old

theorem decisive (x : Branch) (n : ℕ) :
    sampled (origin x n) ↔ agrees x (ofNat n) := by
  constructor
  · intro sensor D pos
    obtain ⟨M,pm,d,_,cold,light⟩ := sensor D pos
    have seen := (rewind _ _ _ pm).mp ((identify _ _ pm).mp ⟨cold,light⟩)
    exact ⟨M,pm,d,0,(sharp _ _ _ _ pm).mpr (flip seen)⟩
  · intro h D pos
    let M := 4*D
    have pm := Nat.mul_pos (by decide : 0<4) pos
    have law := (rewind x n M pm).mpr (flip (showAt (keep h) M pm))
    have ok := (identify _ _ pm).mpr law
    exact ⟨M,pm,dvd_mul_left _ _,dvd_mul_right _ _,ok⟩

theorem sameTest (x : Branch) (n : ℕ) :
    sampled (origin x n) ↔ Core.SilentTrace.preserve (origin x n) :=
  (decisive _ _).trans (recover _ _).symm

theorem oneProbe (B : ℕ) :
    (∃ x, compatiblePair x ∧ ∃ n>B, sampled (origin x n)) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B = 1 := by
  simp only [decisive,reassign]

end
end Core.ContactEcho
