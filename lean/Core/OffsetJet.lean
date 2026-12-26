import Core.DualOffset
import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Data.ZMod.Basic

/-!
# One harmonic with nilpotent subdivision

At binary depth k retain the local ring at the unique root of
X^(2^k) - 1 in characteristic two. Write U = 1 + X. Reading the
coefficient of X^(2^k - 1) factors through truncation at X^(2^k).
Use a second scalar u to keep the forward exponent. There is just one
input signal, one shift U^2 and one common angular origin.
-/

namespace Core.OffsetJet

open Finset Polynomial Core.DualOffset

noncomputable section

variable {R : Type*} [CommRing R] [CharP R 2] {k N : ℕ}

def rotor (R : Type*) [CommRing R] : R[X] := 1 + X

theorem subdivide (k : ℕ) : rotor R ^ (2 ^ k) = 1 + X ^ (2 ^ k) := by
  rw [rotor, add_pow_char_pow _ _ 2, one_pow]

theorem offset (r : R[X]) : rotor R ^ 2 * r = r + X ^ 2 * r := by
  rw [show (2 : ℕ) = 2 ^ 1 by decide, subdivide, add_mul, one_mul]

/-- When the pair is read additively, the two constant parts cancel.
In the time-marked product below the forward factor remains a unit. -/
def twoMarks (R : Type*) [CommRing R] (m : ℕ) : R[X] :=
  rotor R ^ m + rotor R ^ (m + 2)

theorem nilpotent_gap (m : ℕ) : twoMarks R m = X ^ 2 * rotor R ^ m := by
  have two : (1 : R[X]) + 1 = 0 := by
    rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := R[X]) (n := 2)]
    exact (CharP.cast_eq_zero _ 2)
  unfold twoMarks
  rw [Nat.add_comm m, pow_add, offset, ← add_assoc, ← two_mul,
    ← one_add_one_eq_two, two, zero_mul, zero_add]

/-- In slot m split the next digit. The unshifted child first changes
at order 2^k. Pair addition costs exactly two further orders. -/
theorem fork (m k : ℕ) :
    twoMarks R (m + 2 ^ k) - twoMarks R m = X ^ (2 ^ k + 2) * rotor R ^ m := by
  rw [nilpotent_gap, nilpotent_gap, pow_add (rotor R), subdivide, mul_add, mul_one,
    mul_add, add_sub_cancel_left, pow_add]
  ac_rfl

theorem split_at [Nontrivial R] (m k : ℕ) :
    (twoMarks R (m + 2 ^ k)).coeff (2 ^ k + 2) ≠
      (twoMarks R m).coeff (2 ^ k + 2) := by
  intro equal
  have h := congrArg (fun P : R[X] ↦ P.coeff (2 ^ k + 2)) (fork (R := R) m k)
  simp only [coeff_sub, equal, sub_self, coeff_X_pow_mul', if_pos le_rfl, Nat.sub_self,
    rotor, coeff_one_add_X_pow, Nat.choose_zero_right, Nat.cast_one] at h
  exact zero_ne_one h

