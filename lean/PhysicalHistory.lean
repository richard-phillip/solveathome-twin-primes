import Core

/-!
# Cut ownership at a physical translated seam

A fixed native calibration, a finite cost interval, and an observer
control. No hypothesis of another active row after the finite witness.
-/

namespace Audit.PhysicalHistory

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real

open Core.TerminalBand Core.SharedIndex Core.RadialGate

open Core.FixedSignal

open Core.ReceiverLift

open Core.LaunchPrice
open Core.ArmPrice Core.KeptRank

noncomputable section

set_option maxRecDepth 9000 in
set_option maxHeartbeats 3600000 in
theorem physical2111 : lower 2111 = 1 ∧ lower 2113 = 1 ∧ jointAt 2111 ≠ 0 := by
  have first : lower 2111 = 1 := by
    rw [lower_calibration _ (by decide)]
    decide
  have second : lower 2113 = 1 := by
    rw [lower_calibration _ (by decide)]
    decide
  refine ⟨first,second,?_⟩
  rw [single_origin _ (by decide),first,second,one_mul]
  exact one_ne_zero

theorem seamCorners :
    couple (keep 2110) 2111 = 0 ∧ couple (keep 2111) 2111 = 1 ∧
    keep 2111 2113 = 1 ∧ keep 2110 2111 = 0 := by
  obtain ⟨low,up,live⟩ := physical2111
  have kept := oldRows 2111 2111 le_rfl (by decide)
  have actual : couple lower 2111 = 1 := by
    change lower 2111 * lower 2113 = 1
    rw [low,up,one_mul]
  have led : keep 2111 2111 = 1 := (agrees _ _ le_rfl).trans low
  have pair := kept.trans actual
  have upper : keep 2111 2113 = 1 := by
    change keep 2111 2111 * keep 2111 2113 = 1 at pair
    rwa [led,one_mul] at pair
  refine ⟨farRows 2110 2111 (by decide),pair,upper,?_⟩
  rw [discarded 2110 _ (by decide)]
  change lower 2111 * (1-lower 2113) = 0
  rw [up,sub_self,mul_zero]

def probePoint : Branch := Core.ForwardPhase.ofNat 2111

theorem twoScales :
    place probePoint 5 = 31 ∧ carry probePoint 5 = 1 ∧
    place (advance probePoint 2) 5 = 1 ∧
    place probePoint 11 = 63 ∧ carry probePoint 11 = 0 ∧
    place (advance probePoint 2) 11 = 65 := by
  decide

theorem sameTwoBills :
    sectionAt probePoint 5 (keep 2111) 65 *
      sectionAt (advance probePoint 2) 5 (keep 2111) (65+carry probePoint 5) = 1 ∧
    sectionAt probePoint 11 (keep 2111) 1 *
      sectionAt (advance probePoint 2) 11 (keep 2111) (1+carry probePoint 11) = 1 ∧
    sectionAt probePoint 5 (keep 2110) 65 *
      sectionAt (advance probePoint 2) 5 (keep 2110) (65+carry probePoint 5) = 0 := by
  have native := seamCorners
  have read (r j h : ℕ) (addr : place probePoint r + 2^r*j = 2111) :
      sectionAt probePoint r (keep h) j *
        sectionAt (advance probePoint 2) r (keep h) (j+carry probePoint r) =
        couple (keep h) 2111 := by
    change (sectionAt probePoint r (keep h) *
      ahead (carry probePoint r) (sectionAt (advance probePoint 2) r (keep h))) j = _
    rw [←transport]
    change couple (keep h) (place probePoint r + 2^r*j) = _
    rw [addr]
  rw [read 5 65 _ (by decide),read 11 1 _ (by decide),read 5 65 _ (by decide),
    native.1,native.2.1]
  decide

theorem priceCorner :
    2111 ∣ price (ahead 2 lower) (width 11) 11 ∧
    ¬ 2111 ∣ price (ahead 2 (keep 2110)) (width 11) 11 := by
  have low := physical2111.1
  have prime : Nat.Prime 2111 := by
    rw [lower_calibration _ (by decide)] at low
    by_contra cloudy
    simp [speaker,cloudy] at low
  have physicalRow (f : Stream) := needAt f 2111 11 (by decide) (by decide) (by decide) prime
  rw [physicalRow,physicalRow,low,seamCorners.2.2.2]
  simp

