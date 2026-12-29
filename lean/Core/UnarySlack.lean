import Core.UnaryRotor

/-!
# The available unary slack before observing the internal turn

Every newly lit composite spends its assigned prime label strictly
earlier. One prefix comparison covers all the new times at once.
-/
namespace Core.UnarySlack

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullSchedule
open Core.RotationBudget Core.OriginMaximum Core.EarlierSelf
open Filter Topology Finset
noncomputable section
open scoped Classical

def extra (y : Branch) (s : ℕ) := hits y s ∧ ¬ Nat.Prime s

def displaced (y : Branch) (r : ℝ) : ℝ := ∑' s, beam (extra y) r s

theorem nonneg (y : Branch) (r : ℝ) (pos : 0 < r) : 0 ≤ displaced y r := by
  apply tsum_nonneg
  intro s;unfold beam;split <;> positivity

theorem reserve (y : Branch) (row : aligned y)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    r * unaryRead y r + (1-r)*displaced y r ≤ r*unaryRead (ofNat 0) r := by
  let A := fun _ : ℕ => False
  have carry : carries y A := fun _ _ h => False.elim h
  have slot (s : ℕ) : fill A s ↔ Nat.Prime s :=
    ⟨fun h => h.resolve_left id |>.1,fun hp => Or.inr ⟨hp,fun _ _ h => False.elim h⟩⟩
  let feeAt := fun s : ℕ => r*r^s + (1-r)*(if ¬ Nat.Prime s then r^s else 0)
  have enough (s : ℕ) (great : 2 ≤ s) (present : hits y s) :
      feeAt s ≤ r*r^(ticket A s) := by
    have allot := spends _ row _ carry s great present
    by_cases ordinary : Nat.Prime s
    · rw [show feeAt s = r*r^s by simp [feeAt,ordinary]]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_of_le_one pos.le cut.le allot.2.1) pos.le
    have first := (slot _).mp allot.2.2.2
    have apart : ticket A s ≠ s := fun h => ordinary (h ▸ first)
    have earlier : ticket A s+1 ≤ s := by have := allot.2.1;omega
    have law := pow_le_pow_of_le_one pos.le cut.le earlier
    rw [pow_succ] at law
    rw [show feeAt s=r^s by unfold feeAt;rw [if_pos ordinary];ring]
    exact law.trans_eq (mul_comm _ _)
  have limit := ((history y _ pos cut).const_mul r).add
    (((turns (extra y) _ pos cut).hasSum.tendsto_sum_nat).const_mul (1-r))
  refine le_of_tendsto_of_tendsto limit ((history _ _ pos cut).const_mul r) ?_
  filter_upwards with N
  have bill := noOverdraw _ row _ carry N feeAt (fun i => r*r^i)
    (fun _ => by positivity) enough
  have old : lamps (fill A) N = lamps (hits (ofNat 0)) N := by
    ext s
    simp only [lamps,mem_filter]
    exact and_congr_right fun _ => and_congr_right fun high =>
      (slot s).trans (ordinaryHits s high).symm
  have a : (∑ j ∈ lamps (hits y) N, if ¬ Nat.Prime j then r^j else 0) =
      ∑ j ∈ range N, beam (extra y) r j := by
    rw [← sum_filter]
    simp only [lamps,filter_filter,sum_filter,beam,extra,and_assoc]
    refine sum_congr rfl fun j _ => ?_
    split <;> simp [*]
  unfold feeAt at bill
  rw [sum_add_distrib,← Finset.mul_sum,← Finset.mul_sum,old,← Finset.mul_sum,a] at bill
  exact bill

end
end Core.UnarySlack
