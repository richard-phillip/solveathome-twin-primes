import Core.ChartWalk
import Mathlib.Tactic.NormNum.Prime

/-!
# The local price tape needs one shared origin

Compare two two-sample records at stride six. Every prime through 17 sees
the same two ordered pairs of valuation jumps, up to its own choice of
origin. One record admits a simultaneous zero and the other does not.
The signed frequency of order two retains this distinction.
-/

namespace Core.ClockPhase

open Core.PrimePowerSubdivision Core.ChartWalk Core.DualOffset

/-- A branch with no second digit can be evaluated at every depth. -/
theorem first_digit {p m : ℕ} [Fact p.Prime] (above : p < m)
    (stop : ¬ m ≡ p [MOD p ^ 2]) :
    padicValInt p ((m : ℤ) - p) = if p ∣ m then 1 else 0 := by
  have short : ¬ marked p 1 m := by
    rintro ⟨hd, h|h⟩
    · exact h hd
    · exact stop h
  rw [marked_iff] at short
  have initial := marked_iff (p := p) 0 m
  have test : marked p 0 m ↔ p ∣ m :=
    ⟨fun h ↦ h.1, fun h ↦ ⟨h, Or.inr (by simp [Nat.ModEq, Nat.mod_eq_zero_of_dvd h])⟩⟩
  rw [test] at initial
  split <;> omega

def dataAt (p m : ℕ) : ℕ := if p ∣ m then 1 else 0

def UnitOrFirst (p m : ℕ) : Prop := ¬ m ≡ p [MOD p ^ 2]

instance (p m : ℕ) : Decidable (UnitOrFirst p m) := by
  unfold UnitOrFirst
  infer_instance

def Readable (p m : ℕ) : Prop := UnitOrFirst p m ∧ UnitOrFirst p (m + 2)

instance (p m : ℕ) : Decidable (Readable p m) := by
  unfold Readable
  infer_instance

def bits (p m : ℕ) := pairWith Prod.mk 2 (dataAt p) m

noncomputable def prices (p m : ℕ) :=
  pairWith Prod.mk 2 (fun n ↦ padicValInt p ((n : ℤ) - p)) m

theorem prices_eq {p m : ℕ} [Fact p.Prime] (above : p < m) (h : Readable p m) :
    prices p m = bits p m := by
  exact Prod.ext (first_digit above h.1) (first_digit (by omega : p < m + 2) h.2)

def record {R : Type*} (f : ℕ → R) (s : ℕ) := (f s, f (s + 6))

def flip {R : Type*} (p : ℕ) (v : R × R) := if p = 5 then v.swap else v

private theorem audit :
    ∀ p < 18, 2 ≤ p →
      (Readable p 173 ∧ Readable p 179 ∧ Readable p 257 ∧ Readable p 263) ∧
      record (bits p) 173 = flip p (record (bits p) 257) := by
  decide

/-- Even keeping both prices, with all p-adic digits, does not allow
the primewise clocks to be independently re-indexed. -/
theorem local_match {p : ℕ} [Fact p.Prime] (hp : p ≤ 17) :
    record (prices p) 173 = flip p (record (prices p) 257) := by
  obtain ⟨⟨a,b,c,d⟩,eq⟩ := audit p (by omega) (Fact.out : Nat.Prime p).two_le
  unfold record
  rw [prices_eq (by omega) a, prices_eq (by omega) b, prices_eq (by omega) c,
      prices_eq (by omega) d]
  exact eq

def Visits (s : ℕ) : Prop :=
  (Nat.Prime s ∧ Nat.Prime (s + 2)) ∨ (Nat.Prime (s + 6) ∧ Nat.Prime (s + 8))

theorem global_difference : Visits 173 ∧ ¬ Visits 257 := by
  norm_num [Visits]

def signal (p m : ℕ) : ℤ := if bits p m = (0, 0) then 1 else 0

def modes (v : ℤ × ℤ) := (v.1 + v.2, v.1 - v.2)

def interference (v w : ℤ × ℤ) :=
  (modes v).1 * (modes w).1 + (modes v).2 * (modes w).2

theorem sync (v w : ℤ × ℤ) :
    interference v w = 2 * (v.1 * w.1 + v.2 * w.2) := by
  unfold interference modes
  ring

theorem signed_control :
    let first := fun p ↦ record (signal p) 173
    let second := fun p ↦ record (signal p) 257
    modes (first 5) = (1, -1) ∧ modes (first 7) = (1, -1) ∧
    modes (second 5) = (1, 1) ∧ modes (second 7) = (1, -1) ∧
    interference (first 5) (first 7) = 2 ∧
    interference (second 5) (second 7) = 0 := by decide

end Core.ClockPhase
