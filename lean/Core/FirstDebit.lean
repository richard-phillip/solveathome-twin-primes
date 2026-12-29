import Core.AngularLift

/-!
# Earliest erased self on a single native clock

Work before refinement, allowing a completely new aligned profile on
each observed conductor. The earliest missing historical label is a
real prime and all new composite samples occur strictly later than its
internal turn. A surviving proposal cannot borrow from the future.
-/
namespace Core.FirstDebit

open Core.ForwardPhase Core.SourceWord Core.UnaryRotor Core.PrimePowerSubdivision
open Core.PulseLoss Core.SingleScar Core.PrimeShadow Core.AngularLimits
open scoped Classical
noncomputable section

def onRow (y : Branch) (M s : ℕ) := readUnary M (y.val M+s)

/-- Only registration inside the *present* clock is used. -/
def registered (M b : ℕ) : Prop := ∀ p, Nat.Prime p → p ∣ M → p ∣ b

theorem firstRow (y : Branch) (row : aligned y) (M : ℕ) (pos : 0 < M) :
    registered M (y.val M) := by
  intro p hp d
  apply Nat.dvd_of_mod_eq_zero
  rw [y.reduce p M hp.pos pos d,row _ hp]

theorem mainMark (p M : ℕ) (hp : Nat.Prime p) : onRow (ofNat 0) M p := by
  intro q k hq _
  have zero : (ofNat 0).val M = 0 := by simp [ofNat]
  rw [zero,Nat.zero_add]
  exact localFlank_of_prime hq hp

theorem paidDigit (M b : ℕ) (row : registered M b) (p j : ℕ) (hp : Nat.Prime p)
    (d : p^j ∣ M) (live : readUnary M (b+p)) :
    p^j ∣ b := by
  cases j with
  | zero => simp
  | succ j =>
    have pay := dvd_add (row p hp ((dvd_pow_self p (by omega : j+1≠0)).trans d)) (dvd_refl p)
    have name := (live p j hp d).resolve_left (not_not.mpr pay)
    have e := Nat.ModEq.add_right_cancel' p
      (name.trans (show p ≡ 0+p [MOD p^(j+1)] by rw [Nat.zero_add]))
    exact Nat.modEq_zero_iff_dvd.mp e

/-- A deviation on an old subclock cannot hide behind large labels.
At least one *first prime name* dividing that subclock is erased. -/
theorem oldFault (M b D : ℕ) (pos : 0 < D) (sub : D ∣ M) (row : registered M b)
    (diff : ¬ D ∣ b) :
    ∃ p, Nat.Prime p ∧ p ∣ D ∧ p < D ∧ ¬ readUnary M (b+p) := by
  have bad := mt (Nat.dvd_iff_prime_pow_dvd_dvd b D).mpr diff
  push Not at bad
  obtain ⟨p,j,hp,d,no⟩ := bad
  have toM := d.trans sub
  have step : 2 ≤ j := by
    by_contra low
    interval_cases j
    · simp at no
    · rw [pow_one] at toM no
      exact no (row _ hp toM)
  have pay := (dvd_pow_self p (by omega : j≠0)).trans d
  have deep := Nat.le_of_dvd pos d
  have bound := pow_le_pow_right₀ (show 1≤p from hp.one_le) step
  rw [pow_two] at bound
  have under := lt_mul_of_one_lt_right hp.pos hp.one_lt
  exact ⟨p,hp,pay,by omega,fun h => no (paidDigit M b row p j hp toM h)⟩

theorem newHits (M b s : ℕ) (row : registered M b) (old : 2 ≤ s)
    (extra : readUnary M (b+s)) (dead : ¬ readUnary M s) :
    ∃ p, Nat.Prime p ∧ ¬ readUnary M (b+p) ∧ p+p ≤ s := by
  unfold readUnary at dead
  push Not at dead
  obtain ⟨p,k,hp,d,stop⟩ := dead
  have pay : p ∣ s := by
    by_contra miss
    exact stop (Or.inl miss)
  have before := Nat.le_of_dvd (by omega : 0 < s) pay
  have early : p < s := by
    apply lt_of_le_of_ne before
    intro eq
    subst s
    exact stop (Or.inr (Nat.ModEq.refl _))
  have fail : ¬ readUnary M (b+p) := by
    intro on
    have div := paidDigit _ _ row p _ hp d on
    have h := div.modEq_zero_nat.add_right s
    rw [Nat.zero_add] at h
    have here := extra p k hp d
    unfold localFlank at here stop
    rw [h.dvd_iff (dvd_pow_self p (by omega : k+1≠0))] at here
    exact stop (here.imp_right h.symm.trans)
  obtain ⟨u,same⟩ := pay
  have twice : 2 ≤ u := by
    by_contra h
    interval_cases u <;> simp at same <;> omega
  have atLeast := Nat.mul_le_mul_left p twice
  rw [Nat.mul_two,←same] at atLeast
  exact ⟨p,hp,fail,atLeast⟩

/-- Select once before looking at the translated observation. -/
theorem firstOmission (M b D : ℕ) (pm : 0<M) (pos : 0<D) (into : D ∣ M) (row : registered M b)
    (diff : ¬ D ∣ b) :
    ∃ p, 2 ≤ p ∧ p < M ∧ p ≤ D ∧ ¬ readUnary M (b+p) ∧ readUnary M p ∧
      ∀ s ≥ 2, s ≤ p+1 → readUnary M (b+s) → readUnary M s := by
  obtain ⟨q,prime,div,smaller,lost⟩ := oldFault M b D pos into row diff
  let U := fun j => Nat.Prime j ∧ ¬ readUnary M (b+j)
  have one : ∃ j, U j := ⟨q,prime,lost⟩
  let p := Nat.find one
  have atP : U p := Nat.find_spec one
  have first : p ≤ q := Nat.find_min' one ⟨prime,lost⟩
  have low := atP.1.two_le
  have whole := Nat.le_of_dvd pm into
  refine ⟨p,low,by omega,by omega,atP.2,?_,?_⟩
  · simpa only [onRow,ofNat,ite_self,Nat.zero_mod,Nat.zero_add] using mainMark p M atP.1
  · intro s range hi live
    by_contra dead
    obtain ⟨f,fac,spent,late⟩ := newHits M b s row range live dead
    have early : p ≤ f := Nat.find_min' one ⟨fac,spent⟩
    omega

end
end Core.FirstDebit
