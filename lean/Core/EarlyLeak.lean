import Core.SelfRegistration

/-!
# Remove only the origin cell: a counterexample on every late clock

Shift one full 3-component by minus four. Its historical contact
pays at label 7 instead. Every ordinary light through 8 is retained;
9 is newly lit although the underlying translate is composite.
-/
namespace Core.EarlyLeak

open Core.ForwardPhase Core.SourceWord Core.FirstDebit Core.FiniteLock
open Core.InitialContact Core.UnaryRotor Core.PrimeShadow Core.PulseLoss
open Core.EarlyMaximum Core.AngularLimits Core.MovedRegister Core.OriginMaximum
open Core.EarlierSelf Core.WholeSource Core.HistoryControl Core.PrimePowerSubdivision
open Core.SingleScar Core.SelfRegistration
open Finset Filter Topology
open scoped Classical
noncomputable section

def turnedThree := assemble (fun p => if p=3 then origin (ofNat 3) 7 else ofNat 0)

theorem shiftThree (M : ℕ) (pm : 0<M) (s : ℕ) (native : 2≤s) (odd : Nat.Prime s ∨ s=9)
    (small : s≤9) : readUnary M (turnedThree.val M+s) := by
  intro q j hq d
  let Q := q^(j+1)
  have align : turnedThree.val M+s ≡ turnedThree.val Q+s [MOD Q] :=
    (reduceRow _ (pow_pos hq.pos _) pm d).add_right s
  have paid := dvd_pow_self q (by omega : j+1 ≠ 0)
  unfold localFlank
  rw [align.dvd_iff paid]
  apply (or_congr_right (show _ ↔ _ from ⟨align.symm.trans,align.trans⟩)).mpr
  rw [turnedThree,show (assemble _).val Q = _ from installed _ q hq (j+1)]
  by_cases three : q=3
  · rw [if_pos three]
    subst q
    have name := moved (ofNat 3) 7 Q (pow_pos hq.pos _)
    rw [ofNat_val _ _ (pow_pos hq.pos _)] at name
    have lift := name.trans (Nat.mod_modEq 3 Q)
    by_cases old : s=7
    · exact Or.inr (old.symm ▸ lift)
    left
    intro mark
    have u := (lift.dvd_iff paid).mpr (dvd_refl _)
    have list : s=2 ∨ s=3 ∨ s=5 ∨ s=9 := by
      interval_cases s <;> first | omega | (revert odd;decide)
    unfold Q at u
    rcases list with rfl|rfl|rfl|rfl <;> omega
  · rw [if_neg three,ofNat_val _ _ (pow_pos hq.pos _),Nat.zero_mod,Nat.zero_add]
    rcases odd with prime|rfl
    · exact localFlank_of_prime hq prime
    · exact Or.inl fun d9 => three (by
        have div := hq.dvd_of_dvd_pow (show q ∣ 3^2 from d9)
        exact (Nat.dvd_prime_two_le (by decide : Nat.Prime 3) hq.two_le).mp div)

theorem ordinaryDark (M : ℕ) (div : 36 ∣ M) (s : ℕ) (low : 2 ≤ s) (hi : s≤9)
    (lit : readUnary M s) : Nat.Prime s := by
  have q2 := lit 2 1 (by decide) ((by decide : 2^2 ∣ 36).trans div)
  have q3 := lit 3 1 (by decide) ((by decide : 3^2 ∣ 36).trans div)
  have evenDark (s) (e : s=4 ∨ s=8) : ¬ localFlank 2 1 s := by
    rcases e with rfl|rfl <;> norm_num [localFlank,Nat.ModEq]
  have threeDark (s) (e : s=6 ∨ s=9) : ¬ localFlank 3 1 s := by
    rcases e with rfl|rfl <;> norm_num [localFlank,Nat.ModEq]
  have a : s≠4 := fun h => evenDark _ (Or.inl h) q2
  have b : s≠8 := fun h => evenDark _ (Or.inr h) q2
  have c : s≠6 := fun h => threeDark _ (Or.inl h) q3
  have d : s≠9 := fun h => threeDark _ (Or.inr h) q3
  interval_cases s <;> first | decide | omega

