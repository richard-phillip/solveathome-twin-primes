import CommunityDepth
import CommunityLocalPair
import Core.SharedSuccessor
import New.Congruences.Lifting.SidePoints

/-!
# One positive integer degree for several chart specializations
The same D is chosen before specialization to one component. No claim
identifies vectors or additive operators belonging to different lattices.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period Finset

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- Both prices and the full jump interval determine the operator.
Different primes may use different lattices with the same r. -/
theorem exists_priced_pair_raise (r K m a : ℕ)
    (hfirst : offsetOrder p r = twinDepth p K m)
    (hsucc : padicValInt p ((r : ℤ) + 1) = 0) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (r : ℤ)) →
        A x ∈ S.deepElements i (markedRow a ((r : ℤ) + 2)) := by
  let n : ℤ := ↑(r)
  let I : Finset (Σ _ : ℕ, ℤ) := {⟨a, n⟩, ⟨a, n + 1⟩}
  have hn : (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∉ ({⟨a, n + 1⟩} : Finset (Σ _ : ℕ, ℤ)) := by simp
  have ab : k.cost a (n + 1) = k.cost a 0 := by
    simp only [n, cost, hsucc, padicValInt.zero]
  have price : (∑ q ∈ I, k.cost q.1 q.2) = twinDepth p K m + 2 * k.cost a 0 := by
    rw [show I = {⟨a, n⟩, ⟨a, n + 1⟩} by rfl, sum_insert hn, sum_singleton]
    change k.cost a n + k.cost a (n + 1) = _
    have ha : k.cost a n = twinDepth p K m + k.cost a 0 := by
      have v : padicValInt p (r : ℤ) = twinDepth p K m := hfirst
      simp only [n, cost, v, padicValInt.zero, zero_add]
    rw [ha, ab, two_mul, add_assoc]
  obtain ⟨A, hc, hs⟩ := S.exists_isOperatorOfCost_and_mem_deepElements I
  rw [price] at hc
  refine ⟨A, hc, ?_⟩
  intro i x hx
  apply hs hx
  intro b u _ j low high
  by_cases eq : b = a
  · subst b
    simp [markedRow] at low high
    have hh : j = (r : ℤ) ∨ j = (r : ℤ) + 1 := by omega
    rcases hh with rfl | rfl <;> simp [I, n]
  · simp [markedRow, eq] at low high
    omega

/-- At a positive depth the product degree already realizes both prices. -/
theorem exists_shared_pair_raise (P : Finset ℕ) (K m a : ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) (hp : p ∈ P)
    (ht : 0 < twinDepth p K m) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (sharedDegree P K m : ℤ)) →
        A x ∈ S.deepElements i (markedRow a ((sharedDegree P K m : ℤ) + 2)) := by
  apply S.exists_priced_pair_raise (sharedDegree P K m) K m a
  · unfold sharedDegree
    rw [packDegree_val _ _ pr, if_pos hp]
  · exact sharedDegree_succ hp K m ht


/-- Quantifiers matter here. Fix one m and choose the same degree before
choosing p, a chart over p, or the Frobenius row. Local operators still
depend on those choices. The input membership remains an implication. -/
theorem exists_degree_for_all_charts (P : Finset ℕ) (K m extra : ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) (odd : ∀ q ∈ P, 2 < q) :
    ∃ r : ℕ, 0 < r ∧ r ≤ (∏ q ∈ P, q ^ (twinDepth q K m + 1 + extra)) ∧
      (∀ p ∈ P, r ≡ p ^ twinDepth p K m [MOD p ^ (twinDepth p K m + 1 + extra)]) ∧
      ∀ (p : ℕ), p ∈ P →
      ∀ [ThePrime p] [Γ : GroupOverGp p] (k : KummerChart Γ)
        (O : k.Coeffs) (S : PairingSide O) (a : ℕ),
        ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
          S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
          ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
            x ∈ S.deepElements i (markedRow a (r : ℤ)) →
            A x ∈ S.deepElements i (markedRow a ((r : ℤ) + 2)) := by
  obtain ⟨r, hr, height, profile⟩ := common_pair_degree P pr odd (fun q ↦ twinDepth q K m) extra
  refine ⟨r, hr, height, fun p hp ↦ (profile p hp).2.2, ?_⟩
  intro p hp _ Γ k O S a
  exact S.exists_priced_pair_raise r K m a (profile p hp).1 (profile p hp).2.1

end New.Lift.KummerChart.PairingSide

namespace New.Lift.KummerChart

open Period

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

/-- A nonzero degree at every prime in the finite set, including
empty rows and self-factors. Only the price depends on the local depth. -/
theorem exists_shared_step {P : Finset ℕ} (pr : ∀ q ∈ P, Nat.Prime q) (hp : p ∈ P)
    (K m a : ℕ) :
    RealizedAt (k := k) a (sharedDegree P K m : ℤ) (twinDepth p K m + k.cost a 0) := by
  have hn : (sharedDegree P K m : ℤ) ≠ 0 := by
    exact_mod_cast (packDegree_pos pr (fun q ↦ twinDepth q K m)).ne'
  change RealizedAt (k := k) a (sharedDegree P K m : ℤ)
    (twinDepth p K m + stepCost p k.differentBound a 0)
  rw [← sharedDegree_price pr hp K m k.differentBound a]
  exact realize_cost (k := k) a _ hn

end New.Lift.KummerChart
