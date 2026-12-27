import Core.CommonMinor
import Mathlib.NumberTheory.Wilson

/-!
# An integral primitive at the physical label

Feed one word through the old +2 turn over the integers. The weights
are unary. They come before either taking a residue or asking for a
primitive. Their late-row denominator is the transported physical label.
No test of the upper input occurs in the definition of the weights.
-/

namespace Core.PhaseDebt

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor
open Finset

noncomputable section

private lemma two_factors {b u v : ℕ} (left : 0 < u) (right : 0 < v)
    (lo : u < b) (hi : v < b) (different : u ≠ v) :
    u*v ∣ (b-1).factorial := by
  rw [← Finset.prod_Ico_id_eq_factorial, Nat.sub_add_cancel (by omega : 1 ≤ b)]
  have sub : ({u,v} : Finset ℕ) ⊆ Ico 1 b := by
    intro i hit
    simp only [Finset.mem_insert,Finset.mem_singleton] at hit
    rcases hit with rfl|rfl <;> rw [Finset.mem_Ico] <;> omega
  simpa [different] using Finset.prod_dvd_prod_of_subset {u,v} (Ico 1 b) (fun i ↦ i) sub

/-- The square case needs two distinct factors. The exceptional order
four is outside the tail. -/
theorem composite_charge (m : ℕ) (late : 4 < m) (dark : ¬m.Prime) :
    m ∣ (m-1).factorial := by
  obtain ⟨u,du,low,high⟩ := Nat.exists_dvd_of_not_prime2 (by omega : 1 < m) dark
  obtain ⟨v,eq⟩ := du
  have two : 1 < v := by
    by_contra! small
    interval_cases v <;> simp_all
  have less : v < m := by
    rw [eq]
    simpa only [one_mul] using Nat.mul_lt_mul_of_pos_right low (by omega : 0 < v)
  by_cases same : u = v
  · subst v
    have big : 3 ≤ u := by
      by_contra! tiny
      have h : u = 2 := by omega
      subst u
      omega
    have fit : u*2 < m := by
      rw [eq]
      exact Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
    have mult : m ∣ u * (u*2) := by rw [← mul_assoc,← eq]; exact dvd_mul_right _ _
    exact mult.trans (two_factors (by omega) (by omega) high fit (by omega))
  · exact eq.dvd.trans (two_factors (by omega) (by omega) high less same)

/-- This integral launch uses only the old word. The coefficient of
U^(n+1) dU carries the charge below and its primitive is at U^(n+2).
The shift is physical. It does not use the row number of a section. -/
def charge (f : Stream) (n : ℕ) : ℕ :=
  if f n = 1 then (n+1).factorial else 0

def witness (f : Stream) (n : ℕ) : Prop := ¬ n+2 ∣ charge f n

theorem physical (f : Stream) (n : ℕ) (late : 2 < n) :
    witness f n ↔ f n * speaker (n+2) ≠ 0 := by
  unfold witness charge
  by_cases on : f n = 1
  · rw [if_pos on,on,one_mul]
    by_cases p : Nat.Prime (n+2)
    · have val := (Nat.prime_iff_fac_equiv_neg_one (by omega : n+2 ≠ 1)).mp p
      rw [show n+2-1=n+1 by omega] at val
      haveI : NeZero (n+2) := ⟨by omega⟩
      haveI : Fact (Nat.Prime (n+2)) := ⟨p⟩
      rw [← ZMod.natCast_eq_zero_iff,val]
      simp [speaker,p]
    · have silent := composite_charge (n+2) (by omega) p
      rw [show n+2-1=n+1 by omega] at silent
      simp [silent,speaker,p]
  · have zero : f n = 0 := ((by decide : ∀ z : Bit, z = 0 ∨ z = 1) _).resolve_right on
    simp [zero]

/-- Use the carried upper branch. The local label j restarts neither
the factorial nor the denominator. -/
theorem section_read (x : Branch) (k j : ℕ) (late : 2 < place x k + 2^k*j) :
    witness speaker (place x k + 2^k*j) ↔
      sectionAt x k speaker j *
        sectionAt (advance x 2) k speaker (j + carry x k) ≠ 0 := by
  rw [physical _ _ late]
  exact (show sectionAt x k (couple speaker) j ≠ 0 ↔ _ by rw [transport]; rfl)

