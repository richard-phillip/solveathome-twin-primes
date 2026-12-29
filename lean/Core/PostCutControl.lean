import Core.PulseControl
import Mathlib.NumberTheory.LSeries.PrimesInAP

/-!
# The controls can be launched in any prescribed old chart

The ordinary excitation is only a unary prime. Its upper label is
deliberately composite. A complete compatible phase attached at this
source launch retains the whole old family, including its motions at
every precision and the real post-event two-bit tape at all times t>2.
-/
namespace Core.PostCutControl

open Core.ForwardPhase Core.MixedClock Core.PrimeShadow Core.NativeTurn
open Core.NativeClock Core.SingleScar Core.ClockSurgery Core.PulseControl Core.AngularLimits Core.PhaseLock
open Core.CommonCrossing Core.SharedArc Core.Midpoint Core.SignedPacket Filter Topology

/-- Only a one-port arithmetic calibration is used. The unused control
modulus Q has both a common CRT return and a priced +2 carrier. -/
theorem unaryLaunch (B H u : ℕ) (pos : 0 < H)
    (lower : u.Coprime H) (upper : (u+2).Coprime H) :
    ∃ n > B, nonPair n ∧ n ≡ u [MOD H] ∧ (n+2).Coprime H := by
  let Q := 2*H+1
  have co : H.Coprime Q := by
    apply Nat.coprime_of_dvd
    intro p hp l h
    have g := Nat.dvd_sub h (dvd_mul_of_dvd_right l 2)
    exact hp.not_dvd_one (by simpa [Q] using g)
  have localUnit : (2*H-1).Coprime Q := by
    apply Nat.coprime_of_dvd
    intro p hp low high
    have div : p ∣ 2 := by
      rw [show 2 = Q - (2*H-1) by unfold Q;omega]
      exact Nat.dvd_sub high low
    have value := (Nat.dvd_prime Nat.prime_two).mp div |>.resolve_left hp.ne_one
    rw [value] at low
    omega
  let z := Nat.chineseRemainder co u (2*H-1)
  have a : z.val.Coprime H := z.property.1.gcd_eq.trans lower
  have b : z.val.Coprime Q := z.property.2.gcd_eq.trans localUnit
  have unit : z.val.Coprime (H*Q) := Nat.coprime_mul_iff_right.mpr ⟨a,b⟩
  obtain ⟨n,late,lit,angle⟩ := Nat.forall_exists_prime_gt_and_modEq
    (B+Q+3) (Nat.mul_pos pos (by unfold Q;omega)).ne' unit
  have clockH := (angle.of_dvd (dvd_mul_right H Q)).trans z.property.1
  have clockQ := (angle.of_dvd (dvd_mul_left Q H)).trans z.property.2
  have seen := clockQ.add_right 2
  rw [show 2*H-1+2=Q by unfold Q;omega] at seen
  have charged := (seen.dvd_iff (dvd_refl Q)).mpr (dvd_refl _)
  have silent := Nat.not_prime_of_dvd_of_lt charged
    (by unfold Q;omega : 1 < Q) (by omega)
  exact ⟨n,by omega,⟨by omega,lit,silent⟩,clockH,(clockH.add_right 2).gcd_eq.trans upper⟩

/-- This is a physical lower label and a nonordinary surviving input.
All higher precision comparisons over the requested finite base are
correct. One complete binary calibration can be included by taking H even. -/
theorem falseLaunch (B H u : ℕ) (pos : 0 < H)
    (lower : u.Coprime H) (upper : (u+2).Coprime H) :
    ∃ n > B, nonPair n ∧ n ≡ u [MOD H] ∧
      ∃ x : Branch, compatiblePair x ∧
        (∀ k M, 0 < M → M ∣ H^k → agree x (ofNat n) M) ∧
        (∀ k, x.val (n^k) = n % (n^k)) ∧
        (∀ p, Nat.Prime p → p ∣ n+2 → ∀ k, (advance x 2).val (p^k) = p%(p^k)) ∧
        (∀ t, hits x t ↔ hits (ofNat n) t ∨ t=2) ∧
        (∀ t>2, compatiblePair (advance x t) ↔ compatiblePair (advance (ofNat n) t)) ∧
        (∀ b, forwardReading x b=0) ∧ ¬ quiet x ∧ (∀ᶠ M in clocks, replayWall x M) := by
  obtain ⟨n,late,hp,angle,coprime⟩ := unaryLaunch B H u pos lower upper
  obtain ⟨x,actual,rows⟩ := birth n
  obtain ⟨bound,agreement,_,same,dark⟩ := fullTape x n hp actual
  obtain ⟨self,carry⟩ := markedBoth x n hp actual
  refine ⟨n,late,hp,angle,x,bound,?_,?_,carry,agreement,same,dark,?_,
    (hiddenReverse x bound).mpr self⟩
  · intro k M hM div
    have safe := (coprime.pow_right k).of_dvd_right div
    exact exactTape _ _ _ ((rows M hM safe.symm).trans (ofNat_val n M hM).symm)
  · exact fun k => (firstSelf x n hp actual k).trans (ofNat_val _ _ (pow_pos hp.2.1.pos _))
  · intro settled
    have noOrd (m) : ¬ physical x m := by
      intro angle
      have real : m=0 ∨ forward x 0 := by
        rcases Nat.eq_zero_or_pos m with zero|yes
        · exact Or.inl zero
        · exact Or.inr ((forward_iff x 0).mpr ⟨m,yes,angle⟩)
      rcases real with zero|live
      · subst m
        have e := angle 2 (by decide)
        rw [binaryInput x bound] at e
        norm_num at e
      · exact escape x n hp.1 hp.2.1 hp.2.2 actual 0 live
    exact escape x n hp.1 hp.2.1 hp.2.2 actual 0
      ((quietCharge x bound 0).mpr ⟨settled,self,fun m _ => noOrd m⟩)

theorem beyondEveryRequest (B : ℕ) :
    ∃ n > B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
      ∃ x, compatiblePair x ∧ ¬forward x B ∧
        (∀ k, x.val (2^k) = n%(2^k)) ∧
        (∀ t : ℕ, hits x t ↔ hits (ofNat n) t ∨ t=2) := by
  obtain ⟨n,late,hp,_,x,live,read,_,_,support,_,dark,_,_⟩ :=
    falseLaunch B 2 1 (by decide) (by decide) (by decide)
  refine ⟨n,late,hp.2.1,hp.2.2,x,live,?_,?_,support⟩
  · exact (bothOrders x B).2.1.mp (dark B)
  · exact fun k => (read k _ (by positivity) (dvd_refl _)).1.trans
      (ofNat_val _ _ (by positivity))

end Core.PostCutControl
