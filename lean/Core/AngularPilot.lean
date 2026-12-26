import Core.BranchReceiver

/-!
# Two completed launches exercise the same coherent receiver

A live low branch can go quiet through intermediate readings. One
packet emits at two separated angular orders. A later launch can fire
at either of the skipped orders. Absolute time is restored before
mixing launches. These observations are a finite control only.
-/

namespace Core.AngularPilot

open Polynomial Core.OffsetJet Core.RootRing Core.PhaseJet Core.JetAngle
open Core.AngularBranch Core.BranchReceiver

noncomputable section

theorem decode_site {d n : ℕ} (start : 2 ≤ d) :
    (unroll (launched d)).coeff n ≠ 0 ↔
      2 ^ d + 2 ≤ n ∧ n + 2 < 3 * 2 ^ d ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  have width : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) start
  have exactWidth : 2 ^ d + 2 ^ (d + 1) = 3 * 2 ^ d := by rw [pow_succ]; ring
  have past : (3 * 2 ^ d).sqrt < 2 ^ d := Nat.sqrt_lt.mpr
    (Nat.mul_lt_mul_of_pos_right (by omega) (by positivity))
  have two : 2 ≤ (3 * 2 ^ d).sqrt := Nat.le_sqrt.mpr (by omega)
  rw [decode,coeff_X_pow_mul']
  split
  · next enough =>
    rw [ray past two (Nat.succ_pos d) (by rw [exactWidth]), Nat.add_sub_of_le enough]
    have turn : n - 2 ^ d + 2 < 2 ^ (d + 1) ↔ n + 2 < 3 * 2 ^ d := by
      rw [pow_succ 2 d]
      omega
    rw [turn]
    exact and_congr_left fun _ ↦ by omega
  · simp
    omega

/-- A branch can be selected by a single reference direction. This
does not assert that its ordinary launch time is a visit. -/
theorem arm {d k t : ℕ} (start : 2 ≤ d) :
    side (pulse t) k (launched d) ≠ 0 ↔
      ∃ n, (2 ^ d + 2 ≤ n ∧ n + 2 < 3 * 2 ^ d ∧ Nat.Prime n ∧ Nat.Prime (n + 2)) ∧
        n ≡ t [MOD 2 ^ k] ∧ ¬ n ≡ t [MOD 2 ^ (k+1)] := by
  rw [side_live]
  refine exists_congr (fun n ↦ ?_)
  rw [decode_site start,word_iff]
  exact and_congr_right (fun _ ↦ and_congr_right fun prior ↦ not_congr (refine_read prior))

theorem launch_three (k : ℕ) :
    side (pulse 1) k (launched 3) ≠ 0 ↔ k = 1 ∨ k = 4 := by
  rw [arm (by decide)]
  have old (n : ℕ) (bounds : 2 ^ 3 + 2 ≤ n) (late : n + 2 < 3 * 2 ^ 3)
      (lo : Nat.Prime n) (hi : Nat.Prime (n+2)) : n = 11 ∨ n = 17 := by
    have limit : n ≤ 21 := by omega
    have start : 10 ≤ n := by omega
    interval_cases n <;> revert lo hi <;> decide
  constructor
  · rintro ⟨n,⟨a,b,c,d⟩,same,different⟩
    have cut : k < 5 := by
      by_contra! high
      have equal := same.of_dvd (pow_dvd_pow 2 high)
      change n % 32 = 1 % 32 at equal
      omega
    rcases old n a b c d with rfl | rfl <;>
      interval_cases k <;> revert same different <;> decide
  · rintro (rfl | rfl)
    · exact ⟨11, by decide⟩
    · exact ⟨17, by decide⟩

/-- The mixed launch at d=3 has two exits with no other live
departure in between on this direction. At the next launch the
same polynomial tests attain both intervening departures. -/
theorem reentry :
    side (pulse 1) 1 (launched 3) ≠ 0 ∧
    side (pulse 1) 2 (launched 3) = 0 ∧
    side (pulse 1) 3 (launched 3) = 0 ∧
    side (pulse 1) 4 (launched 3) ≠ 0 ∧
    side (pulse 1) 2 (launched 4) ≠ 0 ∧
    side (pulse 1) 3 (launched 4) ≠ 0 ∧ ¬ Nat.Prime 1 := by
  refine ⟨(launch_three _).mpr (by decide),not_ne_iff.mp (by rw [launch_three]; decide),
    not_ne_iff.mp (by rw [launch_three]; decide),(launch_three _).mpr (by decide),
    (arm (by decide)).mpr ⟨29, by decide⟩,(arm (by decide)).mpr ⟨41, by decide⟩,by decide⟩

/-- A completed 17 and a completed 41 agree up to the full tenth
angular row exclusively, then give distinct paired pulses. -/
theorem two_origins :
    (unroll (launched 3)).coeff 17 ≠ 0 ∧ (unroll (launched 4)).coeff 41 ≠ 0 ∧
    (∀ i < 10, (twoMarks Bit 17).coeff i = (twoMarks Bit 41).coeff i) ∧
      (twoMarks Bit 17).coeff 10 ≠ (twoMarks Bit 41).coeff 10 := by
  have old : ∀ i < 3, pulse 17 i = pulse 41 i := word_iff.mpr (by decide)
  have fresh : pulse 17 3 ≠ pulse 41 3 :=
    fun eq ↦ (by decide : ¬ 17 ≡ 41 [MOD 2 ^ (3 + 1)])
      ((refine_read (by decide : 17 ≡ 41 [MOD 2 ^ 3])).mp eq)
  exact ⟨(decode_site (by decide)).mpr (by decide),(decode_site (by decide)).mpr (by decide),
    angular_departure old fresh⟩

end
end Core.AngularPilot
