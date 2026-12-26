import Core.OffsetJet
import Mathlib.Algebra.Polynomial.Div

/-!
# A single input tests commutation through the next subdivision

In characteristic two a scale change on the rotor can look invisible
when tested at finite depth. At twice the precision the square test
detects the entire old scale. The hypothesis concerns one input whose
image has nonzero constant term in the angular coordinate.
-/

namespace Core.JetTransport

open Polynomial Core.OffsetJet

variable {R : Type*} [CommRing R] [IsDomain R]

def agree (M : ℕ) (a b : R[X]) : Prop := X ^ M ∣ a - b

omit [IsDomain R] in
theorem agree_iff {M : ℕ} (a b : R[X]) :
    agree M a b ↔ ∀ i < M, a.coeff i = b.coeff i := by
  simp only [agree, X_pow_dvd_iff, coeff_sub, sub_eq_zero]

private theorem strip (M : ℕ) (a f : R[X]) (hf : f.coeff 0 ≠ 0) :
    X ^ M ∣ a * f ↔ X ^ M ∣ a := by
  induction M generalizing a with
  | zero => simp
  | succ M ih =>
    refine ⟨fun h ↦ ?_, fun h ↦ dvd_mul_of_dvd_left h _⟩
    have initial := (X_pow_dvd_iff.mp h) 0 (Nat.succ_pos M)
    simp [coeff_mul] at initial
    obtain ⟨b, eq⟩ := X_dvd_iff.mpr (initial.resolve_right hf)
    rw [eq, pow_succ', mul_assoc, mul_dvd_mul_iff_left (X_ne_zero (R := R))] at h
    rw [eq, pow_succ']
    exact mul_dvd_mul_left _ ((ih b).mp h)

private theorem halve (M : ℕ) (a : R[X]) : X ^ (2 * M) ∣ a ^ 2 ↔ X ^ M ∣ a := by
  induction M generalizing a with
  | zero => simp
  | succ M ih =>
    constructor
    · intro h
      have initial := (X_pow_dvd_iff.mp h) 0 (by omega)
      simp [sq, coeff_mul] at initial
      obtain ⟨b, eq⟩ := X_dvd_iff.mpr initial
      rw [eq, mul_pow, Nat.mul_succ, Nat.add_comm, pow_add,
        mul_dvd_mul_iff_left (pow_ne_zero 2 (X_ne_zero (R := R)))] at h
      rw [eq, pow_succ']
      exact mul_dvd_mul_left _ ((ih b).mp h)
    · intro h
      rw [Nat.mul_comm, pow_mul]
      exact pow_dvd_pow_of_dvd h 2

variable [CharP R 2]

/-- Read the commutator on one value. A change invisible at the doubled
level already fixes the rotor at the previous level. -/
theorem one_input (M : ℕ) (φ : R[X] →+* R[X]) (f : R[X]) (live : (φ f).coeff 0 ≠ 0) :
    agree (2 * M) (φ (rotor R ^ 2 * f)) (rotor R ^ 2 * φ f) ↔
      agree M (φ (rotor R)) (rotor R) := by
  rw [agree, map_mul, map_pow, ← sub_mul, strip (2 * M) _ _ live,
    ← sub_pow_char (p := 2), halve]
  rfl

theorem all_depths (φ : R[X] →+* R[X]) (f : R[X]) (live : (φ f).coeff 0 ≠ 0)
    (coherent : ∀ k : ℕ,
      agree (2 ^ (k + 1)) (φ (rotor R ^ 2 * f)) (rotor R ^ 2 * φ f)) :
    ∀ m : ℕ, φ (rotor R ^ m) = rotor R ^ m := by
  have fixed : φ (rotor R) = rotor R := by
    ext i
    have eq := coherent i
    rw [pow_succ', one_input _ φ f live] at eq
    exact (agree_iff _ _).mp eq i (Nat.lt_pow_self (by decide))
  intro m
  rw [map_pow, fixed]

end Core.JetTransport
