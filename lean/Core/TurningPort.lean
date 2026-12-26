import Core.AngularPilot

/-!
# Exact transport of the entire angular receiver under a common turn

An individual detector can fail to commute with the lag. At the port
the angular value and the direction travel together. The continuing
and departing parts then commute exactly with a common turn at every
depth, including across a carry. The upper port has no second seed.
-/

namespace Core.TurningPort

open Polynomial Core.OffsetJet Core.RootRing Core.AngularBranch
open Core.BranchReceiver Core.ForwardPhase Core.PhaseContact

noncomputable section

/-- A matching initial segment describes the angular cylinder around
the coherent reading, including at depth zero. -/
theorem cylinder (x : Branch) (m k : ℕ) :
    (∀ i < k, pulse m i = reading x i) ↔ m % 2 ^ k = x.val (2 ^ k) := by
  constructor
  · intro held
    have exactWord : m ≡ x.val (2 ^ k) [MOD 2 ^ k] :=
      word_iff.mp fun i hi ↦ (held i hi).trans
        (match_reading x (Nat.mod_eq_of_lt (x.lt _ (by positivity))) i hi).symm
    change m % 2 ^ k = x.val (2 ^ k) % 2 ^ k at exactWord
    rwa [Nat.mod_eq_of_lt (x.lt _ (by positivity))] at exactWord
  · intro same i hi
    exact match_reading x same i hi

theorem follows (x : Branch) (m k d : ℕ) :
    (∀ i < k, pulse (m+d) i = reading (advance x d) i) ↔
    (∀ i < k, pulse m i = reading x i) := by
  rw [cylinder,cylinder,advance]
  change (m + d) % 2 ^ k = (if 2 ^ k = 0 then 0 else (x.val (2 ^ k)+d) % 2 ^ k) ↔ _
  rw [if_neg (by positivity)]
  have step : m + d ≡ x.val (2 ^ k) + d [MOD 2 ^ k] ↔ m ≡ x.val (2 ^ k) [MOD 2 ^ k] :=
    ⟨Nat.ModEq.add_right_cancel' d, fun h ↦ h.add_right d⟩
  simpa only [Nat.ModEq,Nat.mod_eq_of_lt (x.lt (2 ^ k) (by positivity))] using step

/-- Passing the parent and missing the following subdivision is
covariant even when the shift flips higher angular digits. -/
theorem splits (x : Branch) (m k d : ℕ) :
    ((∀ i < k, pulse (m+d) i = reading (advance x d) i) ∧
      pulse (m+d) k ≠ reading (advance x d) k) ↔
    ((∀ i < k, pulse m i = reading x i) ∧ pulse m k ≠ reading x k) := by
  have turn (a : ℕ) (y : Branch) :
      ((∀ i < k, pulse a i = reading y i) ∧ pulse a k ≠ reading y k) ↔
      ((∀ i < k, pulse a i = reading y i) ∧ ¬ ∀ i < k+1, pulse a i = reading y i) := by
    refine and_congr_right fun pre ↦ ⟨fun diff same ↦ diff (same k (by omega)),?_⟩
    intro missed done
    apply missed
    intro i hi
    rcases lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
    · exact pre _ lt
    · exact done
  rw [turn,turn m x,follows,follows]

private theorem by_atom {a b : Tape} (test : ∀ i, (unroll a).coeff i ≠ 0 ↔
    (unroll b).coeff i ≠ 0) : a = b := by
  have words : unroll a = unroll b := by
    ext i
    have compare : ∀ q r : Bit, (q ≠ 0 ↔ r ≠ 0) → q = r := by decide
    exact compare _ _ (test i)
  rw [← twice a,← twice b,words]

private theorem slide_value (d : ℕ) (w : Tape) :
    unroll (tag 2 d * w) = X ^ d * unroll w := by
  rw [unroll,mul_comp]
  exact congrArg (· * unroll w) (unroll_power d)

theorem along_shift (x : Branch) (d k : ℕ) (w : Tape) :
    along (reading (advance x d)) k (tag 2 d * w) =
      tag 2 d * along (reading x) k w := by
  apply by_atom
  intro i
  rw [along_reading, slide_value,slide_value,coeff_X_pow_mul',coeff_X_pow_mul']
  split
  · next fit =>
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le fit
    rw [Nat.add_sub_cancel_left, Nat.add_comm d m, follows, along_reading]
  · simp

