import Diet
import Core.NaturalLine

/-! Upper-twin addresses with arbitrary integral turns. Read the integer
recovered from the address at its own cutoff. Recurrence stays open. -/
namespace UpperBeat

open Core Core.NaturalLine

/-- The dependency-free test and the full fold read the same upper beat. -/
theorem complexRest_iff_fold (n q : ℕ) (hq : 5 ≤ q) :
    complexRest (n + 1) q = true ↔
      (naturalState n).ost.beatAt q = Beat.complexRest := by
  rw [complexRest_iff, naturalState_rest_iff n (by omega)]
  exact and_iff_right hq

/-- An occupied band is tested at its own square-root exposure. -/
def occupied (T m : ℕ) (d : ℤ) : Prop :=
  ∃ a : ℤ × ℤ, 1 ≤ a.2 ∧ a.2 ≤ m ∧
    let q := recover m d a
    5 ≤ q ∧ T * T ≤ q ∧ q < (T+1) * (T+1) ∧
      (naturalState (T - 1)).ost.beatAt q = Beat.complexRest

theorem occupied_iff (T : ℕ) {m : ℕ} (hm : 0 < m) (d : ℤ) :
    occupied T m d ↔ ∃ q : ℕ, 5 ≤ q ∧ T * T ≤ q ∧ q < (T+1) * (T+1) ∧
      Nat.Prime (q-2) ∧ Nat.Prime q := by
  constructor
  · rintro ⟨a, _, _, h⟩
    let q := recover m d a
    change 5 ≤ q ∧ T * T ≤ q ∧ q < (T+1) * (T+1) ∧ _ at h
    obtain ⟨hq, lo, hi, hit⟩ := h
    exact ⟨q, hq, lo, hi,
      (naturalState_square_band_rest_iff_twin_prime T hq lo hi).mp hit⟩
  · rintro ⟨q, hq, lo, hi, pair⟩
    obtain ⟨one, top⟩ := valid_beat hm d q
    refine ⟨address m d q, one, top, ?_⟩
    dsimp only
    rw [recover_address]
    exact ⟨hq, lo, hi,
      (naturalState_square_band_rest_iff_twin_prime T hq lo hi).mpr pair⟩

theorem turn_invariant (T : ℕ) {m : ℕ} (hm : 0 < m) (d : ℤ) :
    occupied T m d ↔ occupied T m 0 := by
  rw [occupied_iff T hm d, occupied_iff T hm 0]

/-- No existence is assumed or asserted for an unbounded sequence of hits. -/
theorem cofinal_iff (M : ℕ → ℕ) (pos : ∀ T, 0 < M T) (turn : ℕ → ℤ) :
    (∀ B : ℕ, ∃ T > B, occupied T (M T) (turn T)) ↔
    (∀ B : ℕ, ∃ q > B, Nat.Prime (q-2) ∧ Nat.Prime q) := by
  constructor
  · intro h B
    obtain ⟨T, ht, visit⟩ := h B
    obtain ⟨q, _, lo, _, pair⟩ := (occupied_iff T (pos T) (turn T)).mp visit
    have hsq : T ≤ T*T := by simpa using Nat.mul_le_mul_left T (show 1 ≤ T by omega)
    exact ⟨q, by omega, pair⟩
  · intro h B
    obtain ⟨q, high, pair⟩ := h ((B+1)*(B+1)+5)
    have hcut : B + 1 ≤ q.sqrt :=
      Nat.le_sqrt.mpr (show (B+1)*(B+1) ≤ q by omega)
    refine ⟨q.sqrt, hcut, (occupied_iff q.sqrt (pos q.sqrt) (turn q.sqrt)).mpr ?_⟩
    exact ⟨q, by omega, Nat.sqrt_le q, Nat.sqrt_lt.mp (by omega), pair⟩

end UpperBeat

#print axioms UpperBeat.cofinal_iff
#print axioms UpperBeat.turn_invariant
