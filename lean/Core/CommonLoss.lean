import Core.EchoTest
import Mathlib.Data.Nat.ChineseRemainder

/-!
# One turn for a whole request

Each clock is read on the same time t. The label is composite on
the ordinary source and both completed lower bits are dark.
-/
namespace Core.CommonLoss

open Core.ForwardPhase Core.SingleScar Core.AngularLimits Core.PulseLoss
open Core.PhaseLock Core.EchoTest

def batch (x : Branch) (n : ℕ) (S : Finset ℕ) (D : ℕ → ℕ) (T : ℕ) : Prop :=
  ∃ t > T+2, ¬ hits (ofNat n) t ∧ ¬ hits x t ∧
    ∀ p ∈ S, loss (ofNat n) p (D p) t ∧ loss x p (D p) t

theorem atChild (x : Branch) (p k t u : ℕ) (hp : Nat.Prime p)
    (eq : t ≡ u [MOD p^(k+2)]) : loss x p k t ↔ loss x p k u := by
  have left := (eq.of_dvd (pow_dvd_pow p (by omega : k+1 ≤ k+2))).add_left (x.val (p^(k+1)))
  have right := eq.add_left (x.val (p^(k+2)))
  rw [exactLoss x p k t hp,exactLoss x p k u hp]
  exact and_congr ⟨left.symm.trans,left.trans⟩ (not_congr ⟨right.symm.trans,right.trans⟩)

theorem dark (x : Branch) (p k t : ℕ) (hp : Nat.Prime p) (l : loss x p k t) :
    ¬ hits x t := fun line => l.2 (line p (k+1) hp)

theorem mergeTurns (x : Branch) (n : ℕ) (S : Finset ℕ) (D : ℕ → ℕ) (T : ℕ)
    (some : S.Nonempty) (pr : ∀ p ∈ S, Nat.Prime p)
    (loc : ∀ p ∈ S, ∃ t : ℕ, loss (ofNat n) p (D p) t ∧ loss x p (D p) t) :
    batch x n S D T := by
  choose! r same using loc
  let q := fun p => p^(D p+2)
  have nz : ∀ p ∈ S, q p ≠ 0 := fun p hp => pow_ne_zero _ (pr p hp).ne_zero
  have co : Set.Pairwise (↑S : Set ℕ) (fun p u => Nat.Coprime (q p) (q u)) := by
    intro p h u g d
    exact Nat.coprime_pow_primes _ _ (pr p h) (pr u g) d
  let z := Nat.chineseRemainderOfFinset r q S nz co
  let L := ∏ p ∈ S, q p
  have pos : 0 < L := Finset.prod_pos fun p h => Nat.pos_of_ne_zero (nz p h)
  let t := L*(T+3)+z.val
  have high : T+3 ≤ L*(T+3) := Nat.le_mul_of_pos_left _ pos
  have all (p) (hp : p ∈ S) : loss (ofNat n) p (D p) t ∧ loss x p (D p) t := by
    have div : q p ∣ L := Finset.dvd_prod_of_mem q hp
    have angle : t ≡ r p [MOD q p] :=
      (Nat.ModEq.of_dvd div Nat.ModEq.modulus_mul_add).trans (z.property p hp)
    exact ⟨(atChild _ _ _ _ _ (pr p hp) angle).mpr (same p hp).1,
      (atChild _ _ _ _ _ (pr p hp) angle).mpr (same p hp).2⟩
  obtain ⟨p,hp⟩ := some
  exact ⟨t,by unfold t; omega,dark _ _ _ _ (pr p hp) (all p hp).1,
    dark _ _ _ _ (pr p hp) (all p hp).2,all⟩

theorem request (x : Branch) (n : ℕ) :
    physical x n ↔
    ∀ S : Finset ℕ, S.Nonempty → (∀ p ∈ S, Nat.Prime p) →
      ∀ D : ℕ → ℕ, ∀ T, batch x n S D T := by
  constructor
  · intro h S nonempty good D T
    apply mergeTurns x n S D T nonempty good
    intro p hp
    obtain ⟨u,_,hit,_⟩ := lateLoss n p (D p) T (good p hp)
    refine ⟨u,hit,?_⟩
    unfold loss
    rw [h _ (pow_pos (good p hp).pos _),h _ (pow_pos (good p hp).pos _)]
    simpa only [loss,ofNat_val n _ (pow_pos (good p hp).pos _)] using hit
  · intro h
    refine allClocks x n ?_
    intro p hp j
    obtain ⟨t,_,_,_,row⟩ := h {p} (by simp) (by simpa using hp) (fun _ => j) 0
    have test := row p (by simp)
    exact lowerProjection x p n j (j+1) hp (by omega) (captureLoss x n p j t hp test.1 test.2)

end Core.CommonLoss
