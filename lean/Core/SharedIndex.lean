import Core.TurnTrace
import Mathlib.GroupTheory.Index
import Mathlib.LinearAlgebra.Matrix.Adjugate

/-!
# A shared index after pooling the carried orders

Rows are launched on one source and are contracted before charging an
integral lattice. Columns are positive Hasse orders in the original
section. The dimension includes the first order exactly once.
-/

namespace Core.SharedIndex

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset

noncomputable section

def unpaid (f : Stream) (s k : ℕ) : Finset ℕ :=
  (range s).filter fun n ↦ 2 < n ∧ 2^k ≤ n+2 ∧ ¬n+2 ∣ charge f n

def price (f : Stream) (s k : ℕ) := ∏ n ∈ unpaid f s k, (n+2)

theorem prime_row (f : Stream) (s k n : ℕ) (h : n ∈ unpaid f s k) :
    Nat.Prime (n+2) := by
  obtain ⟨_,late,_,active⟩ := mem_filter.mp h
  have on := (physical f n late).mp active
  by_contra off
  simp [speaker,off] at on

theorem price_pos (f : Stream) (s k : ℕ) : 0 < price f s k :=
  Finset.prod_pos fun _ _ ↦ Nat.zero_lt_succ _

theorem cost (f : Stream) (s k i a : ℕ) (deep : 0 < k) :
    (scale s ∣ a * bank f s k i) ↔
      ∀ n < s, 2 < n → 2^k*i ≤ n+2 → witness f n → n+2 ∣ a := by
  have initial : ∀ n ≤ 2, n+2 ∣ a*(24*weight k i n) * charge f n := by
    intro n old
    have clears : n+2 ∣ 24 := by interval_cases n <;> decide
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_mul_of_dvd_left clears _) _) _
  have rel : a*bank f s k i = test f s (fun n ↦ a*(24*weight k i n)) := by
    unfold bank test
    rw [mul_sum]
    exact sum_congr rfl fun i _ ↦ by ring
  rw [rel,scale,scalar _ _ _ initial]
  constructor
  · intro paid n inside past high live
    have prime : Nat.Prime (n+2) := by
      have on := (physical f n past).mp live
      by_contra off
      simp [speaker,off] at on
    have full := prime.dvd_mul.mp (paid n inside past live)
    have bare := (proper_frame f k i n deep past live).mpr high
    have small : ¬ n+2 ∣ 24 := by
      rw [show (24:ℕ)=2*2*2*3 by decide,prime.dvd_mul,prime.dvd_mul,prime.dvd_mul]
      simp [Nat.not_dvd_of_pos_of_lt (by omega : 0 < 2) (by omega : 2 < n+2),
        Nat.not_dvd_of_pos_of_lt (by omega : 0 < 3) (by omega : 3 < n+2)]
    exact full.resolve_right (fun h ↦ (prime.dvd_mul.mp h).elim small bare)
  · intro all n inside past live
    by_cases high : 2^k*i ≤ n+2
    · exact dvd_mul_of_dvd_left (all n inside past high live) _
    have bare := (proper_frame f k i n deep past live).not.mpr high
    exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_right (not_not.mp bare) _) _

theorem product_test (f : Stream) (s k a : ℕ) :
    price f s k ∣ a ↔ ∀ n ∈ unpaid f s k, n+2 ∣ a := by
  constructor
  · intro due n within
    exact (Finset.dvd_prod_of_mem (fun i ↦ i+2) within).trans due
  · intro law
    unfold price
    have rel : ∏ n ∈ (unpaid f s k).image (fun i ↦ i+2), n =
        ∏ n ∈ unpaid f s k, (n+2) := by
      rw [prod_image (by intro x _ y _ eq;simpa using eq)]
    rw [←rel]
    apply Finset.prod_primes_dvd
    · intro q h
      obtain ⟨i,inside,rfl⟩ := mem_image.mp h
      exact (prime_row f _ _ _ inside).prime
    · intro q h
      obtain ⟨i,inside,rfl⟩ := mem_image.mp h
      exact law i inside

theorem bill (f : Stream) (s k a : ℕ) (deep : 0 < k) :
   scale s ∣ a * bank f s k 1 ↔ price f s k ∣ a := by
  rw [cost _ _ _ _ _ deep,product_test]
  simp only [unpaid,mem_filter,mem_range,mul_one,witness]
  aesop

