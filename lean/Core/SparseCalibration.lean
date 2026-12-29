import Core.BothTimestamps
import Core.RecurringAlias

/-!
# A fixed source hostile to any finite repeat count above one and two independent losses
-/
namespace Core.SparseCalibration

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
open Core.BothTimestamps

open Core.CounterTurn Core.SourceWord Core.PersistentSign
open Core.AffineRow Core.SignedPeriod Core.SameDisplacement Core.MovingRequest
open Core.StoredInput Core.RecurringAlias Core.PulseControl Core.FreshLaunch
open Core.JointBooking Core.OrbitLedger Core.ReflectionTape Core.UpperReturn Core.WholeMirror

/-- A single occurrence of the true pair would calibrate arbitrarily
long survival, independent of whether late pairs ever occur again. -/
theorem externalProbe (y : Branch) (early : adjustable y) :
    (∀ B, ∃ n>B, D (advance y n)≠0 ∧ D (back y n)≠0) →
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  intro lights B
  obtain ⟨n,high,up,down⟩ := lights (B+1)
  exact ⟨n,by omega,oppositeSupply _ _ (by omega) (levelOne _ early) up down⟩

theorem zeroZero : neutral (ofNat 0) := by
  rw [←WholeReturn.periods,WholeReturn.hideBinary]
  exact ⟨rfl,fun _ _ _ _ => rfl⟩

theorem anyOldPair (y : Branch) (old : adjustable y) (n k : ℕ) (name : Nat.Prime n)
    (target : ¬Nat.Prime (n+2)) (now : D (advance y n)=1) (later : k≠0) :
    ¬compatiblePair (carryTo (advance y n) y k) := by
  intro paid
  rw [Core.SeatedWord.inOrder] at paid
  have present := ((rightSign _).mp now).1
  rw [←launchOne] at present
  exact target (atTwoTurns (levelOne y old) name.two_le
    (show 1≠k+1 by omega) present paid).2

theorem dualEvidence :
    (∃ y : Branch, adjustable y ∧ ∀ B, ∃ n>B, D (advance y n)≠0 ∧ D (back y n)≠0) ↔
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,ok,signs⟩
    exact externalProbe _ ok signs
  intro raw
  refine ⟨ofNat 0,?_,?_⟩
  · refine fun _ => ⟨backwardUnit,fun k _ => ?_⟩
    exact (nativeSame (quietAddition zeroZero _ _)).mpr backward_passes
  intro B
  obtain ⟨s,high,hp,hq⟩ := raw B
  refine ⟨s,high,?_,?_⟩
  · have light := ordinaryLift _ _ zeroZero hp hq 0
    rw [zeroTimes] at light
    rw [light];decide
  rw [fixedBack,swaps,(WholeReturn.periods _).mpr zeroZero _,turnOver,(naturalName _ hp.two_le).mpr
    ⟨hp,hq⟩]
  decide

theorem wrongTime (H : ℕ) (pos : 0<H) :
    ∃ y : Branch, aligned y ∧ remembers y H ∧ byTime y ∧ byAngle y ∧
      (∀ n b, forwardReading (advance y n) b=0) ∧
      (∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
        (∀ k>0, ¬compatiblePair (carryTo (advance y n) y k)) ∧ D (back y n)=0) := by
  obtain ⟨y,cal,old,paid,angles,dark⟩ := oneOrbit H pos
  refine ⟨y,cal,old,paid,angles,dark,?_⟩
  intro B
  obtain ⟨n,large,⟨⟨oldN,hp,dead⟩,lit,_⟩,_⟩ := paid 1 1 B (by unfold FreshLaunch.admissible;decide)
  have fee := turnRow y n _ hp.pos
  rw [cal _ hp,Nat.zero_add] at fee
  have bright := (rightSign _).mpr ⟨lit,n,hp,Or.inl
    ((fee.dvd_iff (dvd_refl _)).mpr (dvd_refl _))⟩
  refine ⟨n,large,hp,dead,bright,?_,?_⟩
  · intro k big live
    rw [Core.SeatedWord.inOrder] at live
    have input := lit
    rw [←launchOne] at input
    exact dead (atTwoTurns cal hp.two_le (show 1≠k+1 by omega) input live).2
  by_contra cost
  exact dead (oppositeSupply _ _ hp.two_le cal (by rw [bright];decide) cost).2

end
end Core.SparseCalibration
