import Core.ReturnCarry

/-!
# Transport the offset through repeated angular decimation

Rows are the coefficients of an angular polynomial after translating its
root a second time. We first work on an arbitrary stream of rows. The
certificate on the actual response is obtained from one guarded rotor
contraction. The carry depends only on the retained direction and scale.
-/

namespace Core.PhaseSlice

open Polynomial Core.OffsetJet Core.JetAngle Core.RootRing Core.BranchReceiver
open Core.ForwardPhase Core.TurningPort Core.AngularBranch Core.PhaseContact

noncomputable section

abbrev Stream := ℕ → Bit

def ahead (h : ℕ) (f : Stream) : Stream := fun n ↦ f (n+h)

def couple (f : Stream) : Stream := f * ahead 2 f

def cut (r M : ℕ) (f : Stream) : Stream := fun j ↦ f (r + M*j)

def place (x : Branch) (k : ℕ) := x.val (2 ^ k)

def sectionAt (x : Branch) (k : ℕ) (f : Stream) : Stream :=
  cut (place x k) (2 ^ k) f

def carry (x : Branch) (k : ℕ) := (place x k + 2) / 2 ^ k

/-- Transport in the ring of section rows. The old +2 becomes a
possible single step after the first decimation. -/
theorem transport (x : Branch) (k : ℕ) (f : Stream) :
    sectionAt x k (couple f) =
      sectionAt x k f * ahead (carry x k) (sectionAt (advance x 2) k f) := by
  have turn : place (advance x 2) k = (place x k + 2) % 2 ^ k := by
    simp [place,advance]
  ext j
  simp only [couple,sectionAt,cut,Pi.mul_apply,ahead,turn,carry]
  have eq := Nat.mod_add_div (place x k + 2) (2 ^ k)
  rw [mul_add,add_comm (2 ^ k * j),← add_assoc,eq]
  ring_nf

theorem carry_small (x : Branch) {k : ℕ} (positive : 0 < k) :
    carry x k ≤ 1 := by
  have room : place x k < 2 ^ k := x.lt _ (by positivity)
  have wide := Nat.pow_le_pow_right (show 0 < 2 by decide) positive
  rw [carry, ← Nat.lt_succ_iff, Nat.div_lt_iff_lt_mul (by positivity)]
  omega

/-- The rows come from a common finite jet when queried. The height
is allowed to exceed the requested row by an arbitrary amount. -/
theorem from_jet (x : Branch) (k j : ℕ) (f : Stream)
    (a : f 0 = 0) (b : f 1 = 0) {d : ℕ} (start : 0 < d)
    (room : place x k + 2 ^ k*j + 2 < 2 ^ d) :
    sectionAt x k (couple f) j =
      (unroll (response f d)).coeff (place x k + 2 ^ k*j) := by
  have swap : unroll (response f d) = listen f d := by
    rw [translated]
    exact twice _
  rw [swap,digit f a b start,if_pos room]
  rfl

theorem first_child (x : Branch) (k l : ℕ) (le : k ≤ l) :
    place x l % 2 ^ k = place x k :=
  x.reduce _ _ (by positivity) (by positivity) (pow_dvd_pow 2 le)

/-- Regrouping does not restart either arm or discard the carry. -/
theorem compose (x : Branch) (k h : ℕ) (f : Stream) :
    sectionAt x (k+h) f =
      cut (place x (k+h) / 2 ^ k) (2 ^ h) (sectionAt x k f) := by
  have eq := Nat.mod_add_div (place x (k+h)) (2 ^ k)
  rw [first_child x k _ (by omega)] at eq
  ext j
  simp only [sectionAt,cut,mul_add,← add_assoc,eq,pow_add,mul_assoc]

/-- A reading after the old word is a row with positive remaining
index. We strip the constant only for the support comparison. -/
def tail (x : Branch) (k : ℕ) (f : Stream) : Set ℕ :=
  {j | 0 < j ∧ sectionAt x k f j ≠ 0}

theorem pick (x : Branch) (k : ℕ) (f : Stream) :
    (tail x k f).Nonempty ↔
      ∃ n, 2 ^ k ≤ n ∧ n % 2 ^ k = place x k ∧ f n ≠ 0 := by
  have lt : place x k < 2 ^ k := x.lt _ (by positivity)
  constructor
  · rintro ⟨j,pos,live⟩
    refine ⟨place x k + 2 ^ k*j, ?_, ?_,live⟩
    · exact (Nat.le_mul_of_pos_right _ pos).trans (Nat.le_add_left _ _)
    · rw [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt lt]
  · rintro ⟨n,late,held,live⟩
    refine ⟨n / 2 ^ k, Nat.div_pos late (by positivity),?_⟩
    change f (place x k + 2 ^ k * (n / 2 ^ k)) ≠ 0
    rwa [← held, Nat.mod_add_div]

