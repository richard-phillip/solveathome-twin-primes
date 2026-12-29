import Core.RecurringAlias

/-!
# A prefix comparison for strictly discounted unary rotation

Do the comparison on the entire input y before inspecting a turn
through its second sample. The same comparison applies after requiring
specified source labels to remain lit. The finite comparison has no
correction term from either end of the prefix.
-/
namespace Core.RotationBudget

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullSchedule
open Core.StoredInput Core.EarlierSelf
open Finset
noncomputable section
open scoped Classical

def carries (y : Branch) (A : ℕ → Prop) : Prop :=
  ∀ s ≥ 2, A s → hits y s

def lamps (w : ℕ → Prop) (N : ℕ) : Finset ℕ :=
  (range N).filter fun s => 2 ≤ s ∧ w s

def fee (w : ℕ → Prop) (r : ℝ) (N : ℕ) := ∑ s ∈ lamps w N, r^s

/-- Every unrequired active label spends an earlier free ordinary
prime impulse, or pays its own prime time. -/
def ticket (A : ℕ → Prop) (s : ℕ) := if A s then s else s.minFac

theorem spends (y : Branch) (align : aligned y) (A : ℕ → Prop) (force : carries y A)
    (s : ℕ) (ok : 2 ≤ s) (lit : hits y s) :
    2 ≤ ticket A s ∧ ticket A s ≤ s ∧ ticket A s ∣ s ∧ fill A (ticket A s) := by
  by_cases stay : A s
  · rw [ticket,if_pos stay]
    exact ⟨ok,le_rfl,dvd_refl _,Or.inl stay⟩
  rw [ticket,if_neg stay]
  have hp := Nat.minFac_prime (by omega : s≠1)
  have d := Nat.minFac_dvd s
  refine ⟨hp.two_le,Nat.le_of_dvd (by omega) d,d,Or.inr ⟨hp,?_⟩⟩
  intro m enough on div
  have e := necessary y align _ (show writes y (hits y) from fun _ _ => Iff.rfl)
    s ok lit m enough (force m enough on) _ hp d div
  exact stay (e.symm ▸ on)

theorem exclusive (y : Branch) (align : aligned y) (A : ℕ → Prop) (force : carries y A)
    (N : ℕ) : Set.InjOn (ticket A) (↑(lamps (hits y) N) : Set ℕ) := by
  intro a ha b hb eq
  obtain ⟨_,old,lit⟩ := mem_filter.mp ha
  obtain ⟨_,big,paid⟩ := mem_filter.mp hb
  have l := spends _ align A force _ old lit
  have r := spends _ align A force _ big paid
  obtain ⟨q,hq,div⟩ := Nat.exists_prime_and_dvd
    (show ticket A a ≠ 1 from by have := l.1;omega)
  have both := div.trans l.2.2.1
  rw [eq] at div
  exact necessary y align _ (show writes y (hits y) from fun _ _ => Iff.rfl)
    a old lit b big paid q hq both (div.trans r.2.2.1)

theorem noOverdraw (y : Branch) (align : aligned y) (A : ℕ → Prop) (force : carries y A)
    (N : ℕ) (f g : ℕ → ℝ) (credit : ∀ j, 0 ≤ g j)
    (charge : ∀ s ≥ 2, hits y s → f s ≤ g (ticket A s)) :
    ∑ s ∈ lamps (hits y) N, f s ≤ ∑ s ∈ lamps (fill A) N, g s := by
  have contained : (lamps (hits y) N).image (ticket A) ⊆ lamps (fill A) N := by
    intro j hj
    obtain ⟨s,hs,rfl⟩ := mem_image.mp hj
    obtain ⟨hi,ok,lit⟩ := mem_filter.mp hs
    have bill := spends _ align _ force s ok lit
    exact mem_filter.mpr ⟨mem_range.mpr (lt_of_le_of_lt bill.2.1 (mem_range.mp hi)),
      bill.1,bill.2.2.2⟩
  refine le_trans ?_ (sum_le_sum_of_subset_of_nonneg contained (fun i _ _ => credit i))
  rw [sum_image (exclusive y align A force N)]
  exact sum_le_sum fun s h => charge s (mem_filter.mp h).2.1 (mem_filter.mp h).2.2

theorem ceilingAt (y : Branch) (align : aligned y) (A : ℕ → Prop) (force : carries y A)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) (N : ℕ) :
    fee (hits y) r N ≤ fee (fill A) r N := by
  apply noOverdraw y align A force N _ _ (fun _ => by positivity)
  intro s ok lit
  exact pow_le_pow_of_le_one pos.le cut.le (spends y align A force s ok lit).2.1

/-- A missing allowed label costs strictly, even if a later subdivision
uses that prime class again. Keep the gap when taking the radial sum. -/
theorem reduced (y : Branch) (align : aligned y) (A : ℕ → Prop) (force : carries y A)
    (q : ℕ) (ok : 2 ≤ q) (good : fill A q) (lost : ¬ hits y q)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) (N : ℕ) (seen : q<N) :
    fee (hits y) r N + (1-r)*r^q ≤ fee (fill A) r N := by
  let g := fun j : ℕ => if j=q then r^(j+1) else r^j
  have debit (s : ℕ) (large : 2 ≤ s) (lit : hits y s) : r^s ≤ g (ticket A s) := by
    have small := (spends _ align _ force s large lit).2.1
    unfold g
    split
    · next e =>
        have diff : s ≠ q := fun eq => lost (eq ▸ lit)
        exact pow_le_pow_of_le_one pos.le cut.le (by omega)
    · exact pow_le_pow_of_le_one pos.le cut.le small
  have bound := noOverdraw y align A force N (fun i => r^i) g
    (fun i => by unfold g;split <;> positivity) debit
  have attends : q ∈ lamps (fill A) N := mem_filter.mpr ⟨mem_range.mpr seen,ok,good⟩
  have part : (∑ s ∈ lamps (fill A) N, g s) =
      fee (fill A) r N - (1-r)*r^q := by
    rw [← add_sum_erase _ _ attends,fee,← add_sum_erase _ _ attends]
    have agree : ∑ j ∈ (lamps (fill A) N).erase q, g j =
        ∑ j ∈ (lamps (fill A) N).erase q, r^j :=
      sum_congr rfl fun _ h => if_neg (mem_erase.mp h).1
    rw [agree,show g q=r^(q+1) by simp [g],pow_succ]
    ring
  exact le_sub_iff_add_le.mp (bound.trans_eq part)

end
end Core.RotationBudget
