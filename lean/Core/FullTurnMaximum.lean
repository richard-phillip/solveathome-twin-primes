import Core.UnarySlack

/-!
# A strict joint angular maximum from the one input

A nonordinary adjacent mark can charge a composite bit on either
side of the same turn. Count both possibilities including overlap.
The translated charge lands at the completion time s+2.
-/
namespace Core.FullTurnMaximum

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.UnarySlack
open Core.RotationBudget Core.OriginMaximum Core.EarlierSelf Core.AngularLimits
open Core.DiscountSweep Core.UnaryRotor Core.NativeClock
open Filter Topology
noncomputable section
open scoped Classical

/-- A unit of translated power is registered at the two-turn endpoint. -/
def paidJoint (y : Branch) (B : ℕ) (r : ℝ) (s : ℕ) : ℝ :=
  if 2 ≤ s ∧ B<s ∧ compatiblePair (advance y s) then r^(s+2) else 0

def turnedRead (y : Branch) (B : ℕ) (r : ℝ) : ℝ := ∑' s, paidJoint y B r s

theorem pairSum (y : Branch) (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Summable (paidJoint y B r) := by
  refine Summable.of_nonneg_of_le ?_ ?_ (summable_geometric_of_lt_one pos.le cut)
  · intro i;unfold paidJoint;split <;> positivity
  · intro i;unfold paidJoint;split
    · exact pow_le_pow_of_le_one pos.le cut.le (by omega : i ≤ i+2)
    · exact pow_nonneg pos.le _

theorem overlap (y : Branch) (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) (s : ℕ) :
    paidJoint y B r s ≤ paidJoint (ofNat 0) B r s +
      beam (extra y) r s + beam (extra y) r (s+2) := by
  have nn (v : ℕ) : 0 ≤ beam (extra y) r v := by unfold beam;split <;> positivity
  have trueOn : 0 ≤ paidJoint (ofNat 0) B r s := by unfold paidJoint;split <;> positivity
  by_cases on : 2 ≤ s ∧ B<s ∧ compatiblePair (advance y s)
  · rw [paidJoint,if_pos on]
    obtain ⟨lo,hi⟩ := (offsetPair y s).mp on.2.2
    by_cases a : Nat.Prime s
    · by_cases b : Nat.Prime (s+2)
      · have ordinary := (offsetPair (ofNat 0) s).mpr
          ⟨(ordinaryHits _ a.two_le).mpr a,(ordinaryHits _ b.two_le).mpr b⟩
        rw [paidJoint,if_pos ⟨on.1,on.2.1,ordinary⟩]
        exact (le_add_of_nonneg_right (nn s)).trans (le_add_of_nonneg_right (nn _))
      · have tag : beam (extra y) r (s+2) = r^(s+2) := if_pos ⟨by omega,hi,b⟩
        rw [tag]
        exact le_add_of_nonneg_left (add_nonneg trueOn (nn _))
    · have tag : beam (extra y) r s = r^s := if_pos ⟨on.1,lo,a⟩
      rw [tag]
      exact (pow_le_pow_of_le_one pos.le cut.le (by omega : s ≤ s+2)).trans
        ((le_add_of_nonneg_left trueOn).trans (le_add_of_nonneg_right (nn _)))
  · rw [paidJoint,if_neg on]
    exact add_nonneg (add_nonneg trueOn (nn s)) (nn _)

theorem twoCharges (y : Branch) (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    turnedRead y B r ≤ turnedRead (ofNat 0) B r + 2*displaced y r := by
  let g := beam (extra y) r
  have load := turns (extra y) _ pos cut
  have shifted : Summable (fun i => g (i+2)) :=
    (summable_nat_add_iff 2).mpr load
  have tail : ∑' j : ℕ, g (j+2) = displaced y r := by
    have e := load.sum_add_tsum_nat_add 2
    have free : (∑ i ∈ Finset.range 2, beam (extra y) r i) = 0 := by
      apply Finset.sum_eq_zero
      intro i hi
      rw [beam,if_neg (fun on => (Nat.not_le.mpr (Finset.mem_range.mp hi)) on.1)]
    rwa [free,zero_add] at e
  have full := pairSum (ofNat 0) B _ pos cut
  have bound := (pairSum y B _ pos cut).tsum_le_tsum (overlap y B r pos cut)
    ((full.add load).add shifted)
  rw [(full.add load).tsum_add shifted,full.tsum_add load,tail] at bound
  unfold turnedRead displaced
  change _ ≤ _ + 2 * (∑' i, g i)
  rw [two_mul,←add_assoc]
  exact bound

/-- Small positive common coupling. It may depend on r. It has no
dependence on the proposed time or the cut. -/
def response (y : Branch) (B : ℕ) (r : ℝ) :=
  r * unaryRead y r + (1-r)/4 * turnedRead y B r

theorem coupledBound (y : Branch) (row : aligned y) (B : ℕ)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    response y B r + r/2 * (unaryRead (ofNat 0) r - unaryRead y r) ≤
    response (ofNat 0) B r := by
  have slack := reserve y row _ pos cut
  have together := mul_le_mul_of_nonneg_left (twoCharges y B r pos cut)
    (show 0 ≤ (1-r)/4 by linarith)
  unfold response
  linarith

theorem ordinaryPeak (y : Branch) (row : aligned y) (B : ℕ)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    response y B r ≤ response (ofNat 0) B r ∧
      (response y B r = response (ofNat 0) B r ↔ y = ofNat 0) := by
  have unary := greatest _ row _ pos cut
  have saved := coupledBound y row B r pos cut
  have left := le_trans (le_add_of_nonneg_right
    (mul_nonneg (by positivity : 0 ≤ r/2) (sub_nonneg.mpr unary.1))) saved
  refine ⟨left,?_,fun h => by rw [h]⟩
  intro equal
  apply unary.2.mp
  by_contra diff
  have loss := mul_pos (by positivity : 0 < r/2)
    (sub_pos.mpr (lt_of_le_of_ne unary.1 diff))
  linarith

end
end Core.FullTurnMaximum