theorem side_shift (x : Branch) (d k : ℕ) (w : Tape) :
    side (reading (advance x d)) k (tag 2 d * w) =
      tag 2 d * side (reading x) k w := by
  apply by_atom
  intro i
  rw [side_reading,slide_value,slide_value,coeff_X_pow_mul',coeff_X_pow_mul']
  split
  · next fit =>
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le fit
    rw [Nat.add_sub_cancel_left, Nat.add_comm d m, splits, side_reading]
  · simp

/-- The upper aperture is a method of the same lower launch.
The returned value is an exact polynomial, not merely its support. -/
theorem lag_once (x : Branch) (d k : ℕ) :
    side (reading (advance x 2)) k (rotor Bit ^ 2 * launched d) =
      rotor Bit ^ 2 * side (reading x) k (launched d) := side_shift x 2 k _

/-- A source clock can be restored before or after the receiver.
No comparison of uncalibrated packet offsets across launches is required. -/
theorem restore (x : Branch) (d k : ℕ) :
    side (reading (advance x (2 ^ d))) k (launched d) =
      tag 2 (2 ^ d) * side (reading x) k (Core.PhaseJet.packet d) :=
  side_shift x (2 ^ d) k _

/-- A live departing child restricted to the same origin survives
the paired observation. Resolution costs exactly two angular orders. -/
theorem combined (x : Branch) (k : ℕ) (w : Tape) :
    let a := side (reading x) k w
    let b := side (reading (advance x 2)) k (rotor Bit ^ 2 * w)
    (a + b = X ^ 2 * a) ∧ (a + b ≠ 0 ↔ a ≠ 0) := by
  dsimp only
  have law : side (reading (advance x 2)) k (rotor Bit ^ 2 * w) =
      rotor Bit ^ 2 * side (reading x) k w := side_shift x 2 k w
  have cancel : ∀ a : Tape, a + a = 0 := by
    intro a
    rw [← two_mul,← Nat.cast_ofNat (R := Tape) (n := 2),CharP.cast_eq_zero _ 2,zero_mul]
  rw [law, offset,← add_assoc, cancel,zero_add, mul_ne_zero_iff_left
    (pow_ne_zero 2 X_ne_zero)]
  exact ⟨rfl,Iff.rfl⟩

/-- Receiver on one lagged word. The branch and order belong to
the instrument. The data argument supplies both readouts. -/
def listenAt (x : Branch) (k : ℕ) (w : Tape) : Tape :=
  side (reading x) k w + side (reading (advance x 2)) k (rotor Bit ^ 2 * w)

theorem one_read (x : Branch) (k : ℕ) (w : Tape) :
    listenAt x k w = X ^ 2 * side (reading x) k w := (combined x k w).1

theorem live_read (x : Branch) (k : ℕ) (w : Tape) :
    listenAt x k w ≠ 0 ↔ side (reading x) k w ≠ 0 := (combined x k w).2

/-- Exact output equality includes any carries at the origin and
the subsequent +2 turn. -/
theorem commute (x : Branch) (k d : ℕ) (w : Tape) :
    listenAt (advance x d) k (tag 2 d * w) = tag 2 d * listenAt x k w := by
  rw [one_read, side_shift, one_read, mul_left_comm]

theorem identity_at_launch (x : Branch) (d k : ℕ) :
    listenAt (advance x (2 ^ d)) k (launched d) =
      tag 2 (2 ^ d) * listenAt x k (Core.PhaseJet.packet d) :=
  commute x k (2 ^ d) _

/-- The test may therefore be installed on the mixed paired arm
alone. There is still only one input launch, shared at both ports. -/
def departs (x : Branch) : Prop :=
  ∀ B : ℕ, ∃ k d : ℕ, B < k ∧ 2 ≤ d ∧
    listenAt x k (launched d) ≠ 0

theorem paired_direction :
    (∃ x : Branch, departs x) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · rintro ⟨x,go⟩
    apply receive_one.mp
    refine ⟨reading x, ?_⟩
    intro B
    obtain ⟨k,d,late,ok,response⟩ := go B
    exact ⟨k,d,late,ok,(live_read x k _).mp response⟩
  · intro later
    obtain ⟨x,shared,clear⟩ := one_contact.mpr later
    have active := path_to_packet (limit_turns shared clear)
    refine ⟨x,?_⟩
    intro B
    obtain ⟨k,d,late,ok,response⟩ := active B
    exact ⟨k,d,late,ok,(live_read x k _).mpr response⟩

