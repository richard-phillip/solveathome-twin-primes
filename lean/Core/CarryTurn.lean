import Core.DigitPort

/-!
# What the complete turn retains of the lift

At the old period the excess yields a high half with values 0 or 4
modulo eight. Merely working modulo four drops this entire response.
Read the order relative to the moving half, since even an isolated old
firing advances the absolute order at every turn.
-/

namespace Core.CarryTurn

open Core.DigitPort Core.OffsetJet Core.AngularGerm Core.PhaseSlice Core.RotorInput
open Polynomial Finset

noncomputable section

theorem eight : (8 : Wheel) = 0 := by
  have e : (8 : Digit) = 0 := by decide
  simpa only [map_ofNat,map_zero] using congrArg (C : Digit →+* Wheel) e

/-- Only one old order enters the new turn before doubling the signal. -/
theorem spin (k : ℕ) :
    ∃ R : Wheel, U^(2 * 2^k) = 1 + X^(2 * 2^k) + 2 * X^(2^k) + 4*R := by
  induction k with
  | zero => exact ⟨0,by simp [U]; ring⟩
  | succ k old =>
    obtain ⟨R,h⟩ := old
    let t : Wheel := X^(2^k)
    refine ⟨t + t^2 + t^3,?_⟩
    have twice : 2^(k+1) = 2^k*2 := pow_succ _ _
    have grow (p : Wheel) : p^(2*2^(k+1)) = (p^(2*2^k))^2 := by
      rw [twice,← Nat.mul_assoc, pow_mul p (2*2^k) 2]
    have half : (X : Wheel)^(2*2^k) = t^2 := by
      rw [Nat.mul_comm 2 _,pow_mul]
    rw [grow U,grow X,h,half,twice,pow_mul X (2^k) 2]
    calc
      _ = 1 + (t^2)^2 + 2*t^2 + 4*(t+t^2+t^3) +
          8 * (R*(1+t^2+2*t) + 2*R^2) := by ring
      _ = _ := by rw [eight,zero_mul,add_zero]

def drift (s : ℕ) (p : Wheel) := (U^(2*s)-1) * p

/-- The detector takes one angular launch. It requests only the
upper half of the orders below the old period, without cyclic wrapping. -/
def detector (f : Stream) (s j : ℕ) : Digit :=
  (drift s (block f s)).coeff (s+j)

