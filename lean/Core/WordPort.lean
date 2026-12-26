import Core.FreshGate

/-!
# One time word supplies the new-order controls at all ports

Expose one integer polynomial. Insert the lag by one multiplication
in that type, and only then perform the local reads. This module checks
that the positive-word obstruction is a control at this actual boundary.
Its superpositions have distinct atoms, no negative input weights and
no reused upper signal. A single atom has different guarantees.
-/

namespace Core.WordPort

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.OriginTransfer
open Core.WalkHarmonic Core.JetTransport Core.NextDigit Core.LastRow

noncomputable section

/-- A finite word in one integer ring. -/
def word (s c L N : ℕ) := train (X : ℤ[X]) s c L N

theorem unpack {A : Type*} [CommRing A] (u : A[X]) (s c L N : ℕ) :
    train u s c L N = u ^ s + ∑ i ∈ Finset.range N, u ^ (c + L * i) := by
  rw [train,Finset.mul_sum]
  simp_rw [← pow_mul,← pow_add]

theorem binary_word {s c L N : ℕ} (positive : 0 < L)
    (cap : ∀ i < N, c + L * i < s) : bits (word s c L N) := by
  intro t
  rw [word,unpack,coeff_add,finsetSum_coeff]
  by_cases head : s = t
  · subst t
    right
    have drop : (∑ i ∈ Finset.range N, ((X : ℤ[X]) ^ (c + L * i)).coeff s) = 0 := by
      apply Finset.sum_eq_zero
      intro i mem
      rw [coeff_X_pow, if_neg (cap i (Finset.mem_range.mp mem)).ne']
    rw [drop, coeff_X_pow_self,add_zero]
  rw [coeff_X_pow, if_neg (Ne.symm head),zero_add]
  by_cases present : ∃ i < N, c + L * i = t
  · obtain ⟨i,small,rfl⟩ := present
    right
    rw [Finset.sum_eq_single_of_mem i (Finset.mem_range.mpr small), coeff_X_pow_self]
    intro j _ diff
    rw [coeff_X_pow]
    exact if_neg (fun eq ↦ diff (Nat.eq_of_mul_eq_mul_left positive (Nat.add_left_cancel eq.symm)))
  · push Not at present
    left
    exact Finset.sum_eq_zero fun i hi ↦ by rw [coeff_X_pow, if_neg (Ne.symm (present _ (Finset.mem_range.mp hi)))]

def chart (P : ℤ[X]) := P.comp (rotor ℤ)

theorem lift_word (p s c L N : ℕ) :
    feed p (word s c L N) = train (rotor (ZMod p)) s c L N ∧
      chart (word s c L N) = train (rotor ℤ) s c L N := by
  simp only [feed,word,chart,unpack,Polynomial.map_add,Polynomial.map_pow,map_X,
    Polynomial.map_sum,add_comp,pow_comp,X_comp,sum_comp]
  exact ⟨trivial,trivial⟩

theorem single_origin (P : ℤ[X]) (d p : ℕ) :
    chart (P * X ^ d) = chart P * rotor ℤ ^ d ∧
      feed p (P * X ^ d) = feed p P * tag p d := by
  simp only [chart,feed,Polynomial.map_mul,Polynomial.map_pow,map_X,
    mul_comp,pow_comp,X_comp,tag]
  exact ⟨trivial,trivial⟩

theorem advance_word (s c L N d : ℕ) :
    word s c L N * X ^ d = word (s + d) (c + d) L N :=
  (shift_train _ _ _ _ _ _).symm

theorem carry_old {q i L : ℕ} [Fact q.Prime]
    (s c a b t r : ℕ) (prior : q ^ i ∣ L) :
    agree (q ^ i) (feed q (word s c (t * L) r))
      (feed q (word s (c + a * L) (b * L) r)) := by
  rw [(lift_word _ _ _ _ _).1,(lift_word _ _ _ _ _).1,unpack,unpack,agree,
    add_sub_add_left_eq_sub,← Finset.sum_sub_distrib]
  apply Finset.dvd_sum
  intro j _
  change agree (q ^ i) (tag q (c + t * L * j)) (tag q (c + a * L + b * L * j))
  rw [agreement, Nat.add_assoc c]
  have silent (u : ℕ) : u * L * j ≡ 0 [MOD q ^ i] :=
    Nat.modEq_zero_iff_dvd.mpr (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right prior _) _)
  exact ((silent t).trans ((Nat.modEq_zero_iff_dvd.mpr
    (dvd_mul_of_dvd_right prior a)).add (silent b)).symm).add_left c

/-- One common launch correction for every old mark, even when
a requested precision is taken on another prime tower. -/
theorem move_old {q i L : ℕ} [Fact q.Prime] (s c a b t r d : ℕ) (prior : q ^ i ∣ L) :
    agree (q ^ i) (feed q (word s c (t * L) r * X ^ d))
      (feed q (word s (c + a * L) (b * L) r * X ^ d)) := by
  rw [(single_origin _ d q).2,(single_origin _ d q).2,agree,← sub_mul]
  exact dvd_mul_of_dvd_left (carry_old s c a b t r prior) _

