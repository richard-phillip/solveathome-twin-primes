import Core.AngularSquare

/-!
# Feed one packet to the second-angle reader

One launch supplies s+2 guarded bits and is turned internally by U².
All subsequent operations see the combined angular packet only. Retain
two output places for the turn instead of trying to wrap either guard.
The protected identity is a polynomial equality on every binary input.
-/

namespace Core.ProtectedSum

open Core.OffsetJet Core.PhaseSlice Core.DigitPort Core.CarryTurn Core.AngularSquare
open Polynomial Finset

noncomputable section

def launch (f : Stream) (s : ℕ) := expose (origin f (s+2))

/-- One angular input. No label inverse. -/
def receiver (p : Wheel) (s : ℕ) := compareAt (4*s) p

/-- These amplitudes serve only in the derivation. -/
def input (f : Stream) (s i : ℕ) : Digit :=
  if i < s+2 then light (f i) else 0

def delayed (f : Stream) (s i : ℕ) : Digit :=
  if 2 ≤ i then input f s (i-2) else 0

def combined (f : Stream) (s : ℕ) := input f s + delayed f s

private theorem pad {n L : ℕ} {a : ℕ → Digit} (wide : n ≤ L) (dark : ∀ i, n ≤ i → a i = 0) :
    assemble L a = assemble n a := by
  symm
  apply Finset.sum_subset (range_mono wide)
  intro i _ out
  simp [dark i (Nat.le_of_not_lt (fun hit ↦ out (mem_range.mpr hit)))]

theorem padded (f : Stream) (s L : ℕ) (fit : s+4 ≤ L) :
    launch f s = assemble L (combined f s) := by
  have head : assemble L (input f s) = origin f (s+2) := by
    rw [pad (n := s+2) (by omega) (fun i hi ↦ by simp [input,hi.not_gt])]
    apply sum_congr rfl
    intro i hi
    rw [input,if_pos (mem_range.mp hi)]
  have arm : assemble L (delayed f s) = U^2 * origin f (s+2) := by
    rw [pad (n := s+4) fit (fun i hi ↦ by
      simp [delayed,input,show 2 ≤ i by omega,show ¬ i-2 < s+2 by omega])]
    rw [assemble,show s+4=2+(s+2) by omega,Finset.sum_range_add]
    have start : (∑ i ∈ range 2, C (delayed f s i) * U^i) = 0 := by
      apply Finset.sum_eq_zero
      intro i hi
      simp [delayed,not_le_of_gt (mem_range.mp hi)]
    rw [start,zero_add,origin,Finset.mul_sum]
    apply sum_congr rfl
    intro i hi
    rw [delayed,if_pos (by omega),add_comm 2 i,Nat.add_sub_cancel,input,if_pos (mem_range.mp hi),pow_add]
    ring
  rw [launch,expose,add_mul,one_mul,← arm,← head,combined]
  simp only [assemble,Pi.add_apply,map_add,add_mul,Finset.sum_add_distrib]

theorem one_digit (b c : Bit) :
    2*((light b + light c)-(light b + light c)^2) = 4*light (b*c) := by
  revert b c
  decide

private theorem bit_single (x : Bit) : 2*(light x - light x^2) = 0 := by
  revert x
  decide

theorem interior (f : Stream) (s i : ℕ) (hi : i < s+4) :
    2*(combined f s i - (combined f s i)^2) =
      if 2 ≤ i ∧ i < s+2 then 4*light (couple f (i-2)) else 0 := by
  simp only [combined,Pi.add_apply,delayed,input]
  by_cases early : 2 ≤ i
  · rw [if_pos early,if_pos (by omega : i-2 < s+2)]
    by_cases site : i < s+2
    · rw [if_pos site,if_pos ⟨early,site⟩,add_comm,one_digit]
      simp [couple,ahead,Nat.sub_add_cancel early]
    · simp [site,bit_single]
  · simp [early,show i < s+2 by omega,bit_single]

