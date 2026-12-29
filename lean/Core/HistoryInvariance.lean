import Core.EightExceptions

/-!
# A common shift on the entire ordinary tape including the unlit and negative readings
-/
namespace Core.HistoryInvariance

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
open Core.EightExceptions

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign
open Core.SameDisplacement Core.StoredInput Core.UniqueScalar Core.AffineRow

open Core.FreeReading Core.CommonAlias Core.EightExceptions

def products (x z : Branch) : Prop :=
  J z=J x ∧ J (reverse z)=J (reverse x) ∧ D z=D x

theorem editHistory (x z : Branch) (p : ℕ) (hp : Nat.Prime p)
    (elsewhere : ∀ r, Nat.Prime r → r≠p → ∀ k, z.val (r^k)=x.val (r^k))
    (base : z.val p=x.val p) :
    ∃ W : Finset ℕ, W.card≤8 ∧ ∀ n∉W, products (advance x n) (advance z n) := by
  have forward := armHistory x z p hp elsewhere base id (fun w => Iff.rfl) (fun _ _ _ s => s)
    (turnInjective x p hp) (turnInjective z p hp)
  have reflect (u v : Branch) (M : ℕ) (line : u.val M=v.val M) :
      (reverse u).val M=(reverse v).val M := by simp only [reverse,line]
  have backSees (y : Branch) (m n : ℕ)
      (returns : ∀ j, (reverse (advance y m)).val (p^(j+1))=(reverse (advance y n)).val (p^(j+1))) :
      m=n := by
    apply turnInjective y p hp
    intro j
    have line := reflect _ _ _ (returns j)
    rwa [reverseTwice,reverseTwice] at line
  obtain ⟨A,one,out⟩ := forward
  obtain ⟨B,two,backward⟩ := armHistory _ _ _ hp elsewhere base reverse
    (fun w => signFlip w _ hp) reflect (backSees x) (backSees z)
  refine ⟨A∪B,(Finset.card_union_le _ _).trans (by omega),?_⟩
  intro n off
  have a : J (advance z n)=J (advance x n) :=
    out n (fun h => off (Finset.mem_union_left _ h))
  have b := backward n (fun h => off (Finset.mem_union_right _ h))
  exact ⟨a,b,by rw [D,D,a,b]⟩

theorem oneTurn (x y u : Branch) (n : ℕ) :
    readAt (advance x n) y u=advance (readAt x y u) n := by
  apply byRows
  intro M pos
  have initial := (joinRow (advance x n) (scaleBy u y) M pos).trans
    ((turnRow x n M pos).add_right _)
  rw [Nat.add_right_comm] at initial
  exact (initial.trans ((turnRow (readAt x y u) n M pos).trans
    ((joinRow _ _ _ pos).add_right _)).symm).eq_of_lt_of_lt ((readAt _ _ _).lt _ pos)
    ((advance _ _).lt _ pos)

theorem registeredHistory (x y : Branch) (base : aligned y) (p : ℕ) (hp : Nat.Prime p) :
    ∃ W : Finset ℕ, W.card≤8 ∧ ∀ n∉W,
      products (advance x n) (readAt (advance x n) y (localClock p hp)) := by
  have outside (r : ℕ) (hr : Nat.Prime r) (miss : r≠p) (k : ℕ) :
      (readAt x y (localClock p hp)).val (r^k)=x.val (r^k) := by
    have pos := pow_pos hr.pos k
    have line := (joinRow x (scaleBy (localClock p hp) y) _ pos).trans
      ((productRow _ _ _).add_left _)
    rw [clockAway _ hp _ hr miss k,Nat.zero_mul,Nat.add_zero] at line
    exact line.eq_of_lt_of_lt ((readAt _ _ _).lt _ pos) (x.lt _ pos)
  obtain ⟨S,size,rule⟩ := editHistory x _ _ hp outside (firstRow x y base _ p hp)
  exact ⟨S,size,fun n spare => by rw [oneTurn];exact rule n spare⟩

/-- Even every fixed completed comparison on the same launch has just
eight possible physical differences. The exceptional set may depend on v. -/
theorem shiftedHistory (x y : Branch) (base : aligned y) (p : ℕ) (hp : Nat.Prime p)
    (v : Branch) :
    ∃ W : Finset ℕ, W.card≤8 ∧ ∀ n∉W,
      products (readAt (advance x n) y v) (readAt (advance x n) y (together v (localClock p hp))) := by
  obtain ⟨W,cap,stable⟩ := registeredHistory (readAt x y v) y base p hp
  refine ⟨W,cap,fun n off => ?_⟩
  rw [balance,oneTurn]
  exact stable _ off

end
end Core.HistoryInvariance
