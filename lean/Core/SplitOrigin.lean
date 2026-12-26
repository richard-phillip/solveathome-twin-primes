import Core.LagPort
import Mathlib.NumberTheory.LSeries.PrimesInAP

/-!
# Sharp control for doing the two measurements with independent origins

Both marginal rows may come from actual prime times as far forward
as desired. Every finite angular diagram may match the same backward
unit pair. Even the true upper neighbour of the lower witness can
be forced to fail. This is a test of a detector architecture only.
-/

namespace Core.SplitOrigin

open Polynomial Core.OffsetJet Core.RootRing Core.JetTransport Core.ForwardPhase
open Core.PhaseContact Core.ContactRing

noncomputable section

private theorem progression {M : ℕ} (pos : 0 < M) :
    (4 * M - 1).Coprime (M * (4 * M + 1)) := by
  apply Nat.coprime_of_dvd
  intro q hq left right
  have one : 4 * M - (4 * M - 1) = 1 := by omega
  rcases hq.dvd_mul.mp right with h | h
  · exact hq.not_dvd_one (one ▸ Nat.dvd_sub (dvd_mul_of_dvd_right h 4) left)
  · have two : 4 * M + 1 - (4 * M - 1) = 2 := by omega
    have divides : q ∣ 2 := two ▸ Nat.dvd_sub h left
    have same : q = 2 := (Nat.dvd_prime Nat.prime_two).mp divides |>.resolve_left hq.ne_one
    rw [same] at left
    omega

/-- Both individual physical probes are live. A single origin cannot
be reconstructed just by equating the upper phases with lagged lower
phases in all requested local rings. -/
theorem separated (M B : ℕ) (pos : 0 < M) :
    ∃ a b : ℕ, B < a ∧ Nat.Prime a ∧ Nat.Prime b ∧
      a + 2 < b ∧ ¬ Nat.Prime (a + 2) ∧
      a % M = backwardUnit.val M ∧ b ≡ a + 2 [MOD M] := by
  obtain ⟨a,late,pa,res⟩ := Nat.forall_exists_prime_gt_and_modEq
    (B + 4 * M + 1) (by positivity) (progression pos)
  have modM := res.of_dvd (dvd_mul_right M (4*M+1))
  have plus : 4 * M - 1 + 2 = 4 * M + 1 := by omega
  have actual : ¬ Nat.Prime (a + 2) := by
    have upper := (res.of_dvd (dvd_mul_left (4 * M + 1) M)).add_right 2
    rw [plus] at upper
    have div := (upper.dvd_iff dvd_rfl).mpr (dvd_refl _)
    exact Nat.not_prime_of_dvd_of_lt div (by omega) (by omega)
  have start : a % M = backwardUnit.val M := by
    have h : a ≡ M - 1 [MOD M] := by
      apply Nat.ModEq.add_right_cancel' 1
      have lift := modM.add_right 1
      rw [Nat.sub_add_cancel (by omega)] at lift
      rw [Nat.sub_add_cancel pos]
      exact lift.trans ((Nat.modEq_zero_iff_dvd.mpr (dvd_mul_left M 4)).trans
        (Nat.modEq_zero_iff_dvd.mpr (dvd_refl M)).symm)
    change a % M = (M - 1) % M at h
    rwa [Nat.mod_eq_of_lt (by omega : M - 1 < M)] at h
  obtain ⟨b,after,pb,classOne⟩ :=
    Nat.forall_exists_prime_gt_and_modEq (a + 2) pos.ne' (Nat.coprime_one_left M)
  refine ⟨a,b,by omega,pa,pb,after,actual,start,classOne.trans ?_⟩
  have up := modM.add_right 2
  rw [plus] at up
  exact ((Nat.modEq_zero_iff_dvd.mpr (dvd_mul_left M 4)).add_right 1).symm.trans up.symm

/-- A single witness per arm can service the whole batch, through
all requested depths. Neither arm can change within the batch. -/
theorem false_merge (S : Finset ℕ) (e B : ℕ) :
    ∃ a b : ℕ, B < a ∧ Nat.Prime a ∧ Nat.Prime b ∧ a + 2 < b ∧
      ¬ Nat.Prime (a + 2) ∧ ∀ p ∈ S, Nat.Prime p → ∀ i ≤ e,
        agree (p ^ i) (tag p a) (angle backwardUnit p i) ∧
        agree (p ^ i) (tag p b) (tag p a * rotor (ZMod p) ^ 2) := by
  obtain ⟨a,b,late,left,right,diff,dead,origin,offset⟩ :=
    separated _ B (span_pos S e)
  refine ⟨a,b,late,left,right,diff,dead,?_⟩
  intro p mem prime i small
  haveI : Fact p.Prime := ⟨prime⟩
  have div := (pow_dvd_pow p small).trans (divides_span prime mem e)
  refine ⟨read_cylinder backwardUnit (span_pos S e) origin prime div,?_⟩
  rw [← translate, agreement]
  exact offset.of_dvd div

end
end Core.SplitOrigin
