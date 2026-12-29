import Core.FullTurnMaximum

/-!
# Evaluate the combined register on one complete angular tape

No independent untranslated copy is taken for the second port. Use
the actual carried common shift and pay the late reading at s+2.
-/
namespace Core.MovedRegister

open Core.ForwardPhase Core.NativeClock Core.SingleScar Core.RotationBudget
open Core.OriginMaximum Core.AngularLimits Core.FullTurnMaximum
open Core.UnaryRotor Core.SingleSweep Core.DiscountSweep
open Finset Filter Topology
open scoped Classical
noncomputable section

def jointCell (y : Branch) (B M : ℕ) (r : ℝ) (s : ℕ) : ℝ :=
  if light : 0<M then
    letI : NeZero M := ⟨light.ne'⟩
    if 2 ≤ s ∧ B<s ∧ s<M then
      (portRead (turn (head M) (y.val M)) s).re * r^(s+2) else 0
  else 0

def oneInput (y : Branch) (B : ℕ) (r : ℝ) (M : ℕ) :=
  ∑ s ∈ range M, (r * register y M r s + (1-r)/4 * jointCell y B M r s)

theorem refinedCell (y : Branch) (B : ℕ) (r : ℝ) (s : ℕ) :
    ∀ᶠ M in clocks, jointCell y B M r s = paidJoint y B r s := by
  have after : ∀ᶠ M in clocks, s<M :=
    onClocks.mpr ⟨s+1,by omega,fun M pos d => Nat.le_of_dvd pos d⟩
  filter_upwards [positiveClock,after,jointFromAngular y s] with M pos big pair
  haveI : NeZero M := ⟨pos.ne'⟩
  unfold jointCell
  rw [dif_pos pos,pair inferInstance]
  by_cases e : compatiblePair (advance y s) <;> by_cases f : 2≤s <;>
    by_cases g : B<s <;> simp [paidJoint,big,e,f,g]

theorem cells (y : Branch) (B M : ℕ) (pm : 0<M) (r : ℝ) (pos : 0 < r) (cut : r < 1) (s : ℕ) :
    0 ≤ jointCell y B M r s ∧ jointCell y B M r s ≤ r^s := by
  haveI : NeZero M := ⟨pm.ne'⟩
  have h := pow_le_pow_of_le_one pos.le cut.le (by omega : s ≤ s+2)
  simp only [jointCell,dif_pos pm,twoFromHead]
  split
  · split
    · simpa using And.intro (pow_nonneg pos.le (s+2)) h
    · simp [pow_nonneg pos.le]
  · exact ⟨le_rfl,pow_nonneg pos.le _⟩

theorem jointLimit (y : Branch) (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Tendsto (fun M => ∑' s, jointCell y B M r s) clocks (𝓝 (turnedRead y B r)) := by
  let f := fun M => jointCell y B M r
  let g := paidJoint y B r
  let e := fun j : ℕ => r^j
  have geo : Summable e := summable_geometric_of_lt_one pos.le cut
  have ready (M) (pm : 0<M) : Summable (f M) :=
    Summable.of_nonneg_of_le (fun s => (cells y B M pm _ pos cut s).1)
      (fun s => (cells y B M pm _ pos cut s).2) geo
  have hold (s) := refinedCell y B r s
  have lower (v : ℕ → ℕ → ℝ) (h : ℕ → ℝ) (known : Summable h)
      (points : ∀ s, ∀ᶠ M in clocks, v M s = h s) (paid : ∀ M > 0, Summable (v M))
      (bright : ∀ M > 0, ∀ s, 0 ≤ v M s) (b : ℝ) (lt : b < ∑' s, h s) :
      ∀ᶠ M in clocks, b < ∑' s, v M s := by
    obtain ⟨D,high⟩ := (known.hasSum.eventually (lt_mem_nhds lt)).exists
    have same := (eventually_all_finset D).mpr fun j _ => points j
    filter_upwards [positiveClock,same] with M active paidHere
    have bill := (paid M active).sum_le_tsum D (fun j _ => bright _ active j)
    rw [sum_congr rfl paidHere] at bill
    exact lt_of_lt_of_le high bill
  have ordinary : Summable g := pairSum _ _ _ pos cut
  refine tendsto_order.mpr ⟨lower f g ordinary hold ready
    (fun M h s => (cells _ _ _ h _ pos cut s).1),?_⟩
  intro b big
  have comp := lower (fun M j => e j - f M j) (fun j => e j - g j)
    (geo.sub ordinary) (fun j => (hold j).mono fun _ h => congrArg (fun a => e j-a) h)
    (fun M pm => geo.sub (ready M pm)) (fun M pm s => sub_nonneg.mpr (cells y B M pm r pos cut s).2)
    ((∑' j, e j)-b)
  have gt : (∑' j, e j)-b < ∑' j, (e j-g j) := by
    rw [geo.tsum_sub ordinary];exact sub_lt_sub_left big _
  filter_upwards [comp gt,positiveClock] with M inside pm
  rw [geo.tsum_sub (ready M pm)] at inside
  exact (sub_lt_sub_iff_left _).mp inside

theorem sameSource (y : Branch) (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Tendsto (oneInput y B r) clocks (𝓝 (response y B r)) := by
  have both := ((angularRead y _ pos cut).const_mul r).add
    ((jointLimit y B _ pos cut).const_mul ((1-r)/4))
  refine both.congr' ?_
  filter_upwards [positiveClock] with M pm
  have short : (∑' j, jointCell y B M r j) = ∑ j ∈ range M, jointCell y B M r j := by
    refine tsum_eq_sum fun j out => ?_
    have no : ¬ j<M := fun h => out (mem_range.mpr h)
    unfold jointCell
    rw [dif_pos pm,if_neg (by tauto : ¬ (2≤j ∧ B<j ∧ j<M))]
  rw [finiteWindow,short,oneInput,Finset.sum_add_distrib,Finset.mul_sum,Finset.mul_sum]

end
end Core.MovedRegister
