import Core.PaidCoverage

/-!
# What the 47 shear purchases at every ordinary label instead of just at the declared one
-/
namespace Core.ExactUpper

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
open Core.PaidCoverage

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

theorem upperPaid : hits base47 49 := by
  exact ((offsetPair base47 47).mp (by rw [base47,arrives];exact recordedPorts.1)).2

theorem tagSeven (s : ℕ) (paid : hits base47 s) (stamp : 7∣s) : s=49 :=
  onlyOne base47 7 _ _ (by decide) (by rw [firstPaidDigit _ (by decide),Nat.zero_add];exact stamp)
    (by rw [firstPaidDigit _ (by decide)];decide) paid upperPaid

theorem actualPort (s : ℕ) (large : 2≤s) :
    hits base47 s ↔ s=49 ∨ Nat.Prime s ∧ s≠7 := by
  constructor
  · intro paid
    by_cases raw : 7∣s
    · exact Or.inl (tagSeven s paid raw)
    obtain ⟨r,hr,fee⟩ := Nat.exists_prime_and_dvd (by omega : s≠1)
    have honest := (retains _ firstPaidDigit r hr).mpr (sameSource _ hr
      (fun eq => raw (eq ▸ fee)))
    have same : s=r := onlyOne base47 _ _ _ hr
      (by rw [firstPaidDigit _ hr,Nat.zero_add];exact fee)
      (by rw [firstPaidDigit _ hr,Nat.zero_add]) paid honest
    exact Or.inr ⟨same ▸ hr,fun k => raw (by rw [k])⟩
  rintro (rfl|⟨pr,off⟩)
  · exact upperPaid
  exact (retains _ firstPaidDigit _ pr).mpr (sameSource _ pr off)

theorem litAt (s : ℕ) (ready : 2≤s) :
    compatiblePair (advance base47 s) ↔ s=47 ∨
      s≠5 ∧ Nat.Prime s ∧ Nat.Prime (s+2) := by
  rw [offsetPair,actualPort _ ready,actualPort _ (by omega)]
  constructor
  · rintro ⟨lower,upper⟩
    by_cases exceptional : s=47
    · exact Or.inl exceptional
    have light := upper.resolve_left (by omega)
    have high : s≠49 := by rintro rfl;exact (by decide : ¬Nat.Prime 51) light.1
    exact Or.inr ⟨by omega,(lower.resolve_left high).1,light.1⟩
  rintro (rfl|⟨miss,lo,hi⟩)
  · decide
  exact ⟨Or.inr ⟨lo,by rintro rfl;exact (by decide : ¬Nat.Prime 9) hi⟩,Or.inr ⟨hi,by omega⟩⟩

theorem launchPorts (n : ℕ) (adult : 2≤n) :
    J (advance base47 n) =
      if n=5 then 0 else if n=47 then 1 else J (ofNat n) := by
  rw [localRead,litAt _ adult]
  by_cases five : n=5
  · subst n;simp
  by_cases atClaim : n=47
  · subst n;simp
  have registered : ofNat n=advance (ofNat 0) n := by
    apply byRows
    intro M pos
    have row := turnRow (ofNat 0) n M pos
    rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add] at row
    rw [ofNat_val _ _ pos]
    exact ((Nat.mod_modEq _ _).trans row.symm).eq_of_lt_of_lt (Nat.mod_lt _ pos)
      ((advance _ _).lt _ pos)
  rw [if_neg five,if_neg atClaim,localRead,registered,offsetPair,ordinaryHits _ adult,
      ordinaryHits _ (by omega)]
  simp [Ne,atClaim,five]

end
end Core.ExactUpper
