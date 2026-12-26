import Core.OriginTransfer
import Mathlib.Algebra.Polynomial.HasseDeriv

/-!
# Focus a mixed angular packet at its highest surviving time

All operators act on the angular value already output by the common
two-arm instrument. No list of sites and no uniqueness hypothesis are
required. The normalized Hasse operators transport the forward lag
with a correction exactly two orders below. Focusing the final live
order gives a single time that can be interrogated at every conductor.
-/

namespace Core.AngularFocus

open Polynomial Finset Core.OffsetJet Core.JetAngle Core.OrbitTone Core.RootRing
open Core.JetWitness Core.PhaseJet

noncomputable section

def focus (i : ℕ) (w : Tape) : Tape :=
  rotor Bit ^ i * hasseDeriv i w

theorem top_focus {w : Tape} (live : w ≠ 0) :
    focus w.natDegree w = tag 2 w.natDegree := by
  have one : ∀ b : Bit, b ≠ 0 → b = 1 := by decide
  rw [focus, hasseDeriv_natDegree_eq_C, one _ (leadingCoeff_ne_zero.mpr live), C_1, mul_one]
  rfl

theorem dark_above {w : Tape} {i : ℕ} (high : w.natDegree < i) :
    focus i w = 0 := by
  rw [focus, hasseDeriv_eq_zero_of_lt_natDegree _ _ high, mul_zero]

private theorem unit_square (a : ℕ) :
    hasseDeriv a (rotor Bit ^ 2) =
      if a = 0 then rotor Bit ^ 2 else if a = 2 then 1 else 0 := by
  by_cases ha : a = 0
  · simp [ha]
  rw [if_neg ha, show rotor Bit ^ 2 = 1 + X ^ 2 from subdivide 1,
    map_add, hasseDeriv_apply_one a (by omega), zero_add]
  by_cases eq : a = 2
  · subst a
    have top := hasseDeriv_natDegree_eq_C (f := (X : Tape) ^ 2)
    simpa using top
  rw [if_neg eq]
  by_cases low : a = 1
  · subst a
    have h : C (2 : Bit) = 0 := by rw [show (2 : Bit) = 0 by decide, C_0]
    simp [derivative_pow, h]
  exact hasseDeriv_eq_zero_of_lt_natDegree _ _ (by rw [natDegree_X_pow]; omega)

