import ChartDepth
import Core.SharedDegree

open Core.PrimePowerSubdivision
open Lift.FrobGroup

namespace Lift.KummerChart

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

/-- A nonzero degree at every prime in the finite set, including
empty rows and self-factors. Only the price depends on the local depth. -/
theorem exists_shared_step {P : Finset ℕ} (pr : ∀ q ∈ P, Nat.Prime q) (hp : p ∈ P)
    (K m a : ℕ) :
    StepAt (k := k) a (sharedDegree P K m : ℤ) (twinDepth p K m + cost (k := k) a 0) := by
  have hn : (sharedDegree P K m : ℤ) ≠ 0 := by
    exact_mod_cast (packDegree_pos pr (fun q ↦ twinDepth q K m)).ne'
  change StepAt (k := k) a (sharedDegree P K m : ℤ)
    (twinDepth p K m + stepCost p differentExp a 0)
  rw [← sharedDegree_price pr hp K m differentExp a]
  exact exists_depth_step (k := k) a hn

end Lift.KummerChart
