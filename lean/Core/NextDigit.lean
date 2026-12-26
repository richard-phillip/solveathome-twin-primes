import Core.LagPort

/-!
# Minimal local data for one higher signed phase

On a common rotor the first omitted Taylor coefficient is the only
additional reading needed for two already known live extensions.
On arbitrary inputs one must separately certify activity. Identical
inherited records and one new coefficient need not supply it.
-/

namespace Core.NextDigit

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.OriginTransfer
open Core.WalkHarmonic Core.JetTransport

noncomputable section

variable {p k : ℕ} [Fact p.Prime] {R : Type*} [Field R] {z ξ : R}

abbrev Cell (p : ℕ) := (ZMod p)[X]

theorem first_change (m k : ℕ) :
    (tag p (m + p ^ k)).coeff (p ^ k) = (tag p m).coeff (p ^ k) + 1 := by
  rw [refine, coeff_add, coeff_X_pow_mul', if_pos le_rfl, Nat.sub_self]
  simp [tag,rotor,coeff_one_add_X_pow]

theorem full_turns (s d k : ℕ) :
    (tag p (s + p ^ k * d)).coeff (p ^ k) = (tag p s).coeff (p ^ k) + d := by
  induction d with
  | zero => simp
  | succ d ih =>
    rw [Nat.mul_succ, ← Nat.add_assoc, first_change, ih, Nat.cast_succ, add_assoc]

theorem digit_rule (m k : ℕ) :
    (tag p m).coeff (p ^ k) = ((m / p ^ k : ℕ) : ZMod p) := by
  have pos := pow_pos (Fact.out : Nat.Prime p).pos k
  have read := full_turns (p := p) (m % (p ^ k)) (m / p ^ k) k
  rw [Nat.mod_add_div] at read
  simpa [tag, rotor, coeff_one_add_X_pow, Nat.choose_eq_zero_of_lt (Nat.mod_lt m pos)] using read

theorem next_label {a b : ℕ} (old : a ≡ b [MOD p ^ k]) :
    (tag p a).coeff (p ^ k) = (tag p b).coeff (p ^ k) ↔
      a ≡ b [MOD p ^ (k + 1)] := by
  constructor
  · intro same
    rw [digit_rule, digit_rule, ZMod.natCast_eq_natCast_iff] at same
    have eq := (same.mul_left' (p ^ k)).add_left (a % p ^ k)
    rw [Nat.mod_add_div, show a % p ^ k = b % p ^ k from old, Nat.mod_add_div, ← pow_succ] at eq
    exact eq
  · intro eq
    exact (agree_iff _ _).mp ((agreement a b _).mpr eq) _
      (pow_lt_pow_right₀ (Fact.out : p.Prime).one_lt (Nat.lt_succ_self k))

theorem lag_covariant (hz : IsPrimitiveRoot z (p ^ k)) (w : Cell p) (d : ℕ) :
    z ^ d * both z (w * tag p d) k = both z w k := by
  unfold both
  rw [mul_add, mul_right_comm w (tag p d) (rotor (ZMod p) ^ 2), rotates hz, rotates hz]

/-- A complete signed old value already fixes all the old
coefficients on the live subspace. No integer time bound enters. -/
theorem old_live (hz : IsPrimitiveRoot z (p ^ (k + 1))) (visible : z ^ 2 + 1 ≠ 0)
    {w v : Cell p} (left : first z w (k + 1) ≠ 0) (right : first z v (k + 1) ≠ 0) :
    both z w (k + 1) = both z v (k + 1) ↔ agree (p ^ (k + 1)) w v := by
  obtain ⟨a,_,ha⟩ := (rotor_iff hz w).mp left
  obtain ⟨b,_,hb⟩ := (rotor_iff hz v).mp right
  have pair (u : Cell p) (n : ℕ) (eq : agree (p ^ (k + 1)) u (tag p n)) :
      both z u (k + 1) = both z (tag p n) (k + 1) := by
    apply mul_left_cancel₀ (pow_ne_zero 2 (hz.ne_zero (by have := (Fact.out : p.Prime).pos; positivity)))
    rw [paired hz, paired hz, same_reading _ eq]
  rw [pair w a ha, pair v b hb, marked_echo_iff hz visible, ← agreement a b _]
  simp only [agree_iff] at ha hb ⊢
  exact forall_congr' fun i ↦ forall_congr' fun h ↦ by rw [ha i h, hb i h]

/-- For two visible successors the first new angular coefficient is
exactly the missing relative phase. -/
theorem carry_iff (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (shown : z ^ 2 + 1 ≠ 0) (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1)))
    (bright : ξ ^ 2 + 1 ≠ 0) {w v : Cell p}
    (before : first z w (k + 1) ≠ 0) (prior : first z v (k + 1) ≠ 0)
    (after : first ξ w (k + 1 + 1) ≠ 0) (later : first ξ v (k + 1 + 1) ≠ 0)
    (same : both z w (k + 1) = both z v (k + 1)) :
    both ξ w (k + 1 + 1) = both ξ v (k + 1 + 1) ↔
      w.coeff (p ^ (k + 1)) = v.coeff (p ^ (k + 1)) := by
  have known := (old_live hz shown before prior).mp same
  have bound : p ^ (k + 1) < p ^ (k + 1 + 1) :=
    pow_lt_pow_right₀ (Fact.out : p.Prime).one_lt (Nat.lt_succ_self _)
  rw [old_live hx bright after later, agree_iff]
  refine ⟨fun full ↦ full _ bound, fun one ↦ ?_⟩
  obtain ⟨a,_,ha⟩ := (rotor_iff hx w).mp after
  obtain ⟨b,_,hb⟩ := (rotor_iff hx v).mp later
  have ca := (agree_iff _ _).mp ha
  have cb := (agree_iff _ _).mp hb
  have prev : a ≡ b [MOD p ^ (k + 1)] := by
    rw [← agreement a b _, agree_iff]
    intro i hi
    rw [← ca i (hi.trans bound), ← cb i (hi.trans bound)]
    exact (agree_iff _ _).mp known i hi
  rw [ca _ bound, cb _ bound] at one
  have result := (agreement a b _).mpr ((next_label prev).mp one)
  intro i hi
  rw [ca i hi, cb i hi]
  exact (agree_iff _ _).mp result i hi

/-- A common advance, in particular the offset by two, preserves equality of readings. -/
theorem matching_move (h : IsPrimitiveRoot ξ (p ^ (k + 1)))
    {v w : Cell p} (same : both ξ w (k + 1) = both ξ v (k + 1)) (d : ℕ) :
    both ξ (w * tag p d) (k + 1) = both ξ (v * tag p d) (k + 1) := by
  have hp := (Fact.out : p.Prime).pos
  apply mul_left_cancel₀ (pow_ne_zero d (h.ne_zero (by positivity)))
  rw [lag_covariant h, lag_covariant h, same]

end
end Core.NextDigit
