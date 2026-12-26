import Core.DualOffset
import Mathlib.Data.Int.Interval

/-!
# One moving input, two rows, one common clock

The two flanks share one integer m. At the prime p use m-p as the
degree in row 0, and the same degree plus two in row 1. Advancing
the input by one advances each row by one. No product degree is used.

The interface below isolates the finite cover and projected-cost
ingredients of the local depth lemma. The actual chart specialization
lives outside this repository's native build.
-/

namespace Core.ChartWalk

open Core.PrimePowerSubdivision Core.DualOffset Finset

abbrev Profile := ℕ → ℤ → ℤ
abbrev Cell := Σ _ : ℕ, ℤ

/-- All rows outside the two active ones keep the input profile. -/
def rows (base : Profile) (r : ℤ) : Profile :=
  fun a u ↦ if a = 0 then r else if a = 1 then r + 2 else base a u

def tick (r : ℤ) : Finset Cell := {⟨0, r⟩, ⟨1, r + 2⟩}

def Covers (jump : ℕ → ℤ → Prop) (s : Finset Cell) (lo hi : Profile) : Prop :=
  ∀ a u, jump a u → ∀ n : ℤ, lo a u ≤ n → n < hi a u → (⟨a, n⟩ : Cell) ∈ s

theorem tick_covers (jump : ℕ → ℤ → Prop) (base : Profile) (r : ℤ) :
    Covers jump (tick r) (rows base r) (rows base (r + 1)) := by
  intro a u _ n lo hi
  by_cases first : a = 0
  · subst a
    simp [rows] at lo hi
    have h : n = r := by omega
    simp [tick, h]
  by_cases second : a = 1
  · subst a
    simp [rows] at lo hi
    have h : n = r + 2 := by omega
    simp [tick, h]
  simp [rows, first, second] at lo hi
  omega

/-- One finite entry schedule. Its negative starting floor is chosen
before the walk. It can include zero. -/
def entry (D : ℕ) (r : ℤ) : Finset Cell :=
  (Ico (-(D : ℤ)) r).image (fun n ↦ (⟨0,n⟩ : Cell)) ∪
  (Ico (-(D : ℤ)) (r + 2)).image (fun n ↦ (⟨1,n⟩ : Cell))

theorem enter (jump : ℕ → ℤ → Prop) (base : Profile) (D : ℕ)
    (floor : ∀ a ≤ 1, ∀ u, jump a u → -(D : ℤ) ≤ base a u) (r : ℤ) :
    Covers jump (entry D r) base (rows base r) := by
  intro a u hu n lo hi
  by_cases first : a = 0
  · subst a
    simp only [rows] at hi
    exact mem_union_left _ (mem_image.mpr ⟨n, mem_Ico.mpr
      ⟨(floor 0 (by decide) u hu).trans lo, hi⟩, rfl⟩)
  by_cases second : a = 1
  · subst a
    simp [rows] at hi
    exact mem_union_right _ (mem_image.mpr ⟨n, mem_Ico.mpr
      ⟨(floor 1 le_rfl u hu).trans lo, hi⟩, rfl⟩)
  simp [rows, first, second] at hi
  omega

/-- Abstract only the part needed to carry one already lifted constant.
No nonzero arithmetic output is assumed. -/
structure Frame (V W : Type*) [AddCommMonoid W] (p : ℕ) where
  jump : ℕ → ℤ → Prop
  layer : Profile → Set V
  project : V → W
  price : ℕ → ℤ → ℕ
  move : ∀ I : Finset Cell, ∃ A : V → V, ∀ lo hi : Profile, Covers jump I lo hi →
    ∀ x ∈ layer lo, A x ∈ layer hi ∧
      project (A x) = p ^ (∑ q ∈ I, price q.1 q.2) • project x

variable {V W : Type*} [AddCommMonoid W] {p : ℕ}

