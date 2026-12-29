import Core.FaithfulPhase

/-!
# Source-defined return cost on the native tape with no selected prime receiver
-/
namespace Core.SignedReturnCost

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
open Core.FaithfulPhase

open Core.SourceWord Core.SignedPeriod Core.MovingRequest Core.SilentReference Core.UniqueScalar
open Core.SameDisplacement Core.AffineRow Core.UnsignedProbe Core.OnePaidPilot Core.SeatedWord
open Core.TapeRepeat Core.SparseCalibration Core.WholeReprise Core.WholeReturn Core.OneExtraLight
open Core.WholeMirror Core.BothTimestamps Core.CounterTurn Core.UniqueSign

theorem pulseLaw (x y : Branch) (source : seatHeld y) (live : D x=1) :
    D (together x (scaleBy y y))≠0 ↔
    ∀ w, compatiblePair w → D (together x (scaleBy w y))=1 := by
  have entry := (anchorPrice _).mp source
  have same (w : Branch) (good : compatiblePair w) := sameCost x y live entry _ good
  rw [unsignedSquare x y live entry]
  constructor
  · intro history w hot
    apply (same _ hot).mpr
    rw [←single]
    exact history _
  intro all
  have test := (same _ backward_passes).mp (all _ backward_passes)
  rw [←single] at test
  exact simplePlus entry 0 1 (by decide) (by rw [zeroTimes];exact live) test

theorem nameFromSquare (y : Branch) (probe : seatHeld y) (n : ℕ) (big : 2≤n)
    (hit : D (advance y n)=1) (echo : D (together (advance y n) (scaleBy y y))≠0) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  have owed := (unsignedSquare _ _ hit ((anchorPrice _).mp probe)).mp echo
  have other := owed 1
  rw [inOrder] at other
  have launch := ((rightSign _).mp hit).1
  rw [←launchOne] at launch
  exact atTwoTurns ((anchorPrice _).mp probe) big (by omega : 1≠1+1)
    launch ((rightSign _).mp other).1

theorem integerCore (B : ℕ) (pos : 0<B) :
    (∃ y, noPause y ∧ ∃ n>B,
      D (advance y n)=1 ∧ D (together (advance y n) (scaleBy y y))≠0) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,bank,n,late,stamp,other⟩
    exact ⟨n,late,nameFromSquare y (unsignedGauge y bank) n (by omega) stamp other⟩
  rintro ⟨n,late,lo,hi⟩
  have still : aligned (ofNat 0) := fun p hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod]
  have reserve : noPause (ofNat 0) := (endPrice _).mpr
    ⟨still,3,by decide,by decide,fun k => by
      rw [ofNat_val _ _ (pow_pos (by decide : 0<3) _),Nat.zero_mod]⟩
  have run : keepsAll (advance (ofNat 0) n) (ofNat 0) := ordinaryLift _ _ zeroZero lo hi
  have lit := run 0
  rw [zeroTimes] at lit
  exact ⟨ofNat 0,reserve,n,late,lit,(unsignedSquare _ _ lit still).mpr run⟩

theorem allClocksMiss (W : ℕ) :
    ∃ y, noPause y ∧
      (∀ m, 2≤m → m≤W+11 → ∀ j, D (play y m j)=D (ofNat m)) ∧
      (∀ t b, forwardReading (advance y t) b=0) ∧
      ∀ B, ∃ n>B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
        appearsAt y n={1} ∧ D (back y n)=0 ∧ D (advance y n)=1 ∧
        D (together (advance y n) (scaleBy y y))=0 ∧
        ∀ w, compatiblePair w → D (together (advance y n) (scaleBy w y))≠1 := by
  obtain ⟨y,ready,laws,night,draw⟩ := Core.NativeTransfer.bankOnly W
  have entry := unsignedGauge _ ready
  have pins := (anchorPrice _).mp entry
  refine ⟨y,ready,laws,night,?_⟩
  intro B
  obtain ⟨n,high,hp,off,fee,mirror⟩ := draw B
  have key : D (play y n 1)=1 := by
    have due : 1∈signedMultipliers y n := fee.symm ▸ Set.mem_singleton _
    exact due
  have lit := key
  rw [launchOne] at lit
  have no : D (together (advance y n) (scaleBy y y))=0 := by
    by_contra carry
    exact off (nameFromSquare _ entry n hp.two_le lit carry).2
  have calm : D (together (advance y n) y)≠1 := by
    intro shift
    rw [←single,inOrder] at shift
    have escaped : 1+1∈signedMultipliers y n := shift
    rw [fee,Set.mem_singleton_iff] at escaped
    omega
  refine ⟨n,high,hp,off,?_,mirror,lit,no,fun w ok seen =>
    calm ((sameCost _ _ lit pins w ok).mp seen)⟩
  rcases completeRecord _ _ hp.two_le pins with subs|ok
  · have self : 1∈appearsAt y n := ⟨by decide,by rw [key];decide⟩
    exact Set.Subset.antisymm (fun k inside => Set.mem_singleton_iff.mpr (subs inside self))
      (Set.singleton_subset_iff.mpr self)
  exact (off ok.2.2.1).elim

end
end Core.SignedReturnCost
