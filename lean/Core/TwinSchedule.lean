import Core.TwinDepth

/-!
# Finite sets of chart indices from one integer interval

At the fixed index a take the inputs m = p+1,...,p+N. The indexed product
is strictly increasing. Passing to a finset therefore charges every input
once, while the resulting set omits at least one degree between any two.
-/

namespace Core.PrimePowerSubdivision

open Finset

/-- Use the dependent pair type of the depth lemma in the shortened proof. -/
def pairIndex (p a i : ℕ) : (Σ _ : ℕ, ℤ) :=
  ⟨a, twinExponent p (p + (i + 1))⟩

def pairSteps (p a N : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  (range N).image (pairIndex p a)

theorem pairIndex_degree (p a i : ℕ) :
    (pairIndex p a i).2 = ((i : ℤ) + 1) * ((i : ℤ) + 3) := by
  simp only [pairIndex, twinExponent, Nat.cast_add, Nat.cast_one, Nat.cast_ofNat]
  ring

theorem pairIndex_gap (p a : ℕ) {i j : ℕ} (h : i < j) :
    (pairIndex p a i).2 + 1 < (pairIndex p a j).2 := by
  rw [pairIndex_degree, pairIndex_degree]
  have hij : (i : ℤ) + 1 ≤ j := by omega
  nlinarith [show (0 : ℤ) ≤ i by omega]

theorem pairIndex_injective (p a : ℕ) : Function.Injective (pairIndex p a) := by
  intro i j he
  have h := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) he
  change (pairIndex p a i).2 = (pairIndex p a j).2 at h
  rcases lt_trichotomy i j with lt | eq | gt
  · have := pairIndex_gap p a lt
    omega
  · exact eq
  · have := pairIndex_gap p a gt
    omega

/-- No two successive degrees belong to this image, even in distinct rows. -/
theorem pairSteps_no_succ {p a N b : ℕ} {n : ℤ} (hn : ⟨b, n⟩ ∈ pairSteps p a N) :
    (⟨b, n + 1⟩ : Σ _ : ℕ, ℤ) ∉ pairSteps p a N := by
  intro hn'
  obtain ⟨i, _, hi⟩ := mem_image.mp hn
  obtain ⟨j, _, hj⟩ := mem_image.mp hn'
  have h₁ : (pairIndex p a i).2 = n := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) hi
  have h₂ : (pairIndex p a j).2 = n + 1 := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) hj
  rcases lt_trichotomy i j with lt | rfl | gt
  · have := pairIndex_gap p a lt
    omega
  · omega
  · have := pairIndex_gap p a gt
    omega

/-- Any integer interval covered at one fixed chart index has length at most one. -/
theorem pairSteps_cover_bound {p a N b : ℕ} {lo hi : ℤ}
    (cover : ∀ n : ℤ, lo ≤ n → n < hi → (⟨b, n⟩ : Σ _ : ℕ, ℤ) ∈ pairSteps p a N) :
    hi ≤ lo + 1 := by
  by_contra! h
  exact pairSteps_no_succ (cover lo le_rfl (by omega)) (cover (lo + 1) (by omega) h)

/-- The paired window cost as the exact sum required by the multi-step lemma. -/
theorem pairSteps_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ) (ho : Odd p)
    (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ q ∈ pairSteps p a N, stepCost p d q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * stepCost p d a 0 := by
  rw [pairSteps, sum_image (pairIndex_injective p a).injOn]
  exact twin_cost_window (p := p) (K := K) d a ho hN

end Core.PrimePowerSubdivision
