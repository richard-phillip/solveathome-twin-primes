import Core.TwinDepth

/-!
# Consecutive degrees for one input above the self-factors

Keep m fixed and change p. At an occupied odd prime the second degree
costs only the baseline because the product has residue zero there.
-/

namespace Core.PrimePowerSubdivision

open Finset

def localPair (p a m : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  {⟨a, twinExponent p m⟩, ⟨a, twinExponent p m + 1⟩}

/-- One of the two offsets is in the zero class mod p. -/
theorem pair_input_dvd {p m : ℕ} (h : p ∣ m ∨ p ∣ m + 2) :
    (p : ℤ) ∣ twinExponent p m := by
  unfold twinExponent
  rcases h with h | h
  · exact dvd_mul_of_dvd_left (dvd_sub (by exact_mod_cast h) (dvd_refl _)) _
  · exact dvd_mul_of_dvd_right (dvd_sub (by exact_mod_cast h) (dvd_refl _)) _

variable {p K m : ℕ} [hp : Fact p.Prime]

/-- The second stage costs no further p-adic digit on an occupied branch. -/
theorem successor_unit (h : p ∣ m ∨ p ∣ m + 2) :
    padicValInt p (twinExponent p m + 1) = 0 := by
  apply padicValInt.eq_zero_of_not_dvd
  intro hd
  have one := dvd_sub hd (pair_input_dvd h)
  rw [add_sub_cancel_left] at one
  have : p ∣ 1 := by exact_mod_cast one
  exact hp.out.ne_one (Nat.dvd_one.mp this)

/-- At the chosen row the entire length-two interval is in the finite set. -/
theorem localPair_covers (p a m : ℕ) (n : ℤ)
    (hl : twinExponent p m ≤ n) (hr : n < twinExponent p m + 2) :
    (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∈ localPair p a m := by
  rcases (show n = twinExponent p m ∨ n = twinExponent p m + 1 by omega) with rfl | rfl <;>
    simp [localPair]

/-- At a chart index a the fixed-input price is the observed depth plus
two copies of the chart baseline. The same m can be used at other primes. -/
theorem localPair_cost (d a : ℕ) (ho : Odd p) (hl : p < m)
    (hr : m + 2 < p ^ (K + 1)) (h : p ∣ m ∨ p ∣ m + 2) :
    (∑ q ∈ localPair p a m, stepCost p d q.1 q.2) =
      twinDepth p K m + 2 * stepCost p d a 0 := by
  have hn : (⟨a, twinExponent p m⟩ : Σ _ : ℕ, ℤ) ∉ ({⟨a, twinExponent p m + 1⟩} : Finset (Σ _ : ℕ, ℤ)) := by
    simp
  have first := twin_cost d a ho hl.ne' (by omega : m + 2 ≠ p) (prec_of_height ho hl hr)
  have second : stepCost p d a (twinExponent p m + 1) = stepCost p d a 0 := by
    simp only [stepCost, successor_unit h, padicValInt.zero]
  rw [localPair, sum_insert hn, sum_singleton]
  change stepCost p d a (twinExponent p m) + stepCost p d a (twinExponent p m + 1) = _
  rw [← first, second, two_mul, add_assoc]

end Core.PrimePowerSubdivision
