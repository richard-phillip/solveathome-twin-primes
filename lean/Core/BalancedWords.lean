import Core.NextDigit

/-!
# A balanced four-pulse test of the missing activity datum

All four positions in each input are distinct for positive stride.
The signs of the input coefficients are positive and both total time
and highest time are preserved. Over the angular ring the test works
at every ternary depth and allows a common stride carrying arbitrary
old clocks. The claim concerns legal superpositions. A single time
atom is handled separately in the digit calculation.
-/

namespace Core.BalancedWords

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.OriginTransfer
open Core.WalkHarmonic Core.JetTransport Core.NextDigit Core.PhaseJet

noncomputable section

variable {R : Type*} [CommRing R]

def straight (u : R[X]) (s M : ℕ) : R[X] :=
  u ^ s * (1 + (u ^ M) ^ 3 + (u ^ M) ^ 6 + (u ^ M) ^ 9)

def parted (u : R[X]) (s M : ℕ) : R[X] :=
  u ^ s * (1 + (u ^ M) ^ 2 + (u ^ M) ^ 7 + (u ^ M) ^ 9)

theorem endpoints (s M : ℕ) (pos : 0 < M) :
    s < s + 2 * M ∧ s + 2 * M < s + 3 * M ∧ s + 3 * M < s + 6 * M ∧
    s + 6 * M < s + 7 * M ∧ s + 7 * M < s + 9 * M := by omega

theorem form (s M : ℕ) (u : R[X]) :
    parted u s M - straight u s M =
      (u ^ s * (u ^ M) ^ 2) * (u ^ M - 1) * (u ^ (4 * M) - 1) := by
  rw [parted, straight, Nat.mul_comm 4 M, pow_mul]
  ring

theorem move_both (u : R[X]) (s M d : ℕ) :
    straight u (s + d) M = straight u s M * u ^ d ∧
    parted u (s + d) M = parted u s M * u ^ d := by
  rw [straight, straight, parted, parted, pow_add]
  constructor <;> ring

theorem integral (s M : ℕ) :
    agree 2 (parted (rotor ℤ) s M) (straight (rotor ℤ) s M) := by
  have step (j : ℕ) : X ∣ (rotor ℤ) ^ j - 1 := by
    simp [X_dvd_iff, rotor, coeff_zero_eq_eval_zero]
  rw [agree, form, mul_assoc, sq]
  exact dvd_mul_of_dvd_right (mul_dvd_mul (step M) (step _)) _

/-- The same equality holds on both arms after every common
displacement, before coefficient reduction into any local field. -/
theorem old_prices (s M d p : ℕ) :
    inputTick p (parted (rotor ℤ) (s + d) M) =
      inputTick p (straight (rotor ℤ) (s + d) M) := by
  have same (j : ℕ) := (agree_iff _ _).mp (integral (s+j) M) 1 (by decide)
  have shifted := same (d + 2)
  rw [← Nat.add_assoc, (move_both _ _ _ _).1, (move_both _ _ _ _).2] at shifted
  simp only [inputTick,degreeAt,coeff_sub,same d,shifted]

variable {p k : ℕ} [Fact p.Prime]

