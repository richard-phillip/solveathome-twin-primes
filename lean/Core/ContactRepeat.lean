import Core.SignedPeriod

/-!
# An actual charged component has no nonzero repeated displacement
-/
namespace Core.ContactRepeat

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
open Core.SignedPeriod

/-- A single prime self forces the displacement all the way through
that component when the same port is still paid at a return. -/
theorem ownArm (x w : Branch) (p : ℕ) (hp : Nat.Prime p) (offset : ℕ)
    (price : p∣x.val p+offset)
    (first : ∀ k, localFlank p k (x.val (p^(k+1))+offset))
    (second : ∀ k, localFlank p k (w.val (p^(k+1))+offset))
    (same : p∣w.val p+offset) : ∀ j, w.val (p^j)=x.val (p^j) := by
  intro j
  cases j with
  | zero =>
    rw [pow_zero,Nat.lt_one_iff.mp (x.lt 1 (by decide)),Nat.lt_one_iff.mp (w.lt 1 (by decide))]
  | succ k =>
    let M := p^(k+1)
    have pos := pow_pos hp.pos (k+1)
    have sub := dvd_pow_self p (by omega : k+1≠0)
    have collect (z : Branch) (cost : p∣z.val p+offset)
        (pass : localFlank p k (z.val M+offset)) : z.val M+offset ≡ p [MOD M] := by
      have s := (reduceRow z hp.pos pos sub).add_right offset
      exact pass.resolve_left (not_not.mpr ((s.dvd_iff (dvd_refl p)).mpr cost))
    exact (Nat.ModEq.add_right_cancel' offset
      ((collect _ same (second k)).trans (collect _ price (first k)).symm)).eq_of_lt_of_lt
        (w.lt _ pos) (x.lt _ pos)

theorem sameSeat (x w : Branch) (p : ℕ) (hp : Nat.Prime p)
    (a : compatiblePair x) (b : compatiblePair w) (seat : markedAt x p)
    (eq : w.val p=x.val p) : ∀ j, w.val (p^j)=x.val (p^j) := by
  rcases seat with lo|hi
  · apply ownArm x w _ hp 0 (by simpa using lo) _ _ (by simpa [eq] using lo)
    · intro k;rw [Nat.add_zero];exact (a p k hp).1
    intro k;rw [Nat.add_zero];exact (b p k hp).1
  exact ownArm x w _ hp 2 hi (fun k => (a p k hp).2)
    (fun k => (b p k hp).2) (by rwa [eq])

/-- Only one global turn count is used. Once the old q self is
known, looking at repetitions q is already decisive. -/
theorem fullCost (x y : Branch) (p : ℕ) (hp : Nat.Prime p)
    (first : compatiblePair x) (charge : markedAt x p) (again : compatiblePair (carryTo x y p)) :
    clean y p := by
  have eq := carryLaw x y p p hp.pos
  have left := (dvd_mul_right p (y.val p)).modEq_zero_nat.add_left (x.val p)
  rw [Nat.add_zero] at left
  have same := (eq.trans left).eq_of_lt_of_lt ((carryTo x y p).lt _ hp.pos) (x.lt _ hp.pos)
  intro k
  let M := p^(k+1)
  have live : 0<M := pow_pos hp.pos _
  have law := carryLaw x y p M live
  rw [show (carryTo x y p).val M=x.val M from sameSeat _ _ _ hp first again charge same _] at law
  have bill := Nat.ModEq.add_left_cancel' (x.val M) (show x.val M+p*y.val M ≡ x.val M+0 [MOD M]
    by rw [Nat.add_zero];exact law.symm)
  have due : p^k∣y.val M := by
    have r := Nat.modEq_zero_iff_dvd.mp bill
    exact (Nat.mul_dvd_mul_iff_left hp.pos).mp
      (show p*(p^k)∣p*y.val M by rw [←pow_succ'];exact r)
  rw [←y.reduce _ M (pow_pos hp.pos k) live (pow_dvd_pow _ (by omega : k≤k+1))]
  exact Nat.mod_eq_zero_of_dvd due

theorem binaryCost (x y : Branch) (a : compatiblePair x)
    (b : compatiblePair (carryTo x y 1)) : y.val 2=0 := by
  have row := carryLaw x y 1 2 (by decide)
  have bound := y.lt 2 (by decide)
  rw [binaryInput _ a,binaryInput _ b,Nat.one_mul] at row
  unfold Nat.ModEq at row
  omega

end
end Core.ContactRepeat