def total (F : Frame V W p) (I : Finset Cell) : ℕ :=
  ∑ q ∈ I, F.price q.1 q.2

def landing (F : Frame V W p) (D : ℕ) (r : ℤ) (x : V) : W :=
  p ^ total F (entry D r) • F.project x

/-- The boot charge is paid once. The same lifted input, carried forward,
serves the whole window. The charge record is a finite prefix sum. -/
theorem from_seed (F : Frame V W p) (base : Profile) (D : ℕ)
    (floor : ∀ a ≤ 1, ∀ u, F.jump a u → -(D : ℤ) ≤ base a u)
    (r : ℤ) (x : V) (hx : x ∈ F.layer base) :
    ∃ A : ℕ → V → V, ∃ y : ℕ → V,
      (∀ t : ℕ, y t ∈ F.layer (rows base (r + t))) ∧
      (∀ t : ℕ, y (t + 1) = A t (y t)) ∧
      (∀ t : ℕ, F.project (y t) =
        p ^ (∑ i ∈ range t, total F (tick (r + i))) • landing F D r x) := by
  obtain ⟨start, hs⟩ := F.move (entry D r)
  obtain ⟨initial, first⟩ := hs _ _ (enter F.jump base D floor r) x hx
  choose A move using fun t : ℕ ↦ F.move (tick (r + t))
  let y : ℕ → V := fun t ↦ Nat.rec (start x) A t
  have next (t : ℕ) : y (t + 1) = A t (y t) := rfl
  have live (t : ℕ) : y t ∈ F.layer (rows base (r + t)) := by
    induction t with
    | zero =>
      rw [Nat.cast_zero, add_zero]
      exact initial
    | succ t ih =>
      rw [next, Nat.cast_succ, ← add_assoc]
      exact (move t _ _ (tick_covers F.jump base _) _ ih).1
  refine ⟨A, y, live, next, ?_⟩
  intro t
  induction t with
  | zero => simpa [landing, total, y] using first
  | succ t ih =>
    rw [next, (move t _ _ (tick_covers F.jump base _) _ (live t)).2, ih,
      sum_range_succ, Nat.add_comm _ (total F (tick (r + t))), pow_add, mul_smul]
    rfl

/-- Both jumps use the same price law. The second row contributes
its own chart baseline, with free access to the actual +2 degree. -/
theorem tick_price [Fact p.Prime] (F : Frame V W p) (δ : ℕ)
    (law : ∀ a n, F.price a n = stepCost p δ a n)
    {m K : ℕ} (above : p < m) (prec : m + 2 < p ^ (K + 1)) :
    total F (tick ((m : ℤ) - p)) = F.price 0 0 + F.price 1 0 + twinDepth p K m := by
  have read (j : ℕ) (hj : p < j) (small : j < p ^ (K + 1)) :
      markedDepth p K j = padicValInt p ((j : ℤ) - p) := by
    obtain ⟨n, eq⟩ := Nat.exists_eq_add_of_le hj.le
    subst j
    rw [depth_offset (by omega) (by omega : n < p ^ (K + 1))]
    simp [offsetOrder]
  let n : ℤ := (m : ℤ) - p
  have distinct : (⟨0, n⟩ : Cell) ∉ ({⟨1, n + 2⟩} : Finset Cell) := by simp
  change (∑ q ∈ ({⟨0, n⟩, ⟨1, n + 2⟩} : Finset Cell), F.price q.1 q.2) = _
  rw [sum_insert distinct, sum_singleton]
  change F.price 0 n + F.price 1 (n + 2) = _
  rw [twinDepth, read m above (by omega), read (m + 2) (by omega) prec,
      law, law, law, law]
  have high : n + 2 = ((↑(m + 2) : ℤ) - p) := by unfold n; push_cast; ring
  rw [high]
  simp only [stepCost, padicValInt.zero, zero_add, n]
  omega

end Core.ChartWalk
