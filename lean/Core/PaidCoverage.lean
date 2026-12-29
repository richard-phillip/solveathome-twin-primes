import Core.FixedOrChanging

/-!
# The exact name-dependent bill and one displacement with cofinal whole launch aliases
-/
namespace Core.PaidCoverage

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
open Core.FixedOrChanging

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

open Core.AllOldPeriods Core.FixedOrChanging

theorem visibleBank {x y : Branch} (hit : D x=1) (base : aligned y) (W : ℕ) :
    D (readAt x y (partialTime W backwardUnit))=1 ↔
      ∀ p, Nat.Prime p → p≤W → markedAt x p → clean y p := by
  change partialTime W backwardUnit∈lightSet x y ↔ _
  rw [activeArms hit base]
  constructor
  · intro period p hp seen due
    by_contra hidden
    have line := period p hp ⟨due,hidden⟩ 1
    rw [oldTime _ _ _ hp seen 1,pow_one] at line
    change p-1=0 at line
    have := hp.two_le
    omega
  intro raw p hp due
  exact freshTime _ _ _ hp (lt_of_not_ge fun seen => due.2 (raw p hp seen due.1))

/-- A single request covers every possible registered charge by feeding
one restricted source back into itself. There is no depth cutoff. -/
theorem coversName {y : Branch} (base : aligned y) (n : ℕ) (age : 2≤n)
    (live : D (advance y n)=1) :
    D (readAt (advance y n) y (partialTime (n+2) backwardUnit))=1 ↔
      Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [visibleBank live base]
  constructor
  · intro pass
    have all : D (together (advance y n) y)=1 := by
      rw [paidPrice _ _ base live]
      intro p hp seat
      obtain a|b := (ownRow base _ _ hp).mp seat
      · exact pass _ hp ((Nat.le_of_dvd (by omega : 0<n) a).trans (by omega)) seat
      exact pass _ hp (Nat.le_of_dvd (by omega) b) seat
    rw [←single,inOrder] at all
    exact atTwoTurns base age (by decide : 1+1≠1) ((rightSign _).mp all).1
      (by rw [launchOne];exact ((rightSign _).mp live).1)
  intro trueNames p hp _ touch
  have pair := (offsetPair _ _).mp ((rightSign _).mp live).1
  rcases (ownRow base _ _ hp).mp touch with lo|hi
  · have tag := ((Nat.dvd_prime trueNames.1).mp lo).resolve_left hp.ne_one
    subst p
    exact (retains _ base _ trueNames.1).mp pair.1
  have tag := ((Nat.dvd_prime trueNames.2).mp hi).resolve_left hp.ne_one
  subst p
  exact (retains _ base _ trueNames.2).mp pair.2

theorem distinctAreas (H : ℕ) :
    ∃ y, aligned y ∧ noPause y ∧
      ∃ p>H+13, ∃ hp : Nat.Prime p,
        (∀ M, 0<M → M≤H+13 → (localClock p hp).val M=0) ∧
        (∀ x, readAt x y (localClock p hp)≠x) ∧
        (∀ v, ∃ S : Finset ℕ, S.card≤8 ∧ ∀ n∉S,
          products (readAt (advance y n) y v)
            (readAt (advance y n) y (together v (localClock p hp)))) ∧
        ∀ W B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
          D (back y n)=0 ∧ bothArms (advance y n) y (localClock p hp) ∧
          (∀ v, bothArms (advance y n) y (partialTime W v)) ∧
          D (readAt (advance y n) y (partialTime W backwardUnit))=1 ∧
          (∀ M, 0<M → M≤W → (readAt (advance y n) y (partialTime W backwardUnit)).val M=n%M) ∧
          (∀ j, D (readAt (advance y n) y (ofNat j))≠0 ↔ j=0) ∧
          ∀ w, compatiblePair w → D (readAt (advance y n) y w)=0 := by
  obtain ⟨y,base,ready,_,_,p,high,hp,silent,moving,_,_,late⟩ := wholeAlias H
  refine ⟨y,base,ready,p,high,hp,silent,moving,shiftedHistory y y base p hp,fun W B => ?_⟩
  obtain ⟨F,_,obey⟩ := bankReturn y base W
  obtain ⟨n,large,lo,off,bright,dark,check,avoid⟩ := late (B+F.sup id)
  have repeatable := obey n (fun edge => large.not_ge ((Finset.le_sup (f:=id) edge).trans
    (Nat.le_add_left _ _))) bright
  refine ⟨n,by omega,lo,off,bright,dark,check,repeatable,
    (preservesAtZero (repeatable _)).trans bright,?_,avoid⟩
  intro M pos prior
  rw [registration _ _ _ _ pos prior,ofNat_val _ _ pos]

end
end Core.PaidCoverage
