import Core.UnexportedPulse

/-!
# A full-address period is affordable exactly at unpaid whole components
-/
namespace Core.ClockKernel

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
open Core.UnexportedPulse

open Core.JointBooking Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure
open Core.SignedPeriod Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.SparseCalibration

/-- A compatible scalar already costs the same at every coefficient
charge, including a scalar that is the original launch itself. -/
theorem twoWays (x y : Branch) (live : D x=1) (banked : seatHeld y) :
    (∃ u, compatiblePair u ∧ u∈lightSet x y) ↔
    (∀ u, compatiblePair u → u∈lightSet x y) := by
  refine ⟨?_,fun all => ⟨x,((rightSign _).mp live).1,all _ ((rightSign _).mp live).1⟩⟩
  rintro ⟨u,lit,first⟩ v bright
  exact (sameCost x _ live ((anchorPrice _).mp banked) v bright).mpr
    ((sameCost _ _ live ((anchorPrice _).mp banked) u lit).mp first)

theorem arithmeticAt (n : ℕ) (low : 2≤n) :
    (∃ y : Branch, seatHeld y ∧ D (advance y n)=1 ∧
      advance y n∈lightSet (advance y n) y) ↔ Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,vacant,tag,price⟩
    exact forwardName low tag ((anchorPrice _).mp vacant) _ ((rightSign _).mp tag).1 price
  intro bothNames
  have clear : aligned (ofNat 0) := fun p hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod]
  have showUp := ordinaryLift _ _ zeroZero bothNames.1 bothNames.2 0
  rw [zeroTimes] at showUp
  exact ⟨ofNat 0,(anchorPrice _).mpr clear,showUp,(activeArms showUp clear _).mpr
    fun p hp weight => (weight.2 fun k => by rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]).elim⟩

theorem integerTransfer (B : ℕ) :
    (∃ y : Branch, noPause y ∧ ∃ n>B, 2≤n ∧ D (advance y n)=1 ∧
      ∃ u, compatiblePair u ∧ u∈lightSet (advance y n) y) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,tape,n,late,old,first,bill⟩
    have pilot := unsignedGauge _ tape
    apply Exists.intro n
    exact ⟨late,(arithmeticAt _ old).mp
      ⟨y,pilot,first,(twoWays _ _ first pilot).mp bill _ ((rightSign _).mp first).1⟩⟩
  rintro ⟨n,late,p,q⟩
  have ready : noPause (ofNat 0) := (endPrice _).mpr
    ⟨fun _ hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod],3,by decide,by decide,fun k =>
      by rw [ofNat_val _ _ (pow_pos (by decide : 0<3) _),Nat.zero_mod]⟩
  have good := ordinaryLift _ _ zeroZero p q 0
  rw [zeroTimes] at good
  exact ⟨ofNat 0,ready,n,late,p.two_le,good,backwardUnit,backward_passes,
    (activeArms good ((anchorPrice _).mp (unsignedGauge _ ready)) _).mpr
      (fun _ hp tag => (tag.2 fun _ => by rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]).elim)⟩

end
end Core.ClockKernel
