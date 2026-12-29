import Core.FiniteMiss

/-!
# Cold start and hot aliases on a native register

The observed residue is unrestricted. Read the same unary self source
at the common origin through square subclocks. A raw release there
is impossible at zero. A unit shift at the first differing contact
must trigger such a release. A deeper change erases its prime name.
-/
namespace Core.InitialContact

open Core.ForwardPhase Core.UnaryRotor Core.FirstDebit Core.FiniteLock
open Core.PrimePowerSubdivision Core.SingleScar Core.PulseLoss
open Finset
open scoped Classical
noncomputable section

def awake (y : Branch) (d : ℕ) : Prop := readUnary (d^2) (y.val (d^2))

theorem baseRest (d : ℕ) (size : 2≤d) : ¬ awake (ofNat 0) d := by
  intro made
  obtain ⟨p,hp,due⟩ := Nat.exists_prime_and_dvd (by omega : d≠1)
  have on := made p 1 hp (pow_dvd_pow_of_dvd due _)
  rw [ofNat_val _ _ (pow_pos (by omega : 0<d) _),Nat.zero_mod] at on
  have high : p < p^2 := by rw [pow_two];exact lt_mul_of_one_lt_left hp.pos hp.one_lt
  exact high.not_ge (Nat.le_of_dvd hp.pos
    (Nat.modEq_zero_iff_dvd.mp (on.resolve_left (not_not.mpr (dvd_zero _))).symm))

theorem unitAlarm (y : Branch) (M p : ℕ) (pm : 0<M) (hp : Nat.Prime p)
    (div : p ∣ M) (broken : ¬ p ∣ y.val M) : awake y p := by
  intro q j hq seen
  have touch := (dvd_pow_self q (by omega : j+1 ≠ 0)).trans seen
  have same := (Nat.dvd_prime_two_le hp hq.two_le).mp (hq.dvd_of_dvd_pow touch)
  subst q
  left
  intro pay
  have one := y.reduce p _ hp.pos (pow_pos hp.pos 2) (dvd_pow_self p (by decide : 2≠0))
  exact broken (Nat.dvd_of_mod_eq_zero ((y.reduce p M hp.pos pm div).trans
    (one.symm.trans (Nat.mod_eq_zero_of_dvd pay))))

def shiftedDigit (M b p : ℕ) : Prop :=
  Nat.Prime p ∧ ∃ j, p^j ∣ M ∧ ¬ p^j ∣ b

/-- Take any wrong old projection. There is a first angular cell q
at which its historic contact record changes. Earlier completed unary
slots have no extra arrivals even if that cell is a unit. -/
theorem unforced (y : Branch) (M D : ℕ) (pm : 0<M) (pd : 0<D) (d : D ∣ M)
    (wrong : y.val D ≠ 0) :
    ∃ p, Nat.Prime p ∧ p ∣ M ∧ p ≤ M ∧ p ≤ D ∧
      (awake y p ∨ (p<M ∧ ¬ readUnary M (y.val M+p))) ∧
      ∀ s ≥ 2, s ≤ p+1 → readUnary M (y.val M+s) → readUnary M s := by
  have miss : ¬ D ∣ y.val M := fun div => wrong
    ((y.reduce D M pd pm d).symm.trans (Nat.mod_eq_zero_of_dvd div))
  have fail := mt (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr miss
  push Not at fail
  obtain ⟨q,j,prime,inside,lost⟩ := fail
  have j0 : j≠0 := fun e => lost (by rw [e,pow_zero];simp)
  have used : q ∣ D := (dvd_pow_self q j0).trans inside
  have one : ∃ p, shiftedDigit M (y.val M) p := ⟨q,prime,j,inside.trans d,lost⟩
  let p := Nat.find one
  obtain ⟨hp,k,paid,empty⟩ := (show shiftedDigit M (y.val M) p from Nat.find_spec one)
  have first : p ≤ q := Nat.find_min' one ⟨prime,j,inside.trans d,lost⟩
  have k0 : k≠0 := fun e => empty (by rw [e,pow_zero];simp)
  have on : p ∣ M := (dvd_pow_self p k0).trans paid
  have small := Nat.le_of_dvd pm on
  have keep := Nat.le_of_dvd pd used
  have low := hp.two_le
  refine ⟨p,hp,on,small,by omega,?_,?_⟩
  · by_cases b : p ∣ y.val M
    · have depth : 2 ≤ k := by
        by_contra h
        interval_cases k <;> simp [b] at empty
      have step := pow_le_pow_right₀ (show 1 ≤ p from hp.one_le) depth
      have deep := Nat.le_of_dvd pm paid
      have larger := lt_mul_of_one_lt_left hp.pos hp.one_lt
      rw [pow_two] at step
      refine Or.inr ⟨by omega,?_⟩
      intro live
      have large : 0<k := by omega
      cases k with
      | zero => omega
      | succ h =>
        have div := dvd_add b (dvd_refl p)
        have stay := (live p h hp paid).resolve_left (not_not.mpr div)
        have receipt := Nat.ModEq.add_right_cancel' p
          (stay.trans (show p ≡ 0+p [MOD p^(h+1)] by rw [Nat.zero_add]))
        exact empty (Nat.modEq_zero_iff_dvd.mp receipt)
    · exact Or.inl (unitAlarm _ _ _ pm hp on b)
  · intro s old past lit
    by_contra blank
    unfold readUnary at blank
    push Not at blank
    obtain ⟨a,i,ha,present,stop⟩ := blank
    have contact : a ∣ s := by
      by_contra h
      exact stop (Or.inl h)
    have moved : ¬ a^(i+1) ∣ y.val M := by
      intro legal
      have eq := legal.modEq_zero_nat.add_right s
      rw [Nat.zero_add] at eq
      have bar := lit a i ha present
      unfold localFlank at bar stop
      rw [eq.dvd_iff (dvd_pow_self a (by omega : i+1 ≠ 0))] at bar
      exact stop (bar.imp_right eq.symm.trans)
    have before : p ≤ a := Nat.find_min' one ⟨ha,i+1,present,moved⟩
    have tag : s ≠ a := by
      rintro rfl
      exact stop (Or.inr (Nat.ModEq.refl _))
    obtain ⟨l,u⟩ := contact
    have atLeast : 2 ≤ l := by
      by_contra h
      interval_cases l <;> simp at u <;> omega
    have wide := Nat.mul_le_mul_left a atLeast
    rw [Nat.mul_two,← u] at wide
    omega

end
end Core.InitialContact
