import Core.HistoryInvariance

/-!
# Every old time extends to an exact two-product period at all but finitely many bright registered labels
-/
namespace Core.AllOldPeriods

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
open Core.HistoryInvariance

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

def partialTime (H : ℕ) (v : Branch) : Branch :=
  assemble (fun p => if p≤H then v else ofNat 0)

theorem oldTime (H : ℕ) (v : Branch) (p : ℕ) (hp : Nat.Prime p) (seen : p≤H)
    (k : ℕ) : (partialTime H v).val (p^k)=v.val (p^k) := by
  rw [partialTime,installed _ _ hp,if_pos seen]

theorem freshTime (H : ℕ) (v : Branch) (p : ℕ) (hp : Nat.Prime p) (new : H<p) :
    clean (partialTime H v) p := by
  intro k
  rw [partialTime,installed _ _ hp,if_neg new.not_ge,ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]

theorem book (H : ℕ) (v : Branch) (M : ℕ) (pos : 0<M) (small : M≤H) :
    (partialTime H v).val M=v.val M :=
  fromPowers _ _ _ pos fun _ hp factor => oldTime _ _ _ hp ((Nat.le_of_dvd pos factor).trans small)

theorem registration (y : Branch) (H n : ℕ) (M : ℕ) (pos : 0<M) (small : M≤H) :
    (readAt (advance y n) y (partialTime H backwardUnit)).val M=(ofNat n).val M := by
  have row := (joinRow (advance y n) (scaleBy (partialTime H backwardUnit) y) M pos).trans
    ((turnRow _ _ _ pos).add (productRow _ _ _))
  rw [book _ _ _ pos small,show backwardUnit.val M=M-1 by rfl] at row
  have off : y.val M+n+(M-1)*y.val M=n+M*y.val M := by
    have eq : (M-1)*y.val M + y.val M=M*y.val M := by
      conv => lhs; rhs; rw [←Nat.one_mul (y.val M)]
      rw [←Nat.add_mul,Nat.sub_add_cancel pos]
    rw [←eq];omega
  rw [off] at row
  rw [ofNat_val _ _ pos]
  have hold := (Nat.modEq_zero_iff_dvd.mpr (dvd_mul_right M (y.val M))).add_left n
  rw [Nat.add_zero] at hold
  exact ((row.trans hold).trans (Nat.mod_modEq n M).symm).eq_of_lt_of_lt
    ((readAt _ _ _).lt _ pos) (Nat.mod_lt _ pos)

theorem finiteBill (x : Branch) (H : ℕ) :
    ∃ W : Finset ℕ, W.card≤2*H ∧ ∀ n∉W, compatiblePair (advance x n) →
      ∀ p, Nat.Prime p → p≤H → ¬markedAt (advance x n) p := by
  induction H with
  | zero => exact ⟨∅,by simp,fun _ _ _ p hp cap => False.elim (hp.pos.not_ge cap)⟩
  | succ H old =>
    obtain ⟨A,size,avoid⟩ := old
    by_cases tag : Nat.Prime (H+1)
    · obtain ⟨B,extra,last⟩ := twoSlots _ _ tag (turnInjective x _ tag)
      refine ⟨A∪B,(Finset.card_union_le _ _).trans (by omega),?_⟩
      intro n safe visit p hp cap
      by_cases fan : p=H+1
      · rw [fan]
        exact last n (fun yes => safe (Finset.mem_union_right _ yes)) visit
      exact avoid n (fun yes => safe (Finset.mem_union_left _ yes)) visit _ hp (by omega)
    refine ⟨A,by omega,?_⟩
    intro n safe visit p hp cap
    exact avoid n safe visit p hp (by_contra fun late => tag ((by omega : p=H+1) ▸ hp))

theorem bankReturn (y : Branch) (sky : aligned y) (H : ℕ) :
    ∃ W : Finset ℕ, W.card≤2*H ∧ ∀ n∉W, D (advance y n)=1 →
      ∀ v, bothArms (advance y n) y (partialTime H v) := by
  obtain ⟨W,cap,off⟩ := finiteBill y H
  refine ⟨W,cap,fun n free lit v => ?_⟩
  rw [←allReadings lit sky,activeArms lit sky]
  intro p hp bill
  exact freshTime _ _ _ hp (lt_of_not_ge fun tooSmall =>
    off n free ((rightSign _).mp lit).1 _ hp tooSmall bill.1)

end
end Core.AllOldPeriods
