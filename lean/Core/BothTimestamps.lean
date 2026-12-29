import Core.MovingRequest

/-!
# No prescribed orientation at either of the two eventual observations
-/
namespace Core.BothTimestamps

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
open Core.MovingRequest

open Core.AffineRow Core.SignedPeriod Core.ContactRepeat Core.SeatedWord
open Core.CounterTurn Core.SourceWord Core.SameDisplacement

theorem arrears (x : Branch) (p : ℕ) (hp : Nat.Prime p) (s : ℕ) (arm : s=0 ∨ s=2)
    (tag : p∣x.val p+s) (live : compatiblePair x) (k : ℕ) :
    x.val (p^(k+1))+s ≡ p [MOD p^(k+1)] := by
  have step := (reduceRow x hp.pos (pow_pos hp.pos (k+1))
    (dvd_pow_self _ (by omega : k+1≠0))).add_right s
  have due := (step.dvd_iff (dvd_refl _)).mpr tag
  have hot : localFlank p k (x.val (p^(k+1))+s) := by
    rcases arm with rfl|rfl
    · rw [Nat.add_zero];exact (live p k hp).1
    exact (live p k hp).2
  exact hot.resolve_left (not_not.mpr due)

/-- One component is forbidden to change the meaning of a self.
Paying in the other direction gives −p, at the very same clock. -/
theorem eitherDebt (x : Branch) (p : ℕ) (hp : Nat.Prime p) (s : ℕ) (arm : s=0 ∨ s=2)
    (fee : p∣x.val p+s) (live : D x≠0) (k : ℕ) :
    x.val (p^(k+1))+s ≡ p [MOD p^(k+1)] ∨
    x.val (p^(k+1))+s+p ≡ 0 [MOD p^(k+1)] := by
  rcases threeValues x with debt|erase|pos
  · have lit := ((leftSign x).mp debt).1
    have small := reflection x p hp.pos
    have receipt : p ∣ (reverse x).val p+(2-s) := by
      apply (Nat.dvd_add_right fee).mp
      rwa [show x.val p+s+((reverse x).val p+(2-s))=x.val p+((reverse x).val p+2) by omega]
    have other := arrears _ _ hp (2-s) (by omega) receipt lit k
    have seen := reflection x _ (pow_pos hp.pos (k+1))
    rw [show x.val (p^(k+1))+((reverse x).val (p^(k+1))+2)=
      x.val (p^(k+1))+s+((reverse x).val (p^(k+1))+(2-s)) by omega] at seen
    exact Or.inr ((other.symm.add_left _).trans (Nat.modEq_zero_iff_dvd.mpr seen))
  · exact False.elim (live erase)
  exact Or.inl (arrears _ _ hp s arm fee ((rightSign x).mp pos).1 k)

theorem twinDebt (p m a b Q : ℕ) (enough : 0<m)
    (large : m+m+p+p<Q) (bill : a+b ≡ m+m [MOD Q])
    (forward : a ≡ p [MOD Q] ∨ a+p ≡ 0 [MOD Q])
    (backward : b ≡ p [MOD Q] ∨ b+p ≡ 0 [MOD Q]) : m=p := by
  have calm : ¬m+m ≡ 0 [MOD Q] := fun eq => by
    have f := eq.eq_of_lt_of_lt (by omega) (by omega);omega
  rcases forward with lo|lo <;> rcases backward with hi|hi
  · have tag := (bill.symm.trans (lo.add hi)).eq_of_lt_of_lt (by omega) (by omega)
    omega
  · apply False.elim
    apply calm
    exact bill.symm.trans ((lo.add_right b).trans (by rw [Nat.add_comm];exact hi))
  · apply False.elim
    exact calm (bill.symm.trans ((hi.add_left a).trans lo))
  have check : m+m+(p+p) ≡ 0 [MOD Q] := by
    have high := lo.add hi
    rw [show a+p+(b+p)=a+b+(p+p) by omega,Nat.zero_add] at high
    exact (bill.symm.add_right _).trans high
  have short := check.eq_of_lt_of_lt (by omega) (by omega)
  omega

theorem oppositeSupply (y : Branch) (n : ℕ) (age : 2≤n) (fresh : aligned y)
    (ahead : D (advance y n)≠0) (reverseTime : D (back y n)≠0) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  let x := advance y n
  let w := reverse (back y n)
  have cross (m : ℕ) (large : 0<m) : w.val m+y.val m ≡ n [MOD m] := by
    have step := moved y (n+2) m large
    have row := Nat.modEq_zero_iff_dvd.mpr (reflection (back y n) m large)
    apply Nat.ModEq.add_left_cancel' ((back y n).val m+2)
    have shifted := row.add_right (y.val m)
    rw [Nat.zero_add,show (back y n).val m+((reverse (back y n)).val m+2)+y.val m=
      (back y n).val m+2+((reverse (back y n)).val m+y.val m) by omega] at shifted
    refine shifted.trans ?_
    rw [Nat.add_assoc,Nat.add_comm 2 n]
    exact step.symm
  have flip : D w≠0 := by rw [show w=reverse (back y n) by rfl,turnOver];omega
  have pay (s : ℕ) (arm : s=0 ∨ s=2) : Nat.Prime (n+s) := by
    obtain ⟨p,hp,fee⟩ := Nat.exists_prime_and_dvd (show n+s≠1 by omega)
    have fore := turnRow y n _ hp.pos
    have later := cross p hp.pos
    rw [fresh _ hp,Nat.zero_add] at fore
    rw [fresh _ hp,Nat.add_zero] at later
    let k := n+s+(n+s)+p+p
    let M := p^(k+1)
    have huge : n+s+(n+s)+p+p<M := (Nat.lt_succ_self _).trans (Nat.lt_pow_self hp.one_lt)
    have light := eitherDebt x p hp _ arm (((fore.add_right _).dvd_iff (dvd_refl _)).mpr fee) ahead k
    have lost := eitherDebt w p hp _ arm (((later.add_right _).dvd_iff (dvd_refl _)).mpr fee) flip k
    have big := pow_pos hp.pos (k+1)
    have pair : x.val M+s+(w.val M+s) ≡ n+s+(n+s) [MOD M] := by
      have flag := ((turnRow y n M big).add_right s).add ((Nat.ModEq.refl (w.val M)).add_right s)
      rw [show y.val M+n+s+(w.val M+s)=n+s+(w.val M+y.val M+s) by omega] at flag
      exact flag.trans (((cross M big).add_right s).add_left _)
    rw [twinDebt p _ _ _ M (by omega) huge pair light lost]
    exact hp
  exact ⟨pay _ (Or.inl rfl),pay _ (Or.inr rfl)⟩

end
end Core.BothTimestamps
