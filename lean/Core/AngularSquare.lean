import Core.GuardOrder

/-!
# A guarded self-reading from a single angular packet

The two substitutions use the coefficients at the angular origin.
No inverse translation to label rows occurs in the receiver. The
forward view is the same combined signal on the product phase.
Reversal is homogeneous in the new angular variable, with no Laurent
series and no negative powers. The top projection has a single
extra residue when the half period is too short.
-/

namespace Core.AngularSquare

open Polynomial Finset Core.DigitPort Core.GuardOrder
noncomputable section

/-- Homogeneous reciprocal at the second angle V = 1+Z. -/
def reflect (L : ℕ) (p : Wheel) : Wheel :=
  ∑ d ∈ range L, C (p.coeff d) * (-X)^d * U^(L-1-d)

def angular : Wheel →+* Polynomial Wheel :=
  eval₂RingHom ((C : Wheel →+* Polynomial Wheel).comp (C : Digit →+* Wheel))
    (C U * (1+X) - 1)

/-- Keep this precision until after the top contraction. -/
def compareAt (L : ℕ) (p : Wheel) : Wheel :=
  2 * (p - (angular p * (reflect L p).map C).coeff (L-1))

theorem inverse_arm (L i : ℕ) (bound : i < L) :
    reflect L (U^i) = U^(L-1-i) := by
  let part (d : ℕ) := C ((U^i).coeff d) * (-X)^d * U^(L-1-d)
  have small : reflect L (U^i) = ∑ d ∈ range (i+1), part d := by
    symm
    refine Finset.sum_subset (range_mono bound) ?_
    intro d _ high
    have past : i < d := by simp at high; omega
    simp [part,U,coeff_one_add_X_pow,Nat.choose_eq_zero_of_lt past]
  rw [small]
  calc
    _ = ((-X : Wheel) + U)^i * U^(L-1-i) := by
      rw [add_pow,Finset.sum_mul]
      apply sum_congr rfl
      intro d hd
      have inside : d < i+1 := mem_range.mp hd
      unfold part
      rw [show L-1-d = (i-d)+(L-1-i) by omega,pow_add U]
      have charge : (U^i).coeff d = (i.choose d : Digit) := by rw [U,coeff_one_add_X_pow]
      rw [charge,map_natCast]
      ring
    _ = _ := by rw [show (-X : Wheel)+U=1 by unfold U;ring,one_pow,one_mul]

def assemble (L : ℕ) (a : ℕ → Digit) : Wheel := ∑ i ∈ range L, C (a i) * U^i

theorem reflected (L : ℕ) (a : ℕ → Digit) :
    reflect L (assemble L a) = ∑ i ∈ range L, C (a i) * U^(L-1-i) := by
  calc
    _ = ∑ i ∈ range L, C (a i) * reflect L (U^i) := by
      simp only [reflect,assemble,finsetSum_coeff,map_sum,coeff_C_mul,map_mul,
        Finset.sum_mul,Finset.mul_sum]
      rw [Finset.sum_comm]
      apply sum_congr rfl
      intro i _
      exact sum_congr rfl fun _ _ ↦ by ring
    _ = _ := sum_congr rfl (fun i hi ↦ by rw [inverse_arm L i (mem_range.mp hi)])

theorem forward_view (L : ℕ) (a : ℕ → Digit) :
    angular (assemble L a) =
      ∑ i ∈ range L, C (C (a i) * U^i) * (1+X)^i := by
  have launch : angular U = C U * (1+X) := by
    rw [U,map_add,map_one]
    change 1 + (eval₂RingHom _ _ X : Polynomial Wheel) = _
    rw [coe_eval₂RingHom,eval₂_X,add_sub_cancel]
    rfl
  have scalar (z : Digit) : angular (C z) = C (C z) := by
    simp [angular]
  rw [assemble,map_sum]
  apply sum_congr rfl
  intro i _
  rw [map_mul,scalar,map_pow,launch,mul_pow,map_mul,map_pow,mul_assoc]

