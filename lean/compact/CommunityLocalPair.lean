import Core.LocalPair
import New.Congruences.Lifting.SidePoints

/-!
At any chart for an occupied odd prime, the input m determines both integer
offsets. The profile uses a single selected row. The conclusion keeps the
initial lattice membership assumption visible, now with explicit profiles.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- The degree on the selected row is constant across its jumps. -/
def markedRow (a : ℕ) (n : ℤ) : ℕ → ℤ → ℤ :=
  fun b _ ↦ if b = a then n else 0

/-- The same integer m may be used in separate charts. The existence of
an arithmetic input in the initial deep submodule remains a separate premise. -/
theorem exists_local_pair_raise (a K m : ℕ) (ho : Odd p) (hl : p < m)
    (hr : m + 2 < p ^ (K + 1)) (h : p ∣ m ∨ p ∣ m + 2) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (twinExponent p m)) →
        A x ∈ S.deepElements i (markedRow a (twinExponent p m + 2)) := by
  have price : (∑ q ∈ localPair p a m, k.cost q.1 q.2) =
      twinDepth p K m + 2 * k.cost a 0 :=
    localPair_cost k.differentBound a ho hl hr h
  obtain ⟨A, hc, hs⟩ := S.exists_isOperatorOfCost_and_mem_deepElements (localPair p a m)
  rw [price] at hc
  refine ⟨A, hc, ?_⟩
  intro i x hx
  apply hs hx
  intro b u _ n low high
  by_cases eq : b = a
  · subst b
    simp only [markedRow, if_true] at low high
    exact localPair_covers p a m n low high
  · simp only [markedRow, if_neg eq] at low high
    omega

end New.Lift.KummerChart.PairingSide
