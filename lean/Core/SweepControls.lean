import Core.DiscountSweep

/-!
# The end of a complete turn and its silent internal translate
-/
namespace Core.SweepControls

open Core.ForwardPhase Core.AngularRake Core.NativeClock Core.NativeEnvelope
open Core.SingleSweep Core.DiscountSweep Core.AngularLimits Core.PrimePowerSubdivision
open Filter Finset Topology
noncomputable section
open scoped Classical

/-- A forced positive input enforces a true full turn if its initial
residue exactly replays the origin. -/
theorem replayDelay (x : Branch) (B M : ℕ) (pos : 0 < M)
    (echo : x.val M = B % M) : slot x B M + 1 = M := by
  have h := sameRow x B M pos
  rw [echo] at h
  have q : B + (1+slot x B M) ≡ B+0 [MOD M] := by
    rw [←add_assoc]
    exact h
  have law := Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_left_cancel' B q)
  have hi : slot x B M < M := Nat.mod_lt _ pos
  have paid : M ≤ 1+slot x B M := Nat.le_of_dvd (by omega) law
  omega

/-- Every finite membership check pays some monomial. An observer can
see it all the way to the edge by releasing the discount too early.
No label bound is part of this test. -/
theorem allFinite (B M : ℕ) (pos : 0 < M) (r : ℝ) (hr : 0 < r) (edge : r ≤ 1) :
    r^M ≤ whole B M r := by
  let j := first B M
  have small : j < M := withinClock B M pos
  have base : r^M ≤ r^(j+1) := pow_le_pow_of_le_one hr.le edge small
  have observed : gate M (B+1+j) := (fromInput B M pos).1
  have firstBit : (if gate M (B+1+j) then r^(j+1) else 0) ≤ whole B M r := by
    apply single_le_sum (f := fun t => if gate M (B+1+t) then r^(t+1) else 0)
      _ (mem_range.mpr small)
    intro k _
    split <;> positivity
  rw [if_pos observed] at firstBit
  exact base.trans firstBit

theorem oneOnRim (B M : ℕ) (pos : 0 < M) [NeZero M] :
    1 ≤ (packet M B 1).re := by
  rw [packetWord,Complex.ofReal_re]
  simpa using allFinite B M pos 1 zero_lt_one le_rfl

/-- On the lower odd row at physical 7 the upper row is 9.
It is congruent to its own prime at clock 3, but at 9 the same
address is unmarked. The lower input does not turn off. -/
theorem transportedMistake :
    portRead (rotor 3) 7 = 1 ∧ portValue (turn (rotor 9) 7) = 1 ∧
    portRead (rotor 9) 7 = 0 ∧
    (advance (ofNat 7) 2).val 9 = 0 ∧ ((ofNat 7).val 9 + 2) / 9 = 1 := by
  have marked : port 3 7 := by
    refine ⟨by decide,fun p k hp _ => localFlank_of_prime hp (by decide)⟩
  have marked9 : port 9 7 := by
    refine ⟨by decide,fun p k hp _ => localFlank_of_prime hp (by decide)⟩
  have overlay : gate 3 7 := by
    refine ⟨marked,by decide,?_⟩
    intro p k hp d
    have size := Nat.le_of_dvd (show 0 < 3 by decide) d
    have h₁ := hp.two_le
    have h₂ : k+1 < p^(k+1) := Nat.lt_pow_self hp.one_lt
    have div := (dvd_pow_self p (by omega : k+1 ≠ 0)).trans d
    have same := (Nat.dvd_prime_two_le (by decide : Nat.Prime 3) hp.two_le).mp div
    subst p
    have tiny : k = 0 := by
      by_contra larger
      have he : 3^2 ≤ (3:ℕ)^(k+1) := Nat.pow_le_pow_right (by decide) (by omega)
      omega
    subst k
    exact Or.inr (by decide)
  have erased : ¬ gate 9 7 := by
    intro live
    have e : localFlank 3 1 9 := live.2.2 3 1 (by decide) (by decide)
    exact (by unfold localFlank; decide : ¬ localFlank 3 1 9) e
  rw [twoFromOne,singlePort,twoFromOne,if_pos overlay,if_pos marked9,if_neg erased]
  exact ⟨rfl,rfl,rfl,by decide,by decide⟩

/-- At any fixed discount, the cut-to-cut identity retains the
coefficient of the first physical integer exactly, with no overlay. -/
theorem afterTurn (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    glow B r = (if compatiblePair (ofNat (B+1)) then r else 0) + r * glow (B+1) r := by
  have tail (j : ℕ) : native B r (j+1) = r * native (B+1) r j := by
    unfold native
    rw [show B+1+(j+1) = B+1+1+j by omega,pow_succ]
    split <;> ring
  unfold glow
  rw [(nativeSum B r hr cut).tsum_eq_zero_add]
  simp only [tail,tsum_mul_left]
  simp only [native,add_zero,zero_add,pow_one]

end
end Core.SweepControls
