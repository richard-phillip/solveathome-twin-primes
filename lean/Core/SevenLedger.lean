import Core.FiniteBlindness

/-!
# A fixed whole source can pass every old tape and every supported recurrence request
-/
namespace Core.SevenLedger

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
open Core.FiniteBlindness

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign
open Core.SameDisplacement Core.StoredInput Core.UniqueScalar Core.AffineRow

open Core.FreeReading Core.CommonAlias Core.EightExceptions Core.HistoryInvariance
open Core.ClockKernel

open Core.AllOldPeriods Core.FixedOrChanging Core.PaidCoverage Core.OneBinary

open Core.ExactUpper Core.TwoScars Core.FiniteBlindness

theorem eitherSupply (H : ℕ) :
    ∃ y, aligned y ∧ noPause y ∧
      (∀ b n, forwardReading (advance y n) b=0) ∧
      (∀ W v, survives y (partialTime W v)) ∧
      ∀ u, (∃ T, ∀ n>T, D (advance y n)=1 → bothArms (advance y n) y u) → ∀ M, ∃ p>M, Nat.Prime p ∧ ¬clean y p ∧ clean u p := by
  obtain ⟨y,base,alive,_,raw,run⟩ := swapped H
  refine ⟨y,base,alive,fun b n => raw n b,?_,?_⟩
  · intro W v B
    obtain ⟨_,_,tail⟩ := run W
    obtain ⟨n,high,pr,_,live,_,arm,_⟩ := tail B
    exact ⟨n,high,pr.two_le,live,arm v⟩
  rintro u ⟨T,all⟩
  apply lostPower _ _ base
  intro B
  obtain ⟨_,_,tail⟩ := run 0
  obtain ⟨n,late,lower,unpaid,live,_⟩ := tail (B+T)
  exact ⟨n,by omega,lower.two_le,unpaid,live,all n (by omega) live⟩

theorem sevenOnly (n : ℕ) (adult : 2≤n) (live : D (advance base47 n)=1) (u : Branch) :
    bothArms (advance base47 n) base47 u ↔ n≠47 ∨ clean u 7 := by
  rw [←allReadings live firstPaidDigit,activeArms live firstPaidDigit]
  constructor
  · intro cost
    by_cases atTime : n=47
    · subst n
      have tag := (ownRow firstPaidDigit 7 47 (by decide)).mpr (by decide)
      have invoice : ¬clean base47 7 := by
        intro blank
        have same := (retains _ firstPaidDigit _ (by decide : Nat.Prime 7)).mpr blank
        exact (by decide : ¬(7:ℕ)=49) (tagSeven 7 same (dvd_refl _))
      exact Or.inr (cost 7 (by decide) ⟨tag,invoice⟩)
    exact Or.inl atTime
  intro receipt p hp bill
  have same : p=7 := by
    by_contra new
    exact bill.2 (sameSource _ hp new)
  subst p
  by_cases label : n=47
  · exact receipt.resolve_left (not_not.mpr label)
  have stamp := (ownRow firstPaidDigit 7 n hp).mp bill.1
  have forward := (offsetPair _ _).mp ((rightSign _).mp live).1
  rcases stamp with h|h
  · have seven := tagSeven n forward.1 h
    have upper := (actualPort _ (by omega : 2≤n+2)).mp forward.2
    rw [seven] at upper
    exact False.elim ((by decide : ¬(49+2=49 ∨ Nat.Prime (49+2) ∧ 49+2≠7)) upper)
  exact False.elim (label (by have := tagSeven _ forward.2 h;omega))

theorem ordinaryScalar (n : ℕ) (adult : 2≤n) (live : D (advance base47 n)=1)
    (j : ℕ) (nonzero : j≠0) :
    bothArms (advance base47 n) base47 (ofNat j) ↔ n≠47 := by
  rw [sevenOnly _ adult live]
  exact or_iff_left (fun empty => nonzero (cleanScalar _ _ (by decide : Nat.Prime 7) empty))

theorem exactLabel (n : ℕ) (age : 2≤n) :
    D (advance base47 n)=1 ↔ n=47 ∨ n≠5 ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  have lost := (tape _ age).1
  rw [D,lost,sub_zero,localRead,litAt _ age]
  split <;> simp_all

theorem tailSupply :
    (∀ B, ∃ n>B, 2≤n ∧ D (advance base47 n)=1) ↔
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · intro late B
    obtain ⟨n,big,age,on⟩ := late (B+47)
    exact ⟨n,by omega,(((exactLabel _ age).mp on).resolve_left (by omega)).2⟩
  intro regular B
  obtain ⟨n,big,pr,due⟩ := regular (B+47)
  exact ⟨n,by omega,pr.two_le,(exactLabel _ pr.two_le).mpr (Or.inr ⟨by omega,pr,due⟩)⟩

end
end Core.SevenLedger