/-- Even the signed integral tick agrees at every mark for these
two source words, after any common advance. -/
theorem same_tick (s c L h d p : ℕ) :
    let N := 2 * h + 1
    let A := word s c (N * L) N
    let B := word s (c + 2 * h ^ 2 * L) L N
    inputTick p (chart (A * X ^ d)) = inputTick p (chart (B * X ^ d)) := by
  dsimp only
  rw [advance_word,advance_word,(lift_word p _ _ _ _).2,(lift_word p _ _ _ _).2]
  exact signed_price s c L h d p

theorem two_words (c L h : ℕ) (pos : 0 < L) :
    let N := 2 * h + 1
    let s := c + (N * N + 1) * L
    bits (word s c (N * L) N) ∧ bits (word s (c + 2 * h ^ 2 * L) L N) := by
  obtain ⟨cap,_,_⟩ := common_cap c L h pos
  exact ⟨binary_word (by positivity) (fun i hi ↦ (cap i hi).1),
    binary_word pos (fun i hi ↦ (cap i hi).2)⟩

/-- Each fresh decision is made on the image of the very same
integer polynomial that supplied both old rows. -/
theorem one_new_port {p k L : ℕ} [Fact p.Prime] (s a b d : ℕ)
    (odd : p ≠ 2) (primeTo : ¬ p ∣ L)
    {R : Type*} [Field R] {z : R} (root : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) :
    let N := p ^ (k + 1)
    let A := feed p (word s a (N * L) N * X ^ d)
    let B := feed p (word s b L N * X ^ d)
    agree (N - 1) A B ∧ both z A (k + 1) ≠ 0 ∧ both z B (k + 1) = 0 := by
  dsimp only
  rw [advance_word,advance_word,(lift_word _ _ _ _ _).1,(lift_word _ _ _ _ _).1]
  exact final_bit (s+d) (a+d) (b+d) k odd primeTo root visible

/-- Local equality already fixes every signed tone at its precision.
The product-constant does not have to be visible for this direction. -/
theorem previous_signed {q i L : ℕ} [Fact q.Prime] (s c a b t r d : ℕ)
    (prior : q ^ i ∣ L) {R : Type*} [Field R] {z : R} (root : IsPrimitiveRoot z (q ^ i)) :
    both z (feed q (word s c (t * L) r * X ^ d)) i =
      both z (feed q (word s (c + a * L) (b * L) r * X ^ d)) i := by
  have h := move_old s c a b t r d prior
  have pos := (Fact.out : Nat.Prime q).pos
  apply mul_left_cancel₀ (pow_ne_zero 2 (root.ne_zero (by positivity)))
  rw [paired root,paired root,same_reading _ h]

/-- The requested setting can be read at any chosen odd new tower:
the nominal lag, any other common shift and the old sensors are all
wired to the same two deterministic test arguments. -/
theorem compatible_trial {p k L : ℕ} [Fact p.Prime] (c h : ℕ) (stride : 0 < L)
    (size : p ^ (k + 1) = 2 * h + 1) (odd : p ≠ 2) (primeTo : ¬ p ∣ L)
    {R : Type*} [Field R] {z : R} (root : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) :
    let N := 2 * h + 1
    let s := c + (N * N + 1) * L
    let A := word s c (N * L) N
    let B := word s (c + 2 * h ^ 2 * L) L N
    bits A ∧ bits B ∧
    ∀ d : ℕ, (∀ q : ℕ, inputTick q (chart (A * X ^ d)) = inputTick q (chart (B * X ^ d))) ∧
      (∀ q i : ℕ, Nat.Prime q → q ^ i ∣ L →
        agree (q ^ i) (feed q (A * X ^ d)) (feed q (B * X ^ d))) ∧
      agree (N - 1) (feed p (A * X ^ d)) (feed p (B * X ^ d)) ∧
      both z (feed p (A * X ^ d)) (k + 1) ≠ 0 ∧ both z (feed p (B * X ^ d)) (k + 1) = 0 := by
  let N := 2 * h + 1
  let s := c + (N * N + 1) * L
  obtain ⟨left,right⟩ := two_words c L h stride
  refine ⟨left,right,?_⟩
  intro d
  refine ⟨fun q ↦ same_tick s c L h d q,?_,?_⟩
  · intro q i prime div
    haveI : Fact q.Prime := ⟨prime⟩
    simpa only [one_mul] using move_old s c (2*h^2) 1 N N d div
  · have tested := one_new_port s c (c + 2 * h ^ 2 * L) d odd primeTo root visible
    rw [size] at tested
    exact tested

open Core.CommonClock

