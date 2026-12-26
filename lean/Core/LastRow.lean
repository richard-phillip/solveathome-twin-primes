import Core.BalancedWords
import Mathlib.Algebra.Ring.GeomSum

/-!
# The activity flag can be hidden up to the last coefficient

At an odd prime conductor N, even the rows below N−1 and the first
omitted base-p digit can all agree. A pair of positive time words with
the same centroid shows a single missing coefficient can silence the
signed detector. The construction works for every conductor above
four on an odd tower and commutes with a common displacement.
-/

namespace Core.LastRow

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.OriginTransfer
open Core.WalkHarmonic Core.JetTransport Core.NextDigit Core.BalancedWords

noncomputable section

variable {p k : ℕ} [Fact p.Prime]

/-- The centre comes from the time axis. The same base Z, in the
angular implementation U, is used inside every block. -/
def train {R : Type*} [CommRing R] (u : R[X]) (s centre step width : ℕ) : R[X] :=
  u ^ s + u ^ centre * ∑ i ∈ Finset.range width, (u ^ step) ^ i

theorem focus_formula {q k : ℕ} [Fact q.Prime] (s c L : ℕ) (pos : 0 < L) :
    train (rotor (ZMod q)) s c L (q ^ (k + 1)) =
      tag q s + tag q c * (tag q L - 1) ^ (q ^ (k + 1) - 1) := by
  have hp := (Fact.out : q.Prime).pos
  have fresh : tag q L - 1 ≠ 0 := by
    intro h
    have eq := sub_eq_zero.mp h
    have top := congrArg (fun A : Cell q ↦ A.coeff L) eq
    simp [tag,rotor,coeff_one_add_X_pow,coeff_one,pos.ne'] at top
  have N : 0 < q ^ (k + 1) := by positivity
  unfold train
  change tag q s + tag q c * (∑ i ∈ Finset.range (q ^ (k + 1)), tag q L ^ i) = _
  congr 2
  apply mul_right_cancel₀ fresh
  rw [geom_sum_mul, ← pow_succ, Nat.sub_add_cancel N, sub_pow_char_pow, one_pow]

/-- A stride with valuation h makes the first surviving angular order
exactly (N−1) times q^h. -/
theorem order_of_train {L h : ℕ} (s c k : ℕ) (pos : 0 < L)
    (old : p ^ h ∣ L) (fresh : ¬ p ^ (h + 1) ∣ L) :
    ∃ f : Cell p, train (rotor (ZMod p)) s c L (p ^ (k + 1)) - tag p s =
      X ^ (p ^ h * (p ^ (k + 1) - 1)) * f ∧ f.coeff 0 ≠ 0 := by
  obtain ⟨g,hg,alive⟩ := first_order L old fresh
  refine ⟨tag p c * g ^ (p ^ (k + 1) - 1),?_,?_⟩
  · rw [focus_formula _ _ _ pos, add_sub_cancel_left, hg, mul_pow, ← pow_mul, mul_left_comm]
  · simp [tag,rotor, coeff_zero_eq_eval_zero] at alive ⊢
    exact fun eq ↦ (alive eq).elim

private theorem still_atom {L : ℕ} (s c k : ℕ) (pos : 0 < L) (times : p ^ (k + 1) ∣ L) :
    agree (p ^ (k + 1)) (train (rotor (ZMod p)) s c L (p ^ (k + 1))) (tag p s) := by
  have posP := (Fact.out : p.Prime).one_lt
  have big : 1 < p ^ (k + 1) := one_lt_pow₀ posP (by omega)
  have h := (agreement L 0 _ (p := p)).mpr (Nat.modEq_zero_iff_dvd.mpr times)
  rw [agree,show tag p 0 = 1 by simp [tag]] at h
  rw [agree,focus_formula _ _ _ pos, add_sub_cancel_left]
  exact dvd_mul_of_dvd_right (dvd_pow h (by omega)) _

private theorem last_atom {L : ℕ} (s c k : ℕ) (primeTo : ¬ p ∣ L) :
    agree (p ^ (k + 1) - 1) (train (rotor (ZMod p)) s c L (p ^ (k + 1))) (tag p s) ∧
      ¬ agree (p ^ (k + 1)) (train (rotor (ZMod p)) s c L (p ^ (k + 1))) (tag p s) := by
  have pos : 0 < L := Nat.pos_of_ne_zero (fun eq ↦ primeTo (by rw [eq]; exact dvd_zero _))
  have height := pow_pos (Fact.out : p.Prime).pos (k + 1)
  obtain ⟨f,hf,first⟩ := order_of_train (p := p) (h := 0) s c k pos
    (by simp) (by simpa using primeTo)
  rw [pow_zero,one_mul] at hf
  refine ⟨⟨f,hf⟩,?_⟩
  intro read
  have eq := (agree_iff _ _).mp read (p ^ (k + 1) - 1) (by omega)
  have mismatch := sub_eq_zero.mpr eq
  rw [← coeff_sub, hf, coeff_X_pow_mul', if_pos le_rfl, Nat.sub_self] at mismatch
  exact first mismatch

/-- A common shift rotates the whole train. The spacing is not
adjusted for the lagged arm. -/
theorem shift_train {R : Type*} [CommRing R] (u : R[X]) (s c L N d : ℕ) :
    train u (s + d) (c + d) L N = train u s c L N * u ^ d := by
  rw [train,train,pow_add,pow_add]
  ring

/-- The live row extends through the conductor. The other matches
every coefficient short of the very last one, then leaves the orbit.
The two centres may be chosen to give exactly equal total signed price. -/
theorem final_bit {L : ℕ} (s a b : ℕ) (k : ℕ) (odd : p ≠ 2) (primeTo : ¬ p ∣ L)
    {F : Type*} [Field F] {z : F} (root : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) :
    let N := p ^ (k + 1)
    let A := train (rotor (ZMod p)) s a (N * L) N
    let B := train (rotor (ZMod p)) s b L N
    agree (N - 1) A B ∧ both z A (k + 1) ≠ 0 ∧ both z B (k + 1) = 0 := by
  let N := p ^ (k + 1)
  have hp := (Fact.out : p.Prime).two_le
  have pos : 0 < L := Nat.pos_of_ne_zero fun eq ↦ primeTo (by rw [eq]; exact dvd_zero _)
  have width : p ^ k < N - 1 := by
    have base : 0 < p ^ k := by positivity
    have strong : 3 ≤ p := by omega
    have twice := Nat.mul_le_mul_left (p ^ k) strong
    unfold N
    rw [pow_succ]
    omega
  have top : 0 < N := by positivity
  let A := train (rotor (ZMod p)) s a (N * L) N
  let B := train (rotor (ZMod p)) s b L N
  have clean : agree N A (tag p s) := still_atom s a k (Nat.mul_pos top pos) (dvd_mul_right _ _)
  obtain ⟨old,dead⟩ := last_atom (p := p) s b k primeTo
  have thin : agree (N - 1) A B := by
    rw [agree_iff]
    intro i hi
    exact ((agree_iff _ _).mp clean i (by omega)).trans ((agree_iff _ _).mp old i hi).symm
  have test (w : Cell p) : both z w (k + 1) ≠ 0 ↔ first z w (k + 1) ≠ 0 := by
    rw [← mul_ne_zero_iff_left (pow_ne_zero 2 (root.ne_zero (by positivity))),
      paired root, mul_ne_zero_iff_left visible]
  have on : first z A (k + 1) ≠ 0 := by
    rw [rotor_iff root]
    exact ⟨s % N, Nat.mod_lt _ top, (agree_iff _ _).mpr fun i hi ↦
      ((agree_iff _ _).mp clean i hi).trans
        ((agree_iff _ _).mp (Core.RootRing.reduce p s (k + 1)) i hi)⟩
  refine ⟨thin, (test A).mpr on, ?_⟩
  by_contra active
  obtain ⟨t,_,anchor⟩ := (rotor_iff root B).mp ((test B).mp active)
  have shadow (i : ℕ) (hi : i ≤ p ^ k) : (tag p t).coeff i = (tag p s).coeff i := by
    exact ((agree_iff _ _).mp anchor i (by omega)).symm.trans
      ((agree_iff _ _).mp old i (hi.trans_lt width))
  have same : t ≡ s [MOD p ^ k] :=
    (agreement t s k (p := p)).mp ((agree_iff _ _).mpr fun i hi ↦ shadow i hi.le)
  have full := (agreement t s _).mpr ((next_label same).mp (shadow _ le_rfl))
  apply dead
  rw [agree_iff]
  exact fun i hi ↦ ((agree_iff _ _).mp anchor i hi).trans ((agree_iff _ _).mp full i hi)

/-- Before any reduction the first angular coordinate sums all the
actual time labels, including the shared head. -/
theorem moment (s c L N : ℕ) :
    (train (rotor ℤ) s c L N).coeff 1 =
      (s : ℤ) + N * c + L * ((∑ i ∈ Finset.range N, i : ℕ) : ℤ) := by
  rw [train, Finset.mul_sum, coeff_add, finsetSum_coeff]
  have atTime (m : ℕ) : (rotor ℤ ^ m).coeff 1 = (m : ℤ) := by
    simp [rotor, coeff_one_add_X_pow]
  simp_rw [← pow_mul, ← pow_add, atTime, Nat.cast_add, Nat.cast_mul]
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul,
    ← Finset.mul_sum, Nat.cast_sum, add_assoc]

/-- The block at stride L starts later so that its centre of mass
matches that of the long stride. Every offset retains that balance. -/
theorem alignment (s c L h d : ℕ) :
    let N := 2 * h + 1
    let b := c + 2 * h ^ 2 * L
    (train (rotor ℤ) (s + d) (c + d) (N * L) N).coeff 1 =
      (train (rotor ℤ) (s + d) (b + d) L N).coeff 1 := by
  dsimp only
  rw [moment,moment]
  have middle : (∑ i ∈ Finset.range (2*h + 1), i : ℕ) = (2*h+1)*h := by
    apply Nat.eq_of_mul_eq_mul_right (by decide : 0 < 2)
    rw [Finset.sum_range_id_mul_two,Nat.add_sub_cancel]
    ring
  rw [middle]
  push_cast
  ring

theorem signed_price (s c L h d q : ℕ) :
    let N := 2 * h + 1
    let b := c + 2 * h ^ 2 * L
    inputTick q (train (rotor ℤ) (s + d) (c + d) (N * L) N) =
      inputTick q (train (rotor ℤ) (s + d) (b + d) L N) := by
  have later := alignment s c L h (d + 2)
  dsimp only at later ⊢
  rw [← Nat.add_assoc, ← Nat.add_assoc c, ← Nat.add_assoc (c+_), shift_train _ _ _ _ _ 2, shift_train _ _ _ _ _ 2] at later
  have lower := alignment s c L h d
  dsimp only at lower
  simp only [inputTick, degreeAt, coeff_sub, lower, later]

/-- A binary source for the comparison can sit above both trains
on the same time axis with no negative coefficients or duplicates. -/
theorem common_cap (c L h : ℕ) (stride : 0 < L) :
    let N := 2 * h + 1
    let b := c + 2 * h ^ 2 * L
    let s := c + (N * N + 1) * L
    (∀ i < N, c + N * L * i < s ∧ b + L * i < s) ∧
      StrictMono (fun i : ℕ ↦ c + N * L * i) ∧ StrictMono (fun i : ℕ ↦ b + L * i) := by
  dsimp only
  refine ⟨?_,fun _ _ hi ↦ Nat.add_lt_add_left (Nat.mul_lt_mul_of_pos_left hi (by positivity)) _,
    fun _ _ hi ↦ Nat.add_lt_add_left (Nat.mul_lt_mul_of_pos_left hi stride) _⟩
  intro i hi
  have h₁ := Nat.mul_lt_mul_of_pos_left hi (show 0 < 2 * h + 1 by omega)
  have h₂ : 2 * h ^ 2 + i < (2*h+1) * (2*h+1) + 1 := by nlinarith
  constructor
  · rw [mul_right_comm (2*h+1)]
    exact Nat.add_lt_add_left (Nat.mul_lt_mul_of_pos_right (by omega) stride) _
  · rw [Nat.add_assoc, Nat.mul_comm L, ← Nat.add_mul]
    exact Nat.add_lt_add_left (Nat.mul_lt_mul_of_pos_right h₂ stride) _

end
end Core.LastRow
