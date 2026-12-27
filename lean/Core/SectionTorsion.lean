import Core.PhaseDebt

/-!
# Angular orders before and after sectioning

Lift first. On integral primitives an actual carried row has physical
label q. A dyadic section retains an outer residue a and an inner power
t with q = a + M*t. A positive Hasse order of that inner power has
different arithmetic from the same order at q.
-/

namespace Core.SectionTorsion

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Finset

noncomputable section

/-- Angular reading at one origin, pooled across all branches.
At depth zero this is the physical Hasse order. At positive depth
the order is requested on the carried inner variable. -/
def weight (k j n : ℕ) := ((n+2)/2^k).choose j

def test (f : Stream) (s : ℕ) (w : ℕ → ℕ) : ℕ :=
  ∑ n ∈ range s, (s+1).factorial/(n+2) * (w n * charge f n)

/-- Universal weights and one scalar. The first three rows may not
obey the large-row calibration, hence explicit payment for them. -/
theorem scalar (f : Stream) (s : ℕ) (w : ℕ → ℕ)
    (replay : ∀ i ≤ 2, i+2 ∣ w i * charge f i) :
    (s+1).factorial ∣ test f s w ↔
      ∀ n < s, 2 < n → witness f n → n+2 ∣ w n := by
  constructor
  · intro all n inside late live
    have p : (n+2).Prime := by
      have on := (physical f n late).mp live
      by_contra dark
      simp [speaker,dark] at on
    let R := ((range s).erase n).filter (fun i ↦ ¬n+2 ∣ i+2)
    let C := ∏ i ∈ R, (i+2)
    have bare : ¬n+2 ∣ C := by
      have free : ∀ T : Finset ℕ, (∀ i ∈ T, ¬n+2 ∣ i+2) → ¬n+2 ∣ ∏ i ∈ T, (i+2) := by
        intro T
        induction T using Finset.induction_on with
        | empty => simp [p.not_dvd_one]
        | @insert i S away ih =>
          intro clear
          rw [prod_insert away,p.dvd_mul]
          exact not_or.mpr ⟨clear i (mem_insert_self _ _),
            ih (fun j hj ↦ clear j (mem_insert_of_mem hj))⟩
      exact free R (fun _ h ↦ (mem_filter.mp h).2)
    have old : ∀ i ∈ (range s).erase n, i+2 ∣ C * (w i * charge f i) := by
      intro i hi
      by_cases locked : n+2 ∣ i+2
      · have diff := (mem_erase.mp hi).1
        have tall := Nat.le_of_dvd (by omega : 0 < i+2) locked
        have off : ¬Nat.Prime (i+2) := by
          intro h
          have := (Nat.prime_dvd_prime_iff_eq p h).mp locked
          omega
        have free : i+2 ∣ charge f i := by
          by_contra bad
          have row := (physical f i (by omega)).mp bad
          simp [speaker,off] at row
        exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_right free _) _
      · exact dvd_mul_of_dvd_left (Finset.dvd_prod_of_mem (fun i ↦ i+2)
          (mem_filter.mpr ⟨hi,locked⟩ : i ∈ R)) _
    have keep := dvd_mul_of_dvd_right all C
    rw [test,Finset.mul_sum,← Finset.add_sum_erase _
      (fun i ↦ C*((s+1).factorial/(i+2)*(w i*charge f i))) (mem_range.mpr inside)] at keep
    have replayed : (s+1).factorial ∣ ∑ i ∈ (range s).erase n,
        C*((s+1).factorial/(i+2)*(w i*charge f i)) := by
      apply Finset.dvd_sum
      intro i hi
      have before := mem_range.mp (mem_erase.mp hi).2
      have fit : i+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
      obtain ⟨t,eq⟩ := old i hi
      rw [mul_left_comm,eq,← mul_assoc,Nat.div_mul_cancel fit]
      exact dvd_mul_right _ _
    have localized := (Nat.dvd_add_left replayed).mp keep
    let W := (s+1).factorial/(n+2)
    have fit : n+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
    have fact : W * (n+2) = (s+1).factorial := Nat.div_mul_cancel fit
    have positive : 0 < W := by
      have good := Nat.factorial_pos (s+1)
      rw [← fact] at good
      exact Nat.pos_of_mul_pos_right good
    have main : n+2 ∣ C * (w n * charge f n) := by
      apply Nat.dvd_of_mul_dvd_mul_left positive
      rw [fact,mul_left_comm]
      exact localized
    exact (p.dvd_mul.mp ((p.dvd_mul.mp main).resolve_left bare)).resolve_right live
  · intro law
    apply Finset.dvd_sum
    intro i hi
    have bound := mem_range.mp hi
    have row : i+2 ∣ w i * charge f i := by
      by_cases early : i ≤ 2
      · exact replay i early
      by_cases lit : witness f i
      · exact dvd_mul_of_dvd_left (law i bound (by omega) lit) _
      · exact dvd_mul_of_dvd_right (not_not.mp lit) _
    obtain ⟨z,eq⟩ := row
    have fit : i+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
    rw [eq,← mul_assoc,Nat.div_mul_cancel fit]
    exact dvd_mul_right _ _