theorem on_source (n : ℕ) :
    couple speaker n ≠ 0 ↔ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  simp [couple,speaker,ahead,and_comm]

/-- A putative one-sided inclusion can be attacked using the first
positive reading alone. Successive residual rows get the same block
prepended. Their original labels then have geometric increments. -/
theorem no_feed {f : Stream} (filter : ∀ n, f n ≠ 0 → Nat.Prime n) (no_two : f 2 = 0)
    (x : Branch) {k h : ℕ} (more : 0 < h) (seed : (tail x k f).Nonempty) :
    ¬ tail x k f ⊆ tail x (k+h) f := by
  obtain ⟨j,pos,live⟩ := seed
  let a := place x (k+h) / 2 ^ k
  let b := 2 ^ h
  let q := 2 ^ k
  let r := place x k
  let t : ℕ → ℕ := Nat.rec j (fun _ i ↦ a + b*i)
  have init : t 0 = j := rfl
  have step (n : ℕ) : t (n+1) = a + b*t n := rfl
  have big : 1 < b := one_lt_pow₀ (by decide) more.ne'
  let D := q * ((a + b*j) - j)
  have gained : j < b*j := by simpa using Nat.mul_lt_mul_of_pos_right big pos
  have gap : j < a+b*j := gained.trans_le (Nat.le_add_left _ _)
  have grow : 0 < D := Nat.mul_pos (by unfold q; positivity) (Nat.sub_pos_of_lt gap)
  let u := fun i ↦ r + q*t i
  have inc (n : ℕ) : t (n+1) = t n + ((a+b*j)-j)*b^n := by
    induction n with
    | zero =>
      rw [step 0,init,pow_zero,mul_one,Nat.add_sub_of_le gap.le]
    | succ n ih =>
      calc
        t (n+1+1) = a + b * t (n+1) := step (n+1)
        _ = a + b * (t n + ((a+b*j)-j)*b^n) := by rw [ih]
        _ = t (n+1) + ((a+b*j)-j)*b^(n+1) := by rw [step,pow_succ]; ring
  have recur (n : ℕ) : u (n+1) = u n + D*b^n := by
    simp only [u,inc n,D]
    ring
  intro copied
  have allRows (n : ℕ) : t n ∈ tail x k f := by
    induction n with
    | zero => exact ⟨pos,live⟩
    | succ n ih =>
      have deep := (copied ih).2
      rw [compose x k h f] at deep
      exact ⟨Nat.add_pos_right a (Nat.mul_pos (Nat.zero_lt_of_lt big) ih.1), deep⟩
  have prime (n : ℕ) : Nat.Prime (u n) := filter _ (allRows n).2
  have odd : ¬ u 0 ∣ b := by
    intro dvd
    have two := (prime 0).dvd_of_dvd_pow (show u 0 ∣ 2 ^ h from dvd)
    have eq := (Nat.prime_dvd_prime_iff_eq (prime 0) Nat.prime_two).mp two
    have also : f (u 0) ≠ 0 := (allRows 0).2
    exact also ((congrArg f eq).trans no_two)
  obtain ⟨n,_,_,_,dark⟩ := Core.CommonClock.repeated_block (prime 0) odd grow u rfl recur
  exact dark (prime n)

/-- A section cannot be fed intact into a later one. A single
positive residual row in the parent suffices to force a loss, even
if the child is measured only by support. -/
theorem loss (x : Branch) {k h : ℕ} (more : 0 < h) :
    (tail x k (couple speaker)).Nonempty ↔
    ∃ j, j ∈ tail x k (couple speaker) ∧ j ∉ tail x (k+h) (couple speaker) := by
  constructor
  · intro seed
    have dark : couple speaker 2 = 0 := by
      exact not_ne_iff.mp (fun live ↦ (by decide : ¬ Nat.Prime 4) ((on_source 2).mp live).2)
    have broken := no_feed (fun i ok ↦ ((on_source i).mp ok).1) dark x more seed
    exact Set.not_subset.mp broken
  · rintro ⟨j,held,_⟩
    exact ⟨j,held⟩

