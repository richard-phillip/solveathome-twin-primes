import Core.AngularRake

/-!
# Two orders of observation on a fixed compatible branch

Every tail of the clock filter includes every positive multiple of some
positive conductor. In particular the binary ray alone is insufficient.
The inner limits below are proved to exist before using their values.
-/
namespace Core.AngularLimits

open Core.ForwardPhase Core.AngularRake Filter Topology

/-- Common refinement, with no zero clock and no chosen cofinal tower. -/
def clocks : Filter ℕ where
  sets := {s | ∃ M > 0, ∀ L > 0, M ∣ L → L ∈ s}
  univ_sets := ⟨1, by decide, fun _ _ _ => trivial⟩
  sets_of_superset := by
    rintro s t ⟨M, hM, h⟩ sub
    exact ⟨M, hM, fun L hL d => sub (h L hL d)⟩
  inter_sets := by
    rintro s t ⟨M, hM, h⟩ ⟨N, hN, g⟩
    refine ⟨M*N, Nat.mul_pos hM hN, ?_⟩
    intro L hL d
    exact ⟨h L hL ((dvd_mul_right M N).trans d), g L hL ((dvd_mul_left N M).trans d)⟩

theorem onClocks {P : ℕ → Prop} :
    (∀ᶠ M in clocks, P M) ↔ ∃ N > 0, ∀ M > 0, N ∣ M → P M := Iff.rfl

instance : clocks.NeBot := by
  constructor
  intro bot
  have void : ∀ᶠ _ in clocks, False := by simp [bot]
  obtain ⟨N,hN,h⟩ := onClocks.mp void
  exact h N hN (dvd_refl _)

theorem positiveClock : ∀ᶠ M in clocks, 0 < M :=
  onClocks.mpr ⟨1, by decide, fun _ h _ => h⟩