theorem chart_law (x : Branch) (k j i : ℕ) :
    weight k i (place x k + 2^k*j) = (j+carry x k).choose i := by
  unfold weight carry
  rw [show place x k + 2^k*j + 2 = place x k + 2 + 2^k*j by omega,
    Nat.add_mul_div_left _ _ (by positivity : 0 < 2^k),Nat.add_comm]

theorem proper_frame (f : Stream) (k i n : ℕ) (depth : 0 < k)
    (late : 2 < n) (on : witness f n) :
    (¬n+2 ∣ weight k i n) ↔ 2^k*i ≤ n+2 := by
  have prime : (n+2).Prime := by
    have lit := (physical f n late).mp on
    by_contra dark
    simp [speaker,dark] at lit
  have upper : (n+2)/2^k < n+2 := Nat.div_lt_self (by omega) (by
    have := Nat.lt_two_pow_self (n:=k)
    omega)
  rw [weight,mul_comm,← Nat.le_div_iff_mul_le (by positivity : 0 < 2^k)]
  by_cases below : i ≤ (n+2)/2^k
  · have full : n+2 ∣ ((n+2)/2^k).choose i *
        (i.factorial * ((n+2)/2^k-i).factorial) → False := by
      rw [← mul_assoc,Nat.choose_mul_factorial_mul_factorial below]
      intro bad
      have tail := bad.trans (Nat.factorial_dvd_factorial (by omega : (n+2)/2^k ≤ n+1))
      have head : f n = 1 := by
        by_contra no
        exact on (by simp [charge,no])
      exact on (by simpa [charge,head] using tail)
    exact iff_of_true (fun hit ↦ full (dvd_mul_of_dvd_left hit _)) below
  · simp [below,Nat.choose_eq_zero_of_lt (by omega : (n+2)/2^k < i)]