theorem blind_below (m k a : ℕ) (ha : a < 2 ^ k + 2) :
    (twoMarks R (m + 2 ^ k)).coeff a = (twoMarks R m).coeff a := by
  rw [← sub_eq_zero, ← coeff_sub, fork, coeff_X_pow_mul', if_neg (not_le.mpr ha)]

omit [CharP R 2] in
private theorem initial {a : ℕ} (lt : a < N) :
    (rotor R ^ a).coeff (N - 1) = if a = N - 1 then 1 else 0 := by
  rw [rotor, coeff_one_add_X_pow]
  split
  · subst a
    simp
  · rw [Nat.choose_eq_zero_of_lt (by omega), Nat.cast_zero]

theorem top {a : ℕ} (hN : N = 2 ^ k) (bound : a < N + N) :
    (rotor R ^ a).coeff (N - 1) =
      if a = N - 1 ∨ a = N + N - 1 then 1 else 0 := by
  have pos : 0 < N := by rw [hN]; positivity
  by_cases small : a < N
  · rw [initial small]
    simp [show a ≠ N + N - 1 by omega]
  obtain ⟨b, rfl⟩ := Nat.exists_eq_add_of_le (le_of_not_gt small)
  rw [pow_add, show (rotor R) ^ N = 1 + X ^ N by rw [hN, subdivide],
    add_mul, one_mul, coeff_add, coeff_X_pow_mul', if_neg (by omega : ¬N ≤ N - 1),
    add_zero, initial (by omega : b < N)]
  simp only [show N + b ≠ N - 1 by omega, false_or, show N + b = N + N - 1 ↔ b = N - 1 by omega]

/-- A coefficient functional at the repeated root. Each j uses a
power of the same rotor, including j = 0. -/
def twoViews (N : ℕ) (f g : ℕ → R) (u : R) : R :=
  let U := rotor R
  let A := sample (fun i ↦ C (f i)) N (C u * U)
  let B := sample (fun j ↦ C (g j)) N (U ^ (N - 1))
  (U ^ (N - 1) * (U ^ 2 * A) * B).coeff (N - 1)

/-- The common receiver always supplies the two ports from one value. -/
def echo (N : ℕ) (f : ℕ → R) (u : R) : R := twoViews N f f u

def tap (N : ℕ) (i j : ℕ) : R :=
  (rotor R ^ (N - 1) * (rotor R ^ 2 * rotor R ^ i) *
    (rotor R ^ (N - 1)) ^ j).coeff (N - 1)

private theorem period_top (hN : N = 2 ^ k) (e : ℕ) :
    (rotor R ^ (N + e)).coeff (N - 1) = (rotor R ^ e).coeff (N - 1) := by
  have pos : 0 < N := by rw [hN]; positivity
  rw [pow_add, show (rotor R) ^ N = 1 + X ^ N by rw [hN, subdivide],
    add_mul, one_mul, coeff_add, coeff_X_pow_mul', if_neg (by omega : ¬N ≤ N - 1), add_zero]

theorem tap_value (hN : N = 2 ^ k) (wide : 2 ≤ N) {i j : ℕ} (hi : i < N) (hj : j < N) :
    tap (R := R) N i j = if j = i + 2 ∨ j + N = i + 2 then 1 else 0 := by
  have fold (e a : ℕ) :
      (rotor R ^ (N * a + e)).coeff (N - 1) = (rotor R ^ e).coeff (N - 1) := by
    induction a with
    | zero => simp
    | succ a ih =>
      rw [Nat.mul_succ, Nat.add_comm _ N, Nat.add_assoc, period_top hN, ih]
  unfold tap
  rw [← pow_mul, ← pow_add, ← pow_add, ← pow_add]
  rcases j with _ | j
  · rw [Nat.mul_zero, Nat.add_zero]
    by_cases endSite : i + 1 = N
    · rw [show N - 1 + (2 + i) = N + (N + 0) by omega, period_top hN, period_top hN,
        initial (by omega : 0 < N)]
      simp [show 0 ≠ N - 1 by omega, show N ≠ i + 2 by omega]
    · rw [top hN (by omega : N - 1 + (2 + i) < N + N)]
      simp only [show (N - 1 + (2 + i) = N - 1 ∨ N - 1 + (2 + i) = N + N - 1) ↔
        (0 = i + 2 ∨ 0 + N = i + 2) by omega]
  · have idx : N - 1 + (2 + i) + (N - 1) * (j + 1) =
        N * (j + 1) + (N + i - j) := by
      have h : (N - 1) * (j + 1) + (j + 1) = N * j + N := by
        rw [← Nat.succ_mul, Nat.succ_eq_add_one, Nat.sub_add_cancel (by omega : 1 ≤ N), Nat.mul_succ]
      rw [Nat.mul_succ N j]
      omega
    rw [idx, fold, top hN (by omega : N + i - j < N + N)]
    simp only [show (N + i - j = N - 1 ∨ N + i - j = N + N - 1) ↔
      (j + 1 = i + 2 ∨ j + 1 + N = i + 2) by omega]

omit [CharP R 2] in
private theorem permute (a b c d e g h : R[X]) :
    a * (b * (c * (d * e))) * (g * h) = c * d * g * (a * (b * e) * h) := by
  ac_rfl

omit [CharP R 2] in
theorem expand_views (N : ℕ) (f g : ℕ → R) (u : R) :
    twoViews N f g u = ∑ i ∈ range N, ∑ j ∈ range N, f i * u ^ i * g j * tap N i j := by
  unfold twoViews sample
  simp only [Finset.mul_sum, Finset.sum_mul, finsetSum_coeff]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  let U := rotor R
  change (U ^ (N - 1) * (U ^ 2 * (C (f i) * (C u * U) ^ i)) *
    (C (g j) * (U ^ (N - 1)) ^ j)).coeff (N - 1) = _
  have reorder :
      U ^ (N - 1) * (U ^ 2 * (C (f i) * (C u * U) ^ i)) *
        (C (g j) * (U ^ (N - 1)) ^ j) =
      C (f i * u ^ i * g j) *
        (U ^ (N - 1) * (U ^ 2 * U ^ i) * (U ^ (N - 1)) ^ j) := by
    rw [mul_pow, map_mul, map_mul, map_pow]
    exact permute _ _ _ _ _ _ _
  rw [reorder, coeff_C_mul]
  rfl

omit [CharP R 2] in
theorem expand (N : ℕ) (f : ℕ → R) (u : R) :
    echo N f u = ∑ i ∈ range N, ∑ j ∈ range N, f i * u ^ i * f j * tap N i j :=
  expand_views N f f u

/-- The only two cyclic aliases originate at inputs zero and one.
Only the lagged value has to guard these two slots. -/
theorem read_views (f g : ℕ → R) (u : R) (dark₀ : g 0 = 0) (dark₁ : g 1 = 0)
    (hN : N = 2 ^ k) (wide : 2 ≤ N) :
    twoViews N f g u = sample (fun i ↦ f i * g (i+2)) (N - 2) u := by
  rw [expand_views]
  have eq (i : ℕ) (hi : i ∈ range N) :
      (∑ j ∈ range N, f i * u ^ i * g j * tap N i j) =
      if i < N - 2 then (fun i ↦ f i * g (i+2)) i * u ^ i else 0 := by
    have low := mem_range.mp hi
    split
    · rename_i small
      rw [sum_eq_single (i + 2)]
      · rw [tap_value hN wide low (by omega : i + 2 < N), if_pos (Or.inl rfl), mul_one]
        dsimp only
        ac_rfl
      · intro j hj ne
        have bound := mem_range.mp hj
        rw [tap_value hN wide low bound, if_neg (by omega), mul_zero]
      · exact fun bad ↦ (bad (mem_range.mpr (by omega))).elim
    · rename_i high
      refine sum_eq_zero fun j hj ↦ ?_
      have bound := mem_range.mp hj
      rw [tap_value hN wide low bound]
      split
      · have : j = 0 ∨ j = 1 := by omega
        rcases this with rfl | rfl <;> simp [dark₀, dark₁]
      · exact mul_zero _
  rw [sum_congr rfl eq, ← Finset.sum_filter]
  have keep : (range N).filter (fun i ↦ i < N - 2) = range (N - 2) := by
    ext i
    simp only [mem_filter, mem_range]
    omega
  rw [keep]
  rfl

/-- The only two cyclic aliases originate at inputs zero and one.
Both vanish for the usual single prime input. -/
theorem read (f : ℕ → R) (u : R) (dark₀ : f 0 = 0) (dark₁ : f 1 = 0)
    (hN : N = 2 ^ k) (wide : 2 ≤ N) :
    echo N f u = sample (pairWith (· * ·) 2 f) (N - 2) u := by
  exact read_views f f u dark₀ dark₁ hN wide

abbrev Bit := ZMod 2
abbrev Tape := Polynomial Bit

/-- The angular variable is outside the time ring. The inner variable
keeps separate responses from cancelling, even in characteristic two. -/
def listen (f : ℕ → Bit) (k : ℕ) : Tape :=
  echo (2 ^ k) (fun i ↦ C (f i)) X

theorem digit (f : ℕ → Bit) (dark₀ : f 0 = 0) (dark₁ : f 1 = 0)
    {k : ℕ} (pos : 0 < k) (m : ℕ) :
    (listen f k).coeff m = if m + 2 < 2 ^ k then f m * f (m + 2) else 0 := by
  have hk : k < 2 ^ k := Nat.lt_pow_self (by decide)
  have wide : 2 ≤ 2 ^ k := by omega
  unfold listen
  rw [read _ X (by simp [dark₀]) (by simp [dark₁]) rfl wide]
  unfold sample pairWith shift
  simp_rw [← map_mul, finsetSum_coeff, coeff_C_mul_X_pow]
  simp [show m < 2 ^ k - 2 ↔ m + 2 < 2 ^ k by omega]

def speaker (m : ℕ) : Bit := if Nat.Prime m then 1 else 0

theorem decoded {k : ℕ} (pos : 0 < k) (m : ℕ) :
    (listen speaker k).coeff m ≠ 0 ↔ m + 2 < 2 ^ k ∧ Nat.Prime m ∧ Nat.Prime (m + 2) := by
  rw [digit speaker (by unfold speaker; decide) (by unfold speaker; decide) pos]
  simp [speaker, and_comm]

/-- The test asks for one later change after any chosen level. A long
run of equal outputs is allowed. The end stage is existential. -/
theorem change_iff {k l : ℕ} (pos : 0 < k) (later : k < l) :
    listen speaker l ≠ listen speaker k ↔
      ∃ m : ℕ, 2 ^ k ≤ m + 2 ∧ m + 2 < 2 ^ l ∧ Nat.Prime m ∧ Nat.Prime (m + 2) := by
  have off₀ : speaker 0 = 0 := by unfold speaker; decide
  have off₁ : speaker 1 = 0 := by unfold speaker; decide
  have span : 2 ^ k ≤ 2 ^ l := Nat.pow_le_pow_right (by decide) later.le
  constructor
  · intro change
    by_contra! flat
    apply change
    ext m
    rw [digit speaker off₀ off₁ (by omega : 0 < l), digit speaker off₀ off₁ pos]
    by_cases old : m + 2 < 2 ^ k
    · rw [if_pos old, if_pos (old.trans_le span)]
    rw [if_neg old]
    split
    · rename_i within
      by_cases lo : Nat.Prime m
      · simp [speaker, flat m (by omega) within lo]
      · simp [speaker, lo]
    · rfl
  · rintro ⟨m, start, stop, first, second⟩ eq
    have alive := (decoded (by omega : 0 < l) m).mpr ⟨stop, first, second⟩
    rw [eq] at alive
    exact (not_lt.mpr start) ((decoded pos m).mp alive).1

theorem renewed_iff :
    (∀ k : ℕ, 0 < k → ∃ l : ℕ, k < l ∧ listen speaker l ≠ listen speaker k) ↔
      returns (pairWith And 2 exposed) := by
  rw [forward_returns_iff]
  constructor
  · intro fresh B
    obtain ⟨l, later, h⟩ := fresh (B + 3) (by omega)
    obtain ⟨m, big, _, left, right⟩ := (change_iff (by omega) later).mp h
    have : B + 3 < 2 ^ (B + 3) := Nat.lt_pow_self (by decide)
    exact ⟨m, by omega, left, right⟩
  · intro visits k pos
    obtain ⟨m, big, left, right⟩ := visits (2 ^ k)
    have : k < 2 ^ k := Nat.lt_pow_self (by decide)
    refine ⟨m + 2, by omega, (change_iff pos (by omega : k < m + 2)).mpr ?_⟩
    exact ⟨m, by omega, Nat.lt_pow_self (by decide), left, right⟩

end
end Core.OffsetJet
