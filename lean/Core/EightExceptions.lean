import Core.CommonAlias

/-!
# The two ordinary products detect a digit-preserving change at one prime on at most eight labels
-/
namespace Core.EightExceptions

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
open Core.CommonAlias

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign
open Core.SameDisplacement Core.StoredInput Core.UniqueScalar Core.AffineRow

open Core.FreeReading Core.CommonAlias

/-- A paid prime port fixes an address through every depth. -/
theorem oneTime (f : ℕ → Branch) (p : ℕ) (hp : Nat.Prime p)
    (sees : ∀ m n, (∀ i, (f m).val (p^(i+1))=(f n).val (p^(i+1))) → m=n)
    (a : ℕ) (side : a=0 ∨ a=2) :
    ∃ t, ∀ n, compatiblePair (f n) → p∣(f n).val p+a → n=t := by
  by_cases seen : ∃ m, compatiblePair (f m) ∧ p∣(f m).val p+a
  · obtain ⟨m,lit,tag⟩ := seen
    refine ⟨m,fun n live pay => sees n m fun j => ?_⟩
    have bill (x : Branch) (good : compatiblePair x) : hits x a := by
      have both := (offsetPair x 0).mp (by rw [show advance x 0=x by
        apply byRows
        intro M pos
        exact (turnRow _ _ _ pos).eq_of_lt_of_lt ((advance _ _).lt _ pos)
          (by simpa only [Nat.add_zero] using x.lt M pos)];exact good)
      rcases side with rfl|rfl
      · exact both.1
      exact both.2
    have row := Nat.ModEq.add_right_cancel' a
      ((readSelf _ hp pay (bill _ live) j).trans (readSelf _ hp tag (bill _ lit) j).symm)
    exact row.eq_of_lt_of_lt ((f n).lt _ (pow_pos hp.pos _)) ((f m).lt _ (pow_pos hp.pos _))
  exact ⟨0,fun n visit ticket => False.elim (seen ⟨n,visit,ticket⟩)⟩

theorem turnInjective (y : Branch) (p : ℕ) (hp : Nat.Prime p) (m n : ℕ)
    (see : ∀ i, (advance y m).val (p^(i+1))=(advance y n).val (p^(i+1))) :
    m=n := by
  let M := p^(m+n+1)
  have high := Nat.lt_pow_self (n:=m+n+1) hp.one_lt
  have pos := pow_pos hp.pos (m+n+1)
  have right := turnRow y n _ pos
  rw [←see] at right
  have row := Nat.ModEq.add_left_cancel' _ ((turnRow y m _ pos).symm.trans right)
  unfold Nat.ModEq at row
  rwa [Nat.mod_eq_of_lt (by omega : m<M),Nat.mod_eq_of_lt (by omega : n<M)] at row

theorem twoSlots (f : ℕ → Branch) (p : ℕ) (hp : Nat.Prime p)
    (sees : ∀ m n, (∀ i, (f m).val (p^(i+1))=(f n).val (p^(i+1))) → m=n) :
    ∃ W : Finset ℕ, W.card≤2 ∧ ∀ n∉W, compatiblePair (f n) → ¬markedAt (f n) p := by
  obtain ⟨a,first⟩ := oneTime f p hp sees 0 (Or.inl rfl)
  obtain ⟨b,second⟩ := oneTime f p hp sees 2 (Or.inr rfl)
  refine ⟨{a,b},(Finset.card_insert_le _ _).trans (by simp),?_⟩
  intro n avoid pair touch
  apply avoid
  simp only [Finset.mem_insert,Finset.mem_singleton]
  exact touch.imp (fun tag => first n pair (by rwa [Nat.add_zero])) (second n pair)

theorem armHistory (x z : Branch) (p : ℕ) (hp : Nat.Prime p)
    (elsewhere : ∀ r, Nat.Prime r → r≠p → ∀ k, z.val (r^k)=x.val (r^k))
    (base : z.val p=x.val p) (g : Branch → Branch)
    (tag : ∀ w, markedAt (g w) p ↔ markedAt w p)
    (copy : ∀ (u v : Branch) (M : ℕ), u.val M=v.val M → (g u).val M=(g v).val M)
    (inject : ∀ m n, (∀ j, (g (advance x m)).val (p^(j+1))=(g (advance x n)).val (p^(j+1))) → m=n)
    (injectZ : ∀ m n, (∀ j, (g (advance z m)).val (p^(j+1))=(g (advance z n)).val (p^(j+1))) → m=n) :
    ∃ W : Finset ℕ, W.card≤4 ∧ ∀ n∉W, J (g (advance z n))=J (g (advance x n)) := by
  obtain ⟨A,lo,old⟩ := twoSlots _ p hp inject
  obtain ⟨B,hi,new⟩ := twoSlots _ p hp injectZ
  refine ⟨A∪B,(Finset.card_union_le _ _).trans (by omega),?_⟩
  intro n safe
  have small : (advance z n).val p=(advance x n).val p := by simp only [advance,base]
  have cost : markedAt (g (advance z n)) p ↔ markedAt (g (advance x n)) p := by
    rw [tag,tag,markedAt,markedAt,small]
  have change (u w : Branch) (none : compatiblePair u → ¬markedAt u p)
      (same : markedAt w p ↔ markedAt u p)
      (all : ∀ r, Nat.Prime r → r≠p → ∀ k, w.val (r^k)=u.val (r^k)) :
      compatiblePair u → compatiblePair w := by
    intro paid r j hr
    by_cases axis : r=p
    · subst r
      exact Core.OrbitFailure.quietSite _ _ hp (mt same.mp (none paid)) j
    rw [all r hr axis]
    exact paid _ _ hr
  have free (r : ℕ) (hr : Nat.Prime r) (off : r≠p) (k : ℕ) :
      (g (advance z n)).val (r^k)=(g (advance x n)).val (r^k) := by
    apply copy
    simp only [advance,elsewhere r hr off k]
  rw [localRead,localRead,show compatiblePair (g (advance z n)) ↔ compatiblePair (g (advance x n))
      from ⟨change _ _ (new n (fun h => safe (Finset.mem_union_right _ h))) cost.symm
        (fun r hr off k => (free _ hr off k).symm),
        change _ _ (old n (fun h => safe (Finset.mem_union_left _ h))) cost free⟩]

end
end Core.EightExceptions
