import Core.RayTransport

/-!
# A second digit at one rotated sum

The two-bit reading is obtained after turning one angular value and
adding back its source. Read the physical labels of this sum only.
The integral residue at a label can be 0, 1 or 2. Subtracting the
canonical binary lift extracts the carry without a second source.
-/

namespace Core.DigitPort

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.RotorInput
open Core.RayProjection Core.RayTransport
open Polynomial Finset

noncomputable section

abbrev Digit := ZMod 8
abbrev Wheel := Polynomial Digit

def light (b : Bit) : Digit := if b = 0 then 0 else 1

/-- U is the common phase. Work in characteristic eight from the start. -/
def U : Wheel := 1 + X

def origin (f : Stream) (L : ℕ) : Wheel :=
  ∑ i ∈ range L, C (light (f i)) * U ^ i

/-- The sole offset operation. -/
def expose (p : Wheel) : Wheel := (1 + U^2) * p

/-- Invert the angular translation before choosing the second digit.
The first two unmatched rows are outside the response. -/
def label (p : Wheel) (n : ℕ) : Digit := (p.comp (X-1)).coeff (n+2)

theorem reset (f : Stream) (L : ℕ) :
    (origin f L).comp (X-1) = ∑ i ∈ range L, C (light (f i)) * X^i := by
  have back : U.comp (X-1) = X := by simp [U]
  unfold origin
  rw [← coe_compRingHom_apply,map_sum]
  simp only [coe_compRingHom_apply,mul_comp,C_comp,pow_comp,back]

theorem read_label (f : Stream) (L n : ℕ) (inside : n < L) :
    label (expose (origin f (L+2))) n = light (f (n+2)) + light (f n) := by
  have back : U.comp (X-1) = X := by simp [U]
  have selectRow (j : ℕ) (small : j < L+2) :
      ((∑ i ∈ range (L+2), C (light (f i)) * X^i : Wheel)).coeff j = light (f j) := by
    simp [finsetSum_coeff,small]
  rw [label,expose,mul_comp,add_comp,one_comp,pow_comp,back,reset,add_mul,one_mul,
    coeff_add,coeff_X_pow_mul',if_pos (by omega),Nat.add_sub_cancel,
    selectRow (n+2) (by omega),selectRow n (by omega)]

/-- On residues 0,1,2 the fourth power restores the lifted low bit. -/
def spare (z : Digit) := z - z^4

theorem high_digit (b c : Bit) :
    spare (light c + light b) = 2 * light (b*c) := by
  revert b c
  decide

/-- The output is synthesized only from one turned angular sum and
the requested width. It has no separate access to either row. -/
def excess (L : ℕ) (p : Wheel) : Wheel :=
  ∑ n ∈ range L, C (spare (label p n)) * U^n

def block (f : Stream) (L : ℕ) := excess L (expose (origin f (L+2)))

theorem filtered (f : Stream) (L : ℕ) :
    block f L = 2 * origin (couple f) L := by
  rw [block,excess]
  conv_rhs => unfold origin; rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro n hn
  rw [read_label f L n (mem_range.mp hn),high_digit,map_mul,map_ofNat,mul_assoc]
  rfl

/-- Integral commutation on the actual input after finite replay is
equivalent to losing the joint germ. -/
theorem first_digit_only :
    (∃ B : ℕ, ∀ n ≥ B, ∀ L > n, spare (label (expose (origin lower (L+2))) n) = 0) ↔
      value jointAt = 0 := by
  have port (n L : ℕ) (late : n < L) :
      spare (label (expose (origin lower (L+2))) n) = 0 ↔ couple lower n = 0 := by
    rw [read_label _ _ _ late,high_digit]
    exact (by decide : ∀ b : Bit, 2 * light b = 0 ↔ b = 0) _
  rw [wired]
  change _ ↔ value (couple lower) = value 0
  rw [equal]
  constructor
  · rintro ⟨B,tail⟩
    exact ⟨B,fun n tall ↦ (port n (n+1) (by omega)).mp (tail n tall _ (by omega))⟩
  · rintro ⟨B,tail⟩
    exact ⟨B,fun n tall L late ↦ (port n L late).mpr (tail n tall)⟩

/-- At binary precision the rotated sum is fixed by projection.
Its higher digit is erased. -/
theorem split_read :
    projects (value lower + forward 2 (value lower)) (value lower + forward 2 (value lower)) ∧
    projects (value jointAt) 0 := by
  obtain ⟨a,b,g⟩ := on_rotor
  exact ⟨together a b,g⟩

end
end Core.DigitPort