/-- A fixed local Hasse order becomes a tail window. The moving cutoff
is charged to the relative input index, never to half-period drift. -/
theorem one_bank (f : Stream) (s k i : ℕ) (depth : 0 < k) :
    (¬(s+1).factorial ∣ test f s (fun n ↦ 24 * weight k i n)) ↔
      ∃ n < s, 2 < n ∧ 2^k*i ≤ n+2 ∧ witness f n := by
  have initial : ∀ n ≤ 2, n+2 ∣ 24 * weight k i n * charge f n := by
    intro n past
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
      (by interval_cases n <;> decide : n+2 ∣ 24) _) _
  rw [scalar _ _ _ initial]
  push Not
  constructor
  · rintro ⟨n,fit,late,hit,visible⟩
    have bare : ¬n+2 ∣ weight k i n :=
      fun cut ↦ visible (dvd_mul_of_dvd_right cut _)
    exact ⟨n,fit,late,(proper_frame f k i n depth late hit).mp bare,hit⟩
  · rintro ⟨n,inside,late,band,on⟩
    have prime : (n+2).Prime := by
      have tiny := (physical f n late).mp on
      by_contra dark
      simp [speaker,dark] at tiny
    have cannot : ¬ n+2 ∣ 24 := by
      rw [show (24:ℕ)=2*2*2*3 by decide,prime.dvd_mul,prime.dvd_mul,prime.dvd_mul]
      simp [Nat.not_dvd_of_pos_of_lt (by omega : 0 < 2) (by omega : 2 < n+2),
        Nat.not_dvd_of_pos_of_lt (by omega : 0 < 3) (by omega : 3 < n+2)]
    exact ⟨n,inside,late,on,fun loss ↦ (proper_frame f k i n depth late on).mpr band
      ((prime.dvd_mul.mp loss).resolve_left cannot)⟩

/-- The top *physical* moment and the pooled first derivative after
proper subdivision have exactly the same eventual escape condition.
There is no prescribed stage interval between nonintegral banks. -/
def awake (f : Stream) : Prop :=
    ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
      out f (2^k) j = 4 ∧ detector f (2^k) j = 4

def bank (f : Stream) (s k i : ℕ) :=
  test f s (fun n ↦ 24 * weight k i n)

/-- The section depth can be chosen after both cutoffs. Even the order
may move with depth provided it is fixed before asking for a larger launch. -/
theorem moving_order (i : ℕ → ℕ) (growing : ∀ k, 0 < i k) :
    awake speaker ↔ ∀ k : ℕ, 0 < k → ∀ D : ℕ, ∃ d > D,
      ¬(2^d+1).factorial ∣ bank speaker (2^d) k (i k) := by
  rw [awake,one_future_port,survives]
  constructor
  · intro many k start D
    obtain ⟨n,past,live⟩ := many (2^k*i k+3)
    let d := n + D + 2
    have tall : d < 2^d := Nat.lt_two_pow_self
    refine ⟨d,by unfold d;omega,(one_bank speaker _ _ _ start).mpr ?_⟩
    exact ⟨n,by unfold d at *;omega,by omega,by omega,(physical speaker _ (by omega)).mpr live⟩
  · intro later B
    obtain ⟨d,_,fire⟩ := later (B+2) (by omega) 0
    obtain ⟨n,_,late,hit,on⟩ := (one_bank _ _ _ _ (by omega : 0 < B+2)).mp fire
    have growth := Nat.lt_two_pow_self (n:=B+2)
    have os := Nat.le_mul_of_pos_right (2^(B+2)) (growing (B+2))
    exact ⟨n,by omega,(physical _ _ late).mp on⟩

theorem silent_bank (s k i : ℕ) (depth : 0 < k) :
    (s+1).factorial ∣ bank shadow s k i := by
  by_contra hit
  obtain ⟨n,_,late,_,row⟩ := (one_bank _ _ _ _ depth).mp hit
  exact row (silent_lift n late)