/-- No external upper launch. The factor U² at the output
is the physical registration of the common row. -/
theorem protected_read (f : Stream) (k : ℕ) (space : 4 ≤ 2^k) :
    receiver (launch f (2^k)) (2^k) =
      4 * (U^2 * origin (couple f) (2^k)) := by
  let s := 2^k
  have safe : 4 ≤ s := space
  have night (i : ℕ) (hi : 2^(k+1) ≤ i) : combined f s i = 0 := by
    rw [pow_succ] at hi
    simp [combined,input,delayed,show ¬i < s+2 by unfold s;omega,
      show ¬i-2 < s+2 by unfold s;omega]
  have fill : 4*s=2*2^(k+1) := by unfold s;rw [pow_succ];omega
  change compareAt (4*s) (launch f s) = 4*(U^2*origin (couple f) s)
  rw [padded f s (4*s) (by omega),fill,safe_square (k+1) _ night]
  let lamp (i : ℕ) := C (2*(combined f s i - (combined f s i)^2)) * U^i
  change (∑ i ∈ range (2*2^(k+1)), lamp i) = _
  have newsize : s+2 ≤ 2*2^(k+1) := by omega
  rw [← Finset.sum_subset (f := lamp) (range_mono newsize) (by
    intro i _ old
    have hi : s+2 ≤ i := Nat.le_of_not_lt (fun g ↦ old (mem_range.mpr g))
    by_cases top : i < s+4
    · unfold lamp
      rw [interior f s i top,if_neg (by omega),map_zero,zero_mul]
    · have off : combined f s i = 0 := by
        simp [combined,delayed,input,show ¬i < s+2 by omega,show ¬ i-2 < s+2 by omega]
      simp [lamp,off])]
  have shift : (∑ i ∈ range (s+2), lamp i) = ∑ i ∈ range s, lamp (i+2) := by
    rw [add_comm s 2,Finset.sum_range_add]
    have dark : ∑ i ∈ range 2, lamp i = 0 := by
      apply Finset.sum_eq_zero
      intro i hi
      have small := mem_range.mp hi
      unfold lamp
      rw [interior f s i (by omega),if_neg (by omega),map_zero,zero_mul]
    rw [dark,zero_add]
    exact sum_congr rfl fun i _ ↦ congrArg lamp (add_comm _ _)
  rw [shift,origin,Finset.mul_sum,Finset.mul_sum]
  apply sum_congr rfl
  intro i hi
  have small := mem_range.mp hi
  unfold lamp
  rw [interior _ _ _ (by omega),if_pos ⟨by omega,by omega⟩,Nat.add_sub_cancel,
    map_mul,map_ofNat,pow_add]
  ring

/-- The guard leaves two leading orders in the time basis.
In the angular basis the bit at relative order j is the sum of
old orders j and j+2. The middle term has coefficient eight. -/
def out (f : Stream) (s j : ℕ) :=
  (receiver (launch f s) s).coeff (j+2)

theorem no_inverse (f : Stream) (k j : ℕ) (wide : 4 ≤ 2^k) :
    out f (2^k) j =
      ∑ i ∈ range (2^k), 4 * light (couple f i) * ((i+2).choose (j+2) : Digit) := by
  rw [out,protected_read _ _ wide,origin,Finset.mul_sum,Finset.mul_sum,finsetSum_coeff]
  apply sum_congr rfl
  intro i _
  rw [show 4 * (U^2 * (C (light (couple f i))*U^i)) =
      C (4*light (couple f i)) * U^(i+2) by rw [map_mul,map_ofNat,pow_add];ring]
  rw [coeff_C_mul,U,coeff_one_add_X_pow]