theorem earlier (B M : ℕ) (pm : 0<M) (div : 36 ∣ M) :
    ∑ s ∈ range 9, dot (ofNat 0) B M s ≤ ∑ s ∈ range 9, dot turnedThree B M s := by
  apply sum_le_sum
  intro s prior
  have zero : (ofNat 0).val M = 0 := by simp [ofNat]
  have hr := mem_range.mp prior
  have transfer (t) (enough : 2≤t) (small : t ≤ 9) (good : readUnary M t) :
      readUnary M (turnedThree.val M+t) :=
    shiftThree M pm t enough (Or.inl (ordinaryDark _ div _ enough small good)) small
  rw [direct _ _ _ _ pm, direct _ _ _ _ pm,zero,Nat.zero_add]
  apply add_le_add
  · split
    · next h => rw [if_pos ⟨h.1,h.2.1,transfer _ h.1 (by omega) h.2.2⟩]
    · split <;> have := FiniteLock.inside.1 <;> positivity
  · split
    · next h =>
      have prime := ordinaryDark _ div _ h.1 (by omega) h.2.2.2.1
      have last : s≠8 := fun eq => (by decide : ¬ Nat.Prime 8) (eq ▸ prime)
      rw [if_pos ⟨h.1,h.2.1,h.2.2.1,transfer _ h.1 (by omega) h.2.2.2.1,
        transfer _ (by omega) (by omega) h.2.2.2.2⟩]
    · split
      · have c := FiniteLock.inside
        exact mul_nonneg (by linarith) (pow_nonneg c.1.le _)
      · exact le_rfl

theorem skips (B M : ℕ) (pm : 0<M) (div : 36 ∣ M) :
    dot (ofNat 0) B M 9 + radius^10 ≤ dot turnedThree B M 9 := by
  have live := shiftThree M pm 9 (by decide) (Or.inr rfl) le_rfl
  have miss : ¬ readUnary M 9 := fun l =>
    (by decide : ¬Nat.Prime 9) (ordinaryDark _ div _ (by decide) le_rfl l)
  have zero : (ofNat 0).val M = 0 := by simp [ofNat]
  have big := Nat.le_of_dvd pm div
  rw [direct _ _ _ _ pm,direct _ _ _ _ pm,zero,Nat.zero_add]
  simp only [miss,live,true_and,false_and,and_false,ite_false,zero_add,
    show 9<M by omega,show 2≤9 by decide,ite_true]
  split
  · exact le_add_of_nonneg_right (mul_nonneg (by have := FiniteLock.inside.2;linarith)
      (pow_nonneg FiniteLock.inside.1.le _))
  · simp

theorem unrestrictedFails (B M : ℕ) (pm : 0<M) (div : 36 ∣ M) :
    trace (ofNat 0) B M < trace turnedThree B M ∧
      cooled turnedThree B M < cooled (ofNat 0) B M := by
  have high := Nat.le_of_dvd pm div
  have first := earlier B M pm div
  have extra := skips B M pm div
  have stay := afterPart (ofNat 0) B M 9 (M-10) pm
  have safe : 0 ≤ ∑ i ∈ range (M-10), dot turnedThree B M (10+i) :=
    sum_nonneg fun j _ => (under _ _ _ _ pm).1
  have splitAt (z : Branch) : trace z B M =
      ((∑ s ∈ range 9, dot z B M s) + dot z B M 9) + ∑ i ∈ range (M-10), dot z B M (10+i) := by
    change (∑ s ∈ range M, dot z B M s) = _
    rw [← sum_range_succ,←sum_range_add,Nat.add_sub_of_le (by omega : 9+1≤M)]
  have raw : trace (ofNat 0) B M < trace turnedThree B M := by
    rw [splitAt,splitAt]
    have price := pow_pos FiniteLock.inside.1 10
    linarith
  have separate : turnedThree.val M ≠ 0 := by
    intro h
    have law := extOn turnedThree (ofNat 0) B M pm (by rw [h,ofNat_val _ _ pm,Nat.zero_mod])
    exact raw.ne law.symm
  have quiet := physicalQuiet M
  have forced := coldSplit _ B M M pm pm (dvd_refl _) separate
  have zero : cooled (ofNat 0) B M = trace (ofNat 0) B M := by rw [cooled,quiet,sub_zero]
  exact ⟨raw,by rw [zero];linarith [cost M]⟩

end
end Core.EarlyLeak
