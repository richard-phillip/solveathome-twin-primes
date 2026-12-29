import Core.AllOldPeriods

/-!
# Registration before or after the scalar probes and the unbounded false alternatives on a single source
-/
namespace Core.FixedOrChanging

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
open Core.AllOldPeriods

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

open Core.AllOldPeriods

theorem paired {x y u : Branch} (line : bothArms x y u) (v : Branch) :
    products (readAt x y v) (readAt x y (together v u)) := by
  obtain ⟨forward,backward⟩ := line v
  exact ⟨forward,backward,by rw [D,D,forward,backward]⟩

theorem preservesAtZero {x y u : Branch} (line : bothArms x y u) :
    D (readAt x y u)=D x := by
  have eq : together (ofNat 0) u=u := by
    apply byRows
    intro M pos
    have bill := joinRow (ofNat 0) u M pos
    rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add] at bill
    exact bill.eq_of_lt_of_lt ((together _ _).lt _ pos) (u.lt _ pos)
  have hold := (paired line (ofNat 0)).2.2
  rwa [eq,originRead] at hold

theorem diagonal {x y : Branch} (start : D x=1) (base : aligned y) :
    (∀ H, bothArms x y (partialTime H backwardUnit)) ↔
      ∀ u, bothArms x y u := by
  refine ⟨fun test u => ?_,fun every H => every _⟩
  rw [←allReadings start base,activeArms start base]
  intro p hp price
  have cleanNow := (activeArms start base _).mp ((allReadings start base _).mpr
    (test p)) p hp price 1
  rw [oldTime _ _ _ hp (le_refl _) 1,pow_one] at cleanNow
  change p-1=0 at cleanNow
  exact False.elim (by have := hp.two_le;omega)

theorem physicalLine (B : ℕ) :
    (∃ y, noPause y ∧ ∃ n>B, 2≤n ∧ D (advance y n)=1 ∧
      ∀ H, bothArms (advance y n) y (partialTime H backwardUnit)) ↔
     ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [←integerTransfer]
  constructor
  · rintro ⟨y,run,n,late,adult,lit,bank⟩
    have base := (anchorPrice _).mp (unsignedGauge _ run)
    exact ⟨y,run,n,late,adult,lit,backwardUnit,backward_passes,
      (allReadings lit base _).mpr ((diagonal lit base).mp bank _)⟩
  rintro ⟨y,run,n,late,adult,lit,bright⟩
  have pilot := unsignedGauge _ run
  have base := (anchorPrice _).mp pilot
  have next := (twoWays _ _ lit pilot).mp bright _ backward_passes
  have goal := (sameCost _ _ lit base _ backward_passes).mp next
  have pay := (paidPrice _ _ base lit).mp goal
  refine ⟨y,run,n,late,adult,lit,(diagonal lit base).mpr fun u => ?_⟩
  rw [←allReadings lit base,activeArms lit base]
  exact fun p hp due => False.elim (due.2 (pay p hp due.1))

/-- One history, independent of every future cutoff, every old time, and
every label. The returned label at each request is stable through all
subdivisions. Enlarging the scalar bank can require a different label. -/
theorem swapped (H : ℕ) :
    ∃ y, aligned y ∧ noPause y ∧
      (∀ m, 2≤m → m≤H+11 → ∀ k, D (play y m k)=D (ofNat m)) ∧
      (∀ n b, forwardReading (advance y n) b=0) ∧
      ∀ W, ∃ T, (∀ n>T, D (advance y n)=1 →
        ∀ v, bothArms (advance y n) y (partialTime W v)) ∧
        ∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
          D (back y n)=0 ∧
          (∀ v, bothArms (advance y n) y (partialTime W v)) ∧
          D (readAt (advance y n) y (partialTime W backwardUnit))=1 ∧
          (∀ M, 0<M → M≤W → (readAt (advance y n) y (partialTime W backwardUnit)).val M=n%M) ∧
          (∀ j, D (readAt (advance y n) y (ofNat j))≠0 ↔ j=0) ∧
          ∀ w, compatiblePair w → D (readAt (advance y n) y w)=0 := by
  obtain ⟨y,base,gauge,tape,raw,p,_,hp,_,_,_,_,late⟩ := wholeAlias H
  refine ⟨y,base,gauge,tape,raw,fun W => ?_⟩
  obtain ⟨S,_,law⟩ := bankReturn y base W
  let T := S.sup id
  have period (n : ℕ) (high : n>T) := law n
    (fun inside => high.not_ge (Finset.le_sup (f:=id) inside))
  refine ⟨T,period,fun B => ?_⟩
  obtain ⟨n,big,prime,dark,live,off,_,noMatch⟩ := late (B+T)
  have same := period n (by omega) live
  refine ⟨n,by omega,prime,dark,live,off,same,(preservesAtZero (same backwardUnit)).trans live,?_,noMatch⟩
  intro M pos known
  rw [registration _ _ _ _ pos known,ofNat_val _ _ pos]

end
end Core.FixedOrChanging
