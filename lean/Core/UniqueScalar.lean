import Core.RowSurvival

/-!
# Below a single completed address the ordinary coefficient can be a singleton
-/
namespace Core.UniqueScalar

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
open Core.RowSurvival

open Core.SourceWord Core.SignedPeriod Core.ContactRepeat Core.RowSurvival
open Core.ContactRepeat Core.AffineRow Core.MovingRequest Core.SeatedWord
open Core.SameDisplacement Core.WholeReturn

/-- Integrality only in the scalar difference. At every enlarged
conductor the multiplier and the address are inherited. -/
theorem zeroProduct (y : Branch) (p : ℕ) (hp : Nat.Prime p) (d : ℕ) (pos : 0<d)
    (vanish : ∀ k, p^k ∣ d*y.val (p^k)) : clean y p := by
  induction d using Nat.strong_induction_on with
  | h d smaller =>
    by_cases touch : p∣d
    · obtain ⟨e,row⟩ := touch
      rw [row] at vanish pos
      have small : e<d := by
        rw [row]
        exact lt_mul_of_one_lt_left (Nat.pos_of_mul_pos_left pos) hp.one_lt
      apply smaller e small (Nat.pos_of_mul_pos_left pos)
      intro k
      let M := p^(k+1)
      have bill := vanish (k+1)
      rw [Nat.mul_assoc,pow_succ' p k] at bill
      have free : p^k ∣ e*y.val M :=
        (Nat.mul_dvd_mul_iff_left hp.pos).mp (by unfold M;rw [pow_succ'];exact bill)
      have line := (reduceRow y (pow_pos hp.pos k) (pow_pos hp.pos (k+1))
        (pow_dvd_pow p (by omega : k≤k+1))).mul_left e
      exact (line.dvd_iff (dvd_refl _)).mp free
    intro k
    have paid := (hp.coprime_iff_not_dvd.mpr touch).pow_left k
    exact Nat.eq_zero_of_dvd_of_lt (paid.dvd_of_dvd_mul_left (vanish k))
      (y.lt _ (pow_pos hp.pos k))

theorem trueShift (y : Branch) (n p : ℕ) (pr : Nat.Prime p) (i j : ℕ) (sep : i≠j)
    (one : ∀ e, (play y n i).val (p^e)=(ofNat n).val (p^e))
    (two : ∀ e, (play y n j).val (p^e)=(ofNat n).val (p^e)) :
    clean y p := by
  have price (a : ℕ) (ok : ∀ e, (play y n a).val (p^e)=(ofNat n).val (p^e)) (k : ℕ) :
      p^k ∣ a*y.val (p^k) := by
    have row := launch y n a _ (pow_pos pr.pos k)
    rw [ok _,ofNat_val _ _ (pow_pos pr.pos _)] at row
    exact Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_left_cancel' n
      (show n+a*y.val (p^k) ≡ n+0 [MOD p^k] by
        rw [Nat.add_zero];exact row.symm.trans (Nat.mod_modEq _ _)))
  by_cases order : i<j
  · refine zeroProduct y p pr (j-i) (by omega) (fun k => ?_)
    rw [Nat.sub_mul]
    exact Nat.dvd_sub (price _ two k) (price _ one k)
  refine zeroProduct y p pr (i-j) (by omega) (fun k => ?_)
  rw [Nat.sub_mul]
  exact Nat.dvd_sub (price _ one k) (price _ two k)

def signedMultipliers (y : Branch) (n : ℕ) : Set ℕ :=
  {k | D (play y n k) = 1}

theorem wordShape (y : Branch) (n : ℕ) (old : 2≤n) (fresh : aligned y) :
    (signedMultipliers y n).Subsingleton ∨
    (signedMultipliers y n=Set.univ ∧ Nat.Prime n ∧ Nat.Prime (n+2) ∧
      ∀ p, Nat.Prime p → p∣n ∨ p∣n+2 → clean y p) := by
  by_cases short : (signedMultipliers y n).Subsingleton
  · exact Or.inl short
  obtain ⟨i,yes,j,paid,other⟩ := Set.not_subsingleton_iff.mp short
  have first := ((rightSign _).mp (show D (play y n i)=1 from yes)).1
  have second := ((rightSign _).mp (show D (play y n j)=1 from paid)).1
  have trueNames := atTwoTurns fresh old other first second
  have mark := (naturalName _ old).mpr trueNames
  have live := ((rightSign _).mp mark).1
  have free (p : ℕ) (pr : Nat.Prime p) (tap : markedAt (ofNat n) p) : clean y p := by
    exact trueShift _ _ _ pr _ _ other
      (sameSeat _ _ _ pr live first tap (pins _ _ _ fresh _ pr))
      (sameSeat _ _ _ pr live second tap (pins _ _ _ fresh _ pr))
  have hidden := (wholeRepeat _ _).mpr (show D (ofNat n)=1 ∧
      (∀ p, Nat.Prime p → y.val p=0) ∧ (∀ p, Nat.Prime p → markedAt (ofNat n) p → clean y p)
      from ⟨mark,fresh,free⟩)
  right
  refine ⟨Set.eq_univ_of_forall (fun k => ?_),trueNames.1,trueNames.2,?_⟩
  · have row := hidden k
    rw [←launchZero y n] at row
    have whole : carryTo (play y n 0) y k=play y n k := by
      rw [launchZero]
      apply byRows
      intro M h
      have reg := carryLaw (ofNat n) y k _ h
      have lay := (Nat.mod_modEq n M).add_right (k*y.val M)
      rw [ofNat_val _ _ h] at reg
      exact ((reg.trans lay).trans (launch y n k _ h).symm).eq_of_lt_of_lt
        ((carryTo _ _ _).lt _ h) ((play _ _ _).lt _ h)
    rw [whole] at row
    exact row
  intro p pr app
  apply free _ pr
  rw [markedAt,ofNat_val _ _ pr.pos]
  exact app.imp ((Nat.mod_modEq n p).dvd_iff (dvd_refl _)).mpr
    (((Nat.mod_modEq n p).add_right 2).dvd_iff (dvd_refl _)).mpr

end
end Core.UniqueScalar