theorem needs_fresh (f : Stream) (k j : ℕ) (wide : 4 ≤ 2^k)
    (lit : out f (2^k) j ≠ 0) :
    ∃ i, j ≤ i ∧ i < 2^k ∧ couple f i ≠ 0 := by
  by_contra! gone
  apply lit
  rw [no_inverse f k j wide]
  apply Finset.sum_eq_zero
  intro i hi
  by_cases later : j ≤ i
  · simp [gone i later (mem_range.mp hi),light]
  · simp [Nat.choose_eq_zero_of_lt (by omega : i+2 < j+2)]

/-- With both ports wired to the same packet, their last response
is the same physical label. There is no requirement of a signal at
the next launch or the next subdivision. -/
theorem same_crest (f : Stream) (k n : ℕ) (wide : 4 ≤ 2^k) (fit : n < 2^k)
    (on : couple f n ≠ 0) (last : ∀ i, n < i → i < 2^k → couple f i = 0) :
    out f (2^k) n = 4 ∧ detector f (2^k) n = 4 := by
  refine ⟨?_,crest f k n fit on last⟩
  rw [no_inverse _ _ _ wide,Finset.sum_eq_single_of_mem n (mem_range.mpr fit)]
  · simp [light,on]
  · intro i hi away
    rcases lt_or_gt_of_ne away with earlier|after
    · simp [Nat.choose_eq_zero_of_lt (by omega : i+2 < n+2)]
    · simp [last i after (mem_range.mp hi),light]

theorem shared_echo (f : Stream) (k n : ℕ) (wide : 4 ≤ 2^k) (fit : n < 2^k)
    (live : couple f n ≠ 0) :
    ∃ j, n ≤ j ∧ j < 2^k ∧ out f (2^k) j = 4 ∧ detector f (2^k) j = 4 := by
  classical
  let S := (range (2^k)).filter (fun i ↦ couple f i ≠ 0)
  have seed : n ∈ S := Finset.mem_filter.mpr ⟨mem_range.mpr fit,live⟩
  let j := S.max' ⟨n,seed⟩
  have ceiling : ∀ i ∈ S, i ≤ j := fun i hi ↦ Finset.le_max' _ i hi
  obtain ⟨hi,on⟩ := Finset.mem_filter.mp (S.max'_mem ⟨n,seed⟩)
  refine ⟨j,ceiling n seed,mem_range.mp hi,same_crest f k j wide (mem_range.mp hi) on ?_⟩
  intro i past small
  by_contra blink
  exact (not_lt_of_ge (ceiling i (Finset.mem_filter.mpr ⟨mem_range.mpr small,blink⟩))) past

/-- One genuine mixed response in the completed word remains exactly
the missing input. Measuring absolute precision cannot replace j. -/
theorem one_future_port (f : Stream) :
    (∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
      out f (2^k) j = 4 ∧ detector f (2^k) j = 4) ↔
      Core.AngularGerm.value (couple f) ≠ 0 := by
  rw [Core.AngularGerm.survives]
  constructor
  · intro angular B
    obtain ⟨k,j,_,wide,past,_,live,_⟩ := angular B 0
    obtain ⟨i,late,_,hit⟩ := needs_fresh f k j wide (by rw [live];decide)
    exact ⟨i,past.trans_le late,hit⟩
  · intro joint B D
    obtain ⟨n,late,live⟩ := joint B
    let k := n+D+4
    have tall : k < 2^k := Nat.lt_two_pow_self
    have wide : 4 ≤ 2^k := by unfold k at *; omega
    obtain ⟨j,after,inside,hit⟩ := shared_echo f k n wide (by unfold k at *; omega) live
    exact ⟨k,j,by unfold k;omega,wide,late.trans_le after,inside,hit⟩

/-- Connect the two angular probes on the calibrated one-source
stream, including rows that cross a launch seam. -/
theorem rotor_future :
    (∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
        out Core.RotorInput.lower (2^k) j = 4 ∧
        detector Core.RotorInput.lower (2^k) j = 4) ↔
      Core.AngularGerm.value Core.RotorInput.jointAt ≠ 0 := by
  rw [one_future_port,Core.RotorInput.wired]
  rfl

end
end Core.ProtectedSum
