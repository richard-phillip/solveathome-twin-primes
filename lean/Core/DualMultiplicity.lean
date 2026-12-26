import Core.RotorInput
import Mathlib.Data.Nat.Pairing

/-!
# One point in the dual supplies infinitely many disjoint readouts

A branch alone does not assign a value to a general word. Given a
single multiplicative observer above the branch with the two bits
specified, split a sequence of simultaneous returns into independent
subsequences. Every new observer keeps that exact same branch and that
same pair of bits. A separate completed mask distinguishes each one.
The simultaneous positive input remains an open hypothesis.
-/

namespace Core.DualMultiplicity

open Filter Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.ForwardPhase
open Core.PhaseFibre Core.RotorInput

noncomputable section

/-- Build a strictly advancing response sequence, then interleave it
using the two natural coordinates only on the request indices. -/
theorem partition_visits (x : Branch) {a b : Bit} (point : reads x a b) :
    ∃ n : ℕ → ℕ → ℕ, (∀ i j, j < n i j) ∧ (∀ i, StrictMono (n i)) ∧
      (∀ i j t u, n i j = n t u → i = t ∧ j = u) ∧
      (∀ i j, speaker (n i j) = a ∧ speaker (n i j+2) = b) ∧
      (∀ M, 0 < M → ∀ i j, M ≤ j → n i j % M = x.val M) := by
  have supply := (reading_iff x _ _).mp point
  choose next past active using (fun i B ↦ supply i.factorial (Nat.factorial_pos i) B)
  let t : ℕ → ℕ := Nat.rec (next 0 0) (fun i v ↦ next (i+1) v)
  have step (i : ℕ) : t i < t (i+1) := past _ _
  have rise : StrictMono t := strictMono_nat_of_lt_succ step
  have fresh (k : ℕ) : k < t k := by
    induction k with
    | zero => exact past _ _
    | succ k ih => have later := step k; omega
  have clean (i : ℕ) : t i % i.factorial = x.val i.factorial ∧
      speaker (t i) = a ∧ speaker (t i+2) = b := by
    cases i with
    | zero => exact active 0 0
    | succ i => exact active (i+1) (t i)
  refine ⟨fun i j ↦ t (Nat.pair i j),?_,?_,?_,?_,?_⟩
  · exact fun i j ↦ (Nat.right_le_pair i j).trans_lt (fresh _)
  · intro i
    apply rise.comp
    intro a b less
    exact Nat.pair_lt_pair_right i less
  · intro i j l u same
    exact Nat.pair_eq_pair.mp (rise.injective same)
  · intro i j
    exact (clean _).2
  · intro M pos i j late
    have dvd := Nat.dvd_factorial pos (late.trans (Nat.right_le_pair i j))
    have agree := x.reduce M (Nat.pair i j).factorial pos (Nat.factorial_pos _) dvd
    rw [← (clean _).1,Nat.mod_mod_of_dvd _ dvd] at agree
    exact agree

/-- The readout indexed i sees a label invisible to all other
readouts in this family. All values are evaluated on the same source. -/
theorem one_gives_many (x : Branch) {a b : Bit} (point : reads x a b) :
    ∃ χ : ℕ → Observer, Function.Injective χ ∧
      (∀ i, over x (χ i) ∧ χ i (value lower) = a ∧
        χ i (forward 2 (value lower)) = b) ∧
      ∃ e : ℕ → RingAtInfinity,
        (∀ i, χ i (e i) = 1) ∧
        (∀ i j, i ≠ j → e i * e j = 0) ∧
        (∀ i M, 0 < M → e i * gate x M = e i) ∧
        (∀ i, e i * value lower = e i * value (fun _ ↦ a) ∧
          e i * forward 2 (value lower) = e i * value (fun _ ↦ b)) := by
  classical
  obtain ⟨t,past,increasing,unique,both,angle⟩ := partition_visits x point
  choose χ law using fun i ↦ character (t i) (past i)
  let f : ℕ → Stream := fun i n ↦ if ∃ l, t i l = n then 1 else 0
  let e := fun i ↦ value (f i)
  have active (i : ℕ) : χ i (e i) = 1 :=
    law i _ _ (Eventually.of_forall fun j ↦ if_pos ⟨j,rfl⟩)
  have separate (i j : ℕ) (diff : i ≠ j) : e i * e j = 0 := by
    change value (f i * f j) = value 0
    refine (equal _ _).mpr ⟨0,fun n _ ↦ ?_⟩
    simp only [Pi.mul_apply,Pi.zero_apply,f]
    split_ifs
    · next first last =>
      obtain ⟨l,low⟩ := first
      obtain ⟨u,high⟩ := last
      exact (diff (unique i l j u (low.trans high.symm)).1).elim
    all_goals simp
  have mark (i : ℕ) (g : Stream) (c : Bit) (B : ℕ)
      (fixed : ∀ j ≥ B, g (t i j) = c) :
      e i * value g = e i * value (fun _ ↦ c) := by
    change value (f i * g) = value (f i * (fun _ ↦ c))
    refine (equal _ _).mpr ⟨t i B + 1,fun n late ↦ ?_⟩
    simp only [Pi.mul_apply,f]
    split
    · next yes =>
      obtain ⟨j,rfl⟩ := yes
      have lt : B < j := by
        by_contra! small
        have monotone := (increasing i).monotone small
        omega
      rw [fixed j lt.le]
    · simp
  refine ⟨χ,?_,?_,e,active,separate,?_,?_⟩
  · intro i j same
    by_contra diff
    have zero := congrArg (χ i) (separate i j diff)
    rw [map_mul,active,one_mul,same,active,map_zero] at zero
    exact one_ne_zero zero
  · intro i
    rw [lower_value]
    refine ⟨fun M positive ↦ ?_,law i _ _ (Eventually.of_forall (fun j ↦ (both i j).1)),
      law i (ahead 2 speaker) _ (Eventually.of_forall (fun j ↦ (both i j).2))⟩
    exact law i _ _ ((eventually_ge_atTop M).mono (fun j late ↦ if_pos (angle M positive i j late)))
  · intro i M positive
    have result := mark i (fun n ↦ if n%M = x.val M then 1 else 0) 1 M
      (fun j late ↦ if_pos (angle M positive i j late))
    change e i * gate x M = e i * 1 at result
    exact result.trans (mul_one _)
  · intro i
    rw [lower_value]
    exact ⟨mark i speaker a 0 (fun j _ ↦ (both i j).1),
      mark i (ahead 2 speaker) b 0 (fun j _ ↦ (both i j).2)⟩