/-- Positive words whose sites all occupy the moving odd chart
obey the exact integral subdivision operator before taking prices. -/
theorem realised_move {s c L : ℕ} (hs : Odd s) (hc : Odd c) (stride : Even L) (N d : ℕ) :
    move d (word s c L N) = word s c L N * X ^ d := by
  have act (a : ℕ) (ha : Odd a) : move d ((X : ℤ[X]) ^ a) = X ^ (a + d) := by
    rw [on_power,send,if_pos (Nat.odd_iff.mp ha)]
  have blocks (r : ℕ) :
      move d (∑ i ∈ Finset.range r, (X : ℤ[X]) ^ (c + L * i)) =
      ∑ i ∈ Finset.range r, (X : ℤ[X]) ^ (c + d + L * i) := by
    induction r with
    | zero => simp [move]
    | succ r ih =>
      rw [Finset.sum_range_succ,Core.CommonClock.add, ih,
        act _ (hc.add_even (stride.mul_right r)),Finset.sum_range_succ, Nat.add_right_comm c (L*r)]
  rw [advance_word, word,word,unpack,unpack,Core.CommonClock.add,act s hs,blocks]

theorem located_lag {s c L : ℕ} (hs : Odd s) (hc : Odd c) (stride : Even L)
    (N d p : ℕ) :
    let W := word s c L N
    feed p (move d (W * X ^ 2)) =
      feed p (move d W) * rotor (ZMod p) ^ 2 ∧
    feed p (move d W) = feed p W * tag p d := by
  dsimp only
  rw [mul_comm _ (X ^ 2),Core.CommonClock.lag,mul_comm (X ^ 2),
    (single_origin _ 2 p).2,realised_move hs hc stride,(single_origin _ _ p).2]
  exact ⟨rfl,rfl⟩

open Core.FreshGate

/-- The public two-arm read has one time-word argument. -/
def inspectAt {F : Type*} [Field F] (p e : ℕ) (z : F) (P : ℤ[X]) : F :=
  first z (feed p P) e + first z (feed p (P * X ^ 2)) e

theorem linked {F : Type*} [Field F] (p e : ℕ) (z : F) (P : ℤ[X]) :
    inspectAt p e z P = both z (feed p P) e := by
  rw [inspectAt, (single_origin _ 2 p).2,both]
  rfl

/-- This identity passes through both clocks for an arbitrary source
word. It does not require activity on either row. -/
theorem slide {p e : ℕ} [Fact p.Prime] {F : Type*} [Field F] {z : F}
    (root : IsPrimitiveRoot z (p ^ e)) (P : ℤ[X]) (d : ℕ) :
    z ^ d * inspectAt p e z (P * X ^ d) = inspectAt p e z P := by
  rw [linked,linked,(single_origin _ _ _).2,lag_covariant root]

/-- One word, one release height and one displacement. Decide
whether the next response is live and return its signed reading or
zero. The binary conductor four is intrinsically paired-blind, hence
the old eligibility check here uses one row. -/
theorem read_next {p k : ℕ} [Fact p.Prime] {F : Type*} [Field F]
    {z ξ : F} (oldRoot : IsPrimitiveRoot z (p ^ (k + 1)))
    (newRoot : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) {a : ℕ} (P : ℤ[X])
    (old : first z (feed p P) (k + 1) ≠ 0) (small : a < p ^ (k + 1))
    (origin : agree (p ^ (k + 1)) (feed p P) (tag p a)) (d : ℕ) :
    let w := feed p P
    let M := p ^ (k + 1)
    let r := (w.coeff M).val
    let b := a + M * r
    (test p (k + 1) (feed p (P * X ^ d)) ↔ test p (k + 1) w) ∧
    (test p (k + 1) w →
      ξ ^ (b + d + 2) * inspectAt p (k + 1 + 1) ξ (P * X ^ d) =
        ξ ^ p * (ξ ^ 2 + 1)) ∧
    (¬ test p (k + 1) w → inspectAt p (k + 1 + 1) ξ (P * X ^ d) = 0) := by
  dsimp only
  refine ⟨by rw [(single_origin _ _ _).2,shifted_test oldRoot newRoot old],?_,?_⟩
  · intro yes
    rw [linked,(single_origin _ _ _).2]
    exact signed_output oldRoot newRoot old small origin yes d
  · intro off
    have pass := (single_gate oldRoot newRoot old).not.mpr off
    have quiet := not_ne_iff.mp pass
    have hp := (Fact.out : p.Prime).pos
    apply mul_left_cancel₀ (pow_ne_zero d (newRoot.ne_zero (by positivity)))
    rw [slide newRoot, linked, mul_zero]
    apply mul_left_cancel₀ (pow_ne_zero 2 (newRoot.ne_zero (by positivity)))
    rw [paired newRoot,quiet,mul_zero,mul_zero]

end
end Core.WordPort