theorem launchFloor (B : ℕ) (base : 4 ≤ B) :
    1 / (2*(scaleBill B 5:ℝ)) ≤ displacement B 2110 := by
  have fee := stillSpike 2110 B 2111 base (by decide) (by decide) physical2111.2.2
  have flat : stamp 2111 = 11 := (band_at _ _ (by decide)).mpr (by decide)
  rw [flat] at fee
  exact fee

theorem strictReceipt (B : ℕ) (base : 4 ≤ B) :
    2 / (receipt B 5:ℝ) < displacement B 2110 := by
  have pos := positiveBill B 5 base
  have safe := signedSaving B 5 base
  have allowance : (4:ℝ) * scaleBill B 5 < receipt B 5 := by
    exact_mod_cast (show 4 * scaleBill B 5 < receipt B 5 from
      (Nat.mul_lt_mul_of_pos_right (by decide : 4 < 2^5) pos).trans_le safe)
  have rise : 0 < B := by omega
  apply lt_of_lt_of_le _ (launchFloor B base)
  have S : 0 < (scaleBill B 5:ℝ) := by exact_mod_cast pos
  have R : 0 < (receipt B 5:ℝ) := by unfold receipt;positivity
  rw [div_lt_div_iff₀ R (mul_pos (by norm_num) S),one_mul,←mul_assoc]
  rw [show (2:ℝ)*2=4 by norm_num]
  exact allowance

theorem upperReceipt (B : ℕ) (base : 4 ≤ B) :
    displacement B 2110 ≤ 2 / (receipt B 4:ℝ) := by
  have prefixEq (f g : Stream) (rows : ∀ i < width 10, f i = g i) :
      headCost f B 4 = headCost g B 4 := by
    unfold headCost
    apply sum_congr rfl
    intro i within
    have deep : i < 4 := mem_range.mp within
    have frameOK : width (7+i) ≤ width 10 :=
      Nat.pow_le_pow_right (show 0 < 2 by decide) (by omega)
    have same : readout f (7+i) = readout g (7+i) := by
      unfold readout test
      refine sum_congr rfl ?_
      intro j hh
      rw [charge,charge,rows _ ((mem_range.mp hh).trans_le frameOK)]
    rw [component,component,angle,angle,same]
  have pf := stillDue (ahead 2 lower) B 4 (by omega)
  have pg := stillDue (ahead 2 (keep 2110)) B 4 (by omega)
  have old (i : ℕ) (within : i < width 10) :
      (ahead 2 lower) i = (ahead 2 (keep 2110)) i := by
    have room : i < 2048 := within
    rw [ahead,ahead,agrees _ _ (by omega)]
  rw [prefixEq _ _ old] at pf
  exact abs_le.mpr ⟨by linarith [pf.1,pg.2],by linarith [pf.2,pg.1]⟩

theorem registered (B : ℕ) (base : 4 ≤ B) :
    ∃ n, 2110 < n ∧ n < width (7+5)+2 ∧ lower n=1 ∧ lower (n+2)=1 :=
  physicallyBilled B _ _ (by omega) (by decide) (strictReceipt B base)

theorem noRemaining (χ : Observer) :
    χ (value (keep 2111)) * χ (forward 2 (value (keep 2111))) = 0 := by
  rw [←map_mul,noOutput,map_zero]

#print axioms Audit.PhysicalHistory.physical2111
#print axioms Audit.PhysicalHistory.seamCorners
#print axioms Audit.PhysicalHistory.twoScales
#print axioms Audit.PhysicalHistory.sameTwoBills
#print axioms Audit.PhysicalHistory.priceCorner
#print axioms Audit.PhysicalHistory.launchFloor
#print axioms Audit.PhysicalHistory.strictReceipt
#print axioms Audit.PhysicalHistory.upperReceipt
#print axioms Audit.PhysicalHistory.registered
#print axioms Audit.PhysicalHistory.noRemaining

end
end Audit.PhysicalHistory
