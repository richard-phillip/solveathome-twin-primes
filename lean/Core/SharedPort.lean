import Core.AngularBranch

/-!
# When angular comparison at the common port recovers the actual lag

After focusing and launch correction, the two observations need a common
turn. A conductor covering the guarded angular aperture resolves it. One
signed paired harmonic above four suffices. Without common time support
one can confuse two independent upper coordinates differing by a turn.
-/

namespace Core.SharedPort

open Polynomial Core.OffsetJet Core.RootRing Core.JetTransport Core.AngularBranch
open Core.OrbitTone Core.OriginTransfer Core.WalkHarmonic

noncomputable section

variable {R : Type*} [Field R] {p k : ℕ} [Fact p.Prime] {z : R}

theorem no_wrap {s a b M : ℕ} (lower : s ≤ a) (upper : s ≤ b)
    (left : a + 2 < s + M) (right : b < s + M) :
    b ≡ a + 2 [MOD M] ↔ b = a + 2 := by
  constructor
  · intro seen
    have small : b - s < M := by omega
    have short : a + 2 - s < M := by omega
    have aligned : b - s ≡ a + 2 - s [MOD M] := by
      apply Nat.ModEq.add_right_cancel' s
      rwa [Nat.sub_add_cancel upper, Nat.sub_add_cancel (by omega : s ≤ a + 2)]
    change (b - s) % M = (a + 2 - s) % M at aligned
    rw [Nat.mod_eq_of_lt small, Nat.mod_eq_of_lt short] at aligned
    omega
  · intro eq
    rw [eq]

/-- The two signed values are compared directly after the lag,
without taking absolute values or separate choices of origin. -/
theorem harmonic_lock (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (big : 4 < p ^ (k + 1)) {s a b : ℕ} (lower : s ≤ a) (upper : s ≤ b)
    (left : a + 2 < s + p ^ (k + 1)) (right : b < s + p ^ (k + 1)) :
    both z (tag p b) (k + 1) = both z (tag p a * rotor (ZMod p) ^ 2) (k + 1) ↔
      b = a + 2 := by
  rw [← translate, marked_echo_iff hz (visible_above_four hz big), no_wrap lower upper left right]

/-- The binary lagged response drops into the same interface using
only the sparse angular orders of the paired word. -/
theorem one_turn {d a b : ℕ} (low : a + 2 < 2 ^ (d + 1)) (high : b < 2 ^ (d + 1)) :
    (∀ i < d + 1, pulse b i = pulse (a + 2) i) ↔ b = a + 2 := by
  rw [word_iff]
  change b % (2 ^ (d + 1)) = (a + 2) % (2 ^ (d + 1)) ↔ _
  rw [Nat.mod_eq_of_lt low, Nat.mod_eq_of_lt high]

/-- The angular lock is already precise enough for two heights in
the stipulated dyadic observation width. The lower launch boundary
does not have to be zero. -/
theorem detector_turn {d a b : ℕ} (base : 2 ≤ d) (lo : 2 ^ d ≤ a) (hi : 2 ^ d ≤ b)
    (lower : a + 2 < 3 * 2 ^ d) (upper : b < 3 * 2 ^ d)
    (root : IsPrimitiveRoot z (2 ^ (d + 1))) :
    both z (tag 2 b) (d + 1) = both z (tag 2 a * rotor Bit ^ 2) (d + 1) ↔
      b = a + 2 := by
  have power : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) base
  have width : 2 ^ d + 2 ^ (d + 1) = 3 * 2 ^ d := by rw [pow_succ]; ring
  exact harmonic_lock root (by rw [pow_succ]; omega) lo hi
    (by rw [width]; exact lower) (by rw [width]; exact upper)

/-- One whole extra turn is invisible even with the calibrated
amplitude, if the source can lie outside the launch. -/
theorem whole_turn (hz : IsPrimitiveRoot z (p ^ (k + 1))) (a : ℕ) :
    let b := a + 2 + p ^ (k + 1)
    a + 2 < b ∧ both z (tag p b) (k + 1) =
      both z (tag p a * rotor (ZMod p) ^ 2) (k + 1) := by
  have pos := (Fact.out : p.Prime).pos
  refine ⟨Nat.lt_add_of_pos_right (by positivity),?_⟩
  rw [← translate]
  apply old_echo hz
  show (a + 2 + p ^ (k + 1)) % (p ^ (k + 1)) = (a + 2) % (p ^ (k + 1))
  exact Nat.add_mod_right _ _

end
end Core.SharedPort
