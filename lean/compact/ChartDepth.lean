import Core.MarkedDepth
import New.Lift.ExponentLattices

/-!
Compare the local count with the cost of a depth step in grh-compact.
Here a is a Frobenius index. Only K counts successive congruences.
No global GRH endpoint or existence of a chart is assumed.
-/

open Core.PrimePowerSubdivision
open Lift.FrobGroup

namespace Lift.KummerChart

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

/-- The compact definition supplies exactly the scalar cost parameter. -/
theorem cost_eq_stepCost (a : ℕ) (n : ℤ) :
    cost (k := k) a n = stepCost p differentExp a n := rfl

/-- Preserve all four conclusions of the compact step. The local valuation
does not determine the chart, its untilt or its Galois action. -/
def StepAt (a : ℕ) (n : ℤ) (c : ℕ) : Prop :=
    ∃ g : galMonoid, ∃ ω : _ˣ, ∃ υ X,
      g • (k.frobE a).1 = ↑ω * k.frobE a ∧
      (∀ s : k.S, (k.frobE a).1 ∣ g • s - s) ∧
      (k.frobE a).1 ∣ υ * X - p ^ c ∧
      zTau * X = (ω ^ n).1 - 1

theorem exists_marked_step (a K m : ℕ) (hne : m ≠ p)
    (hK : padicValInt p ((m : ℤ) - p) ≤ K) :
    StepAt (k := k) a ((m : ℤ) - p) (markedDepth p K m + cost (k := k) a 0) := by
  apply transport_depth_step (step := StepAt (k := k) a) (d := differentExp) (a := a) hne hK
  intro n hn
  exact exists_depth_step (k := k) a hn

end Lift.KummerChart