theorem silent_lift (n : ℕ) (late : 2 < n) : n+2 ∣ charge shadow n := by
  by_contra miss
  have on : shadow n * speaker (n+2) ≠ 0 := (physical shadow n late).mp miss
  apply on
  exact (by decide : ∀ a b : Bit, a * (1-b) * b = 0) (speaker n) (speaker (n+2))

/-- Exactness past replay with one integer clearing every remaining
denominator. No sign, magnitude or frequency assumption on the ports. -/
def integralTail (f : Stream) : Prop :=
  ∃ D : ℕ, 0 < D ∧ ∀ n : ℕ, n+2 ∣ D * charge f n

def constantTop (f : Stream) (s : ℕ) : ℚ :=
  ∑ i ∈ range s, (charge f i : ℚ) / (i+2 : ℕ)

theorem fresh_denominator (f : Stream) (n D : ℕ) (late : 2 < n) (pos : 0 < D)
    (past : D < n+2) (live : witness f n) : ¬ n+2 ∣ D * charge f n := by
  have on := (physical f n late).mp live
  have prime : Nat.Prime (n+2) := by
    by_contra off
    simp [speaker,off] at on
  intro divides
  exact live ((prime.dvd_mul.mp divides).resolve_left (Nat.not_dvd_of_pos_of_lt pos past))

/-- An exact test at a single angular origin. The factorial carrier
allows consolidation before reducing modulo one. -/
def pooled (f : Stream) (s : ℕ) : ℕ :=
  ∑ n ∈ range s, (s+1).factorial / (n+2) * charge f n

