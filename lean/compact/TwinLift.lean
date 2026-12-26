import TwinChart
import New.Lift.HodgeExpansion

/-!
Use the p-adic observation in the actual filtration conclusion. The degree
n is the input to the Hodge filtration. Its valuation only prices the step.
-/

open Core.PrimePowerSubdivision

namespace Lift.KummerChart.JumpLattice

open FrobGroup

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O} {L : JumpLattice O}

/-- The upstream one-stage conclusion with the price displayed separately. -/
def RaisesAt (L : JumpLattice O) (a : ℕ) (n : ℤ) (e : ℕ) : Prop :=
  ∃ j : ℕ, ∃ t : Fin j → k.galMonoid, ∃ υ : Ainf, ∀ x ∈ L.kisinLoc,
    ∀ μ ∈ L.forms, (∃ c : localFieldOf k.Γ', valueAt a μ x - c ∈ hodgeFil n) →
      ∃ c : localFieldOf k.Γ',
        valueAt a μ (p ^ e • x + ∑ l, υ • k.zTauUnit⁻¹ • (t l • x - x)) - c ∈ hodgeFil (n + 1)

theorem raises_at_cost (a : ℕ) (n : ℤ) (hn : n ≠ 0) :
    RaisesAt L a n (stepCost p differentExp a n) := by
  exact exists_reaches_depth_succ (L := L) a n

theorem raises_at_pair (a K m : ℕ) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) :
    RaisesAt L a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact transport_twin_step (step := RaisesAt L a) differentExp a ho hl.ne' (by omega)
    (prec_of_height ho hl hr) (raises_at_cost (L := L) a)

/-- This advances the terminal filtration degree by one. The orbit length t
contributes to the charge. The bound K only needs to cover the initial depth. -/
theorem raises_at_orbit {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    RaisesAt L (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + k.cost a 0 + t + 3 * b) := by
  exact transport_orbit_step (step := RaisesAt L (a + b)) differentExp ho hz hd K a b t hK
    (raises_at_cost (L := L) (a + b))

end Lift.KummerChart.JumpLattice