theorem reduced (N b a : ℕ) (hi : 0 < N) :
    N ∣ a*b ↔ N/(b.gcd N) ∣ a := by
  let g := b.gcd N
  have pos : 0 < g := Nat.gcd_pos_of_pos_right b hi
  have co := Nat.coprime_div_gcd_div_gcd pos
  have h1 : g ∣ b := Nat.gcd_dvd_left _ _
  have h2 : g ∣ N := Nat.gcd_dvd_right _ _
  have pay : N ∣ a*b ↔ N/g ∣ a*(b/g) := by
    conv_rhs => rw [← Nat.mul_dvd_mul_iff_left pos, Nat.mul_div_cancel' h2,
      mul_left_comm g,Nat.mul_div_cancel' h1]
  rw [pay]
  exact ⟨co.symm.dvd_of_dvd_mul_right,fun h ↦ dvd_mul_of_dvd_left h _⟩

def content (f : Stream) (s k : ℕ) := (bank f s k 1).gcd (scale s)

theorem common_cost (f : Stream) (s k : ℕ) (deep : 0 < k) :
    scale s / content f s k = price f s k := by
  have tab (a : ℕ) := (reduced (scale s) (bank f s k 1) a (Nat.factorial_pos _)).symm.trans
    (bill f s k a deep)
  exact Nat.dvd_antisymm ((tab _).mpr (dvd_refl _)) ((tab _).mp (dvd_refl _))

theorem divides (f : Stream) (s k i : ℕ) (deep : 0 < k) (order : 0 < i) :
    content f s k ∣ bank f s k i := by
  have cone : scale s ∣ price f s k * bank f s k i := by
    rw [cost _ _ _ _ _ deep]
    intro n inside past orderOn live
    have tall := Nat.le_mul_of_pos_right (2^k) order
    exact (product_test f s k _).mp (dvd_refl _) n
      (mem_filter.mpr ⟨mem_range.mpr inside,past,by omega,live⟩)
  have h := Nat.gcd_dvd_right (bank f s k 1) (scale s)
  have prime : 0 < price f s k := price_pos _ _ _
  have form : price f s k * content f s k = scale s := by
    rw [← common_cost _ _ _ deep]
    exact Nat.div_mul_cancel h
  rw [←form] at cone
  exact Nat.dvd_of_mul_dvd_mul_left prime cone

/-- One integer residual for a signed family. A pure first reading
is the scalar vertex with all extra coordinates zero. -/
def mix (f : Stream) (s k d : ℕ) (x : ℤ × (Fin d → ℤ)) : ℤ :=
  x.1 * bank f s k 1 + ∑ i, x.2 i * bank f s k (i.val+2)

def reducedMix (f : Stream) (s k d : ℕ) (x : ℤ × (Fin d → ℤ)) : ℤ :=
  x.1 * (↑(bank f s k 1 / content f s k):ℤ) +
    ∑ i, x.2 i * (↑(bank f s k (i.val+2) / content f s k):ℤ)

theorem scaled_mix (f : Stream) (s k d : ℕ) (deep : 0 < k)
    (x : ℤ × (Fin d → ℤ)) :
    mix f s k d x = (content f s k : ℤ) * reducedMix f s k d x := by
  have restore (j : ℕ) (ok : 0 < j) :
      (content f s k:ℤ) * (↑(bank f s k j/content f s k):ℤ) = bank f s k j := by
    exact_mod_cast Nat.mul_div_cancel' (divides f s k j deep ok)
  unfold mix reducedMix
  rw [mul_add,mul_sum,mul_left_comm,restore _ (by decide)]
  congr 1
  apply sum_congr rfl
  intro i _
  rw [mul_left_comm,restore _ (by omega)]

/-- Residue after contraction. -/
def receiver (f : Stream) (s k d : ℕ) :
    (ℤ × (Fin d → ℤ)) →+ ZMod (price f s k) where
  toFun x := (reducedMix f s k d x : ZMod (price f s k))
  map_zero' := by simp [reducedMix]
  map_add' a b := by
    simp only [reducedMix,Prod.fst_add,Prod.snd_add,Pi.add_apply,add_mul,sum_add_distrib]
    push_cast
    ring

theorem kernel (f : Stream) (s k d : ℕ) (deep : 0 < k)
    (x : ℤ × (Fin d → ℤ)) :
    x ∈ (receiver f s k d).ker ↔ (scale s : ℤ) ∣ mix f s k d x := by
  have positive : 0 < content f s k := Nat.gcd_pos_of_pos_right _ (Nat.factorial_pos _)
  have cost : scale s = content f s k * price f s k := by
    rw [← common_cost _ _ _ deep]
    exact (Nat.mul_div_cancel' (Nat.gcd_dvd_right _ _)).symm
  rw [scaled_mix _ _ _ _ deep,cost,Nat.cast_mul]
  change (↑(reducedMix f s k d x) : ZMod (price f s k)) = 0 ↔ _
  rw [ZMod.intCast_zmod_eq_zero_iff_dvd, mul_dvd_mul_iff_left (by positivity : (content f s k : ℤ) ≠ 0)]

theorem reachable (f : Stream) (s k d : ℕ) (deep : 0 < k) :
    Function.Surjective (receiver f s k d) := by
  haveI : NeZero (price f s k) := ⟨(price_pos f s k).ne'⟩
  have first : (bank f s k 1 / content f s k).Coprime (price f s k) := by
    rw [← common_cost _ _ _ deep,content]
    exact Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right _ (Nat.factorial_pos _))
  let v := ZMod.unitOfCoprime _ first
  intro y
  let z := y * (↑v⁻¹ : ZMod (price f s k))
  refine ⟨((z.val:ℤ),0),?_⟩
  change ((reducedMix f s k d ((z.val:ℤ),0):ℤ) : ZMod (price f s k)) = y
  simp only [reducedMix,Pi.zero_apply,zero_mul,sum_const_zero,add_zero,
    Int.cast_mul,Int.cast_natCast,ZMod.natCast_zmod_val]
  change z * (v : ZMod (price f s k)) = y
  rw [show z = _ from rfl,mul_assoc,Units.inv_mul,mul_one]

theorem cyclic (f : Stream) (s k d : ℕ) (deep : 0 < k) :
    Nonempty (((ℤ × (Fin d → ℤ)) ⧸ (receiver f s k d).ker) ≃+ ZMod (price f s k)) :=
  ⟨QuotientAddGroup.quotientKerEquivOfSurjective _ (reachable _ _ _ _ deep)⟩

theorem colength (f : Stream) (s k d : ℕ) (deep : 0 < k) :
    (receiver f s k d).ker.index = price f s k := by
  haveI : NeZero (price f s k) := ⟨(price_pos f s k).ne'⟩
  rw [AddSubgroup.index_ker,AddMonoidHom.range_eq_top.mpr (reachable _ _ _ _ deep),
      AddSubgroup.card_top,Nat.card_eq_fintype_card,ZMod.card]

theorem deleting (s k d : ℕ) (deep : 0 < k) :
    (receiver shadow s k d).ker.index = 1 := by
  rw [colength _ _ _ _ deep]
  exact Nat.dvd_one.mp ((bill shadow _ _ _ deep).mp
    (by rw [one_mul];exact silent_bank _ _ _ deep))

/-- A simultaneous integer combination cannot generate a cheaper
multiple of the first axis. -/
theorem axis (f : Stream) (s k d : ℕ) (deep : 0 < k) (a : ℤ) :
    (scale s:ℤ) ∣ mix f s k d (a,0) ↔ (price f s k:ℤ) ∣ a := by
  rw [← kernel _ _ _ _ deep]
  have lead := (ZMod.isUnit_iff_coprime (bank f s k 1 / content f s k) (price f s k)).mpr (by
    rw [← common_cost _ _ _ deep,content]
    exact Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right _ (Nat.factorial_pos _)))
  change ((reducedMix f s k d (a,0):ℤ) : ZMod (price f s k)) = 0 ↔ _
  simp only [reducedMix,Pi.zero_apply,zero_mul,sum_const_zero,add_zero,
    Int.cast_mul,Int.cast_natCast]
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  exact ⟨fun h ↦ lead.mul_left_inj.mp (h.trans (zero_mul _).symm),fun h ↦ by rw [h,zero_mul]⟩