/-- The two exclusive controls and silence are all genuinely rich
fibres. These distinguished points already act on the actual rotor
tapes. Their product readings are silent. -/
theorem three_families (x : Branch) (allowed : admissible x)
    (a b : Bit) (apart : a * b = 0) :
    ∃ χ : ℕ → Observer, Function.Injective χ ∧
      ∀ i, over x (χ i) ∧ χ i (value lower) = a ∧
        χ i (forward 2 (value lower)) = b ∧ χ i (value jointAt) = 0 := by
  have chosen : reads x a b := by
    obtain ⟨dark,left,right⟩ := three x allowed
    have bits : ∀ t : Bit, t=0 ∨ t=1 := by decide
    rcases bits a with rfl|rfl <;> rcases bits b with rfl|rfl
    · exact dark
    · exact right
    · exact left
    · exact (one_ne_zero ((one_mul _).symm.trans apart)).elim
  obtain ⟨χ,distinct,states,_⟩ := one_gives_many x chosen
  refine ⟨χ,distinct,fun i ↦ ?_⟩
  obtain ⟨fixed,lo,hi⟩ := states i
  exact ⟨fixed,lo,hi,by rw [wired,map_mul,lo,hi,apart]⟩

/-- One positive point above x supplies a countable collection of
different positive points above x. Each cut of the source is retained
by the whole family past finite replay, and each member's own mask
is orthogonal to all the other masks. Existence is still open. -/
theorem same_angle (x : Branch) :
    reads x 1 1 ↔ ∃ χ : ℕ → Observer, Function.Injective χ ∧
      (∀ i, over x (χ i) ∧ χ i (value jointAt) = 1) ∧
      ∃ e : ℕ → RingAtInfinity,
        (∀ i, χ i (e i) = 1 ∧ e i ≠ 0 ∧ e i * value jointAt = e i) ∧
        (∀ i j, i ≠ j → e i * e j = 0) ∧
        (∀ i M, 0 < M → e i * gate x M = e i) := by
  constructor
  · intro seed
    obtain ⟨χ,distinct,arm,e,entry,separate,stable,pass⟩ := one_gives_many x seed
    refine ⟨χ,distinct,fun i ↦ ⟨(arm i).1,?_⟩,e,fun i ↦ ⟨entry i,?_,?_⟩,separate,stable⟩
    · rw [wired,map_mul,(arm i).2.1,(arm i).2.2,one_mul]
    · intro hush
      have once := entry i
      rw [hush,map_zero] at once
      exact zero_ne_one once
    · obtain ⟨left,right⟩ := pass i
      change e i * value lower = e i * 1 at left
      change e i * forward 2 (value lower) = e i * 1 at right
      rw [wired,← mul_assoc,left,mul_one,right,mul_one]
  · rintro ⟨χ,_,arm,_⟩
    have hit := (arm 0).2
    rw [wired,map_mul,lower_value] at hit
    have both : ∀ a b : Bit, a*b=1 → a=1 ∧ b=1 := by decide
    exact ⟨χ 0,(arm 0).1,both _ _ hit⟩

/-- The common reading is equivalent to one fresh response to any
phase and launch request at that fixed direction. Intermediate
launches are unconstrained. This uses the actual one-word output. -/
theorem one_later (x : Branch) :
    reads x 1 1 ↔ ∀ M : ℕ, 0 < M → ∀ B D : ℕ, ∃ n : ℕ,
      B < n ∧ D < launchAt n ∧ n % M = x.val M ∧ jointAt n ≠ 0 := by
  rw [reading_iff]
  constructor
  · intro reply M pos B D
    obtain ⟨n,late,held,low,high⟩ := reply M pos (max B (2^(D+1)+6))
    have mark := (max_lt_iff.mp late).1
    have upper := (max_lt_iff.mp late).2
    have large : 6 ≤ n := (Nat.le_add_left _ _).trans upper.le
    have deep : D < launchAt n := by
      by_contra! early
      have cap := Nat.pow_le_pow_right (by decide : 0 < 2)
        (show launchAt n + 1 ≤ D+1 by omega)
      have highBit : n-2 < 2 ^ (launchAt n+1) :=
        Nat.lt_pow_succ_log_self (by decide) _
      omega
    refine ⟨n,mark,deep,held,?_⟩
    rw [single_origin n large,lower_calibration n large,lower_calibration _ (by omega),
      low,high,one_mul]
    exact one_ne_zero
  · intro reply M pos B
    obtain ⟨n,late,_,held,on⟩ := reply M pos (B+6) 0
    rw [single_origin n (by omega),lower_calibration _ (by omega),
      lower_calibration _ (by omega),mul_ne_zero_iff] at on
    have bit : ∀ z : Bit, z ≠ 0 → z = 1 := by decide
    exact ⟨n,by omega,held,bit _ on.1,bit _ on.2⟩

end
end Core.DualMultiplicity