theorem flat_sum (f : Stream) (s : ℕ) :
    (pooled f s : ℚ) = ((s+1).factorial : ℚ) * constantTop f s := by
  rw [pooled,constantTop,Nat.cast_sum,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i hi
  have lo := Finset.mem_range.mp hi
  have incl : i+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
  rw [Nat.cast_mul,Nat.cast_div incl (by positivity)]
  ring

theorem flatten (f : Stream) (s D : ℕ) (all : ∀ n < s, n+2 ∣ D * charge f n) :
    (s+1).factorial ∣ D * pooled f s := by
  rw [pooled,Finset.mul_sum]
  apply Finset.dvd_sum
  intro n hn
  have inside := Finset.mem_range.mp hn
  have divides : n+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
  obtain ⟨z,reprice⟩ := all n inside
  rw [mul_left_comm,reprice,← mul_assoc,Nat.div_mul_cancel divides]
  exact dvd_mul_right _ _

theorem single_origin_rejects (f : Stream) (n D : ℕ) (late : 2 < n) (pos : 0 < D)
    (past : D < n+2) (live : witness f n) :
    ¬ (n+2).factorial ∣ D * pooled f (n+1) := by
  intro bound
  have no := fresh_denominator f n D late pos past live
  let q := n+2
  have prime : q.Prime := by
    have on := (physical f _ late).mp live
    by_contra off
    simp [q] at off
    simp [speaker,off] at on
  have base : q ∣ D * pooled f (n+1) := (Nat.dvd_factorial prime.pos le_rfl).trans bound
  have diff : pooled f (n+1) = q * pooled f n + (n+1).factorial * charge f n := by
    unfold pooled
    rw [sum_range_succ,mul_sum]
    congr 1
    · apply sum_congr rfl
      intro i hi
      have on := mem_range.mp hi
      have divides : i+2 ∣ (n+1).factorial := Nat.dvd_factorial (by omega) (by omega)
      rw [Nat.factorial_succ (n+1),Nat.mul_div_assoc _ divides,mul_assoc]
    · rw [Nat.factorial_succ (n+1),Nat.mul_div_cancel_left _ (by omega)]
  rw [diff,mul_add,mul_left_comm D q,mul_left_comm D (n+1).factorial] at base
  have only := (Nat.dvd_add_right (dvd_mul_right q _)).mp base
  have nofac : ¬q ∣ (n+1).factorial := by
    have lit := (physical f n late).mp live
    have one : f n = 1 := ((by decide : ∀ x : Bit, x = 1 ∨ x = 0) _).resolve_right
      (fun z ↦ lit (by simp [z]))
    simpa [q,witness,charge,one] using live
  exact no ((prime.dvd_mul.mp only).resolve_left nofac)

/-- If the coefficient at n has a new prime, no larger truncation on the
same launch can remove it, even when the carrier has extra copies of q. -/
theorem no_cancellation (f : Stream) (n D s : ℕ) (late : 2 < n) (pos : 0 < D)
    (past : D < n+2) (live : witness f n) (inFrame : n < s) :
    ¬ (s+1).factorial ∣ D * pooled f s := by
  intro all
  have prime : Nat.Prime (n+2) := by
    have on := (physical f n late).mp live
    by_contra off
    simp [speaker,off] at on
  let R := ((range s).erase n).filter (fun i ↦ ¬ n+2 ∣ i+2)
  let C := ∏ i ∈ R, (i+2)
  have bare : ¬ n+2 ∣ C := by
    have one : ∀ T : Finset ℕ, (∀ i ∈ T, ¬n+2 ∣ i+2) → ¬n+2 ∣ ∏ i ∈ T, (i+2) := by
      intro T
      induction T using Finset.induction_on with
      | empty => simp [prime.not_dvd_one]
      | @insert i S away ih =>
        intro clear
        rw [prod_insert away,prime.dvd_mul]
        exact not_or.mpr ⟨clear i (mem_insert_self _ _),
          ih (fun j hj ↦ clear j (mem_insert_of_mem hj))⟩
    exact one R (fun _ h ↦ (mem_filter.mp h).2)
  have old : ∀ i ∈ (range s).erase n, i+2 ∣ C * charge f i := by
    intro i hi
    by_cases locked : n+2 ∣ i+2
    · have diff := (Finset.mem_erase.mp hi).1
      have tall := Nat.le_of_dvd (by omega : 0 < i+2) locked
      have off : ¬ Nat.Prime (i+2) := by
        intro h
        have := (Nat.prime_dvd_prime_iff_eq prime h).mp locked
        omega
      have offload := composite_charge (i+2) (by omega) off
      rw [show i+2-1=i+1 by omega] at offload
      unfold charge
      split
      · exact dvd_mul_of_dvd_right offload _
      · simp
    · exact dvd_mul_of_dvd_left (Finset.dvd_prod_of_mem (fun t ↦ t+2)
        (mem_filter.mpr ⟨hi,locked⟩ : i ∈ R)) _
  have keep : (s+1).factorial ∣ C * (D * pooled f s) := dvd_mul_of_dvd_right all _
  rw [pooled,Finset.mul_sum,Finset.mul_sum,← Finset.add_sum_erase _
    (fun i ↦ C*(D*((s+1).factorial/(i+2)*charge f i))) (mem_range.mpr inFrame)] at keep
  have replay : (s+1).factorial ∣ ∑ i ∈ (range s).erase n,
      C * (D * ((s+1).factorial/(i+2)*charge f i)) := by
    apply Finset.dvd_sum
    intro i hi
    have before := mem_range.mp (mem_erase.mp hi).2
    have oldFit : i+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
    obtain ⟨t,eq⟩ := old i hi
    rw [show C * (D * ((s+1).factorial/(i+2)*charge f i)) =
          (s+1).factorial/(i+2)*(C*charge f i)*D by ring,eq,← mul_assoc,Nat.div_mul_cancel oldFit]
    exact dvd_mul_of_dvd_left (dvd_mul_right _ _) _
  have localize := (Nat.dvd_add_left replay).mp keep
  let W := (s+1).factorial/(n+2)
  have fit : n+2 ∣ (s+1).factorial := Nat.dvd_factorial (by omega) (by omega)
  have fact : W * (n+2) = (s+1).factorial := Nat.div_mul_cancel fit
  have positive : 0 < W := by
    have good := Nat.factorial_pos (s+1)
    rw [← fact] at good
    exact Nat.pos_of_mul_pos_right good
  have main : n+2 ∣ C * (D * charge f n) := by
    apply Nat.dvd_of_mul_dvd_mul_left positive
    rw [fact,show W*(C*(D*charge f n)) = C*(D*(W*charge f n)) by ring]
    exact localize
  exact fresh_denominator f n D late pos past live ((prime.dvd_mul.mp main).resolve_left bare)
/-- There is a single angular obstruction. All the intermediate Hasse
orders of a physical row are integral after the internal turn. -/
theorem sparse_angles (f : Stream) (n i : ℕ) (late : 2 < n) (pos : 0 < i) :
    (¬n+2 ∣ charge f n * (n+2).choose i) ↔ witness f n ∧ i = n+2 := by
  by_cases hit : n+2 ∣ charge f n
  · simp [witness,hit,dvd_mul_of_dvd_left hit]
  have prime : Nat.Prime (n+2) := by
    have on := (physical f n late).mp hit
    by_contra off
    simp [speaker,off] at on
  rcases lt_trichotomy i (n+2) with low|eq|high
  · have hidden : n+2 ∣ (n+2).choose i := by
      have cut : i = i-1+1 := by omega
      have divided : n+2 ∣ ((n+2).choose i) * i := by
        conv_rhs => rw [cut, ← Nat.add_one_mul_choose_eq (n+1) (i-1)]
        exact dvd_mul_right _ _
      exact (prime.dvd_mul.mp divided).resolve_right (Nat.not_dvd_of_pos_of_lt pos low)
    simp [low.ne,dvd_mul_of_dvd_right hidden (charge f n)]
  · simp [eq,witness,hit]
  · simp [high.ne',Nat.choose_eq_zero_of_lt high]

theorem dyadic_origin :
    (∃ D : ℕ, 0 < D ∧ ∀ k : ℕ, (2^k+1).factorial ∣ D * pooled speaker (2^k)) ↔
    integralTail speaker := by
  constructor
  · rintro ⟨D,pos,bound⟩
    refine ⟨(D+4).factorial,Nat.factorial_pos _,?_⟩
    intro n
    by_cases early : n+2 ≤ D+4
    · exact dvd_mul_of_dvd_left (Nat.dvd_factorial (by omega) early) _
    have silent : n+2 ∣ charge speaker n := by
      by_contra live
      exact no_cancellation speaker n D (2^n) (by omega) pos (by omega) live Nat.lt_two_pow_self (bound n)
    exact dvd_mul_of_dvd_right silent _
  · rintro ⟨D,pos,all⟩
    exact ⟨D,pos,fun k ↦ flatten speaker _ D (fun n _ ↦ all n)⟩

theorem debt_escape :
    ¬integralTail speaker ↔
    ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
        out speaker (2^k) j = 4 ∧ detector speaker (2^k) j = 4 := by
  rw [one_future_port,survives]
  constructor
  · intro no B
    by_contra! late
    apply no
    refine ⟨(B+4).factorial,Nat.factorial_pos _,?_⟩
    intro n
    by_cases small : n ≤ B+2
    · exact dvd_mul_of_dvd_left (Nat.dvd_factorial (by omega) (by omega)) _
    · have quiet := late n (by omega)
      have enough : n+2 ∣ charge speaker n := by
        by_contra miss
        exact (physical speaker n (by omega)).mp miss quiet
      exact dvd_mul_of_dvd_right enough _
  · intro unbounded cert
    obtain ⟨D,positive,clears⟩ := cert
    obtain ⟨n,late,on⟩ := unbounded (D+2)
    have debt := (physical speaker n (by omega)).mpr on
    exact fresh_denominator speaker n D (by omega) positive (by omega) debt (clears n)

/-- The single integral pulse is enough if its global denominator
cannot be bounded. The statement allows every fixed launch to expire. -/
theorem phase_test :
    (∀ D : ℕ, 0 < D → ∃ k : ℕ, ¬(2^k+1).factorial ∣ D * pooled speaker (2^k)) ↔
    ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
        out speaker (2^k) j = 4 ∧ detector speaker (2^k) j = 4 := by
  rw [← debt_escape,← dyadic_origin]
  push Not
  rfl

theorem shadow_clears : integralTail shadow := by
  refine ⟨24,by decide,fun n ↦ ?_⟩
  by_cases past : 2 < n
  · exact dvd_mul_of_dvd_right (silent_lift n past) _
  · have init : n+2 ∣ 24 := by interval_cases n <;> decide
    exact dvd_mul_of_dvd_left init _

end
end Core.PhaseDebt