abbrev Positions (d : ℕ) := Option (Fin d)

def vector {d : ℕ} (A : Matrix (Positions d) (Positions d) ℤ) (j : Positions d) :
    ℤ × (Fin d → ℤ) := (A none j,fun i ↦ A (some i) j)

theorem volume (f : Stream) (s k d : ℕ) (deep : 0 < k)
    (A : Matrix (Positions d) (Positions d) ℤ)
    (paid : ∀ j, (scale s:ℤ) ∣ mix f s k d (vector A j)) :
    (price f s k:ℤ) ∣ A.det := by
  have credits (j : Positions d) :=
    (kernel _ _ _ _ deep _).mpr (paid j)
  let w (j : Positions d) := A.adjugate j none
  have axisForm : ∑ j, w j • vector A j = (A.det,0) := by
    have ledger (a : Positions d) :
        ∑ j, w j * A a j = if a=none then A.det else 0 := by
      have eq := congrArg (fun V : Matrix (Positions d) (Positions d) ℤ ↦ V a none)
        (Matrix.mul_adjugate A)
      simpa only [Matrix.mul_apply,Pi.smul_apply,Matrix.smul_apply,smul_eq_mul,
        Matrix.one_apply,mul_ite,mul_one,mul_zero,w,mul_comm] using eq
    apply Prod.ext
    · rw [Prod.fst_sum]
      simpa [vector] using ledger none
    · funext i
      rw [Prod.snd_sum]
      simpa [vector,Finset.sum_apply] using ledger (some i)
  apply (axis _ _ _ d deep _).mp
  rw [←kernel f s k d deep,← axisForm]
  exact AddSubgroup.sum_mem _ fun j _ ↦ AddSubgroup.zsmul_mem _ (credits j) (w j)

