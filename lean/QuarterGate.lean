import Core

/-!
# Height control in the very first relative arc
This file is a finite control for the signed pressure. Its explicit
numerical conclusion supplies no second firing past arbitrary replay.
-/

namespace Audit.OrdinaryAngle

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real

open Core.TerminalBand Core.SharedIndex Core.RadialGate

open Core.FixedSignal

open Core.ReceiverLift

open Core.LaunchPrice
noncomputable section

theorem bill7 : 0 < angle lower 7 := by
  rw [fresh _ (by decide),exact_phase _ (by decide),terminal _ _ (by decide)]
  exact ⟨137,by decide,by decide,by decide,by
    rw [physical _ _ (by decide : 2 < 137)]
    decide⟩

theorem receipt_at (b : ℕ) (base : 2 ≤ b) :
    0 < reading b ∧ reading b ≤ 2 / (b:ℝ)^256 := by
  have live : 0 < entry b 0 := by
    unfold entry receipt
    have chargeNow : 0 < angle lower (7+0) := bill7
    have start : 0 < b := by omega
    positivity
  refine ⟨live.trans_le ((recap _ base).le_tsum 0 (fun i _ ↦ nonneg _ _)),?_⟩
  have small := (rest b 0 base).2
  simpa only [snip,range_zero,sum_empty,sub_zero,receipt,show placeSize (0+1)=256 from
    (by decide),Nat.cast_pow] using small

theorem actual_floor (d : ℕ) (height : 0 < d) (a : ℤ) (old : reading 2 * d = a) :
    2^255 ≤ d := by
  obtain ⟨positive,short⟩ := receipt_at 2 le_rfl
  have paid : 0 < (a:ℝ) := old ▸ (mul_pos positive (by exact_mod_cast height))
  have bill : 1 ≤ (a:ℝ) := by
    exact_mod_cast (show 1 ≤ a from Int.add_one_le_of_lt (by exact_mod_cast paid))
  have limit : reading 2 ≤ 1 / (2:ℝ)^255 := by
    rw [Nat.cast_ofNat] at short
    exact short.trans (by rw [show 256=255+1 by rfl,pow_succ];field_simp;norm_num)
  have total : 1 ≤ (1/(2:ℝ)^255)* (d:ℝ) :=
    bill.trans (by rw [← old];exact mul_le_mul_of_nonneg_right limit (by positivity))
  rw [div_mul_eq_mul_div,one_mul,le_div_iff₀ (by positivity),one_mul] at total
  exact_mod_cast total

/-- A finite real register below the tested denominator wall cannot be exact. -/
theorem dearer_than_old_receipt (D : ℕ) (positive : 0 < D)
    (a : ℤ) (cheap : D < 2^255) : reading 2 * D ≠ a := by
  intro paid
  exact (not_le.mpr cheap) (actual_floor D positive a paid)

theorem arbitrary_turns_dual :
    reading 2 ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) ↔
      (∀ K : ℕ, ∃ k > K, 5 ≤ k ∧
        ‖Core.ClosedBill.stack (Core.ClosedBill.phase speaker k)
          (Core.ClosedBill.register k)‖ < (2:ℝ)^(Core.ClosedBill.register k)) := by
  rw [one_reading _ le_rfl,endpoint]
  exact Core.ClosedBill.excess_frame.symm

#print axioms Audit.OrdinaryAngle.bill7
#print axioms Audit.OrdinaryAngle.receipt_at
#print axioms Audit.OrdinaryAngle.actual_floor
#print axioms Audit.OrdinaryAngle.dearer_than_old_receipt
#print axioms Audit.OrdinaryAngle.arbitrary_turns_dual

end
end Audit.OrdinaryAngle