theorem first_order (M : ℕ) (div : p ^ k ∣ M) (fresh : ¬ p ^ (k + 1) ∣ M) :
    ∃ f : Cell p, tag p M - 1 = X ^ (p ^ k) * f ∧ f.coeff 0 ≠ 0 := by
  have old : M ≡ 0 [MOD p ^ k] := Nat.modEq_zero_iff_dvd.mpr div
  have top : (tag p M).coeff (p ^ k) ≠ (tag p 0).coeff (p ^ k) :=
    fun eq ↦ fresh (Nat.modEq_zero_iff_dvd.mp ((next_label old).mp eq))
  obtain ⟨f,hf⟩ := (agreement M 0 k (p := p)).mpr old
  rw [show tag p 0 = 1 by simp [tag]] at hf top
  refine ⟨f,hf,?_⟩
  intro zero
  have h := congrArg (fun v : Cell p ↦ v.coeff (p ^ k)) hf
  simp only [coeff_sub, coeff_X_pow_mul', if_pos le_rfl, Nat.sub_self, zero, sub_eq_zero] at h
  exact top h

theorem past_rows (s M : ℕ) (div : p ^ k ∣ M) :
    agree (p ^ k + p ^ k) (parted (rotor (ZMod p)) s M) (straight (rotor (ZMod p)) s M) := by
  have arm (r : ℕ) (h : p ^ k ∣ r) : X ^ (p ^ k) ∣ tag p r - 1 := by
    simpa [agree,tag] using
      (agreement r 0 k (p := p)).mpr (Nat.modEq_zero_iff_dvd.mpr h)
  rw [agree, form, mul_assoc, pow_add]
  exact dvd_mul_of_dvd_right (mul_dvd_mul (arm M div) (arm _ (dvd_mul_of_dvd_right div 4))) _

/-- Balanced displacement preserves the complete old time profile
and the first new digit. At the second new order the two disagree. -/
theorem first_split (s M : ℕ) (odd : p ≠ 2) (div : p ^ k ∣ M) (fresh : ¬ p ^ (k + 1) ∣ M) :
    ¬ agree (p ^ (k + 1)) (parted (rotor (ZMod p)) s M) (straight (rotor (ZMod p)) s M) := by
  obtain ⟨f, hf, live⟩ := first_order M div fresh
  have once : ¬ p ^ (k + 1) ∣ 4 * M := by
    have cop : Nat.Coprime (p ^ (k + 1)) 4 := by
      have small : Nat.Coprime p 4 := by
        apply (Fact.out : p.Prime).coprime_iff_not_dvd.mpr
        intro bad
        rw [show 4 = 2 * 2 by rfl] at bad
        have d := (Fact.out : p.Prime).dvd_mul.mp bad
        exact odd ((Nat.dvd_prime Nat.prime_two).mp (d.elim id id) |>.resolve_left
          (Fact.out : p.Prime).ne_one)
      exact small.pow_left _
    exact fun h ↦ fresh (cop.dvd_of_dvd_mul_left h)
  obtain ⟨g,hg,other⟩ := first_order (4*M) (dvd_mul_of_dvd_right div 4) once
  intro same
  have hp := (Fact.out : p.Prime).two_le
  have before : p ^ k + p ^ k < p ^ (k + 1) := by
    rw [pow_succ, ← Nat.mul_two]
    exact Nat.mul_lt_mul_of_pos_left (by omega) (by positivity)
  have checked := (agree_iff _ _).mp same _ before
  have vanish := (sub_eq_zero.mpr checked)
  rw [← coeff_sub, form] at vanish
  change (((tag p s * tag p M ^ 2) * (tag p M - 1)) * (tag p (4 * M) - 1)).coeff _ = 0 at vanish
  rw [hf,hg,show tag p s * tag p M ^ 2 * (X ^ (p ^ k) * f) * (X ^ (p ^ k) * g) =
    X ^ (p ^ k + p ^ k) * (tag p s * tag p M ^ 2 * f * g) by rw [pow_add]; ring,
    coeff_X_pow_mul', if_pos le_rfl, Nat.sub_self] at vanish
  simp [tag,rotor,coeff_zero_eq_eval_zero] at vanish live other
  exact vanish.elim live other

omit [Fact p.Prime] in
private theorem chain {N : ℕ} {u v w : Cell p} (h : agree N u v) (g : agree N v w) :
    agree N u w := by
  rw [agree_iff] at h g ⊢
  exact fun i hi ↦ (h i hi).trans (g i hi)

omit [Fact p.Prime] in
private theorem reversed {N : ℕ} {v w : Cell p} (h : agree N v w) : agree N w v := by
  rw [agree_iff] at h ⊢
  exact fun i hi ↦ (h i hi).symm

theorem old_tones {A : Type*} [Field A] {z : A} (s M : ℕ)
    (div : p ^ k ∣ M) (hz : IsPrimitiveRoot z (p ^ k)) :
    both z (parted (rotor (ZMod p)) s M) k = both z (straight (rotor (ZMod p)) s M) k := by
  have pos := (Fact.out : p.Prime).pos
  apply mul_left_cancel₀ (pow_ne_zero 2 (hz.ne_zero (by positivity)))
  have matchOld := past_rows s M div
  have one : agree (p ^ k) (parted (rotor (ZMod p)) s M) (straight (rotor (ZMod p)) s M) :=
    (agree_iff _ _).mpr (fun i hi ↦ (agree_iff _ _).mp matchOld i (by omega))
  rw [paired hz, paired hz, same_reading _ one]

/-- At a tripled conductor all equally spaced cells of the first
word have the same reading. The multiplicity four is one in this ring. -/
theorem stays (s M k : ℕ) (div : 3 ^ k ∣ M) :
    agree (3 ^ (k + 1)) (straight (rotor (ZMod 3)) s M) (tag 3 s) := by
  have cycle (i : ℕ) (hi : 3 ∣ i) :
      X ^ (3 ^ (k + 1)) ∣ (rotor (ZMod 3) ^ M) ^ i - 1 := by
    have law : M * i ≡ 0 [MOD 3 ^ (k + 1)] :=
      Nat.modEq_zero_iff_dvd.mpr (by rw [pow_succ]; exact mul_dvd_mul div hi)
    have eq := (agreement (M*i) 0 _ (p := 3)).mpr law
    simpa only [tag, agree, pow_mul, pow_zero] using eq
  have three : (3 : Cell 3) = 0 := by
    rw [← Nat.cast_ofNat (R := Cell 3) (n := 3), CharP.cast_eq_zero _ 3]
  rw [agree,straight,tag]
  have h := dvd_add (dvd_add (cycle 3 (by decide)) (cycle 6 (by decide))) (cycle 9 (by decide))
  convert dvd_mul_of_dvd_left h (rotor (ZMod 3) ^ s) using 1
  rw [mul_comm]
  linear_combination rotor (ZMod 3) ^ s * three

private theorem to_rotor {M s k : ℕ} (div : 3 ^ k ∣ M)
    {A : Type*} [Field A] {z : A} (hz : IsPrimitiveRoot z (3 ^ (k + 1))) :
    first z (straight (rotor (ZMod 3)) s M) (k + 1) ≠ 0 := by
  have positive : 0 < 3 ^ (k + 1) := by positivity
  rw [rotor_iff hz]
  exact ⟨s % _, Nat.mod_lt _ positive, chain (stays s M k div) (Core.RootRing.reduce 3 s _)⟩

/-- The words have the same first new digit but only one has a
reference pulse at the next full tower. This holds at every launch
and after any common displacement. -/
theorem muted {M k : ℕ} (s : ℕ) (div : 3 ^ k ∣ M) (fresh : ¬ 3 ^ (k + 1) ∣ M)
    {A : Type*} [Field A] {z : A} (hz : IsPrimitiveRoot z (3 ^ (k + 1))) :
    first z (parted (rotor (ZMod 3)) s M) (k + 1) = 0 := by
  by_contra live
  obtain ⟨a,_,eq⟩ := (rotor_iff hz _).mp live
  have shift := stays s M k div
  have old := past_rows s M div
  have width : 3 ^ k < 3 ^ k + 3 ^ k := by have := pow_pos (by decide : 0 < 3) k; omega
  have small : 3 ^ k < 3 ^ (k + 1) := pow_lt_pow_right₀ (by decide) (Nat.lt_succ_self _)
  have coincide (i : ℕ) (hi : i ≤ 3 ^ k) : (tag 3 a).coeff i = (tag 3 s).coeff i := by
    rw [← (agree_iff _ _).mp eq i (hi.trans_lt small),
      (agree_iff _ _).mp old i (hi.trans_lt width)]
    exact (agree_iff _ _).mp shift i (hi.trans_lt small)
  have ident : a ≡ s [MOD 3 ^ k] :=
    (agreement a s k (p := 3)).mp ((agree_iff _ _).mpr fun i hi ↦ coincide i hi.le)
  have now := (agreement a s _).mpr ((next_label ident).mp (coincide _ le_rfl))
  exact first_split s M (by decide : 3 ≠ 2) div fresh (chain (chain eq now) (reversed shift))

theorem signed_split {M k : ℕ} (s : ℕ) (div : 3 ^ k ∣ M) (fresh : ¬ 3 ^ (k + 1) ∣ M)
    {A : Type*} [Field A] {z : A} (hz : IsPrimitiveRoot z (3 ^ (k + 1)))
    (seen : z ^ 2 + 1 ≠ 0) :
    both z (straight (rotor (ZMod 3)) s M) (k + 1) ≠ 0 ∧
    both z (parted (rotor (ZMod 3)) s M) (k + 1) = 0 := by
  have probe (w : Cell 3) : both z w (k + 1) ≠ 0 ↔ first z w (k + 1) ≠ 0 := by
    rw [← mul_ne_zero_iff_left (pow_ne_zero 2 (hz.ne_zero (by positivity))),
      paired hz, mul_ne_zero_iff_left seen]
  exact ⟨(probe _).mpr (to_rotor div hz), by
    by_contra active
    exact (probe _).mp active (muted s div fresh hz)⟩

/-- One extra angular order is sufficient within the live domain,
yet even the first mixed row after that order agrees in this control. -/
theorem mixed_prefix {M k : ℕ} (s : ℕ) (start : 0 < k) (div : 3 ^ k ∣ M) :
    ∀ i ≤ 3 ^ k + 2, (parted (rotor (ZMod 3)) s M).coeff i =
      (straight (rotor (ZMod 3)) s M).coeff i := by
  have wide : 3 ≤ 3 ^ k := Nat.pow_le_pow_right (by decide : 0 < 3) start
  exact fun i low ↦ (agree_iff _ _).mp (past_rows s M div) i (by omega)

/-- The old packet can have clocks of different characteristics,
including the complete old binary subdivision. -/
theorem common_stride (j : ℕ) :
    2 ^ j ∣ 225 * 2 ^ j ∧ 3 ^ 2 ∣ 225 * 2 ^ j ∧ 5 ^ 2 ∣ 225 * 2 ^ j ∧
      ¬ 3 ^ (2 + 1) ∣ 225 * 2 ^ j := by
  refine ⟨dvd_mul_left _ _,dvd_mul_of_dvd_left (by decide) _,dvd_mul_of_dvd_left (by decide) _,?_⟩
  have cop : Nat.Coprime (3 ^ (2 + 1)) (2 ^ j) := Nat.Coprime.pow_right _ (by decide)
  exact fun h ↦ (by decide : ¬ 3 ^ (2 + 1) ∣ 225) (cop.dvd_of_dvd_mul_right h)

end
end Core.BalancedWords