theorem keep_lag (w : Tape) :
    focus 1 (rotor Bit ^ 2 * w) = rotor Bit ^ 2 * focus 1 w := by
  have h : hasseDeriv 1 (rotor Bit ^ 2) = 0 := by rw [unit_square]; simp
  have diff : derivative (rotor Bit ^ 2) = 0 := by rwa [hasseDeriv_one'] at h
  simp only [focus, hasseDeriv_one', derivative_mul, diff, zero_mul, zero_add]
  ring

/-- At all higher orders the lag sends a second contribution from
two orders down. It cannot be commuted term by term without it. -/
theorem transport (w : Tape) (j : ℕ) :
    focus (j + 2) (rotor Bit ^ 2 * w) =
      rotor Bit ^ 2 * (focus (j + 2) w + focus j w) := by
  have expand : hasseDeriv (j + 2) (rotor Bit ^ 2 * w) =
      rotor Bit ^ 2 * hasseDeriv (j + 2) w + hasseDeriv j w := by
    rw [hasseDeriv_mul]
    have subset : ({(0,j + 2), (2,j)} : Finset (ℕ × ℕ)) ⊆ antidiagonal (j + 2) := by
      intro a ha
      simp only [mem_insert, mem_singleton] at ha
      rcases ha with rfl | rfl <;> simp [mem_antidiagonal, Nat.add_comm]
    rw [← sum_subset subset]
    · simp [unit_square]
    · rintro ⟨a,b⟩ hi outside
      simp only [mem_antidiagonal] at hi
      simp only [mem_insert, Prod.mk.injEq, mem_singleton] at outside
      rw [unit_square, if_neg (by omega), if_neg (by omega), zero_mul]
  rw [focus, expand, focus, focus, pow_add]
  ring

theorem upper_cut (w : Tape) (B : ℕ) :
    (∃ i : ℕ, B < i ∧ w.coeff i ≠ 0) ↔ B < w.natDegree := by
  rw [← not_le, natDegree_le_iff_coeff_eq_zero]
  push Not
  rfl

theorem extract (w : Tape) (B : ℕ) :
    (∃ i : ℕ, B < i ∧ w.coeff i ≠ 0) ↔
      ∃ j : ℕ, B < j ∧ focus j w ≠ 0 ∧ ∀ i > j, focus i w = 0 := by
  rw [upper_cut]
  constructor
  · intro above
    have live : w ≠ 0 := by
      intro clear
      simp [clear] at above
    refine ⟨w.natDegree, above, ?_, fun i hi ↦ dark_above hi⟩
    rw [top_focus live, tag]
    exact pow_ne_zero _ (by intro h; simpa [rotor] using congrArg (fun u : Tape ↦ u.coeff 0) h)
  · rintro ⟨j, high, live, _⟩
    exact high.trans_le (le_of_not_gt (fun lt ↦ live (dark_above lt)))

/-- No arbitrary choice of one time among many is required. -/
theorem located (w : Tape) {j : ℕ} (live : focus j w ≠ 0)
    (last : ∀ i > j, focus i w = 0) :
    j = w.natDegree ∧ focus j w = tag 2 j := by
  have nz : w ≠ 0 := fun eq ↦ live (by simp [eq, focus])
  have low : j ≤ w.natDegree := le_of_not_gt (fun gt ↦ live (dark_above gt))
  have eq : j = w.natDegree := by
    apply le_antisymm low
    by_contra! gt
    have lost := last _ gt
    rw [top_focus nz, tag] at lost
    exact (pow_ne_zero _ (by intro h; simpa [rotor] using congrArg (fun u : Tape ↦ u.coeff 0) h)) lost
  rw [eq]
  exact ⟨rfl, top_focus nz⟩

/-- The last order is a physical lower coordinate even when other
lower coordinates are present. -/
theorem physical {s T k j : ℕ} (past : T < s) (two : 2 ≤ T) (pos : 0 < k)
    (height : (s + 2 ^ k).sqrt ≤ T)
    (live : focus j (event s T k) ≠ 0)
    (last : ∀ i > j, focus i (event s T k) = 0) :
    2 ≤ j ∧ j + 2 < 2 ^ k ∧ Nat.Prime (s + j) ∧ Nat.Prime (s + j + 2) := by
  have eq := (located _ live last).1
  have nonzero : (listen (emit T (rotor ℤ ^ s)) k).coeff j ≠ 0 := by
    have nz : listen (emit T (rotor ℤ ^ s)) k ≠ 0 := by
      intro vanished
      rw [event, translated, vanished, zero_comp] at live
      exact live (by simp [focus])
    rw [event, same_order] at eq
    rw [eq]
    exact leadingCoeff_ne_zero.mpr nz
  exact (ray past two pos height j).mp nonzero

/-- At all resolutions one signed identity follows from this one
angular decision. It keeps the same j even when other sites exist. -/
theorem lasting {R : Type*} [Field R] {w : Tape} {j : ℕ}
    (live : focus j w ≠ 0) (last : ∀ i > j, focus i w = 0)
    (k : ℕ) (z : R) (root : IsPrimitiveRoot z (2 ^ (k + 1))) :
    z ^ j * first z (focus j w) (k + 1) = z ^ 2 ∧
      z ^ (j + 2) * both z (focus j w) (k + 1) = z ^ 2 * (z ^ 2 + 1) := by
  rw [(located _ live last).2]
  refine ⟨phase_law root _, ?_⟩
  rw [pow_add, mul_assoc, paired root, ← phase_law root j]
  ring

/-- A fixed harmonic suffices for the decision after applying the
angular operators. The response width can be much larger than this
one fixed probe. -/
theorem test_zero {R : Type*} [Field R] {z : R} {k : ℕ}
    (hz : IsPrimitiveRoot z (2 ^ (k + 1))) : first z (0 : Tape) (k + 1) = 0 := by
  by_contra h
  obtain ⟨a, he⟩ := (resolved hz 0 (by simp)).mp h
  rw [tag] at he
  have nonzero : rotor (ZMod 2) ≠ 0 := by
    intro eq
    simpa [rotor] using congrArg (fun u : Tape ↦ u.coeff 0) eq
  exact (pow_ne_zero a nonzero) he.symm

theorem single_probe {R : Type*} [Field R] {z : R} {k : ℕ}
    (hz : IsPrimitiveRoot z (2 ^ (k + 1))) (w : Tape) (B : ℕ) :
    (∃ i : ℕ, B < i ∧ w.coeff i ≠ 0) ↔
      ∃ j : ℕ, B < j ∧ first z (focus j w) (k + 1) ≠ 0 := by
  constructor
  · intro hit
    obtain ⟨j, large, live, last⟩ := (extract _ _).mp hit
    exact ⟨j, large, right_ne_zero_of_mul
      (((lasting live last _ z hz).1).trans_ne (pow_ne_zero _ (hz.ne_zero (by positivity))))⟩
  · rintro ⟨j, above, live⟩
    rw [upper_cut]
    by_contra! low
    rw [dark_above (low.trans_lt above), test_zero hz] at live
    exact live rfl

theorem next_probe {R : Type*} [Field R] {z : R} {k : ℕ}
    (hz : IsPrimitiveRoot z (2 ^ (k + 1))) :
    (∀ B : ℕ, ∃ d j : ℕ, B < d ∧ 1 < j ∧ first z (focus j (packet d)) (k + 1) ≠ 0) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  rw [← one_later_packet]
  apply forall_congr'
  intro B
  apply exists_congr
  intro d
  constructor
  · rintro ⟨j, late, high, live⟩
    obtain ⟨i, gt, atom⟩ := (single_probe hz _ 1).mpr ⟨j, high, live⟩
    exact ⟨i, late, gt, atom⟩
  · rintro ⟨j, late, high, atom⟩
    obtain ⟨i, gt, live⟩ := (single_probe hz _ 1).mp ⟨j, high, atom⟩
    exact ⟨i, late, gt, live⟩

/-- A diagonal observer that commutes strictly with lag two has
only two possible multipliers. The value at one odd seed already
determines the response on all odd translates. -/
theorem rigid (L : Tape → Tape) (a : ℕ → Tape)
    (diagonal : ∀ m, L (tag 2 m) = a m * tag 2 m)
    (commutes : ∀ w, L (w * rotor Bit ^ 2) = L w * rotor Bit ^ 2) (m : ℕ) :
    a m = a (m % 2) := by
  have step (n : ℕ) : a (n + 2) = a n := by
    have eq := commutes (tag 2 n)
    rw [← translate, diagonal, diagonal, mul_assoc, ← translate] at eq
    have nz : rotor (ZMod 2) ≠ 0 := by
      intro h
      simpa [rotor] using congrArg (fun u : Tape ↦ u.coeff 0) h
    exact mul_right_cancel₀ (pow_ne_zero _ nz) eq
  induction m using Nat.strong_induction_on with
  | h m ih =>
    by_cases low : m < 2
    · rw [Nat.mod_eq_of_lt low]
    have shift : m = m - 2 + 2 := by omega
    calc
      a m = a (m - 2) := by simpa only [← shift] using step (m - 2)
      _ = a ((m - 2) % 2) := ih _ (by omega)
      _ = a (m % 2) := by congr 1; omega

end
end Core.AngularFocus
