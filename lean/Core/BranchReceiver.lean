import Core.AngularBranch
import Core.FreshGate

/-!
# A receiver for an angular direction on the whole lagged response

The input to this receiver is a completed angular packet. The origin
is reattached once. All the selection steps are additive and use one
Hasse operator order per subdivision. No selected time, maximum degree
or resolution of the number of atoms is required in the live test.
The existence of one returning direction is open.
-/

namespace Core.BranchReceiver

open Polynomial Core.OffsetJet Core.RootRing Core.AngularBranch Core.FreshGate
open Core.PhaseJet Core.AngularFocus Core.PhaseContact Core.JetAngle

noncomputable section

def unroll (w : Tape) : Tape := w.comp (rotor Bit)

theorem twice (w : Tape) : unroll (unroll w) = w := by
  have two : (1 : Tape) + 1 = 0 := by
    rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := Tape) (n := 2),CharP.cast_eq_zero _ 2]
  rw [unroll,unroll,comp_assoc,rotor,add_comp,one_comp,X_comp,← add_assoc,two,zero_add,comp_X]

theorem unroll_power (m : ℕ) : unroll (tag 2 m) = X ^ m := by
  have single : tag 2 m = unroll (X ^ m) := by
    rw [unroll,pow_comp,X_comp,tag]
  rw [single,twice]

theorem resolve_all (w : Tape) :
    w = ∑ i ∈ (unroll w).support, C ((unroll w).coeff i) * tag 2 i := by
  have h := congrArg unroll (Polynomial.as_sum_support_C_mul_X_pow (unroll w))
  rw [twice] at h
  simpa only [unroll,sum_comp,mul_comp,C_comp,pow_comp,X_comp,tag] using h