theorem move (k : ℕ) (p : Wheel) {j : ℕ} (short : j < 2^k) :
    (drift (2^k) (2*p)).coeff (2^k+j) = 4 * p.coeff j := by
  let s := 2^k
  obtain ⟨R,rule⟩ := spin k
  have split : drift s (2*p) = X^(2*s)*(2*p) + X^s*(4*p) := by
    unfold drift s
    rw [rule]
    calc
      _ = X^(2*2^k)*(2*p) + X^(2^k)*(4*p) + 8 * (R*p) := by ring
      _ = _ := by rw [eight,zero_mul,add_zero]
  have scale : (4 : Wheel) * p = C (4 : Digit)*p := by rw [map_ofNat]
  change (drift s (2*p)).coeff (s+j) = _
  rw [split,coeff_add,coeff_X_pow_mul',if_neg (by unfold s; omega),zero_add,
    coeff_X_pow_mul',if_pos (by omega),Nat.add_sub_cancel_left,scale,coeff_C_mul]

theorem vanishes_mod_four (f : Stream) (k j : ℕ) (h : j < 2^k) :
    2 * detector f (2^k) j = 0 := by
  rw [detector,filtered,move k _ h,← mul_assoc]
  rw [show (2 : Digit)*4 = 0 by decide,zero_mul]

theorem transfer (f : Stream) (k : ℕ) {j : ℕ} (small : j < 2^k) :
    detector f (2^k) j = 4 * (origin (couple f) (2^k)).coeff j := by
  rw [detector,filtered,move k _ small]

/-- The joint word is only used after deriving the port identity. -/
theorem registered (f : Stream) (k : ℕ) {j : ℕ} (small : j < 2^k) :
    detector f (2^k) j =
    ∑ i ∈ range (2^k), 4 * light (couple f i) * (i.choose j : Digit) := by
  rw [transfer _ _ small,origin,finsetSum_coeff,Finset.mul_sum]
  exact sum_congr rfl fun i _ ↦ by
    rw [coeff_C_mul,U,coeff_one_add_X_pow,mul_assoc]

/-- A high order cannot come from replay below that order, even if
all later levels sit in exactly the same coarse residue. -/
theorem needs_input (f : Stream) (k j : ℕ) (short : j < 2^k)
    (live : detector f (2^k) j ≠ 0) :
    ∃ i, j ≤ i ∧ i < 2^k ∧ couple f i ≠ 0 := by
  by_contra! silent
  apply live
  rw [registered f k short]
  apply Finset.sum_eq_zero
  intro i hi
  by_cases late : j ≤ i
  · simp [silent i late (mem_range.mp hi),light]
  · simp [Nat.choose_eq_zero_of_lt (by omega : i < j)]

/-- A last lit input exactly illuminates its own angular order, with
no dependence on lower rows and no sign or size hypothesis. -/
theorem crest (f : Stream) (k j : ℕ) (short : j < 2^k) (live : couple f j ≠ 0)
    (last : ∀ i, j < i → i < 2^k → couple f i = 0) :
    detector f (2^k) j = 4 := by
  rw [registered _ _ short,Finset.sum_eq_single_of_mem j (mem_range.mpr short)]
  · simp [light,live]
  · intro i hi off
    rcases lt_or_gt_of_ne off with before|later
    · simp [Nat.choose_eq_zero_of_lt before]
    · simp [last i later (mem_range.mp hi),light]

theorem extend (f : Stream) (k n : ℕ) (fit : n < 2^k) (lit : couple f n ≠ 0) :
    ∃ j, n ≤ j ∧ j < 2^k ∧ detector f (2^k) j = 4 := by
  classical
  let active := (range (2^k)).filter (fun i ↦ couple f i ≠ 0)
  have fired : n ∈ active := Finset.mem_filter.mpr ⟨mem_range.mpr fit,lit⟩
  let j := active.max' ⟨n,fired⟩
  have tall : ∀ i ∈ active, i ≤ j := fun i hi ↦ Finset.le_max' _ i hi
  obtain ⟨hi,on⟩ := Finset.mem_filter.mp (active.max'_mem ⟨n,fired⟩)
  refine ⟨j,tall n fired,mem_range.mp hi,crest f k j (mem_range.mp hi) on ?_⟩
  intro i past small
  by_contra blink
  exact (not_lt_of_ge (tall i (Finset.mem_filter.mpr ⟨mem_range.mpr small,blink⟩))) past

/-- A single launch later than the requested one is sufficient.
The requested order is measured after subtracting the moving half. -/
def escapes (f : Stream) : Prop :=
  ∀ B D : ℕ, ∃ k j : ℕ, D < k ∧ B < j ∧ j < 2^k ∧ detector f (2^k) j = 4

theorem escaping (f : Stream) :
    escapes f ↔ value (couple f) ≠ 0 := by
  rw [survives]
  constructor
  · intro port B
    obtain ⟨k,j,_,tall,small,response⟩ := port B 0
    obtain ⟨i,past,_,on⟩ := needs_input f k j small (by rw [response]; decide)
    exact ⟨i,tall.trans_le past,on⟩
  · intro alive B D
    obtain ⟨n,late,live⟩ := alive B
    let k := n+D+1
    have wide : n < 2^k := lt_trans (by unfold k; omega : n < k) (Nat.lt_two_pow_self)
    obtain ⟨j,past,small,hit⟩ := extend f k n wide live
    exact ⟨k,j,by unfold k; omega,late.trans_le past,small,hit⟩

theorem one_carry :
    escapes lower ↔ value jointAt ≠ 0 := by
  rw [escaping,wired]
  rfl

theorem calibration :
    escapes lower ↔ ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) :=
  one_carry.trans arithmetic

end
end Core.CarryTurn
