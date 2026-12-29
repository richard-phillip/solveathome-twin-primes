import Core.SignedReturnCost

/-!
# Price receipts and the old cancellation controls after the new probes
-/
namespace Core.PilotControls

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
open Core.SignedReturnCost

open Core.SelfSquareEcho Core.CounterTurn
open Core.SignedPeriod Core.AffineRow Core.SourceWord Core.SameDisplacement
open Core.UniqueScalar Core.TapeRepeat Core.SeatedWord Core.ContactRepeat
open Core.NativeTransfer Core.UnsignedProbe Core.OnePaidPilot Core.UpperReturn
open Core.WholeMirror Core.WholeReturn Core.WholeReprise Core.SilentReference
open Core.ContactSigns Core.MovingRequest Core.OneShotControls Core.OneExtraLight

theorem launchCost (y : Branch) (p : ℕ) (pr : Nat.Prime p) (miss : y.val p≠0) :
    (¬seatHeld y) ∧ (¬noPause y) ∧ ∀ z, ∃ k<p+p+p, D (carryTo z y k)=0 := by
  have closed : ¬seatHeld y := fun test => miss (((anchorPrice _).mp test) _ pr)
  refine ⟨closed,fun h => closed (unsignedGauge _ h),fun z => ?_⟩
  by_contra! stable
  exact miss (classPrice _ _ pr z stable)

theorem firstTrials :
    ¬seatHeld fiveLaunch ∧ ¬noPause fiveLaunch ∧
    (∀ z, ∃ k<15, D (carryTo z fiveLaunch k)=0) ∧
    ¬seatHeld (origin fake 47) ∧ ¬noPause (origin fake 47) ∧
    (∀ z, ∃ k<21, D (carryTo z (origin fake 47) k)=0) := by
  have first := launchCost fiveLaunch 5 (by decide) (by rw [labelFive.1];decide)
  have tap : (origin fake 47).val 7≠0 := by
    rw [fakeRegistered]
    have row := atPrime 7 (by decide) (ofNat 0) (ofNat 4) 1
    rw [pow_one,ofNat_val _ _ (by decide)] at row
    rw [row];decide
  exact ⟨first.1,first.2.1,first.2.2,launchCost _ _ (by decide : Nat.Prime 7) tap⟩

theorem copyEleven :
    let x := Core.OneBinary.control
    let y := origin x 11
    noPause y ∧ seatHeld y ∧ D x=1 ∧
    D (together x (scaleBy y y))=1 ∧
    (∀ t, D (back y t)= -D (advance y t)) ∧
    (∀ t, D (advance y t)=D (ofNat t)) ∧
    (∀ b, forwardReading x b=0) ∧ ¬atTwo y := by
  let x := Core.OneBinary.control
  let y := origin x 11
  have bright := binaryDifference.1
  have endless : keepsAll x y := deepControl.1
  have probe : noPause y := fun _ => ⟨x,fun j _ => by rw [endless];decide⟩
  have ready := unsignedGauge _ probe
  have full := ((anchorPrice _).mp ready)
  have mirror : globalReflection y := (WholeMirror.allReflection _).mpr ((recover _).mp binaryCopies.1)
  have responsive : neutral y :=
    ⟨full 2 Nat.prime_two,((WholeMirror.allReflection _).mp mirror)⟩
  refine ⟨probe,ready,bright,(doubledSource _ _ full bright).mpr endless,?_,?_,
    binaryDifference.2.2.2.2,binaryCopies.2⟩
  · intro t
    rw [fixedBack,mirror,atNameRow]
  intro t
  rw [←atNameRow,WholeMirror.swaps]
  exact (WholeReturn.periods _).mpr responsive _

theorem backwardPrice (y : Branch) (held : seatHeld y) :
    ∀ k, D (carryTo backwardUnit y k)=0 := by
  intro k
  rw [D,(held k).1,(held k).2,sub_self]

end
end Core.PilotControls
