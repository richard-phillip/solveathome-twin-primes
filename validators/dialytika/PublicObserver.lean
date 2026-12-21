import Core.PrimeDialytika

open Core.PrimeDialytika

/-- Assert the *pre*-state is actuate (centre−2); next observation differs
    from the independent sieve watermark and from periodic ±1 openness. -/
example : (actuate (30-2)).t = 29 ∧
    ((observe (actuate (30-2))).1.state = .primeTwin) := by
  constructor
  · exact (prepare_invariants 28).1
  · exact (observe_primeTwin_iff _ (prepare_invariants 28).2.2.2.2.2.2.1).2
      ⟨by rw [(prepare_invariants 28).1]; decide,
       by rw [(prepare_invariants 28).1]; decide⟩

example : (actuate (24-2)).t = 23 ∧
    ((observe (actuate (24-2))).1.state ≠ .primeTwin) := by
  constructor
  · exact (prepare_invariants 22).1
  · intro H
    have hc := (observe_primeTwin_iff _ (prepare_invariants 22).2.2.2.2.2.2.1).1 H
    rw [(prepare_invariants 22).1] at hc
    exact (by decide : ¬ Nat.Prime (23+1+1)) hc.2

namespace DifferentialFixture

/-- A certificate horizon uses the verified contiguous cutoff, not an
    observer iteration or the largest factor seen so far. -/
def effectiveRange (cutoff centre : ℕ) : Prop :=
  1 ≤ centre ∧ centre + 1 < (cutoff + 1)^2

instance (cutoff centre : ℕ) : Decidable (effectiveRange cutoff centre) :=
  inferInstanceAs (Decidable (1 ≤ centre ∧ centre + 1 < (cutoff + 1)^2))

theorem effectiveRange_iff (cutoff centre : ℕ) :
    effectiveRange cutoff centre ↔ 1 ≤ centre ∧ Nat.sqrt (centre+1) ≤ cutoff := by
  unfold effectiveRange
  rw [← Nat.sqrt_lt', Nat.lt_succ_iff]

example : ¬ effectiveRange 4 24 ∧ effectiveRange 5 24 := by decide

/-- At the public observer state for centre 30, the period already contains
    factor 29; that raw periodic hit is not a right or left proper divisor. -/
example : ¬ Nat.Coprime (actuate (30-2)).period 29 := by
  intro hc
  have h29 : 29 ∣ (actuate (30-2)).period :=
    (prepare_invariants 28).2.2.2.2.1 29 (by decide)
      (by rw [(prepare_invariants 28).1])
  have hg := Nat.dvd_gcd h29 (Nat.dvd_refl 29)
  change Nat.gcd (actuate (30-2)).period 29 = 1 at hc
  rw [hc] at hg
  exact (by decide : ¬ (29 : ℕ) ∣ 1) hg

end DifferentialFixture
