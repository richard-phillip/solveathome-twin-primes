import Core.ReceiptKernel

/-!
# All prime components of the completed scalar criterion and the genuine centre hidden by one dark collar
-/
namespace Core.UnexportedPulse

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
open Core.ReceiptKernel

open Core.SameDisplacement Core.JointBooking Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure
open Core.SignedPeriod Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference

theorem forwardName {y : Branch} {n : ℕ} (nominated : 2≤n)
    (initial : D (advance y n)=1) (paid : aligned y) (u : Branch) (eligible : compatiblePair u)
    (struck : u∈lightSet (advance y n) y) : Nat.Prime n ∧ Nat.Prime (n+2) := by
  have again := (sameCost _ _ initial paid u eligible).mp struck
  rw [←single,inOrder] at again
  apply atTwoTurns paid nominated (by decide : 1≠1+1)
  · rw [launchOne];exact ((rightSign _).mp initial).1
  exact ((rightSign _).mp again).1

theorem cheapEither {x y : Branch} (live : D x=1) (shifted : aligned y) :
    (∀ u, compatiblePair u → u∈lightSet x y) ∨
    (∃ p, Nat.Prime p ∧ owes x y p ∧ ∀ u∈lightSet x y, ¬compatiblePair u) := by
  by_cases due : ∃ p, Nat.Prime p ∧ owes x y p
  · obtain ⟨p,pr,tag⟩ := due
    right
    refine ⟨p,pr,tag,fun t run active => ?_⟩
    have turned := (activeArms live shifted _).mp run p pr tag
    have cost := (active p 1 pr).1
    rw [turned] at cost
    have blank := cost.resolve_left (not_not.mpr (dvd_zero _))
    exact (lt_mul_of_one_lt_right pr.pos pr.one_lt).not_ge (by
      have fee := Nat.modEq_zero_iff_dvd.mp blank.symm
      rw [pow_two] at fee
      exact Nat.le_of_dvd pr.pos fee)
  exact Or.inl fun t _ => (activeArms live shifted _).mpr fun p pr tag =>
    False.elim (due ⟨p,pr,tag⟩)

end
end Core.UnexportedPulse
