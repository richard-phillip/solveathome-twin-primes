import Core.FirstDebit

/-!
# The finite register has a pinned origin

Before taking any infinite-clock limit the common unary and internally
translated terms already select the ordinary phase at radius 1/3.
Every strict loss at an old divisor persists on all refinements.
-/
namespace Core.FiniteLock

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullTurnMaximum
open Core.UnaryRotor Core.MovedRegister Core.FirstDebit Core.AngularLimits
open Filter Topology Finset
open scoped Classical
noncomputable section

def radius : ℝ := 1/3

theorem inside : 0<radius ∧ radius<1 := by unfold radius;norm_num

def dot (y : Branch) (B M s : ℕ) : ℝ :=
  radius * register y M radius s + (1-radius)/4 * jointCell y B M radius s

def trace (y : Branch) (B M : ℕ) := oneInput y B radius M

theorem direct (y : Branch) (B M s : ℕ) (pm : 0<M) :
    dot y B M s =
     (if 2≤s ∧ s<M ∧ readUnary M (y.val M+s) then radius^(s+1) else 0) +
     (if 2≤s ∧ B<s ∧ s<M ∧ readUnary M (y.val M+s) ∧
       readUnary M (y.val M+s+2) then (1-radius)/4 * radius^(s+2) else 0) := by
  haveI : NeZero M := ⟨pm.ne'⟩
  rw [dot,standardRow _ _ pm,jointCell,dif_pos pm,twoFromHead]
  rw [mul_ite,mul_zero,← pow_succ',mul_ite,mul_zero]
  congr 1
  by_cases l : readUnary M (y.val M+s) <;> by_cases u : readUnary M (y.val M+s+2) <;>
    simp only [l,u] <;>
    split_ifs <;> first | rfl | tauto | simp

theorem under (y : Branch) (B M s : ℕ) (pm : 0<M) :
    0 ≤ dot y B M s ∧ dot y B M s ≤
      (2/3 : ℝ)*radius^s - (2/3 : ℝ)*radius^(s+1) := by
  rw [direct _ _ _ _ pm,pow_succ,pow_succ radius (s+1),pow_succ]
  have lamp : 0 < radius^s := pow_pos inside.1 _
  split <;> split <;> unfold radius at * <;> constructor <;> linarith

theorem firstPart (y : Branch) (B M p : ℕ) (pm : 0<M) (low : 2≤p) (room : p<M)
    (lost : ¬ readUnary M (y.val M+p)) (real : readUnary M p)
    (old : ∀ s ≥ 2, s ≤ p+1 → readUnary M (y.val M+s) → readUnary M s) :
    (∑ s ∈ range (p+1), dot y B M s) + radius^(p+1) ≤
      ∑ s ∈ range (p+1), dot (ofNat 0) B M s := by
  have zero : (ofNat 0).val M = 0 := by simp [ofNat]
  have prior (s : ℕ) (hi : s<p) : dot y B M s ≤ dot (ofNat 0) B M s := by
    rw [direct _ _ _ _ pm,direct _ _ _ _ pm,zero,Nat.zero_add]
    apply add_le_add
    · split
      · next h => rw [if_pos ⟨h.1,h.2.1,old _ h.1 (by omega) h.2.2⟩]
      · split <;> have := inside.1 <;> positivity
    · split
      · next h =>
        rw [if_pos ⟨h.1,h.2.1,h.2.2.1,old _ h.1 (by omega) h.2.2.2.1,
          old _ (by omega) (by omega) h.2.2.2.2⟩]
      · split
        · have e := inside
          exact mul_nonneg (by linarith) (pow_nonneg e.1.le _)
        · exact le_rfl
  have endSlot : dot y B M p + radius^(p+1) ≤ dot (ofNat 0) B M p := by
    rw [direct _ _ _ _ pm,direct _ _ _ _ pm,zero,Nat.zero_add]
    simp only [lost,real,low,room,false_and,true_and,and_false,ite_false,ite_true,add_zero,zero_add]
    split
    · exact le_add_of_nonneg_right (mul_nonneg (by have := inside.2;linarith)
        (pow_nonneg inside.1.le _))
    · simp
  rw [sum_range_succ,sum_range_succ,add_assoc]
  exact add_le_add (sum_le_sum (fun s h => prior s (mem_range.mp h))) endSlot

theorem afterPart (y : Branch) (B M p k : ℕ) (pm : 0<M) :
    ∑ i ∈ range k, dot y B M (p+1+i) ≤ (2/3 : ℝ)*radius^(p+1) := by
  have stronger : (∑ i ∈ range k, dot y B M (p+1+i)) +
      (2/3 : ℝ)*radius^(p+1+k) ≤ (2/3 : ℝ)*radius^(p+1) := by
    induction k with
    | zero => simp
    | succ k ih =>
      have line := (under y B M (p+1+k) pm).2
      rw [sum_range_succ,← Nat.add_assoc (p+1) k 1]
      linarith
  exact le_trans (le_add_of_nonneg_right
    (mul_nonneg (by norm_num) (pow_nonneg inside.1.le _))) stronger

def toll (D : ℕ) := (1/3 : ℝ)*radius^(D+1)

theorem separation (y : Branch) (B M D : ℕ) (pm : 0<M) (dd : 0<D) (sub : D ∣ M)
    (row : registered M (y.val M)) (wrong : y.val D ≠ 0) :
    trace y B M + toll D ≤ trace (ofNat 0) B M := by
  have no : ¬ D ∣ y.val M := fun d => wrong
    ((y.reduce D M dd pm sub).symm.trans (Nat.mod_eq_zero_of_dvd d))
  obtain ⟨p,small,room,old,blot,self,behind⟩ := firstOmission _ _ _ pm dd sub row no
  have stage := firstPart y B M p pm small room blot self behind
  have limited := afterPart y B M p (M-(p+1)) pm
  have safe : 0 ≤ ∑ j ∈ range (M-(p+1)), dot (ofNat 0) B M (p+1+j) :=
    sum_nonneg fun j _ => (under _ _ _ _ pm).1
  have splitAt (z : Branch) : trace z B M =
      (∑ s ∈ range (p+1), dot z B M s) + ∑ i ∈ range (M-(p+1)), dot z B M (p+1+i) := by
    change (∑ s ∈ range M, dot z B M s) = _
    rw [← sum_range_add, Nat.add_sub_of_le (by omega : p+1≤M)]
  have dim := pow_le_pow_of_le_one inside.1.le inside.2.le (by omega : p+1 ≤ D+1)
  rw [splitAt,splitAt,toll]
  linarith

end
end Core.FiniteLock
