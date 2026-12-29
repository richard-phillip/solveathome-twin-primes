import Core.EarlyMaximum

/-!
# A full-strength false observation at the exact finite peak

There is plenty of room left for the translated cell without wrapping.
Even all powers of the clock can miss the historical departure, with
one unaltered ordinary label and one compatible but dark comparison
input. This tests the same row through the given old finite request.
-/
namespace Core.FiniteMiss

open Core.ForwardPhase Core.FirstDebit Core.FiniteLock Core.EarlyMaximum
open Core.SourceWord Core.OriginMaximum Core.EarlierSelf Core.PulseControl
open Core.PostCutControl Core.HistoryControl Core.PrimeShadow Core.PhaseLock
open Core.SingleScar Core.FreshLaunch Core.ClockSurgery Core.AngularLimits
open Core.MovedRegister Core.UnaryRotor
open Filter Topology
open scoped Classical
noncomputable section

theorem rawAlias (M n : ℕ) (_pos : 0<M) (_actual : 2≤n) (lower : Nat.Prime n)
    (safe : (n+2).Coprime M) : readUnary M n ∧ readUnary M (n+2) := by
  refine ⟨fun p k hp _ => (ordinaryPort _actual).mpr lower _ hp k,?_⟩
  intro p k hp div
  have d := (dvd_pow_self p (by omega : k+1≠0)).trans div
  exact Or.inl (fun touch => hp.not_dvd_one (by simpa only [safe] using Nat.dvd_gcd touch d))

theorem oldAngleCost (B H u : ℕ) (ok : admissible H u) :
    ∃ n > B, nonPair n ∧ n ≡ u [MOD H] ∧
      ∃ M > n+2, H ∣ M ∧
        (∀ y, registered M (y.val M) → trace y B M ≤ trace (ofNat 0) B M) ∧
        (∀ k ≥ 1, jointCell (ofNat 0) B (M^k) radius n = radius^(n+2)) ∧
        (∃ x, compatiblePair x ∧
          (∀ k L, 0<L → L ∣ M^k → agree x (ofNat n) L) ∧
          (∀ C, forwardReading x C = 0) ∧
          ¬ compatiblePair (advance (ofNat 0) n)) := by
  obtain ⟨n,high,pr,hit,_,free⟩ := unaryRequest H u 1 B ok (by decide)
  let M := H*((n+1)*(n+1))
  have old := pr.1
  have late : n+2 < M := by
    have span := Nat.mul_le_mul_left (n+1) (by omega : 3 ≤ n+1)
    exact lt_of_lt_of_le (by omega : n+2 < (n+1)*(n+1)) (Nat.le_mul_of_pos_left _ ok.1)
  have pos : 0<M := by omega
  have neighbor : (n+2).Coprime (n+1) := by
    apply Nat.coprime_of_dvd
    intro p hp l r
    have c := Nat.dvd_sub l r
    rw [show n+2-(n+1) = 1 by omega] at c
    exact hp.not_dvd_one c
  have cozy : (n+2).Coprime M := Nat.coprime_mul_iff_right.mpr
    ⟨(hit.add_right 2).gcd_eq.trans ok.2.2,Nat.coprime_mul_iff_right.mpr ⟨neighbor,neighbor⟩⟩
  refine ⟨n,high,pr,hit,M,late,dvd_mul_right _ _,
    fun y reg => (winner _ _ _ pos reg).1,?_,?_⟩
  · intro k large
    have pm : 0<M^k := pow_pos pos _
    haveI : NeZero (M^k) := ⟨pm.ne'⟩
    obtain ⟨one,two⟩ := rawAlias _ _ pm pr.2.1.two_le pr.2.1 (cozy.pow_right k)
    have big := Nat.le_of_dvd pm (dvd_pow_self M (by omega : k≠0))
    rw [jointCell,dif_pos pm,if_pos ⟨by omega,high,by omega⟩,twoFromHead]
    simp [ofNat_val _ _ pm,one,two]
  · obtain ⟨x,paid,hist⟩ := birth n
    obtain ⟨pair,_,_,_,dark⟩ := fullTape x n pr paid
    refine ⟨x,pair,?_,dark,fun hitPair => pr.2.2 ((ordinaryHits _ (by omega)).mp
      ((offsetPair _ _).mp hitPair).2)⟩
    intro k L big d
    have safe := (cozy.pow_right k).of_dvd_right d
    exact exactTape _ _ _ ((hist L big safe.symm).trans (ofNat_val _ _ big).symm)

end
end Core.FiniteMiss