/-- At most one true exit for an individual angular atom along a
fixed branch. Its equality at ever finer clocks is a different datum. -/
theorem once (x : Branch) {m i j : ℕ}
    (left : (∀ a < i, pulse m a = reading x a) ∧ pulse m i ≠ reading x i)
    (right : (∀ a < j, pulse m a = reading x a) ∧ pulse m j ≠ reading x j) : i = j := by
  rcases lt_trichotomy i j with lt | eq | gt
  · exact (left.2 (right.1 i lt)).elim
  · exact eq
  · exact (right.2 (left.1 j gt)).elim

private theorem quiet (x : Branch) (S : Finset ℕ) :
    ∃ B : ℕ, ∀ i > B, ∀ n ∈ S, (∀ a < i, pulse n a = reading x a) → pulse n i = reading x i := by
  classical
  induction S using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert n S _ ih =>
    obtain ⟨B,off⟩ := ih
    by_cases same : ∀ i, pulse n i = reading x i
    · refine ⟨B,?_⟩
      intro i hi t mem held
      rcases Finset.mem_insert.mp mem with rfl | old
      · exact same _
      · exact off i hi t old held
    push Not at same
    obtain ⟨j,diff⟩ := same
    refine ⟨max j B,?_⟩
    intro i hi t mem held
    rcases Finset.mem_insert.mp mem with rfl | old
    · exact (diff (held j (by omega))).elim
    · exact off i (by omega) t old held

/-- No angular unit can resurrect a departing word of a fixed source
after its last disagreement. This uses finite polynomial support. -/
theorem spent (x : Branch) (w : Tape) :
    ∃ B : ℕ, ∀ i > B, listenAt x i w = 0 := by
  obtain ⟨B,old⟩ := quiet x (unroll w).support
  refine ⟨B,fun i late ↦ ?_⟩
  by_contra active
  obtain ⟨n,read,held,apart⟩ := (side_live _ _ _).mp ((live_read _ _ _).mp active)
  exact apart (old i late n (Polynomial.mem_support_iff.mpr read) held)

/-- One future nonzero departure per request forces the responding
origin itself to move, for this very branch. -/
theorem later_launch {x : Branch} (fresh : departs x) (cut subdivision : ℕ) :
    ∃ i d : ℕ, subdivision < i ∧ 2 ≤ d ∧ cut < d ∧ listenAt x i (launched d) ≠ 0 := by
  choose limit extinguish using (fun d ↦ spent x (launched d))
  let top := (Finset.range (cut + 1)).sup limit
  obtain ⟨i,d,late,start,active⟩ := fresh (max top subdivision)
  refine ⟨i,d,by omega,start,?_,active⟩
  by_contra! early
  have bound : limit d ≤ top := Finset.le_sup (f := limit) (Finset.mem_range.mpr (by omega))
  exact active (extinguish d i (by omega))

/-- A response is exactly located on the receiver without picking a
preferred representative among the exposed pairs. -/
theorem located_read (x : Branch) (k : ℕ) (w : Tape) :
    listenAt x k w ≠ 0 ↔ ∃ n, (unroll w).coeff n ≠ 0 ∧
      n % 2 ^ k = x.val (2 ^ k) ∧ n % 2 ^ (k + 1) ≠ x.val (2 ^ (k + 1)) := by
  rw [live_read, side_live]
  refine exists_congr fun n ↦ and_congr_right fun _ ↦ ?_
  rw [← cylinder,show n % 2 ^ (k + 1) ≠ x.val (2 ^ (k + 1)) ↔
    ¬ ∀ i < k + 1, pulse n i = reading x i from (not_congr (cylinder x n (k+1))).symm]
  refine and_congr_right fun held ↦ ?_
  refine ⟨fun diff longer ↦ diff (longer k (by omega)),?_⟩
  intro diff eq
  apply diff
  intro i hi
  rcases lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
  · exact held _ lt
  · exact eq

end
end Core.TurningPort
