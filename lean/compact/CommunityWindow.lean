import Core.PairCover
import New.Congruences.Lifting.SidePoints

/-!
# Use the exact p-adic window in the community composition theorem

The chosen degrees price the same ordered gap-two window at one chart
index. Keep the upstream coverage premise explicit. Its successor test
bounds every covered interval, including those at unselected indices.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- An actual chart operator on the upstream lattice, conditional on the
original interval-coverage premise for the filtration improvement. -/
theorem exists_pair_operator (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        N * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃lo : ℕ → ℤ → ℤ⦄ ⦃x : S.extensionLattice.kisinLoc⦄, x ∈ S.deepElements i lo →
        ∀ hi : ℕ → ℤ → ℤ,
          (∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), ∀ n : ℤ,
            lo b u ≤ n → n < hi b u → ⟨b, n⟩ ∈ pairSteps p a N) →
          A x ∈ S.deepElements i hi := by
  have price : (∑ q ∈ pairSteps p a N, k.cost q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * k.cost a 0 :=
    pairSteps_cost (p := p) (K := K) k.differentBound a ho hN
  rw [← price]
  exact S.exists_isOperatorOfCost_and_mem_deepElements (pairSteps p a N)

/-- The hypothesis retained above allows at most a one-degree rise for
each jump. It cannot justify a two-degree rise with this set alone. -/
theorem pair_cover_bound {a N : ℕ} {i : k.Letter} {lo hi : ℕ → ℤ → ℤ}
    (cover : ∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), ∀ n : ℤ,
      lo b u ≤ n → n < hi b u → ⟨b, n⟩ ∈ pairSteps p a N)
    (b : ℕ) (u : ℤ) (hu : u ∈ S.jumpSet (i.stepBack b)) :
    hi b u ≤ lo b u + 1 :=
  pairSteps_cover_bound (cover b u hu)

/-- Every active interval starts at a selected pair and requires at most
two consecutive degrees. Each indexed center contributes its successor once. -/
theorem exists_two_step_operator (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        2 * offsetOrder p (N + 1).factorial + 2 * N * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃lo : ℕ → ℤ → ℤ⦄ ⦃x : S.extensionLattice.kisinLoc⦄, x ∈ S.deepElements i lo →
        ∀ hi : ℕ → ℤ → ℤ,
          (∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), lo b u < hi b u →
            b = a ∧ ∃ j < N, lo b u = (pairIndex p a j).2 ∧ hi b u ≤ lo b u + 2) →
          A x ∈ S.deepElements i hi := by
  have price : (∑ q ∈ pairCover p a N, k.cost q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + 2 * offsetOrder p (N + 1).factorial + 2 * N * k.cost a 0 :=
    pairCover_cost (p := p) (K := K) k.differentBound a ho hN
  obtain ⟨A, hp, he⟩ := S.exists_isOperatorOfCost_and_mem_deepElements (pairCover p a N)
  rw [price] at hp
  refine ⟨A, hp, ?_⟩
  intro i lo x hx hi cover
  apply he hx hi
  intro b u hu n hl hr
  obtain ⟨rfl, j, hj, start, stop⟩ := cover b u hu (by omega)
  exact pairCover_two hj n (by omega) (by omega)

end New.Lift.KummerChart.PairingSide
