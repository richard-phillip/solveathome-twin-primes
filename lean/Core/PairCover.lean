import Core.TwinSchedule

/-!
# Add a single successor to each gap-two degree

At degree (i+1)(i+3), the missing next degree is (i+2)^2.
The augmented schedule pays for both rows at the same chart index.
-/

namespace Core.PrimePowerSubdivision

open Finset

def nextIndex (p a i : ℕ) : (Σ _ : ℕ, ℤ) := ⟨a, (pairIndex p a i).2 + 1⟩

def nextSteps (p a N : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  (range N).image (nextIndex p a)

def pairCover (p a N : ℕ) := pairSteps p a N ∪ nextSteps p a N

theorem nextDegree (p a i : ℕ) :
    (nextIndex p a i).2 = ↑((i + 2 : ℕ) ^ 2) := by
  change (pairIndex p a i).2 + 1 = _
  rw [pairIndex_degree]
  push_cast
  ring

theorem nextIndex_injective (p a : ℕ) : Function.Injective (nextIndex p a) := by
  intro i j he
  have eq := congrArg (fun x : Σ _ : ℕ, ℤ => x.2) he
  change (pairIndex p a i).2 + 1 = (pairIndex p a j).2 + 1 at eq
  rcases lt_trichotomy i j with h | rfl | h
  · have := pairIndex_gap p a h
    omega
  · rfl
  · have := pairIndex_gap p a h
    omega

theorem rows_disjoint (p a N : ℕ) : Disjoint (pairSteps p a N) (nextSteps p a N) := by
  rw [disjoint_left]
  intro q h h'
  obtain ⟨i, hi, rfl⟩ := mem_image.mp h'
  exact pairSteps_no_succ (show (⟨a, (pairIndex p a i).2⟩ : Σ _ : ℕ, ℤ) ∈ pairSteps p a N from
    mem_image.mpr ⟨i, hi, rfl⟩) h

/-- Each paired degree and its successor cover a full two-step interval. -/
theorem pairCover_two {p a N i : ℕ} (hi : i < N) (n : ℤ)
    (lo : (pairIndex p a i).2 ≤ n) (high : n < (pairIndex p a i).2 + 2) :
    (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∈ pairCover p a N := by
  rw [pairCover, mem_union]
  rcases (show n = (pairIndex p a i).2 ∨ n = (pairIndex p a i).2 + 1 by omega) with rfl | rfl
  · exact Or.inl (mem_image.mpr ⟨i, mem_range.mpr hi, rfl⟩)
  · exact Or.inr (mem_image.mpr ⟨i, mem_range.mpr hi, rfl⟩)

/-- Integer values are cast after squaring, so no offset is truncated. -/
theorem nextSteps_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ)
    (hN : N + 1 < p ^ (K + 1)) :
    (∑ q ∈ nextSteps p a N, stepCost p d q.1 q.2) =
      2 * offsetOrder p (N + 1).factorial + N * stepCost p d a 0 := by
  have v : (∑ i ∈ range N, offsetOrder p (i + 2)) = offsetOrder p (N + 1).factorial := by
    have h := depth_factorial (p := p) (K := K) hN
    rw [Nat.add_comm N 1, sum_range_add, sum_range_one, depth_offset (by decide) (by omega)] at h
    have h1 : offsetOrder p 1 = 0 := by simp [offsetOrder]
    rw [h1, zero_add] at h
    rw [Nat.add_comm 1 N] at h
    rw [← h]
    exact sum_congr rfl fun i hi => by
      rw [show 1 + i + 1 = i + 2 by omega, depth_offset (by omega) (by have := mem_range.mp hi; omega)]
  have one (i : ℕ) :
      stepCost p d (nextIndex p a i).1 (nextIndex p a i).2 =
        2 * offsetOrder p (i + 2) + stepCost p d a 0 := by
    rw [nextDegree, sq]
    change stepCost p d a _ = _
    simp only [stepCost, offsetOrder, padicValInt.of_nat, padicValInt.zero, zero_add]
    rw [padicValNat.mul (by omega) (by omega), two_mul]
  rw [nextSteps, sum_image (nextIndex_injective p a).injOn]
  simp_rw [one]
  rw [sum_add_distrib, ← mul_sum, v, sum_const, card_range, smul_eq_mul]

theorem pairCover_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ) (ho : Odd p)
    (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ q ∈ pairCover p a N, stepCost p d q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        2 * offsetOrder p (N + 1).factorial + 2 * N * stepCost p d a 0 := by
  rw [pairCover, sum_union (rows_disjoint p a N), pairSteps_cost d a ho hN,
    nextSteps_cost (K := K) d a (by omega), two_mul N, Nat.add_mul]
  omega

end Core.PrimePowerSubdivision
