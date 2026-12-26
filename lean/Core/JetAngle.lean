import Core.OffsetJet
import Mathlib.Algebra.Polynomial.Degree.Lemmas

/-!
# One repeated root in each of two directions

The entire input at time n is a single bit. The second occurrence
in the instrument is a reflection of this same polynomial. Apply
one multiplier U² before contraction. On the other axis the generator
is 1 + X, so all measurements are at the same point of the dual.
-/

namespace Core.JetAngle

open Polynomial Finset Core.OffsetJet Core.DualOffset

noncomputable section

def response (f : ℕ → Bit) (k : ℕ) : Tape :=
  echo (2 ^ k) (fun i ↦ C (f i)) (rotor Bit)

theorem translated (f : ℕ → Bit) (k : ℕ) :
    response f k = (listen f k).comp (rotor Bit) := by
  let q : Tape →+* Tape := (eval₂RingHom C (rotor Bit))
  have transport (r : Tape[X]) (n : ℕ) : q (r.coeff n) = (r.map q).coeff n :=
    (coeff_map _ _).symm
  have one : q X = rotor Bit := by simp [q]
  have scalar (v : Bit) : q (C v) = C v := by simp [q]
  change _ = q _
  unfold response listen echo twoViews sample
  dsimp only
  rw [transport]
  simp only [Polynomial.map_mul, Polynomial.map_pow, Polynomial.map_sum, map_C, scalar, one,
    rotor, Polynomial.map_add, Polynomial.map_one, map_X]

/-- Translation in the time variable cannot destroy the highest mode. -/
theorem same_order (f : ℕ → Bit) (k : ℕ) :
    (response f k).natDegree = (listen f k).natDegree := by
  rw [translated, natDegree_comp, rotor, add_comm (1 : Bit[X]) X,
    ← C_1 (R := Bit), natDegree_X_add_C, mul_one]

theorem high_iff {k B : ℕ} (pos : 0 < k) :
    (∃ j : ℕ, B < j ∧ (response speaker k).coeff j ≠ 0) ↔
    ∃ m : ℕ, B < m ∧ m + 2 < 2 ^ k ∧ Nat.Prime m ∧ Nat.Prime (m + 2) := by
  have high (g : Tape) : (∃ j : ℕ, B < j ∧ g.coeff j ≠ 0) ↔ B < g.natDegree := by
    rw [← not_le, natDegree_le_iff_coeff_eq_zero]
    push Not
    rfl
  rw [high, same_order, ← high]
  simp only [decoded pos]

/-- A single nonzero mixed coefficient on the dual above each angular
cutoff suffices. The level may be chosen arbitrarily far ahead. -/
theorem angular_iff :
    (∀ B : ℕ, ∃ k j : ℕ, 0 < k ∧ B < j ∧ (response speaker k).coeff j ≠ 0) ↔
      returns (pairWith And 2 exposed) := by
  rw [forward_returns_iff]
  constructor
  · intro h B
    obtain ⟨k, j, pos, late, fires⟩ := h B
    obtain ⟨m, later, _, left, right⟩ := (high_iff pos).mp ⟨j, late, fires⟩
    exact ⟨m, later, left, right⟩
  · intro visit B
    obtain ⟨m, later, left, right⟩ := visit B
    have pos : 0 < m + 2 := by omega
    obtain ⟨j, high, fires⟩ := (high_iff pos (B := B)).mpr
      ⟨m, later, Nat.lt_pow_self (by decide), left, right⟩
    exact ⟨m + 2, j, pos, high, fires⟩

end
end Core.JetAngle
