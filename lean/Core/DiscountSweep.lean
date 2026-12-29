import Core.SingleSweep

/-!
# Read every slot of the same row, avoiding observer selection

First take the limit along divisibility. The angular packet itself tends
to a held series in the ordinary displacements. The test needs one fixed
interior radius, with arbitrary decay allowed as the cutoff moves.
-/
namespace Core.DiscountSweep

open Core.ForwardPhase Core.NativeClock Core.NativeEnvelope Core.AngularRake
open Core.AngularLimits Core.SingleSweep Core.PrimePowerSubdivision Core.DualOffset
open Filter Topology
open scoped Classical
noncomputable section

/-- A single fixed integer evaluated through the full marked input. -/
theorem finalWord (n : ℕ) : (∀ M > 0, gate M n) ↔ compatiblePair (ofNat n) := by
  constructor
  · intro allM p k hp
    let M := p^(k+1)
    have pos : 0 < M := pow_pos hp.pos _
    have row : n ≡ n % M [MOD M] := (Nat.mod_mod _ _).symm
    rw [ofNat_val _ _ pos]
    have pair := gateDescend M M n (n%M) (dvd_refl _) row (allM M pos)
    exact ⟨pair.1.2 p k hp (dvd_refl _),pair.2.2 p k hp (dvd_refl _)⟩
  · intro pass M pos
    have eq : (ofNat n).val M ≡ n [MOD M] := by
      rw [ofNat_val n M pos]
      exact Nat.mod_mod _ _
    exact gateDescend M M _ _ (dvd_refl _) eq (nativeProjects _ pass M pos)

def row (B : ℕ) (r : ℝ) (M j : ℕ) : ℝ :=
  if j < M ∧ gate M (B+1+j) then r^(j+1) else 0

def native (B : ℕ) (r : ℝ) (j : ℕ) : ℝ :=
  if compatiblePair (ofNat (B+1+j)) then r^(j+1) else 0

/-- After the j-th slot has stabilized, its coefficient now has
its actual arithmetic value. This stage can depend on j. -/
theorem settle (B : ℕ) (r : ℝ) (j : ℕ) :
    ∀ᶠ M in clocks, row B r M j = native B r j := by
  by_cases h : compatiblePair (ofNat (B+1+j))
  · refine onClocks.mpr ⟨j+1, by omega, ?_⟩
    intro M pos div
    have after : j < M := Nat.le_of_dvd pos div
    rw [row,native,if_pos ⟨after,(finalWord _).mpr h M pos⟩,if_pos h]
  · have lost := mt (finalWord _).mp h
    push Not at lost
    obtain ⟨N,pos,miss⟩ := lost
    refine onClocks.mpr ⟨N,pos,?_⟩
    intro M _ finer
    have out : ¬ (j < M ∧ gate M (B+1+j)) :=
      fun q => miss (gateDescend N M _ _ finer (Nat.ModEq.refl _) q.2)
    rw [row,native,if_neg out,if_neg h]

theorem actualSeries (B M : ℕ) (r : ℝ) :
    ∑' j : ℕ, row B r M j = whole B M r := by
  rw [whole,tsum_eq_sum (s := Finset.range M)]
  · refine Finset.sum_congr rfl fun j hj => ?_
    simp only [row,Finset.mem_range.mp hj,true_and]
  · intro j miss
    simp only [row,Finset.mem_range] at *
    simp [miss]

def glow (B : ℕ) (r : ℝ) := ∑' j, native B r j

