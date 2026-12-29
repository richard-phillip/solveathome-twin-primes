import Core.FreeReading

/-!
# One moving period for the whole scalar records of cofinally many false launches
-/
namespace Core.CommonAlias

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
open Core.FreeReading

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign
open Core.SameDisplacement Core.StoredInput Core.UniqueScalar Core.AffineRow

open Core.UpperReturn Core.FreeReading Core.ClockKernel

theorem signedLine {y : Branch} (base : aligned y) (n : ℕ) (prime : Nat.Prime n)
    (odd : 2<n) (live : D (advance y n)=1) (u : Branch) :
    D (readAt (advance y n) y u)≠0 ↔ bothArms (advance y n) y u := by
  have pair := ((rightSign _).mp live).1
  have stamped := (offsetPair _ _).mp pair
  have lower := (retains y base n prime).mp stamped.1
  have cleanLower : clean (scaleBy u y) n := by
    intro k
    change (u.val (n^k)*y.val (n^k))%(n^k)=0
    rw [lower k,Nat.mul_zero,Nat.zero_mod]
  have mark := turnRow y n _ prime.pos
  rw [base _ prime,Nat.zero_add] at mark
  have dark := keepsLower n 1 prime odd.ne' pair cleanLower
    ((mark.dvd_iff (dvd_refl _)).mpr (dvd_refl _))
  rw [single] at dark
  rw [←allReadings live base]
  change D (readAt _ _ _)≠0 ↔ D (readAt _ _ _)=1
  refine ⟨fun seen => ?_,fun bright => by rw [bright];decide⟩
  exact ((threeValues _).resolve_left fun neg => dark (((leftSign _).mp neg).1)).resolve_left seen

theorem noPhysical {y : Branch} (base : aligned y) (n : ℕ) (prime : Nat.Prime n)
    (odd : 2<n) (live : D (advance y n)=1) (fraud : ¬Nat.Prime (n+2)) :
    (∀ j, D (readAt (advance y n) y (ofNat j))≠0 ↔ j=0) ∧
    (∀ w, compatiblePair w → D (readAt (advance y n) y w)=0) := by
  obtain ⟨p,pr,tag⟩ := newDebt base _ prime.two_le live fraud
  have law (u : Branch) : D (readAt (advance y n) y u)≠0 → clean u p := fun hit =>
    (activeArms live base u).mp ((allReadings live base u).mpr
       ((signedLine base _ prime odd live u).mp hit)) p pr tag
  constructor
  · intro j
    exact ⟨fun hit => cleanScalar _ _ pr (law _ hit),fun zero => by
      rw [zero,originRead,live];decide⟩
  intro w eligible
  by_contra fires
  have arm := (signedLine base _ prime odd live w).mp fires
  exact fraud (forwardName prime.two_le live base w eligible
    ((allReadings live base w).mpr arm)).2

theorem wholeAlias (H : ℕ) :
    ∃ y, aligned y ∧ noPause y ∧
      (∀ m, 2≤m → m≤H+11 → ∀ k, D (play y m k)=D (ofNat m)) ∧
      (∀ n b, forwardReading (advance y n) b=0) ∧
      ∃ p>H+13, ∃ hp : Nat.Prime p,
        (∀ M, 0<M → M≤H+13 → (localClock p hp).val M=0) ∧
        (∀ x, readAt x y (localClock p hp)≠x) ∧
        ∃ T, (∀ n>T, D (advance y n)=1 → bothArms (advance y n) y (localClock p hp)) ∧
          ∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
            D (back y n)=0 ∧ bothArms (advance y n) y (localClock p hp) ∧
            (∀ j, D (readAt (advance y n) y (ofNat j))≠0 ↔ j=0) ∧
            ∀ w, compatiblePair w → D (readAt (advance y n) y w)=0 := by
  obtain ⟨y,base,book,_,_,_,lost,tape,late⟩ := oldCalibration H
  obtain ⟨m,large,first,unpaid,pass,_,_⟩ := late 2
  obtain ⟨p,pr,stamp⟩ := newDebt base _ first.two_le pass unpaid
  have high : H+13<p := by
    by_contra! prior
    apply stamp.2
    intro k
    have pos := pow_pos pr.pos k
    have old := book k _ pos (pow_dvd_pow_of_dvd (Nat.dvd_factorial pr.pos prior) k)
    exact old.1.trans (by rw [ofNat_val _ _ pos,Nat.zero_mod])
  have clean3 : clean y 3 := by
    intro k
    have pos := pow_pos (by decide : 0<3) k
    have old := book k _ pos (pow_dvd_pow_of_dvd (Nat.dvd_factorial
      (by decide : 0<3) (by omega : 3≤H+13)) k)
    exact old.1.trans (by rw [ofNat_val _ _ pos,Nat.zero_mod])
  have stops (n : ℕ) (after : m+2<n) (hot : D (advance y n)=1) :
      bothArms (advance y n) y (localClock p pr) :=
    armAt base _ pr _ hot (separate base _ pr m n after pass hot stamp.1)
  refine ⟨y,base,(endPrice _).mpr ⟨base,3,by decide,by decide,clean3⟩,tape,lost,
    p,high,pr,?_,fun x => changes x _ _ pr stamp.2,m+2,stops,?_⟩
  · intro M pos small
    rw [localClock,offPrime _ _ _ _ _ pos (fun d => high.not_ge ((Nat.le_of_dvd pos d).trans small)),
      ofNat_val _ _ pos,Nat.zero_mod]
  intro B
  obtain ⟨n,above,lower,bad,light,_,miss⟩ := late (B+m+2)
  exact ⟨n,by omega,lower,bad,light,miss,stops _ (by omega) light,
    noPhysical base _ lower (by omega) light bad⟩

end
end Core.CommonAlias
