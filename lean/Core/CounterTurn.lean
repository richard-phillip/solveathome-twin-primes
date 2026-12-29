import Core.WholeReturn

/-!
# Both directions of one ordinary turn about the same center
-/
namespace Core.CounterTurn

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
open Core.WholeReturn

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.OrbitFailure

def back (y : Branch) (n : ℕ) := origin y (n+2)

theorem turnRow (y : Branch) (n M : ℕ) (pos : 0<M) :
    (advance y n).val M ≡ y.val M+n [MOD M] := by
  simp only [advance,if_neg pos.ne']
  exact Nat.mod_modEq _ _

theorem resetRow (y : Branch) (n : ℕ) : origin (advance y n) n=y := by
  apply byRows
  intro M h
  exact (Nat.ModEq.add_right_cancel' n
    ((moved (advance y n) n M h).trans (turnRow _ _ _ h))).eq_of_lt_of_lt
      ((origin _ _).lt _ h) (y.lt _ h)

theorem fixedBack (y : Branch) (n : ℕ) :
    back y n=together y (reverse (ofNat n)) := by
  apply byRows
  intro M h
  have due := reflection (ofNat n) M h
  rw [ofNat_val _ _ h] at due
  have fee := Nat.modEq_zero_iff_dvd.mpr due
  have rev : (reverse (ofNat n)).val M + (n+2) ≡ 0 [MOD M] := by
    rw [show (reverse (ofNat n)).val M + (n+2) = n+((reverse (ofNat n)).val M+2) by omega]
    exact (((Nat.mod_modEq n M).add_right _).symm.trans fee)
  have turn := ((joinRow y (reverse (ofNat n)) _ h).add_right (n+2)).trans
    (show y.val M+(reverse (ofNat n)).val M+(n+2) ≡ y.val M [MOD M] by
      rw [Nat.add_assoc];simpa only [Nat.add_zero] using rev.add_left (y.val M))
  exact (Nat.ModEq.add_right_cancel' _ ((moved y (n+2) M h).trans turn.symm)).eq_of_lt_of_lt
    ((origin _ _).lt _ h) ((together _ _).lt _ h)

theorem signFlip (x : Branch) (p : ℕ) (hp : Nat.Prime p) :
    markedAt (reverse x) p ↔ markedAt x p := by
  have top := mirrorFee x p hp
  have bottom := mirrorFee (reverse x) p hp
  rw [reverseTwice] at bottom
  exact ⟨not_imp_not.mp top,not_imp_not.mp bottom⟩

/-- The residue normalized by the previous request is −1. Both
directions use the same y at every old component. -/
theorem oldUnmarked (y : Branch) (n p : ℕ) (hp : Nat.Prime p)
    (seat : shield y backwardUnit p) (align : n ≡ p-1 [MOD p]) :
    ¬markedAt (advance y n) p ∧ ¬markedAt (back y n) p := by
  have due := unitSeat _ _ hp seat
  have step := (turnRow y n p hp.pos).trans (align.add_left _)
  have up : ¬markedAt (advance y n) p := fun bill => bill.elim
    (fun lo => due.1 ((step.dvd_iff (dvd_refl _)).mp lo))
    (fun hi => due.2 (((step.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  have rewind := moved y (n+2) p hp.pos
  have eval : (back y n).val p ≡ y.val p+(p-1) [MOD p] := by
    have row : (p-1)+(n+2) ≡ 0 [MOD p] := by
      have link := (align.add_right 2).add_left (p-1)
      refine link.trans (Nat.modEq_zero_iff_dvd.mpr ?_)
      rw [show p-1+(p-1+2)=p*2 by have:=hp.pos;omega]
      exact dvd_mul_right _ _
    have tag := (row.add_left (y.val p))
    rw [←Nat.add_assoc,Nat.add_zero] at tag
    exact Nat.ModEq.add_right_cancel' _ (rewind.trans tag.symm)
  exact ⟨up,fun bill => bill.elim (fun lo => due.1 ((eval.dvd_iff (dvd_refl _)).mp lo))
    (fun hi => due.2 (((eval.add_right 2).dvd_iff (dvd_refl _)).mp hi))⟩

theorem backTurns (y : Branch) (n : ℕ) :
    reverse (back y n)=advance (reverse y) (n+2) := by
  rw [back,origin,reverseTwice]

theorem twice (y : Branch) (n : ℕ) :
    advance (advance y n) 2=advance y (n+2) := by
  apply byRows
  intro M h
  have first := (turnRow (advance y n) 2 M h).trans ((turnRow y n _ h).add_right 2)
  rw [Nat.add_assoc] at first
  exact (first.trans (turnRow _ _ _ h).symm).eq_of_lt_of_lt ((advance _ _).lt _ h)
    ((advance _ _).lt _ h)

def clearBoth (y : Branch) (n p : ℕ) :=
  ¬ markedAt (advance y n) p ∧ ¬markedAt (back y n) p

theorem pairedCopies {y w : Branch} {p : ℕ} (same : sameP y w p) (n : ℕ) :
    sameP (advance y n) (advance w n) p ∧ sameP (back y n) (back w n) p := by
  rw [fixedBack,fixedBack]
  exact ⟨turnSame same n,addSame same _⟩

theorem clearTransport {y w : Branch} {p : ℕ} (same : sameP y w p) (n : ℕ) :
    clearBoth y n p ↔ clearBoth w n p := by
  rw [clearBoth,clearBoth,markedAt,markedAt,markedAt,markedAt,
    firstSame (pairedCopies same n).1,firstSame (pairedCopies same n).2]

end
end Core.CounterTurn
