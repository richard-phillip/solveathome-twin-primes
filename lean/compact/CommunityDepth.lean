import Core.TwinDepth
import New.Congruences.Lifting.ExponentLattices

/-!
Direct application at the community project's local depth lemma.
No final analytic theorem is imported. This file uses the checkout's
own toolchain, independently of the compact module names.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart

open Period

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

theorem telescope_cost_def (a : ℕ) (n : ℤ) :
    k.cost a n = stepCost p k.differentBound a n := rfl

/-- Carry the original record, including the Galois action and the untilt
equation. The extra divisibility reindexes the cost at the same witnesses. -/
def RealizedAt (a : ℕ) (n : ℤ) (charge : ℕ) : Prop :=
  ∃ (g : k.galMonoid) (ω : Ainfˣ) (υ X : Ainf),
    IsDepthStep (k := k) a n g ω υ X ∧
    (k.frobE a).val ∣ υ * X - p ^ charge

theorem realize_cost (a : ℕ) (n : ℤ) (hn : n ≠ 0) :
    RealizedAt (k := k) a n (stepCost p k.differentBound a n) := by
  obtain ⟨g, ω, υ, X, h⟩ := exists_isDepthStep (k := k) a hn
  exact ⟨g, ω, υ, X, h, h.frobE_dvd_mul_sub_pow⟩

theorem exists_twin_step (a K m : ℕ) (ho : Odd p) (hl : m ≠ p) (hr : m + 2 ≠ p)
    (hK : padicValInt p (twinExponent p m) ≤ K) :
    RealizedAt (k := k) a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact transport_twin_step (step := RealizedAt (k := k) a) k.differentBound a ho hl hr hK (realize_cost (k := k) a)

/-- A single height bound on the larger flank suffices for both offsets. -/
theorem exists_twin_step_of_height (a K m : ℕ) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) :
    RealizedAt (k := k) a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact exists_twin_step (k := k) a K m ho hl.ne' (by omega) (prec_of_height ho hl hr)

theorem exists_orbit_step {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    RealizedAt (k := k) (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + k.cost a 0 + t + 3 * b) := by
  exact transport_orbit_step (step := RealizedAt (k := k) (a + b)) k.differentBound ho hz hd K a b t hK
    (realize_cost (k := k) (a + b))

/-- Sum the charges over ordered inputs, with repetitions, at a fixed chart. -/
theorem cost_pair_window (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, k.cost a (twinExponent p (p + (i + 1)))) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * k.cost a 0 := by
  exact twin_cost_window (p := p) (K := K) k.differentBound a ho hN

/-- Consecutive filtration degrees include every intermediate charge. -/
theorem cost_strip (a K M r : ℕ) (h : M + r < p ^ (K + 1)) :
    (∑ i ∈ Finset.range r, k.cost a (↑(M + i) + 1)) + offsetOrder p M.factorial =
      offsetOrder p (M + r).factorial + r * k.cost a 0 := by
  exact strip_cost (p := p) (K := K) k.differentBound a h

end New.Lift.KummerChart
