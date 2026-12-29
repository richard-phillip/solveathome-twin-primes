import Core.ControlSeparation

/-!
# Calibrate by moving the authentic cancellation in both directions
-/
namespace Core.SilentReference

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
open Core.ControlSeparation

open Core.SignedPeriod Core.AffineRow Core.OrbitFailure Core.MovingRequest Core.SourceWord
open Core.HeldRow Core.SameDisplacement Core.BothTimestamps Core.CounterTurn
open Core.SparseCalibration Core.UpperReturn

/-- A true cancellation at the backward unit. Both entries are read
on the same completed displacement before their tags are forgotten. -/
def seatHeld (y : Branch) : Prop :=
  ∀ k, J (carryTo backwardUnit y k)=1 ∧
    J (reverse (carryTo backwardUnit y k))=1

theorem blankOrigin (y : Branch) (k : ℕ) (paid : aligned y)
    (p : ℕ) (hp : Nat.Prime p) : ¬markedAt (carryTo backwardUnit y k) p := by
  have row := carryLaw backwardUnit y k _ hp.pos
  rw [paid _ hp,Nat.mul_zero,Nat.add_zero] at row
  have oldRow := row.eq_of_lt_of_lt ((carryTo _ _ _).lt _ hp.pos) (backwardUnit.lt _ hp.pos)
  rw [markedAt,oldRow]
  have first := hp.two_le
  change ¬ (p∣p-1 ∨ p∣p-1+2)
  intro bill
  rcases bill with low|high
  · exact (Nat.le_of_dvd (by omega) low).not_gt (by omega)
  have penny := Nat.dvd_sub high (dvd_refl p)
  rw [show p-1+2-p=1 by omega] at penny
  exact hp.not_dvd_one penny

theorem lightSeat (y : Branch) (alignedY : aligned y) : seatHeld y := by
  intro k
  have unit := blankOrigin y k alignedY
  constructor
  · rw [localRead,if_pos (show compatiblePair (carryTo backwardUnit y k) from
      fun p j hp => quietSite _ _ hp (unit _ hp) j)]
  rw [localRead,if_pos (show compatiblePair (reverse (carryTo backwardUnit y k)) from
    fun p j hp => quietSite _ _ hp (mirrorFee _ _ hp (unit _ hp)) j)]

theorem calibrated (y : Branch) :
    adjustable y ↔ seatHeld y := by
  constructor
  · exact fun supply => lightSeat _ (levelOne _ supply)
  intro bill H
  refine ⟨backwardUnit,fun k _ => ?_⟩
  have lit := (bill k).1
  rw [localRead] at lit
  split at lit
  · assumption
  contradiction

theorem anchorPrice (y : Branch) :
    seatHeld y ↔ aligned y := by
  exact ⟨fun h => levelOne _ ((calibrated _).mpr h),lightSeat y⟩

theorem firstTransfer (B : ℕ) (late : 0<B) :
    (∃ y : Branch, seatHeld y ∧ ∃ n>B, D (advance y n)≠0 ∧ D (back y n)≠0) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,tests,n,big,call,echo⟩
    exact ⟨n,big,oppositeSupply y n (by omega) ((anchorPrice _).mp tests) call echo⟩
  rintro ⟨n,big,lo,hi⟩
  have read := (naturalName n lo.two_le).mpr ⟨lo,hi⟩
  have cold : seatHeld (ofNat 0) := (anchorPrice _).mpr fun p hp =>
    by rw [ofNat_val _ _ hp.pos,Nat.zero_mod]
  refine ⟨ofNat 0,cold,n,big,?_,?_⟩
  · rw [show advance (ofNat 0) n=ofNat n by
      apply byRows;intro M pm;simp [advance,pm.ne',ofNat_val _ _ pm],read];decide
  · rw [fixedBack,WholeMirror.swaps,(WholeReturn.periods _).mpr zeroZero _,turnOver,read];decide

end
end Core.SilentReference