private theorem lockedSeries {f : ℕ → ℕ → ℝ} {g w : ℕ → ℝ}
    (sum : Summable w)
    (stable : ∀ j, ∀ᶠ M in clocks, f M j = g j)
    (positive : ∀ M j, 0 ≤ f M j) (cap : ∀ M j, f M j ≤ w j)
    (small : ∀ M, Summable (f M)) :
    Tendsto (fun M => ∑' j, f M j) clocks (𝓝 (∑' j, g j)) := by
  have existsS : Summable g := by
    refine Summable.of_nonneg_of_le ?_ ?_ sum
    · intro j
      obtain ⟨M,eq⟩ := (stable j).exists
      exact eq ▸ positive M j
    · intro j
      obtain ⟨M,eq⟩ := (stable j).exists
      exact eq ▸ cap M j
  have prefixTest {a : ℕ → ℝ} {u : ℕ → ℕ → ℝ} (ha : Summable a)
      (nn : ∀ M j, 0 ≤ u M j) (sub : ∀ j, ∀ᶠ M in clocks, u M j = a j)
      (total : ∀ M, Summable (u M)) :
      ∀ b < ∑' j, a j, ∀ᶠ M in clocks, b < ∑' j, u M j := by
    intro b lt
    obtain ⟨D,over⟩ := ((ha.hasSum.eventually (lt_mem_nhds lt))).exists
    have stableD : ∀ᶠ M in clocks, ∀ j ∈ D, u M j = a j :=
      (eventually_all_finset D).mpr (fun j _ => sub j)
    filter_upwards [stableD] with M rowEq
    have law : (∑ j ∈ D, u M j) = ∑ j ∈ D, a j := Finset.sum_congr rfl rowEq
    change b < ∑ j ∈ D, a j at over
    rw [←law] at over
    exact over.trans_le ((total M).sum_le_tsum D (fun j _ => nn M j))
  apply tendsto_order.mpr
  refine ⟨prefixTest existsS positive stable small,?_⟩
  intro b good
  have opp := prefixTest (sum.sub existsS) (fun M j => sub_nonneg.mpr (cap M j))
    (fun j => (stable j).mono fun M eq => congrArg (fun z => w j - z) eq)
    (fun M => sum.sub (small M)) ((∑' j, w j) - b)
  have law : (∑' j, w j) - b < ∑' j, (w j - g j) := by
    rw [sum.tsum_sub existsS]
    linarith
  filter_upwards [opp law] with M step
  rw [sum.tsum_sub (small M)] at step
  linarith

/-- No upper arm, output measure or choice of a winning branch occurs.
Every term is majorized by its own bare monomial. -/
theorem commonPacket (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => whole B M r) clocks (𝓝 (glow B r)) := by
  have geo : Summable fun j : ℕ => r^(j+1) := by
    simp only [pow_succ]
    exact (summable_geometric_of_lt_one hr.le cut).mul_right r
  have applied : Tendsto (fun M => ∑' j, row B r M j) clocks (𝓝 (glow B r)) := by
    have nonneg (M j) : 0 ≤ row B r M j := by unfold row; split <;> positivity
    have cap (M j) : row B r M j ≤ r^(j+1) := by
      unfold row
      split
      · exact le_rfl
      · positivity
    exact lockedSeries geo (settle B r) nonneg cap (fun M =>
      Summable.of_nonneg_of_le (nonneg M) (cap M) geo)
  simpa only [actualSeries] using applied

/-- The complex two-frequency contraction uses one input at every clock. -/
def angular (B : ℕ) (r : ℝ) (M : ℕ) : ℂ :=
  if pos : M ≠ 0 then
    letI : NeZero M := ⟨pos⟩
    packet M B r
  else 0

theorem commonRotation (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (angular B r) clocks (𝓝 (glow B r : ℂ)) := by
  refine (Complex.continuous_ofReal.continuousAt.tendsto.comp
    (commonPacket B r hr cut)).congr' ?_
  filter_upwards [positiveClock] with M pos
  haveI : NeZero M := ⟨pos.ne'⟩
  simpa only [Function.comp_apply,angular,dif_pos pos.ne'] using (packetWord M B r).symm

theorem nativeSum (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Summable (native B r) := by
  apply Summable.of_nonneg_of_le
    (f := fun j : ℕ => r^(j+1)) (g := native B r)
  · intro j
    unfold native
    split <;> positivity
  · intro j
    unfold native
    split
    · exact le_rfl
    · positivity
  · simp only [pow_succ]
    exact (summable_geometric_of_lt_one hr.le cut).mul_right r

/-- Positivity may be arbitrarily small and is tested after taking all
clock refinements. The row extracted here is a single input branch. -/
theorem lightSource (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    0 < glow B r ↔ ∃ x, compatiblePair x ∧ forward x B := by
  have nn (j : ℕ) : 0 ≤ native B r j := by unfold native; split <;> positivity
  constructor
  · intro haveLight
    by_contra empty
    have blank (j : ℕ) : native B r j = 0 := by
      apply if_neg
      exact fun hx => empty ⟨ofNat (B+1+j),hx,
        (forward_iff _ _).mpr ⟨B+1+j,by omega,ofNat_val _⟩⟩
    simp only [glow,blank,tsum_zero,lt_self_iff_false] at haveLight
  · rintro ⟨x,hx,f⟩
    obtain ⟨n,late,rep⟩ := (forward_iff x B).mp f
    have hy : compatiblePair (ofNat n) := by
      intro p k hp
      rw [ofNat_val _ _ (pow_pos hp.pos _),←rep _ (pow_pos hp.pos _)]
      exact hx p k hp
    refine lt_of_lt_of_le ?_ ((nativeSum B r hr cut).le_tsum (n-(B+1))
      (fun j _ => nn j))
    rw [native,Nat.add_sub_cancel' (show B+1 ≤ n by omega),if_pos hy]
    positivity

theorem apertureEquivalence (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    0 < glow B r ↔ nativeReading B = 1 := by
  rw [lightSource _ _ hr cut,←selectOne,nativeReading,(radialPeak B).limUnder_eq]
  split <;> simp_all

theorem oneRadius (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    (∀ B, 0 < glow B r) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [lightSource _ _ hr cut,late_phase_iff]

end
end Core.DiscountSweep
