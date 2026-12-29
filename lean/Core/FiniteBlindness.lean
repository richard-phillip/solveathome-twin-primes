import Core.TwoScars

/-!
# A fixed period may omit any fixed finite family of active components
-/
namespace Core.FiniteBlindness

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
open Core.TwoScars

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

open Core.ExactUpper Core.TwoScars

def oldBlind (y u : Branch) (H : ℕ) : Prop :=
  ∀ p, Nat.Prime p → ¬clean y p → clean u p → p≤H

def survives (y u : Branch) : Prop :=
  ∀ B, ∃ n>B, 2≤n ∧ D (advance y n)=1 ∧ bothArms (advance y n) y u

theorem afterOld (y u : Branch) (H : ℕ) (base : aligned y)
    (cover : oldBlind y u H) :
    ∃ W : Finset ℕ, W.card≤2*H ∧ ∀ n∉W, 2≤n → D (advance y n)=1 →
      bothArms (advance y n) y u → Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨W,size,untouched⟩ := finiteBill y H
  refine ⟨W,size,fun n fine adult live returnTime => ?_⟩
  have bill := (activeArms live base u).mp ((allReadings live base u).mpr returnTime)
  have all : bothArms (advance y n) y (partialTime (n+2) backwardUnit) := by
    rw [←allReadings live base,activeArms live base]
    intro p hp weight
    exact (untouched n fine ((rightSign _).mp live).1 _ hp
      (cover p hp weight.2 (bill p hp weight)) weight.1).elim
  exact (coversName base n adult live).mp ((preservesAtZero all).trans live)

theorem eventual (y u : Branch) (H : ℕ) (base : aligned y)
    (mask : oldBlind y u H) (late : survives y u) :
    ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨W,_,price⟩ := afterOld _ _ _ base mask
  intro B
  obtain ⟨n,large,size,good,solid⟩ := late (B + W.sup id)
  have free : n∉W := fun here =>
    large.not_ge ((Finset.le_sup (f:=id) here).trans (Nat.le_add_left _ _))
  exact ⟨n,by omega,price n free size good solid⟩

theorem fixedCenter :
    (∃ y, noPause y ∧ ∃ u H, oldBlind y u H ∧ survives y u) ↔
    ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,run,u,H,clear,paid⟩
    exact eventual y u H ((anchorPrice _).mp (unsignedGauge _ run)) clear paid
  intro ordinary
  have honest : aligned (ofNat 0) := fun p hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod]
  have absent (p : ℕ) (hp : Nat.Prime p) : clean (ofNat 0) p := fun k => by
    rw [ofNat_val _ _ (pow_pos hp.pos k),Nat.zero_mod]
  refine ⟨ofNat 0,(endPrice _).mpr ⟨honest,3,by decide,by decide,absent _ (by decide)⟩,
    ofNat 1,0,fun p hp debt => False.elim (debt (absent _ hp)),fun B => ?_⟩
  obtain ⟨n,high,lower,upper⟩ := ordinary B
  have word := ordinaryLift _ _ zeroZero lower upper 0
  rw [zeroTimes] at word
  refine ⟨n,high,lower.two_le,word,?_⟩
  rw [←allReadings word honest,activeArms word honest]
  exact fun p hp price => False.elim (price.2 (absent _ hp))

theorem lostPower (y u : Branch) (base : aligned y)
    (late : ∀ B, ∃ n>B, 2≤n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
      bothArms (advance y n) y u) :
    ∀ H, ∃ p>H, Nat.Prime p ∧ ¬clean y p ∧ clean u p := by
  intro H
  by_contra failure
  have cover : oldBlind y u H := fun p hp due quiet =>
    le_of_not_gt fun large => failure ⟨p,large,hp,due,quiet⟩
  obtain ⟨S,_,honest⟩ := afterOld _ _ _ base cover
  obtain ⟨n,high,size,fake,bright,bill⟩ := late (S.sup id)
  exact fake (honest n (fun old => high.not_ge (Finset.le_sup (f:=id) old))
    size bright bill).2

end
end Core.FiniteBlindness
