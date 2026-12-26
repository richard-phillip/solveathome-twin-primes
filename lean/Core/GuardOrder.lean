import Core.CarryTurn

/-!
# An angular top coefficient one digit beyond the binary calculation

Terms below an old period are not automatically separated at the next
precision. Exactly one positive displacement leaks into the top port.
A factor two on the outside lets the combined response use the same
eight-element ring as the full-turn detector.
-/

namespace Core.GuardOrder

open Polynomial Core.DigitPort Core.CarryTurn

noncomputable section

private theorem before (a N : ℕ) (small : a < N) :
    (U^a).coeff (N-1) = if a = N-1 then 1 else 0 := by
  rw [U,coeff_one_add_X_pow]
  split
  · subst a; simp
  · rw [Nat.choose_eq_zero_of_lt (by omega),Nat.cast_zero]

private theorem scaled_spin (k : ℕ) :
    (4 : Wheel) * U^(2^k) = 4 * (1 + X^(2^k)) := by
  cases k with
  | zero => simp [U]
  | succ k =>
    obtain ⟨R,turn⟩ := spin k
    rw [pow_succ 2 k,Nat.mul_comm (2^k) 2,turn]
    calc
      _ = 4 * (1 + X^(2 * 2^k)) + 8 * (X^(2^k) + 2*R) := by ring
      _ = _ := by rw [eight,zero_mul,add_zero]

private theorem times_coeff (p : Wheel) (n : ℕ) :
    (4*p).coeff n = 4*p.coeff n := by
  have scale : (4 : Wheel) = C (4 : Digit) := by rw [map_ofNat]
  rw [scale,coeff_C_mul]

/-- The old binary port multiplied by four, over the lifted ring. -/
private theorem old_port (k : ℕ) {b : ℕ} (hi : b < 2 * 2^k - 1) :
    4 * (U^b).coeff (2^k-1) = if b = 2^k-1 then 4 else 0 := by
  let s := 2^k
  have positive : 0 < s := by unfold s; positivity
  by_cases low : b < s
  · rw [before b s low]
    split <;> simp
  obtain ⟨d,hd⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_gt low)
  have short : d < s-1 := by unfold s at *; omega
  change 4 * (U^b).coeff (s-1) = if b = s-1 then 4 else 0
  rw [hd,if_neg (by omega : s+d ≠ s-1),← times_coeff,pow_add,← mul_assoc,
    scaled_spin k,mul_assoc,add_mul,one_mul,times_coeff,coeff_add,
    coeff_X_pow_mul',if_neg (by change ¬ s ≤ s-1; omega),add_zero,
    before d s (by omega),if_neg short.ne,mul_zero]

private theorem late_port (k b : ℕ) (hi : b < 2 * 2^k - 1) :
    2 * (U^(2*2^k+b)).coeff (2*2^k-1) =
      if b = 2^k-1 then 4 else 0 := by
  let s := 2^k
  obtain ⟨R,phase⟩ := spin k
  have transfer : 2 * U^(2*s+b) =
      2 * U^b + X^(2*s)*(2*U^b) + X^s*(4*U^b) := by
    rw [pow_add U (2*s) b]
    change 2 * (U ^ (2*2^k) * U^b) = _
    rw [phase]
    unfold s
    calc
      _ = 2 * U^b + X^(2*2^k)*(2*U^b) + X^(2^k)*(4*U^b) + 8*(R*U^b) := by ring
      _ = _ := by rw [eight,zero_mul,add_zero]
  have two_coeff (p : Wheel) (n : ℕ) : (2*p).coeff n = 2*p.coeff n := by
    rw [show (2 : Wheel) = C (2 : Digit) by rw [map_ofNat],coeff_C_mul]
  have positive : 0 < s := by unfold s; positivity
  change 2 * (U^(2*s+b)).coeff (2*s-1) = if b = s-1 then 4 else 0
  rw [← two_coeff,transfer,coeff_add,coeff_add,two_coeff,
    before b (2*s) (by unfold s; omega),if_neg (by unfold s; omega : b ≠ 2*s-1),mul_zero,
    coeff_X_pow_mul',if_neg (by omega),zero_add,zero_add,coeff_X_pow_mul',if_pos (by omega),
    show 2*s-1-s=s-1 by omega,times_coeff]
  exact old_port k hi

/-- Reversal uses a nonnegative exponent. The orientation of the
extra response is significant even though the desired entries match. -/
def kernel (L i j : ℕ) : Digit := 2 * (U^i * U^(L-1-j)).coeff (L-1)

theorem top_weight (k i j : ℕ) (left : i < 2*2^k) (right : j < 2*2^k) :
    kernel (2*2^k) i j =
      if i = j then 2 else if i = j+2^k then 4 else 0 := by
  have pos : 0 < 2^k := by positivity
  rw [kernel,← pow_add]
  by_cases earlier : i ≤ j
  · rw [before _ _ (by omega)]
    by_cases eq : i = j
    · rw [if_pos (by omega),if_pos eq,mul_one]
    · rw [if_neg (by omega : i+(2*2^k-1-j) ≠ 2*2^k-1),if_neg eq,
        if_neg (by omega),mul_zero]
  · let b := i-j-1
    rw [show i+(2*2^k-1-j)=2*2^k+b by unfold b; omega,
      late_port k b (by unfold b;omega),if_neg (by omega : i ≠ j)]
    split_ifs <;> first | rfl | (unfold b at *; omega)

theorem guarded (k i j : ℕ) (left : i < 2^k) (right : j < 2^k) :
    kernel (2*2^k) i j = if i = j then 2 else 0 := by
  rw [top_weight k i j (by omega) (by omega),if_neg (show i ≠ j+2^k by omega)]

end
end Core.GuardOrder
