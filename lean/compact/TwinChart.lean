import ChartDepth
import Core.TwinDepth

open Core.PrimePowerSubdivision

namespace Lift.KummerChart

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

/-- One nonzero compact depth step, retaining its chart data, for the
common input m and m+2. At p=2 the two sides cannot share the cap. -/
theorem exists_twin_step (a K m : ℕ) (ho : Odd p) (hl : m ≠ p) (hr : m + 2 ≠ p)
    (hK : padicValInt p (twinExponent p m) ≤ K) :
    StepAt (k := k) a (twinExponent p m) (twinDepth p K m + cost (k := k) a 0) := by
  apply transport_twin_step (p := p) (step := StepAt (k := k) a) differentExp a ho hl hr hK
  intro n hn
  exact exists_depth_step (k := k) a hn

/-- A single height bound on the larger flank suffices for both offsets. -/
theorem exists_twin_step_of_height (a K m : ℕ) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) :
    StepAt (k := k) a (twinExponent p m) (twinDepth p K m + cost (k := k) a 0) := by
  exact exists_twin_step (k := k) a K m ho hl.ne' (by omega) (prec_of_height ho hl hr)

/-- Realize the entire finite orbit telescope using one compact step at
the terminal exponent. There is one witness per choice of endpoint. -/
theorem exists_orbit_step {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    StepAt (k := k) (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + cost (k := k) a 0 + t + 3 * b) := by
  apply transport_orbit_step (step := StepAt (k := k) (a + b)) differentExp ho hz hd K a b t hK
  intro n hn
  exact exists_depth_step (k := k) (a + b) hn

/-- Sum the charges over ordered inputs, with repetitions, at a fixed chart. -/
theorem cost_pair_window (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, cost (k := k) a (twinExponent p (p + (i + 1)))) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * cost (k := k) a 0 := by
  exact twin_cost_window (p := p) (K := K) differentExp a ho hN

/-- Consecutive filtration degrees include every intermediate charge. -/
theorem cost_strip (a K M r : ℕ) (h : M + r < p ^ (K + 1)) :
    (∑ i ∈ Finset.range r, cost (k := k) a (↑(M + i) + 1)) + offsetOrder p M.factorial =
      offsetOrder p (M + r).factorial + r * cost (k := k) a 0 := by
  exact strip_cost (p := p) (K := K) differentExp a h

end Lift.KummerChart