/-- The requested determinant comparison has an absolute cutoff on
this one family. A nonzero paid minor below the conductor radius would
instead certify deletion throughout that band. -/
theorem low_clears (f : Stream) (s k d : ℕ) (deep : 0 < k)
    (A : Matrix (Positions d) (Positions d) ℤ)
    (paid : ∀ j, (scale s:ℤ) ∣ mix f s k d (vector A j))
    (base : A.det ≠ 0) (short : A.det.natAbs < 2^k) : price f s k = 1 := by
  have bound : price f s k ≤ A.det.natAbs :=
    Nat.le_of_dvd (Int.natAbs_pos.mpr base) (by
      simpa using Int.natAbs_dvd_natAbs.mpr (volume f s k d deep A paid))
  by_contra off
  have rows : (unpaid f s k).Nonempty := by
    by_contra! gone
    simp [price,gone] at off
  obtain ⟨n,hn⟩ := rows
  have lower := (mem_filter.mp hn).2.2.1
  have divisor := (product_test f s k _).mp (dvd_refl _) n hn
  exact (not_lt_of_ge (lower.trans (Nat.le_of_dvd (price_pos _ _ _) divisor))) (bound.trans_lt short)

def saving (k d : ℕ) := ∃ s > d, (receiver speaker (2^s) k d).ker.index ≠ 1

theorem forcing (d : ℕ → ℕ) :
    (∀ k : ℕ, 0 < k → saving k (d k)) ↔ awake speaker := by
  have eq (k s : ℕ) (deep : 0 < k) :
      (receiver speaker (2^s) k (d k)).ker.index ≠ 1 ↔
       ¬(2^s+1).factorial ∣ bank speaker (2^s) k 1 := by
    rw [colength _ _ _ _ deep,ne_eq,←Nat.dvd_one,←bill _ _ _ _ deep,one_mul]
    rfl
  rw [moving_order (fun _ ↦ 1) (fun _ ↦ by decide)]
  constructor
  · intro law k deep cutoff
    obtain ⟨s,_,hit⟩ := law k deep
    have fire := (eq k s deep).mp hit
    obtain ⟨n,_,late,tall,lit⟩ := (one_bank _ _ _ _ deep).mp fire
    have room := Nat.lt_two_pow_self (n:=n+cutoff+1)
    exact ⟨n+cutoff+1,by omega,(one_bank _ _ _ _ deep).mpr ⟨n,by omega,late,tall,lit⟩⟩
  · intro live k deep
    obtain ⟨s,late,lit⟩ := live k deep (d k)
    exact ⟨s,late,(eq k s deep).mpr lit⟩

/-- The two guard addresses have been retained. At the actual last
address one of the two physical source charges has a proper factor
three. This proof uses only the original source at the seam. -/
theorem last_labels (s k n : ℕ) (deep : 5 ≤ k) (live : n ∈ unpaid speaker s k)
    (fit : n < 2*2^k) : n+2 < 2*2^k := by
  have prime := prime_row _ _ _ _ live
  obtain ⟨_,late,_,openRow⟩ := mem_filter.mp live
  have on := (physical speaker n late).mp openRow
  have low : Nat.Prime n := by
    by_contra miss
    simp [speaker,miss] at on
  have size := (Core.TerminalBand.frame k deep).1
  by_contra! after
  by_cases edge : n+2 = 2*2^k
  · have two : 2 ∣ n+2 := ⟨_,edge⟩
    have := (Nat.prime_dvd_prime_iff_eq Nat.prime_two prime).mp two
    omega
  have turn : n+2 = 2*2^k+1 := by omega
  have cycle (i : ℕ) : 2^i % 3 = 1 ∨ 2^i % 3 = 2 := by
    induction i with
    | zero => decide
    | succ i ih =>
      rw [pow_succ,Nat.mul_mod]
      rcases ih with alt|alt <;> rw [alt] <;> decide
  have seam : n%3=0 ∨ (n+2)%3=0 := by
    rcases cycle k with a|a <;> omega
  rcases seam with early|final
  · have := (Nat.prime_dvd_prime_iff_eq Nat.prime_three low).mp (Nat.dvd_of_mod_eq_zero early)
    omega
  · have := (Nat.prime_dvd_prime_iff_eq Nat.prime_three prime).mp (Nat.dvd_of_mod_eq_zero final)
    omega