/-- Force a valuation obstruction at an angular order picked before
the firing. There is no upper bit in the operator being averaged. -/
theorem same_row (x : Branch) (k i j : ℕ) (depth : 0 < k)
    (late : 2 < place x k + 2^k*j) :
    (¬ place x k + 2^k*j + 2 ∣
       weight k i (place x k + 2^k*j) * charge speaker (place x k + 2^k*j)) ↔
     i ≤ j + carry x k ∧
       sectionAt x k speaker j * sectionAt (advance x 2) k speaker (j + carry x k) ≠ 0 := by
  rw [←section_read _ _ _ late]
  let n := place x k + 2^k*j
  by_cases live : witness speaker n
  · have p : (n+2).Prime := by
      have on := (physical speaker n late).mp live
      by_contra off
      simp [speaker,off] at on
    have t : (n+2)/2^k = j+carry x k := by
      unfold n carry
      rw [show place x k + 2^k*j + 2 = place x k + 2 + 2^k*j by omega,
        Nat.add_mul_div_left _ _ (by positivity : 0 < 2^k),Nat.add_comm]
    change (¬ n+2 ∣ weight k i n * charge speaker n) ↔ i ≤ j+carry x k ∧ witness speaker n
    rw [p.dvd_mul,not_or,proper_frame _ _ _ _ depth late live,
      mul_comm,← Nat.le_div_iff_mul_le (by positivity : 0 < 2^k),t]
    rfl
  · have clear : n+2 ∣ charge speaker n := not_not.mp live
    exact iff_of_false (not_not.mpr (dvd_mul_of_dvd_right clear _)) (fun both ↦ live both.2)

/-- At a lit physical row the first relative differentiator reads
the *complement* of the law annihilating the global first angle.
The response lasts until the upper label fits entirely in the prefix. -/
theorem angular_asymmetry (f : Stream) (n k : ℕ) (late : 2 < n)
    (lit : witness f n) (depth : 0 < k) :
    n+2 ∣ charge f n * (n+2).choose 1 ∧
      ((¬n+2 ∣ weight k 1 n) ↔ 2^k ≤ n+2) := by
  refine ⟨?_,by simpa using proper_frame f k 1 n depth late lit⟩
  exact dvd_mul_of_dvd_right (by simp) _

/-- The comparison with the mixed channel is conditioned only on the
late carried observation. At the receiver, dyadic descent tests every
future support threshold, without needing one preassigned live phase. -/
theorem first_at_origin :
    (∀ k : ℕ, 0 < k → ∃ d : ℕ, ¬ (2^d+1).factorial ∣ bank speaker (2^d) k 1) ↔
      ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
        out speaker (2^k) j = 4 ∧ detector speaker (2^k) j = 4 := by
  change _ ↔ awake speaker
  rw [moving_order (fun _ ↦ 1) (fun _ ↦ by decide)]
  constructor
  · intro visit k pos D
    obtain ⟨d,prev⟩ := visit k pos
    obtain ⟨n,_,late,large,live⟩ := (one_bank _ _ _ _ pos).mp prev
    let future := n+D+1
    have edge : future < 2^future := Nat.lt_two_pow_self
    exact ⟨future,by unfold future;omega,(one_bank _ _ _ _ pos).mpr
      ⟨n,by unfold future at *;omega,late,large,live⟩⟩
  · intro later k pos
    obtain ⟨d,_,response⟩ := later k pos 0
    exact ⟨d,response⟩

theorem no_replay (f : Stream) (B s k i : ℕ) (depth : 0 < k) (order : B+2 < 2^k*i)
    (hit : ¬ (s+1).factorial ∣ bank f s k i) :
    ∃ n > B, n < s ∧ f n * speaker (n+2) ≠ 0 := by
  obtain ⟨n,within,late,high,on⟩ := (one_bank _ _ _ _ depth).mp hit
  exact ⟨n,by omega,within,(physical _ _ late).mp on⟩

/-- Check both sorts of wrong physical re-registration at genuine
input labels. At 71 the upper branch crosses and its local index is
composite. At 43 it stays in the original level and its local index is
prime. Neither local index supplies a new physical conductor. -/
theorem seam_pair :
    71 % 8 = 7 ∧ (71%8+2)/8 = 1 ∧ (71+2)/8 = 9 ∧ ¬ Nat.Prime 9 ∧
    witness speaker 71 ∧
    43 % 8 = 3 ∧ (43%8+2)/8 = 0 ∧ (43+2)/8 = 5 ∧ Nat.Prime 5 ∧
    ¬witness speaker 43 := by
  rw [physical _ _ (by decide : 2 < 71),physical _ _ (by decide : 2 < 43)]
  decide

end
end Core.SectionTorsion
