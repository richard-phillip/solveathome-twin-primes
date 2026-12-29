import Core.SameDisplacement

/-!
# The late turn can change on every request while the origin stays fixed
-/
namespace Core.MovingRequest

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
open Core.SameDisplacement

open Core.SourceWord Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.CounterTurn Core.SeatedWord Core.WholeMirror

def lateRuns (y : Branch) : Prop :=
  ∀ B H, ∃ n>B, ∀ k<H, D (carryTo (advance y n) y k)=1

theorem launchZero (y : Branch) (n : ℕ) :
    play y n 0=ofNat n := by
  apply byRows
  intro M h
  have row := launch y n 0 _ h
  rw [Nat.zero_mul,Nat.add_zero] at row
  rw [ofNat_val _ _ h]
  exact (row.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt ((play _ _ _).lt _ h) (Nat.mod_lt _ h)

theorem launchOne (y : Branch) (n : ℕ) : play y n 1=advance y n := by
  simpa only [zeroTimes,Nat.zero_add] using (inOrder y n 0).symm

theorem direct (y : Branch) (n : ℕ) (old : 2≤n) (calibrated : adjustable y)
    (two : ∃ i j : ℕ, i≠j ∧ D (play y n i)=1 ∧ D (play y n j)=1) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨i,j,gap,one,both⟩ := two
  exact atTwoTurns (levelOne y calibrated) old gap
    ((rightSign _).mp one).1 ((rightSign _).mp both).1

/-- An unlimited positive bank on one displacement can use a different
whole address on *each* request. Only the late launch needs a second
sample. No timing relation connects the calibration and request. -/
theorem twoStages (y : Branch) (early : adjustable y) :
    (∀ B, ∃ n>B, ∃ i j, i≠j ∧ D (play y n i)=1 ∧ D (play y n j)=1) →
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  intro present B
  obtain ⟨n,high,law⟩ := present (B+2)
  exact ⟨n,by omega,direct _ _ (by omega) early law⟩

theorem ordinaryLift (y : Branch) (n : ℕ) (clear : neutral y)
    (hp : Nat.Prime n) (upper : Nat.Prime (n+2)) (k : ℕ) :
    D (carryTo (advance y n) y k)=1 := by
  have live := (naturalName _ hp.two_le).mpr ⟨hp,upper⟩
  have ordinary : advance y n=together (ofNat n) y := by rw [swaps,atNameRow]
  exact (signSame (quietAddition clear _ _)).trans
    ((congrArg D ordinary).trans (((periods y).mpr clear _).trans live))

theorem nativeLaunch :
    (∃ y, lateRuns y) ↔ ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,flame⟩
    have ready : adjustable y := by
      intro H
      obtain ⟨n,_,start⟩ := flame 0 H
      exact ⟨advance y n,fun k range => ((rightSign _).mp (start k range)).1⟩
    apply twoStages y ready
    intro b
    obtain ⟨n,late,shout⟩ := flame b 2
    refine ⟨n,late,1,2,by decide,?_,?_⟩
    · rw [←zero_add 1,←inOrder];exact shout 0 (by decide)
    · rw [←show 1+1=2 from rfl,←inOrder];exact shout 1 (by decide)
  intro supply
  have valid : neutral (ofNat 0) := by
    rw [←periods,hideBinary]
    exact ⟨rfl,fun _ _ _ _ => rfl⟩
  refine ⟨ofNat 0,fun B H => ?_⟩
  obtain ⟨n,large,lower,higher⟩ := supply B
  exact ⟨n,large,fun k _ => ordinaryLift _ _ valid lower higher _⟩

theorem darkCut {y : Branch} {p : ℕ} (hp : Nat.Prime p) (skew : y.val p≠0)
    (z : Branch) : ∃ k<p+p, D (carryTo z y k)≠1 := by
  by_contra! law
  exact skew (firstEscape _ _ _ hp fun k j => ((rightSign _).mp (law k j)).1)

end
end Core.MovingRequest
