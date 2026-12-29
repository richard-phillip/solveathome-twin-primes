import Core.SelfRelay

/-!
# Paying a fresh name with every old component fixed
-/
namespace Core.HeldRow

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls Core.ContactSigns
open Core.SourceTime Core.FiniteLights Core.InitialContact Core.LaunchCollection
open Core.PositiveLaunch Core.RotorChecks Core.HiddenContact Core.UnaryRotor
open Core.SignedPresets Core.PaidParity Core.ReservedSeat
open Core.DoubleAlias
open Core.LateNames
open Core.OrderedCopies Core.ContactSigns
open Finset
open scoped Classical
noncomputable section
open Core.SelfRelay

/-- At an affected component both contacts on this recorded input are
units. On an unaffected one we have every digit, even at a dark input. -/
def shield (y z : Branch) (p : ℕ) : Prop :=
  clean y p ∨ ¬markedAt (together y z) p

def boundedSupport (y : Branch) (W : ℕ) : Prop :=
  ∀ p, Nat.Prime p → W<p → clean y p

theorem unitSeat (y : Branch) (p : ℕ) (hp : Nat.Prime p)
    (h : shield y backwardUnit p) :
    ¬p∣y.val p+(p-1) ∧ ¬p∣y.val p+(p-1)+2 := by
  rcases h with old|h
  · have base := old 1
    rw [pow_one] at base
    rw [base,Nat.zero_add]
    have two := hp.two_le
    exact ⟨fun d => (Nat.le_of_dvd (by omega : 0<p-1) d).not_gt (by omega),
      fun d => hp.not_dvd_one (by simpa [show p-1+2-p=1 by omega] using Nat.dvd_sub d (dvd_refl p))⟩
  have row : (together y backwardUnit).val p ≡ y.val p+(p-1) [MOD p] :=
    joinRow y backwardUnit _ hp.pos
  exact ⟨fun d => h (Or.inl ((row.dvd_iff (dvd_refl _)).mpr d)),
    fun d => h (Or.inr (((row.add_right 2).dvd_iff (dvd_refl _)).mpr d))⟩

/-- Set the next launch on the unmarked backward residue at each old
prime. At all those places the ordinary name and its translate are units
as well. The freedom in the *new* name concerns later stages only. -/
theorem roomAgain (y : Branch) (stable : ∀ p, Nat.Prime p → shield y backwardUnit p)
    (S : Finset Branch) (B W : ℕ) :
    ∃ n>B+W+2, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      (∀ p, Nat.Prime p → p ∣ n+2 → W+2<p) ∧
      (∀ p, Nat.Prime p → p≤W+2 → ¬markedAt (advance y n) p) ∧
      (advance y n).val (W+2).factorial = backwardUnit.val (W+2).factorial := by
  let L := W+2+2*(S.card+2)
  let H := L.factorial
  have ph : 0<H := Nat.factorial_pos _
  let u := H-(y.val H+1)
  have fill : y.val H+u=H-1 := by have := y.lt H ph;unfold u;omega
  have rule (p : ℕ) (hp : Nat.Prime p) (d : p∣H) :
      y.val p+u ≡ p-1 [MOD p] := by
    have row := (reduceRow y hp.pos ph d).add_right u
    rw [fill] at row
    apply row.symm.trans
    apply Nat.ModEq.add_right_cancel' 1
    rw [Nat.sub_add_cancel ph,Nat.sub_add_cancel hp.pos]
    exact (Nat.modEq_zero_iff_dvd.mpr d).trans (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)).symm
  have free (p : ℕ) (hp : Nat.Prime p) (d : p∣H) : ¬p∣u ∧ ¬p∣u+2 := by
    have stage := rule p hp d
    obtain ⟨lo,hi⟩ := unitSeat _ _ hp (stable _ hp)
    constructor
    · intro dv
      have pay := (stage.add_right 1).dvd_iff (dvd_refl _)
      have present := pay.mpr (by rw [Nat.sub_add_cancel hp.pos])
      rw [Nat.add_right_comm] at present
      have tag := (Nat.dvd_add_left dv).mp present
      apply hi
      rw [show y.val p+(p-1)+2=y.val p+1+p by have := hp.pos;omega]
      exact dvd_add tag (dvd_refl _)
    · intro dv
      have present := (stage.add_right 1).dvd_iff (dvd_refl _)
      have pass := present.mpr (by rw [Nat.sub_add_cancel hp.pos])
      have bill : p∣y.val p+(p-1)+(u+2) := by
        rw [show y.val p+(p-1)+(u+2)=y.val p+u+1+p by have := hp.pos;omega]
        exact dvd_add pass (dvd_refl _)
      exact lo ((Nat.dvd_add_left dv).mp bill)
  have cop : u.Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp bill d
    exact (free _ hp d).1 bill
  obtain ⟨n,big,hp,dead,tape⟩ := deadTranslate (B+W+2) H u ph cop
  have size (p : ℕ) (pr : Nat.Prime p) (bill : p∣n+2) : L<p := by
    by_contra! inside
    have d := Nat.dvd_factorial pr.pos inside
    exact (free p pr d).2 (((tape.add_right 2).dvd_iff d).mp bill)
  refine ⟨n,big,hp,dead,?_,fun p pr bill => by have := size _ pr bill;unfold L at this;omega,?_,?_⟩
  · intro p pr bill
    have a := card_insert_le (ofNat n) (insert (ofNat 0) S)
    have b := card_insert_le (ofNat 0) S
    have c := size _ pr bill
    unfold L at c
    omega
  swap
  · have sub := Nat.factorial_dvd_factorial (show W+2≤L by unfold L;omega)
    have tapeH : (advance y n).val H ≡ H-1 [MOD H] := by
      simp only [advance,if_neg ph.ne']
      exact (Nat.mod_modEq _ _).trans (by rw [←fill];exact tape.add_left _)
    have level : (advance y n).val H=backwardUnit.val H :=
      tapeH.eq_of_lt_of_lt ((advance y n).lt _ ph) (by omega)
    rw [←(advance y n).reduce _ H (Nat.factorial_pos _) ph sub,level,
      backwardUnit.reduce _ _ (Nat.factorial_pos _) ph sub]
  intro p pr small
  have d := Nat.dvd_factorial pr.pos (show p≤L by unfold L;omega)
  have step : (advance y n).val p ≡ y.val p+n [MOD p] := by
    simp only [advance,if_neg pr.pos.ne'];exact Nat.mod_modEq _ _
  have ok := step.trans (((tape.of_dvd d).add_left _).trans (rule _ pr d))
  have units := unitSeat (ofNat 0) p pr (Or.inl (by
    intro j;rw [ofNat_val _ _ (pow_pos pr.pos j),Nat.zero_mod]))
  rw [ofNat_val _ _ pr.pos,Nat.zero_mod,Nat.zero_add] at units
  exact fun tag => tag.elim (fun lo => units.1 ((ok.dvd_iff (dvd_refl _)).mp lo))
    (fun hi => units.2 (((ok.add_right 2).dvd_iff (dvd_refl _)).mp hi))

end
end Core.HeldRow