/-- Even if the true delay is a multiple of a small clock, all sufficiently
fine turns give the same strictly positive delay. -/
theorem finalSlot (x : Branch) (B n : ℕ) (late : B < n)
    (rep : ∀ M > 0, x.val M = n % M) (M : ℕ) (long : n < M) :
    slot x B M + 1 = n - B := by
  have pos : 0 < M := by omega
  have agree : B+1 + slot x B M ≡ B+1 + (n-(B+1)) [MOD M] := by
    rw [Nat.add_sub_cancel' (by omega : B+1 ≤ n)]
    exact (sameRow x B M pos).trans (rep M pos)
  have s := Nat.ModEq.add_left_cancel' (B+1) agree
  unfold Nat.ModEq at s
  rw [Nat.mod_eq_of_lt (show slot x B M < M from Nat.mod_lt _ pos),
    Nat.mod_eq_of_lt (by omega : n-(B+1) < M)] at s
  omega

noncomputable section
open scoped Classical

def refined (x : Branch) (B : ℕ) (r : ℝ) :=
  limUnder clocks (fun M => energy x B M r)

def released (x : Branch) (B M : ℕ) :=
  limUnder (𝓝[<] (1 : ℝ)) (energy x B M)

def forwardReading (x : Branch) (B : ℕ) :=
  limUnder (𝓝[<] (1 : ℝ)) (refined x B)

def reversedReading (x : Branch) (B : ℕ) :=
  limUnder clocks (released x B)

/-- At a future row the complete clock limit is eventually a fixed monomial. -/
theorem refineRow (x : Branch) (B n : ℕ) (late : B < n)
    (rep : ∀ M > 0, x.val M = n % M) (r : ℝ) (hr : 0 < r) :
    Tendsto (fun M => energy x B M r) clocks (𝓝 ((r^(n-B))^2)) := by
  refine tendsto_const_nhds.congr' (onClocks.mpr ⟨n+1, by omega, ?_⟩)
  intro L pos finer
  have long : n < L := Nat.le_of_dvd pos finer
  dsimp only
  rw [exactEnergy x B L pos r hr, finalSlot x B n late rep L long]

/-- On a failed branch the entire net tends to zero. -/
theorem refineLost (x : Branch) (B : ℕ) (lost : ¬ forward x B)
    (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => energy x B M r) clocks (𝓝 0) := by
  have h : dark x B r := by
    by_contra light
    exact lost ((infiniteFirst x B r hr cut).mp light)
  apply tendsto_order.mpr
  constructor
  · intro a neg
    filter_upwards [positiveClock] with M hM
    rw [exactEnergy x B M hM r hr]
    exact neg.trans_le (sq_nonneg _)
  · exact fun a ha => onClocks.mpr (h a ha)

theorem refineExists (x : Branch) (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => energy x B M r) clocks (𝓝 (refined x B r)) := by
  apply tendsto_nhds_limUnder
  by_cases f : forward x B
  · obtain ⟨n, late, rep⟩ := (forward_iff x B).mp f
    exact ⟨_,refineRow x B n late rep r hr⟩
  · exact ⟨_,refineLost x B f r hr cut⟩

theorem leftPower (m : ℕ) :
    Tendsto (fun r : ℝ => (r^m)^2) (𝓝[<] 1) (𝓝 1) := by
  simpa using (((tendsto_nhdsWithin_of_tendsto_nhds
    (s := Set.Iio (1 : ℝ)) (tendsto_id (α := ℝ) (x := 𝓝 1))).pow m).pow 2)

theorem inside : ∀ᶠ r : ℝ in 𝓝[<] 1, 0 < r ∧ r < 1 :=
  ((lt_mem_nhds (show (0:ℝ) < 1 by norm_num)).filter_mono nhdsWithin_le_nhds).and
    self_mem_nhdsWithin

/-- Refinement, then removal of the discount. -/
theorem clockFirst (x : Branch) (B : ℕ) :
    Tendsto (refined x B) (𝓝[<] 1) (𝓝 (if forward x B then (1:ℝ) else 0)) := by
  classical
  by_cases h : forward x B
  · rw [if_pos h]
    obtain ⟨n, late, rep⟩ := (forward_iff x B).mp h
    refine (leftPower (n-B)).congr' ?_
    filter_upwards [inside] with r hr
    exact (refineRow x B n late rep r hr.1).limUnder_eq.symm
  · rw [if_neg h]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [inside] with r hr
    exact (refineLost x B h r hr.1 hr.2).limUnder_eq.symm

/-- Every fixed positive clock accepts every branch at the radial edge. -/
theorem fixedClock (x : Branch) (B M : ℕ) (pos : 0 < M) :
    Tendsto (energy x B M) (𝓝[<] 1) (𝓝 1) := by
  refine (leftPower (slot x B M + 1)).congr' ?_
  filter_upwards [inside] with r hr
  exact (exactEnergy x B M pos r hr.1).symm

theorem radiusFirst (x : Branch) (B : ℕ) :
    Tendsto (released x B) clocks (𝓝 1) := by
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [positiveClock] with M hM
  exact (fixedClock x B M hM).limUnder_eq.symm

theorem bothOrders (x : Branch) (B : ℕ) :
    (forwardReading x B = 1 ↔ forward x B) ∧
    (forwardReading x B = 0 ↔ ¬ forward x B) ∧ reversedReading x B = 1 := by
  classical
  rw [forwardReading, (clockFirst x B).limUnder_eq, reversedReading,
    (radiusFirst x B).limUnder_eq]
  by_cases h : forward x B <;> simp [h]

theorem backwardControl (B : ℕ) :
    compatiblePair backwardUnit ∧ forwardReading backwardUnit B = 0 ∧
      reversedReading backwardUnit B = 1 :=
  ⟨backward_passes, (bothOrders _ _).2.1.mpr (backward_fails B), (bothOrders _ _).2.2⟩

theorem forwardPair :
    (∀ B : ℕ, ∃ x : Branch, compatiblePair x ∧ forwardReading x B = 1) ↔
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [(bothOrders _ _).1, late_phase_iff]

end

end Core.AngularLimits
