import Core.RotationBudget

/-!
# Rigidity from a single completed unary radial evaluation

At every fixed interior radius there is one optimal branch before
the joint test. Specifying a consistent list of required active labels
also has a unique optimizer. The translator never leaves this input.
-/
namespace Core.OriginMaximum

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullSchedule
open Core.StoredInput Core.EarlierSelf Core.EchoTest Core.SourceTime
open Core.RotationBudget Core.WholeSource Core.PrimePowerSubdivision Core.PhaseLock
open Finset Filter Topology
noncomputable section
open scoped Classical

def beam (w : ℕ → Prop) (r : ℝ) (s : ℕ) : ℝ :=
  if 2 ≤ s ∧ w s then r^s else 0

def unaryRead (y : Branch) (r : ℝ) : ℝ := ∑' s, beam (hits y) r s

theorem turns (w : ℕ → Prop) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Summable (beam w r) := by
  apply Summable.of_nonneg_of_le _ _ (summable_geometric_of_lt_one pos.le cut)
  · intro i;unfold beam;split <;> positivity
  · intro i;unfold beam;split
    · exact le_rfl
    · exact pow_nonneg pos.le _

theorem history (y : Branch) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    Tendsto (fee (hits y) r) atTop (𝓝 (unaryRead y r)) := by
  unfold fee unaryRead
  simpa only [lamps,sum_filter,beam] using (turns (hits y) r pos cut).hasSum.tendsto_sum_nat

theorem frame (y : Branch) (w : ℕ → Prop) (word : writes y w) (r : ℝ) (N : ℕ) :
    fee (hits y) r N = fee w r N := by
  apply congrArg (fun S : Finset ℕ => ∑ s ∈ S, r^s)
  ext s
  simp only [lamps,mem_filter]
  exact and_congr_right fun _ => and_congr_right fun hi => word s hi

theorem constrained (A : ℕ → Prop) (pay : disjointMarks A)
    (y : Branch) (row : aligned y) (keep : carries y A)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead y r ≤ unaryRead (source (fill A)) r := by
  refine le_of_tendsto_of_tendsto (history y _ pos cut) (history _ _ pos cut) ?_
  filter_upwards with N
  rw [frame _ _ (installedWord _ pay).2.1]
  exact ceilingAt y row A keep _ pos cut N

theorem strictBill (A : ℕ → Prop) (pay : disjointMarks A)
    (y : Branch) (row : aligned y) (keep : carries y A)
    (q : ℕ) (ok : 2 ≤ q) (good : fill A q) (lost : ¬ hits y q)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead y r + (1-r)*r^q ≤ unaryRead (source (fill A)) r := by
  refine le_of_tendsto_of_tendsto ((history y _ pos cut).add_const _)
    (history _ _ pos cut) ?_
  filter_upwards [eventually_gt_atTop q] with N h
  rw [frame _ _ (installedWord _ pay).2.1]
  exact reduced y row A keep q ok good lost _ pos cut N h

theorem extClocks (x y : Branch) (same : ∀ M > 0, x.val M = y.val M) : x=y := by
  have eq : x.val = y.val := by
    funext M
    cases M with
    | zero => exact x.zero.trans y.zero.symm
    | succ j => exact same _ (Nat.succ_pos _)
  cases x
  cases y
  congr

/-- No two origins can share this optimum. Every prime component has
a forward receipt committing its value at every refinement. -/
theorem fullCalibration (A : ℕ → Prop) (pay : disjointMarks A)
    (y : Branch) (row : aligned y) (keep : carries y A)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead (source (fill A)) r ≤ unaryRead y r ↔ y = source (fill A) := by
  constructor
  · intro optimal
    have all (q : ℕ) (ok : 2 ≤ q) (good : fill A q) : hits y q := by
      by_contra lost
      have debt := (strictBill _ pay y row keep _ ok good lost _ pos cut).trans optimal
      exact (lt_add_of_pos_right _ (mul_pos (sub_pos.mpr cut) (pow_pos pos _))).not_ge debt
    apply extClocks
    intro M posM
    apply fromPowers _ _ M posM
    intro p hp _ j
    have own : ∃ s ≥ 2, fill A s ∧ p ∣ s := by
      by_cases claim : freeAt A p
      · exact ⟨p,hp.two_le,Or.inr ⟨hp,claim⟩,dvd_refl _⟩
      unfold freeAt at claim
      push Not at claim
      obtain ⟨s,size,on,div⟩ := claim
      exact ⟨s,size,Or.inl on,div⟩
    obtain ⟨s,old,lit,div⟩ := own
    cases j with
    | zero =>
      rw [pow_zero,Nat.lt_one_iff.mp (y.lt _ (by decide)),
        Nat.lt_one_iff.mp ((source (fill A)).lt _ (by decide))]
    | succ j =>
      have contact : p ∣ y.val p+s := by rw [row _ hp,Nat.zero_add];exact div
      have name := readSelf _ hp contact (all s old lit) j
      have receipt := docket (fill A) p (j+1) hp
      rw [owns _ (allowed _ pay) p s old lit hp div] at receipt
      have eq := Nat.ModEq.add_right_cancel' s (name.trans receipt.symm)
      unfold Nat.ModEq at eq
      rwa [Nat.mod_eq_of_lt (y.lt _ (pow_pos hp.pos _)),
        Nat.mod_eq_of_lt ((source (fill A)).lt _ (pow_pos hp.pos _))] at eq
  · rintro rfl;exact le_rfl

theorem standard : aligned (ofNat 0) := fun p hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod]

theorem greatest (y : Branch) (row : aligned y) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead y r ≤ unaryRead (ofNat 0) r ∧
      (unaryRead y r = unaryRead (ofNat 0) r ↔ y = ofNat 0) := by
  let A : ℕ → Prop := fun _ => False
  have allow : disjointMarks A := fun _ _ h => False.elim h
  have none (x) : carries x A := fun _ _ h => False.elim h
  have same : source (fill A) = ofNat 0 := by
    apply extClocks
    have g := (pure _ (zeroDigit (fill A))).mpr fun p hp =>
      ((installedWord _ allow).2.2 _ hp).mpr fun _ _ dead _ => False.elim dead
    exact fun M pos => (g _ pos).trans (ofNat_val _ _ pos).symm
  have peak := constrained _ allow y row (none y) r pos cut
  have equality := fullCalibration _ allow y row (none y) _ pos cut
  rw [same] at peak equality
  exact ⟨peak,⟨fun eq => equality.mp eq.ge,fun h => by rw [h]⟩⟩

end
end Core.OriginMaximum