theorem expand (L : ℕ) (a : ℕ → Digit) :
    2 * (angular (assemble L a) * (reflect L (assemble L a)).map C).coeff (L-1) =
      ∑ i ∈ range L, ∑ j ∈ range L,
        C (kernel L i j * a i * a j) * U^i := by
  rw [forward_view,reflected]
  simp only [Polynomial.map_sum, Polynomial.map_mul,Polynomial.map_pow,map_C,
    Finset.sum_mul,Finset.mul_sum,finsetSum_coeff]
  rw [Finset.sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  have rot : Polynomial.map (C : Digit →+* Wheel) U = 1 + X := by
    simp [U]
  have product :
      C (C (a i)*U^i) * ((1+X : Polynomial Wheel)^i) *
        (C (C (a j)) * (1+X)^(L-1-j)) =
      C (C (a i)*C (a j)*U^i) * Polynomial.map C (U^i * U^(L-1-j)) := by
    rw [Polynomial.map_mul,Polynomial.map_pow,Polynomial.map_pow,rot]
    simp only [map_mul]
    ring
  rw [rot,product,coeff_C_mul,coeff_map,kernel]
  simp only [map_mul,map_ofNat]
  ring

/-- At the protected width the single packet supplies its own square
on matched labels. In this representation the labels appear only in the
correctness statement. -/
theorem safe_square (k : ℕ) (a : ℕ → Digit) (wide : ∀ i, 2^k ≤ i → a i = 0) :
    compareAt (2*2^k) (assemble (2*2^k) a) =
      ∑ i ∈ range (2*2^k), C (2*(a i-(a i)^2)) * U^i := by
  rw [compareAt,mul_sub,expand]
  conv_lhs => lhs; unfold assemble; rw [Finset.mul_sum]
  rw [← Finset.sum_sub_distrib]
  apply sum_congr rfl
  intro i hi
  by_cases ok : i < 2^k
  · rw [Finset.sum_eq_single_of_mem i hi]
    · rw [guarded k i i ok ok, if_pos rfl]
      simp only [map_mul,map_sub,map_pow,map_ofNat]
      ring
    · intro j hj ne
      by_cases right : j < 2^k
      · rw [guarded k i j ok right,if_neg (Ne.symm ne)]
        simp
      · simp [wide j (by omega)]
  · simp [wide i (by omega)]

theorem guard_digit (s : ℕ) (dyadic : ∃ k : ℕ, s = 2^k) (space : 4 ≤ s) (i j : ℕ)
    (li : i < s+4) (lj : j < s+4) :
    kernel (4*s) i j = if i = j then 2 else 0 := by
  obtain ⟨k,rfl⟩ := dyadic
  rw [show 4*2^k = 2*2^(k+1) by rw [pow_succ];omega]
  apply guarded (k+1)
  · rw [pow_succ]; omega
  · rw [pow_succ]; omega

theorem short_length_can_lie :
    kernel 8 4 0 = 4 ∧ kernel 8 0 4 = 0 ∧ kernel 16 4 0 = 0 := by
  constructor
  · simpa only [show (2:ℕ)*2^2=8 by decide,if_neg (by decide : (4 : ℕ) ≠ 0),if_pos (by decide : (4 : ℕ) = 0+2^2)]
      using top_weight 2 4 0 (by decide) (by decide)
  constructor
  · simpa only [show (2:ℕ)*2^2=8 by decide,if_neg (by decide : (0 : ℕ) ≠ 4),if_neg (by decide : (0 : ℕ) ≠ 4+2^2)]
      using top_weight 2 0 4 (by decide) (by decide)
  · simpa only [show (2:ℕ)*2^3=16 by decide,if_neg (by decide : (4 : ℕ) ≠ 0)] using guarded 3 4 0 (by decide) (by decide)

end
end Core.AngularSquare
