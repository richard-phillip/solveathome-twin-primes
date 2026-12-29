import Core.UnattainedTest
import Mathlib.Analysis.Fourier.ZMod

/-!
# Read the unary maximum on the angular source

Use the same turn, inverse rotation and fixed two-turn action as in
the joint register. Keep the raw binary self label for the unary
calibration. Joint survival itself enforces the binary unit convention.
-/
namespace Core.UnaryRotor

open Core.ForwardPhase Core.SingleScar Core.PrimePowerSubdivision
open Core.RotationBudget Core.OriginMaximum Core.HistoryControl Core.PulseLoss Core.SourceTime
open Core.AngularLimits Core.SingleSweep Core.NativeClock
open Finset Filter Topology
open scoped Classical
noncomputable section

def readUnary (M v : ℕ) : Prop :=
  ∀ p k, Nat.Prime p → p^(k+1) ∣ M → localFlank p k v

theorem reduceSelf (M v : ℕ) : readUnary M (v%M) ↔ readUnary M v := by
  refine forall_congr' fun p => forall_congr' fun k => imp_congr_right fun _ =>
    forall_congr' fun d => ?_
  have h := (Nat.mod_modEq v M).of_dvd d
  unfold localFlank
  rw [h.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
  exact or_congr_right ⟨h.symm.trans,h.trans⟩

def profile (M : ℕ) [NeZero M] : ZMod M → ℂ :=
  fun j => if readUnary M j.val then 1 else 0

def head (M : ℕ) [NeZero M] : ZMod M → ℂ :=
  (ZMod.dft.symm (profile M))

theorem rotateOne (M : ℕ) [NeZero M] (v : ℕ) :
    portValue (turn (head M) v) = if readUnary M v then 1 else 0 := by
  have back := congrFun (ZMod.dft.apply_symm_apply (profile M)) (v : ZMod M)
  rw [ZMod.dft_apply,profile,ZMod.val_natCast] at back
  simp only [reduceSelf,smul_eq_mul] at back
  unfold portValue turn head
  rw [← back]
  exact sum_congr rfl fun i _ => by rw [mul_comm i,neg_mul,mul_comm]

theorem twoFromHead (M : ℕ) [NeZero M] (y : Branch) (s : ℕ) :
    portRead (turn (head M) (y.val M)) s =
    (if readUnary M (y.val M+s) ∧ readUnary M (y.val M+s+2) then 1 else 0) := by
  rw [portRead,compose,compose,compose,rotateOne,rotateOne]
  rw [Nat.add_comm s (y.val M),show s+2+y.val M=y.val M+s+2 by omega]
  by_cases h : readUnary M (y.val M+s) <;> simp [h]

theorem rowAgrees (y : Branch) (s : ℕ) :
    ∀ᶠ M in clocks, readUnary M (y.val M+s) ↔ hits y s := by
  have localChart (p k M : ℕ) (hp : Nat.Prime p) (size : 0 < M)
      (d : p^(k+1) ∣ M) :
      localFlank p k (y.val M+s) ↔ localFlank p k (y.val (p^(k+1))+s) := by
    have h := (reduceRow y (pow_pos hp.pos _) size d).add_right s
    unfold localFlank
    rw [h.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
    exact or_congr_right ⟨h.symm.trans,h.trans⟩
  by_cases keep : hits y s
  · filter_upwards [positiveClock] with M size
    exact iff_of_true (fun p k hp d => (localChart p k M hp size d).mpr (keep p k hp)) keep
  · have dark := keep
    unfold hits at dark
    push Not at dark
    obtain ⟨p,k,hp,off⟩ := dark
    exact onClocks.mpr ⟨p^(k+1),pow_pos hp.pos _,fun M size d =>
      iff_of_false (fun row => off ((localChart _ _ _ hp size d).mp (row _ _ hp d))) keep⟩

/-- The exact cofinal projection using the original phase y, with one
common movement and fixed internal rotation. -/
theorem jointFromAngular (y : Branch) (s : ℕ) :
    ∀ᶠ M in clocks, ∀ _ : NeZero M, portRead (turn (head M) (y.val M)) s =
      if compatiblePair (advance y s) then 1 else 0 := by
  filter_upwards [rowAgrees y s,rowAgrees y (s+2)] with M down up
  intro instanceM
  rw [twoFromHead,Nat.add_assoc,offsetPair]
  by_cases h : hits y s <;> by_cases g : hits y (s+2) <;> simp [h,g,down,up]

def register (y : Branch) (M : ℕ) (r : ℝ) (s : ℕ) : ℝ :=
  if live : 0 < M then
    letI : NeZero M := ⟨live.ne'⟩
    if 2 ≤ s ∧ s<M then
      (portValue (turn (turn (head M) (y.val M)) s)).re * r^s else 0
  else 0

theorem standardRow (y : Branch) (M : ℕ) (pos : 0 < M) (r : ℝ) (s : ℕ) :
    register y M r s =
      (if 2 ≤ s ∧ s<M ∧ readUnary M (y.val M+s) then r^s else 0) := by
  unfold register
  haveI : NeZero M := ⟨pos.ne'⟩
  simp only [dif_pos pos,compose,rotateOne,Nat.add_comm s (y.val M)]
  by_cases old : 2 ≤ s <;> by_cases late : s<M <;>
    by_cases h : readUnary M (y.val M+s) <;> simp [old,late,h]

def radial (y : Branch) (r : ℝ) (M : ℕ) : ℝ := ∑' s, register y M r s

theorem finiteWindow (y : Branch) (r : ℝ) (M : ℕ) :
    radial y r M = ∑ s ∈ range M, register y M r s := by
  unfold radial
  exact tsum_eq_sum (fun s outside => by
    unfold register
    have lt : ¬ s < M := fun e => outside (mem_range.mpr e)
    split
    · rw [if_neg (by tauto : ¬ (2≤s ∧ s<M))]
    · rfl)

private theorem lifts {f : ℕ → ℕ → ℝ} {g : ℕ → ℝ}
    (stable : ∀ s, ∀ᶠ M in clocks, f M s = g s) (atRow : ∀ M > 0, Summable (f M))
    (alive : ∀ M > 0, ∀ s, 0 ≤ f M s) (known : Summable g)
    (b : ℝ) (low : b < ∑' s, g s) : ∀ᶠ M in clocks, b < ∑' s, f M s := by
  obtain ⟨S,high⟩ := (known.hasSum.eventually (lt_mem_nhds low)).exists
  have old := (eventually_all_finset S).mpr (fun j _ => stable j)
  filter_upwards [old,positiveClock] with M seen live
  have step := (atRow M live).sum_le_tsum S (fun i _ => alive M live i)
  rw [sum_congr rfl seen] at step
  exact lt_of_lt_of_le high step

theorem angularRead (y : Branch) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Tendsto (radial y r) clocks (𝓝 (unaryRead y r)) := by
  have cap := summable_geometric_of_lt_one pos.le cut
  have hold (s : ℕ) : ∀ᶠ M in clocks, register y M r s = beam (hits y) r s := by
    have big : ∀ᶠ M in clocks, s<M :=
      onClocks.mpr ⟨s+1,by omega,fun M pm d => Nat.le_of_dvd pm d⟩
    filter_upwards [positiveClock,big,rowAgrees y s] with M pm after current
    rw [standardRow y M pm r s]
    simp only [beam,current,after,true_and]
  have bound (M) (pm : 0 < M) (s : ℕ) :
      0 ≤ register y M r s ∧ register y M r s ≤ r^s := by
    rw [standardRow _ _ pm];split
    · exact ⟨pow_nonneg pos.le _,le_rfl⟩
    · exact ⟨le_rfl,pow_nonneg pos.le _⟩
  have paid (M) (pm : 0 < M) : Summable (register y M r) :=
    Summable.of_nonneg_of_le (fun j => (bound M pm j).1) (fun j => (bound M pm j).2) cap
  have limit := turns (hits y) r pos cut
  unfold radial unaryRead
  apply tendsto_order.mpr
  refine ⟨lifts hold paid (fun M pm s => (bound M pm s).1) limit,?_⟩
  intro b thick
  have invert := lifts (fun s => (hold s).mono fun M h => congrArg (fun a : ℝ => r^s - a) h)
    (fun M pm => cap.sub (paid M pm)) (fun M pm i => sub_nonneg.mpr (bound M pm i).2)
    (cap.sub limit) ((∑' s : ℕ, r^s) - b)
  have old : (∑' s : ℕ, r^s) - b < ∑' s, (r^s - beam (hits y) r s) := by
    rw [cap.tsum_sub limit];exact sub_lt_sub_left thick _
  filter_upwards [invert old,positiveClock] with M h pm
  rw [cap.tsum_sub (paid M pm)] at h
  exact (sub_lt_sub_iff_left _).mp h

end
end Core.UnaryRotor