theorem upper_paid (k i : ℕ) (deep : 5 ≤ k) (next : 2 ≤ i) :
    scale (2*2^k) ∣ bank speaker (2*2^k) k i := by
  by_contra missed
  obtain ⟨n,inside,past,raised,live⟩ := (one_bank speaker _ _ _ (by omega : 0 < k)).mp missed
  have gap := Nat.mul_le_mul_left (2^k) next
  rw [mul_comm (2^k) 2] at gap
  have prior := Nat.le_mul_of_pos_right (2^k) (by omega : 0 < i)
  have actual : n ∈ unpaid speaker (2*2^k) k :=
    mem_filter.mpr ⟨mem_range.mpr inside,past,prior.trans raised,live⟩
  exact (not_lt_of_ge (gap.trans raised)) (last_labels _ _ _ deep actual inside)

/-- The terminal lattice is rectangular in the original order basis.
No shear has been silently charged to the real height. -/
theorem fixed_axes (k d : ℕ) (deep : 5 ≤ k) (x : ℤ × (Fin d → ℤ)) :
    x ∈ (receiver speaker (2*2^k) k d).ker ↔
      (price speaker (2*2^k) k : ℤ) ∣ x.1 := by
  have pos : 0 < k := by omega
  rw [kernel _ _ _ _ pos,← axis _ _ _ d pos]
  have off : (scale (2*2^k) : ℤ) ∣
      ∑ i : Fin d, x.2 i * (bank speaker (2*2^k) k (i.val+2) : ℤ) := by
    apply dvd_sum
    intro i _
    apply dvd_mul_of_dvd_right
    exact_mod_cast upper_paid k _ deep (by omega)
  unfold mix
  simp only [Pi.zero_apply,zero_mul,sum_const_zero,add_zero]
  exact dvd_add_left off

/-- The silent deletion's standard identity itself pays each column
at the very same height on this entire family. -/
theorem unit_basis (s k d : ℕ) (deep : 0 < k) (x : ℤ × (Fin d → ℤ)) :
    (scale s:ℤ) ∣ mix shadow s k d x := by
  apply dvd_add
  · apply dvd_mul_of_dvd_right
    exact_mod_cast silent_bank s k 1 deep
  · apply dvd_sum
    intro i _
    apply dvd_mul_of_dvd_right
    exact_mod_cast silent_bank s k (i.val+2) deep

theorem gap_after (k d : ℕ) (deep : 5 ≤ k) :
    (receiver speaker (2*2^k) k d).ker.index ≠ 1 ↔
       ¬(scale (Core.TerminalBand.width k)) ∣ Core.TerminalBand.readout speaker k := by
  have launch := (Core.TerminalBand.frame k (show 5 ≤ k by omega)).2
  have positive : 0 < k := by omega
  rw [colength _ _ _ _ positive,ne_eq,← Nat.dvd_one,←bill _ _ _ _ positive,one_mul,
    ←launch]
  apply not_congr
  have a := one_bank speaker (Core.TerminalBand.width k) k 1 positive
  have b := Core.TerminalBand.terminal speaker k (by omega)
  rw [scale] at b ⊢
  simp only [mul_one] at a
  exact not_iff_not.mp (a.trans b.symm)

theorem escape_at_either_width (d : ℕ → ℕ) :
    (∀ K : ℕ, ∃ k > K, 5 ≤ k ∧
      (receiver speaker (2*2^k) k (d k)).ker.index ≠ 1) ↔ awake speaker := by
  rw [← Core.TerminalBand.endpoint]
  unfold Core.TerminalBand.globalSaving
  exact forall_congr' fun _ ↦ exists_congr fun k ↦ and_congr_right fun _ ↦
    and_congr_right fun deep ↦ (gap_after k _ deep).trans (Core.TerminalBand.exact_phase k deep).symm

end
end Core.SharedIndex