/-- Along one direction a whole bank of residual row sets may be
replaced by the test that no two stages have the same state. -/
theorem no_repetition (x : Branch) :
    Function.Injective (fun k ↦ tail x k (couple speaker)) ↔
    ∀ k, (tail x k (couple speaker)).Nonempty := by
  constructor
  · intro inj k
    by_contra silent
    apply Nat.ne_of_lt (Nat.lt_succ_self k)
    apply inj
    apply Set.eq_empty_iff_forall_notMem.mpr (fun j mem ↦ silent ⟨j,mem⟩) |>.trans
    symm
    apply Set.eq_empty_iff_forall_notMem.mpr
    intro j mem
    apply silent
    have row := mem.2
    rw [compose x k 1 _] at row
    exact ⟨_,Nat.add_pos_right _ (Nat.mul_pos (by positivity : 0 < 2 ^ 1) mem.1),row⟩
  · intro awake
    have split (i j : ℕ) (lt : i < j) :
        tail x i (couple speaker) ≠ tail x j (couple speaker) := by
      obtain ⟨n,old,absent⟩ := (loss x (k := i) (h := j-i) (by omega)).mp (awake i)
      rw [Nat.add_sub_of_le lt.le] at absent
      intro same
      exact absent (same ▸ old)
    intro i j eq
    rcases lt_trichotomy i j with lt | same | gt
    · exact (split i j lt eq).elim
    · exact same
    · exact (split j i gt eq.symm).elim

/-- A single output with infinitely many distinct residual states.
Only one illumination is queried for each nonempty state, with no
cutoff in its launch time. Existence of this trace is open. -/
theorem unique_trace :
    (∃ x : Branch, Function.Injective (fun k ↦ tail x k (couple speaker))) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,distinct⟩ B
    obtain ⟨n,large,_,signal⟩ := (pick x B _).mp ((no_repetition x).mp distinct B)
    exact ⟨n,(Nat.lt_pow_self (by decide : 1 < 2)).trans_le large,(on_source n).mp signal⟩
  · intro late
    obtain ⟨x,touch,clean⟩ := one_contact.mpr late
    refine ⟨x,(no_repetition x).mpr fun k ↦ (pick x k _).mpr ?_⟩
    obtain ⟨n,past,hit,angle⟩ := later_at_angle touch clean (2 ^ k) (2 ^ k) (by positivity)
    exact ⟨n,past.le,angle,(on_source n).mpr (certified hit)⟩

/-- Agreement of two finite readouts need not persist. If the parent
has one seed, a *single* sufficiently high angular response exposes
a nonconstant row present at the parent and lost at the deeper view. -/
theorem finite_difference (x : Branch) {k h : ℕ} (more : 0 < h)
    (seed : (tail x k (couple speaker)).Nonempty) :
    ∃ d j : ℕ, 0 < d ∧ 0 < j ∧ place x (k+h) + 2 ^ (k+h) * j + 2 < 2 ^ d ∧
      (unroll (response speaker d)).coeff (place x k + 2 ^ k * j) ≠ 0 ∧
      (unroll (response speaker d)).coeff (place x (k+h) + 2 ^ (k+h) * j) = 0 := by
  obtain ⟨j,left,right⟩ := (loss x more).mp seed
  let d := place x (k+h) + 2 ^ (k+h)*j + 2
  have room : place x (k+h) + 2 ^ (k+h)*j + 2 < 2 ^ d := Nat.lt_pow_self (by decide)
  have smaller : place x k ≤ place x (k+h) :=
    (first_child x k _ (by omega)).symm.le.trans (Nat.mod_le _ _)
  have size := Nat.mul_le_mul_right j (Nat.pow_le_pow_right (by decide : 0 < 2) (Nat.le_add_right k h))
  have earlier : place x k + 2 ^ k*j + 2 < 2 ^ d := lt_of_le_of_lt (by omega) room
  have start : 0 < d := by unfold d; omega
  have low : speaker 0 = 0 := by unfold speaker; decide
  have next : speaker 1 = 0 := by unfold speaker; decide
  refine ⟨d,j,start,left.1,room,?_,?_⟩
  · rw [← from_jet _ _ _ _ low next start earlier]
    exact left.2
  · rw [← from_jet _ _ _ _ low next start room]
    exact not_ne_iff.mp (fun live ↦ right ⟨left.1,live⟩)

end
end Core.PhaseSlice
