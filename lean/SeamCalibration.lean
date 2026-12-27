import Core

/-! Supplemental calibration of the two physical origins, guard seam,
marginal erasure, signed comparison and moving upper half of a packet.
Read the declarations in the supplied checkout. This does not assume
or prove any unbounded positive reading. -/

namespace Audit.SameFamily
open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe
noncomputable section

set_option maxHeartbeats 2400000 in
theorem seam_transfer :
    Core.RotorInput.jointAt 71 ≠ 0 ∧ Core.RotorInput.jointAt 43 = 0 ∧
    ¬ (129).factorial ∣ bank speaker 128 3 9 ∧
    (129).factorial ∣ bank shadow 128 3 9 := by
  refine ⟨?_,?_,?_,silent_bank _ _ _ (by decide)⟩
  · rw [Core.RotorInput.single_origin 71 (by decide),
        Core.RotorInput.lower_calibration 71 (by decide),
        Core.RotorInput.lower_calibration 73 (by decide)]
    decide
  · rw [Core.RotorInput.single_origin 43 (by decide),
        Core.RotorInput.lower_calibration 43 (by decide),
        Core.RotorInput.lower_calibration 45 (by decide)]
    decide
  · apply (one_bank _ _ _ _ (by decide : 0 < 3)).mpr
    exact ⟨71,by decide,by decide,by decide,seam_pair.2.2.2.2.1⟩

theorem guard_across (x : Branch) (address : place x 3 = 7) :
    carry x 3 = 1 ∧ place (advance x 2) 3 = 1 ∧
    sectionAt x 3 (couple speaker) 8 = 1 ∧
    sectionAt x 3 speaker 8 * sectionAt (advance x 2) 3 speaker (8+1) = 1 ∧
    sectionAt x 3 shadow 8 * sectionAt (advance x 2) 3 shadow (8+1) = 0 := by
  have flip : place (advance x 2) 3 = 1 := by
    change (place x 3+2)%2^3=1
    rw [address];decide
  have crossed : carry x 3 = 1 := by rw [carry,address];decide
  have hit : sectionAt x 3 (couple speaker) 8 = 1 := by
    unfold sectionAt cut
    rw [address];decide
  have align := congrFun (transport x 3 speaker) 8
  rw [Pi.mul_apply,ahead,crossed,hit] at align
  have dark := congrFun (no_crossing x 3) 8
  rw [Pi.mul_apply,ahead,crossed] at dark
  exact ⟨crossed,flip,hit,align.symm,dark⟩

set_option maxHeartbeats 1200000 in
theorem width_64 :
    out speaker 64 59 = 4 ∧ detector speaker 64 59 = 4 := by
  have last : ∀ i, 59 < i → i < 2^6 → couple speaker i = 0 := by
    intro i late bound
    norm_num at bound
    interval_cases i <;> decide
  exact same_crest speaker 6 59 (by decide) (by decide) (by decide) last

theorem scale_fails_64 :
    ¬ scale 64 ∣ bank speaker 64 5 1 ∧ (¬ ∃ m, short speaker 64 5 m) :=
  ⟨actual_control.1,no_window_at_packet⟩

set_option maxHeartbeats 5000000 in
theorem paid_128 :
    out speaker 128 107 = 4 ∧ detector speaker 128 107 = 4 ∧
    ¬ scale 128 ∣ bank speaker 128 6 1 ∧
    (4 * (mark speaker 128 6 / scale 128) + 1) * scale 128 ≤ 4 * mark speaker 128 6 ∧
    4 * mark speaker 128 6 ≤ (4 * (mark speaker 128 6 / scale 128) + 3) * scale 128 := by
  have last : ∀ i, 107 < i → i < 2^7 → couple speaker i = 0 := by
    intro i next step
    norm_num at step
    interval_cases i <;> decide
  obtain ⟨x,y⟩ := same_crest speaker 7 107 (by decide) (by decide) (by decide) last
  exact ⟨x,y,by decide +kernel⟩

theorem paired_control :
    (∃ m, short speaker 128 6 m) ∧ (∀ m, ¬short shadow 128 6 m) := by
  constructor
  · exact ⟨_, (window _ _ _ _).mpr paid_128.2.2.2⟩
  · intro m tiny
    have enough := silent_long 128 6 m (by decide)
    have positive : 0 < scale 128 := Nat.factorial_pos _
    unfold short at tiny
    omega

end
end Audit.SameFamily

#print axioms Audit.SameFamily.seam_transfer
#print axioms Audit.SameFamily.guard_across
#print axioms Audit.SameFamily.width_64
#print axioms Audit.SameFamily.scale_fails_64
#print axioms Audit.SameFamily.paid_128
#print axioms Audit.SameFamily.paired_control