theorem view (M n : ℕ) (w : Tape) :
    (unroll (lens M w)).coeff n = (tag 2 n).coeff M * (unroll w).coeff n := by
  have each (i : ℕ) (v : Bit) :
      lens M (C v * tag 2 i) = C (v * (tag 2 i).coeff M) * tag 2 i := by
    have bit : v = 0 ∨ v = 1 := by revert v; decide
    rcases bit with rfl | rfl
    · simp [lens]
    · simp only [C_1,one_mul,lens_atom]
  have full : lens M w =
      ∑ i ∈ (unroll w).support, C ((unroll w).coeff i * (tag 2 i).coeff M) * tag 2 i := by
    have applyAll (S : Finset ℕ) :
        lens M (∑ i ∈ S, C ((unroll w).coeff i) * tag 2 i) =
        ∑ i ∈ S, C ((unroll w).coeff i * (tag 2 i).coeff M) * tag 2 i := by
      simp only [lens,map_sum,Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ ↦ each i _
    exact (congrArg (lens M) (resolve_all w)).trans (applyAll _)
  rw [full, unroll, sum_comp,finsetSum_coeff]
  have unit (i : ℕ) : (tag 2 i).comp (rotor Bit) = X ^ i := unroll_power i
  simp only [mul_comp,C_comp,unit,coeff_C_mul,coeff_X_pow]
  rw [Finset.sum_eq_single n]
  · simp [mul_comm]
  · intro j _ diff
    simp [Ne.symm diff]
  · intro missing
    simp [Polynomial.notMem_support_iff.mp missing]

/-- Retain the eigenspace at one requested character bit. -/
def keep (k : ℕ) (b : Bit) (w : Tape) : Tape :=
  w + (lens (2 ^ k) w - C b * w)

def along (x : ℕ → Bit) : ℕ → Tape → Tape
  | 0, w => w
  | i + 1, w => keep i (x i) (along x i w)

/-- The departing child is taken from the very same filtered value. -/
def side (x : ℕ → Bit) (k : ℕ) (w : Tape) :=
  let u := along x k w
  lens (2 ^ k) u - C (x k) * u

theorem keep_reading (k n : ℕ) (b : Bit) (w : Tape) :
    (unroll (keep k b w)).coeff n ≠ 0 ↔
      (unroll w).coeff n ≠ 0 ∧ pulse n k = b := by
  have digit : ∀ a c r : Bit, r + (a * r - c * r) ≠ 0 ↔ r ≠ 0 ∧ a = c := by decide
  rw [keep,unroll,add_comp,sub_comp,mul_comp,C_comp,coeff_add,coeff_sub,coeff_C_mul]
  change (unroll w).coeff n + ((unroll (lens (2 ^ k) w)).coeff n -
    b * (unroll w).coeff n) ≠ 0 ↔ _
  rw [view,← scalar,digit]

theorem along_reading (x : ℕ → Bit) (k n : ℕ) (w : Tape) :
    (unroll (along x k w)).coeff n ≠ 0 ↔
      (unroll w).coeff n ≠ 0 ∧ ∀ i < k, pulse n i = x i := by
  induction k with
  | zero => simp [along]
  | succ k ih =>
    rw [along,keep_reading,ih]
    constructor
    · rintro ⟨⟨live,early⟩,last⟩
      refine ⟨live,fun i hi ↦ ?_⟩
      rcases lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
      · exact early _ lt
      · exact last
    · rintro ⟨live,hold⟩
      exact ⟨⟨live,fun i hi ↦ hold i (by omega)⟩, hold k (by omega)⟩

theorem side_reading (x : ℕ → Bit) (k n : ℕ) (w : Tape) :
    (unroll (side x k w)).coeff n ≠ 0 ↔
      (unroll w).coeff n ≠ 0 ∧ (∀ i < k, pulse n i = x i) ∧ pulse n k ≠ x k := by
  simp only [side,unroll,sub_comp,mul_comp,C_comp,coeff_sub,coeff_C_mul]
  change (unroll (lens (2 ^ k) (along x k w))).coeff n -
    x k * (unroll (along x k w)).coeff n ≠ 0 ↔ _
  rw [view, ← scalar, ← sub_mul, mul_ne_zero_iff,sub_ne_zero,along_reading]
  tauto

/-- A polynomial can register presence even when the constant
coefficient at the angular root cancels. -/
theorem side_live (x : ℕ → Bit) (k : ℕ) (w : Tape) :
    side x k w ≠ 0 ↔ ∃ n, (unroll w).coeff n ≠ 0 ∧
      (∀ i < k, pulse n i = x i) ∧ pulse n k ≠ x k := by
  simp only [← side_reading]
  constructor
  · intro active
    by_contra! vanished
    have zero : unroll (side x k w) = 0 := by
      ext n
      rw [vanished,coeff_zero]
    exact active (by rw [← twice (side x k w), zero]; simp [unroll])
  · rintro ⟨n,live⟩ off
    exact live (by simp [off,unroll])

/-- Reattach the origin before comparing packets from different
directions or different launch depths. This changes neither height
nor either mark in the guarded physical observation. -/
def launched (d : ℕ) := tag 2 (2 ^ d) * packet d

theorem decode (d : ℕ) :
    unroll (launched d) = X ^ (2 ^ d) *
      listen (emit (3 * 2 ^ d).sqrt (rotor ℤ ^ (2 ^ d))) (d + 1) := by
  have one (m : ℕ) : (tag 2 m).comp (rotor Bit) = X ^ m := unroll_power _
  rw [launched,unroll,mul_comp,one,packet,event,Core.JetWitness.undo]

theorem supported {d n : ℕ} (start : 2 ≤ d)
    (hit : (unroll (launched d)).coeff n ≠ 0) :
    Nat.Prime n ∧ Nat.Prime (n + 2) := by
  have width : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) start
  have exactWidth : 2 ^ d + 2 ^ (d + 1) = 3 * 2 ^ d := by rw [pow_succ]; ring
  have past : (3 * 2 ^ d).sqrt < 2 ^ d := Nat.sqrt_lt.mpr
    (Nat.mul_lt_mul_of_pos_right (by omega) (by positivity))
  have two : 2 ≤ (3 * 2 ^ d).sqrt := Nat.le_sqrt.mpr (by omega)
  rw [decode,coeff_X_pow_mul'] at hit
  split at hit
  · next enough =>
    have pair := ((ray past two (Nat.succ_pos d) (by rw [exactWidth]) _).mp hit).2.2
    rwa [Nat.add_sub_of_le enough] at pair
  · exact (hit rfl).elim

theorem from_word {n : ℕ} (returned : recorded n) :
    ∃ d : ℕ, 2 ≤ d ∧ (unroll (launched d)).coeff n ≠ 0 := by
  obtain ⟨d,j,base,live,last,rfl⟩ := returned
  have peak := (located _ live last).1
  have signal : packet d ≠ 0 := by
    intro clear
    exact live (by simp [clear,focus])
  rw [packet,event,same_order] at peak
  have sure : listen (emit (3 * 2 ^ d).sqrt (rotor ℤ ^ (2 ^ d))) (d + 1) ≠ 0 := by
    intro dark
    rw [packet,event,translated,dark,zero_comp] at signal
    exact signal rfl
  refine ⟨d,base,?_⟩
  rw [decode, coeff_X_pow_mul',if_pos (Nat.le_add_right _ _),Nat.add_sub_cancel_left,peak]
  exact leadingCoeff_ne_zero.mpr sure

/-- This is a test on a single angular output. It has no list of
per-site inputs, no sign bound and no lower limit on the source clock. -/
def recurs (x : ℕ → Bit) : Prop :=
  ∀ B : ℕ, ∃ k d : ℕ, B < k ∧ 2 ≤ d ∧ side x k (launched d) ≠ 0

theorem path_to_packet {x : ℕ → Bit} (fresh : turns x) : recurs x := by
  intro B
  obtain ⟨k,late,w,emitted,head,leaves⟩ := fresh B
  obtain ⟨n,source,rfl⟩ := (is_word _).mp emitted
  obtain ⟨d,start,hit⟩ := from_word source
  exact ⟨k,d,late,start,(side_live _ _ _).mpr ⟨n,hit,head,leaves⟩⟩

theorem pulse_escape {x : ℕ → Bit} (fresh : recurs x) (B : ℕ) :
    ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  obtain ⟨k,_,high,start,active⟩ := fresh B
  obtain ⟨n,left,head,sideA⟩ := (side_live _ _ _).mp active
  obtain ⟨j,_,later,begin,live⟩ := fresh k
  obtain ⟨m,right,trunk,_⟩ := (side_live _ _ _).mp live
  have meet : n ≡ m [MOD 2 ^ k] :=
    word_iff.mp (fun i hi ↦ (head i hi).trans (trunk i (hi.trans later)).symm)
  have distinct : n ≠ m := by
    rintro rfl
    exact sideA (trunk k later)
  by_cases late : B < m
  · exact ⟨m,late,supported begin right⟩
  refine ⟨n,?_,supported start left⟩
  by_contra! small
  have wide : B < 2 ^ k := high.trans (Nat.lt_pow_self (by decide))
  change n % 2 ^ k = m % 2 ^ k at meet
  rw [Nat.mod_eq_of_lt (by omega : n < 2 ^ k),Nat.mod_eq_of_lt (by omega : m < 2 ^ k)] at meet
  exact distinct meet

theorem receive_one :
    (∃ x, recurs x) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · rintro ⟨_,heard⟩
    exact pulse_escape heard
  · intro live
    obtain ⟨x,steady⟩ := one_direction.mpr live
    exact ⟨x,path_to_packet steady⟩

end
end Core.BranchReceiver
