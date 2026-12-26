import Core.PhaseJet

/-!
# What one measured tone says about the entire tower

Among all local ring values, the primitive tone of the marked tape
is nonzero precisely on the rotor orbit. For a polynomial this local
test becomes permanent once the precision exceeds its degree. The
prime is fixed throughout that implication.
-/

namespace Core.OrbitTone

open Core.RootRing Core.OffsetJet Core.JetTransport Core.WalkHarmonic Polynomial Finset

noncomputable section

variable {p k : ℕ} [Fact p.Prime] {R : Type*} [Field R] {z : R}

abbrev Leaf (p : ℕ) := Polynomial (ZMod p)

def voice (w : Leaf p) (K t : ℕ) : ℕ := digits p K (w * tag p t)

def first (z : R) (w : Leaf p) (K : ℕ) : R :=
  tone z (p ^ K) (voice w K) 0

theorem cycle (w : Leaf p) (k t : ℕ) :
    voice w k (t + p ^ k) = voice w k t := by
  classical
  unfold voice digits
  refine sum_congr rfl fun j hj ↦ ?_
  have le : j + 1 ≤ k := mem_range.mp hj
  have diff : X ^ (p ^ (j + 1)) ∣
      w * tag p (t + p ^ k) - w * tag p t := by
    rw [← mul_sub, refine, add_sub_cancel_left]
    exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_left
      (pow_dvd_pow _ (pow_le_pow_right₀ (Fact.out : Nat.Prime p).one_le le)) _) _
  have same : agree (p ^ (j + 1)) (w * tag p (t + p ^ k)) (tag p p) ↔
      agree (p ^ (j + 1)) (w * tag p t) (tag p p) := by
    unfold agree
    rw [← dvd_add_right (c := w * tag p t - tag p p) diff, sub_add_sub_cancel]
  simp only [same]

theorem rotates (hz : IsPrimitiveRoot z (p ^ k)) (w : Leaf p) (d : ℕ) :
    z ^ d * first z (w * tag p d) k = first z w k := by
  have eq : first z (w * tag p d) k = tone z (p ^ k) (voice w k) (0 + d) := by
    unfold first tone
    refine sum_congr rfl fun i _ ↦ ?_
    simp only [voice, zero_add, mul_assoc, tag, pow_add]
  rw [eq, rotate hz.pow_eq_one (cycle w k)]
  rfl

theorem same_reading (k : ℕ) {v w : Leaf p} (h : agree (p ^ k) v w) (z : R) :
    first z v k = first z w k := by
  classical
  have digits_eq (t : ℕ) : voice v k t = voice w k t := by
    unfold voice digits
    refine sum_congr rfl fun j hj ↦ ?_
    have diff : X ^ (p ^ (j + 1)) ∣ v * tag p t - w * tag p t := by
      rw [← sub_mul]
      exact dvd_mul_of_dvd_left (dvd_trans (pow_dvd_pow _ (pow_le_pow_right₀
        (Fact.out : Nat.Prime p).one_le (mem_range.mp hj))) h) _
    have eq : agree (p ^ (j + 1)) (v * tag p t) (tag p p) ↔
        agree (p ^ (j + 1)) (w * tag p t) (tag p p) := by
      unfold agree
      rw [← dvd_add_right (c := w * tag p t - tag p p) diff, sub_add_sub_cancel]
    simp only [eq]
  rw [first, first, funext digits_eq]

theorem at_mark (hz : IsPrimitiveRoot z (p ^ (k + 1))) :
    first z (tag p p) (k + 1) = 1 := by
  have eq : first z (tag p p) (k + 1) =
      tone z (p ^ (k + 1)) (Core.PrimePowerSubdivision.markedDepth p (k + 1)) p := by
    unfold first tone
    refine sum_congr rfl fun i _ ↦ ?_
    rw [voice, zero_add, show tag p p * tag p i = tag p (p + i) by
          rw [tag, tag, tag, pow_add], single]
  rw [eq, seed hz]

/-- An invisible top digit leaves the whole depth pulse periodic at
the old conductor, even if it had a response at a coarser level. -/
theorem missed (hz : IsPrimitiveRoot z (p ^ (k + 1))) (w : Leaf p)
    (off : ∀ t : ℕ, ¬ agree (p ^ (k + 1)) (w * tag p t) (tag p p)) :
    first z w (k + 1) = 0 := by
  classical
  have hp := (Fact.out : Nat.Prime p).one_lt
  have truncate : voice w (k + 1) = voice w k := by
    funext t
    unfold voice digits
    rw [sum_range_succ, if_neg (off t), add_zero]
  unfold first
  rw [truncate]
  have cyc (s : ℕ) : voice w k (s + p ^ (k + 1)) = voice w k s := by
    rw [pow_succ]
    have periodic (a : ℕ) : voice w k (s + p ^ k * a) = voice w k s := by
      induction a with
      | zero => simp
      | succ a ih =>
        rw [Nat.mul_succ, ← Nat.add_assoc, cycle, ih]
    exact periodic p
  have spin := rotate hz.pow_eq_one cyc 0 (p ^ k)
  have frozen : tone z (p ^ (k + 1)) (voice w k) (0 + p ^ k) =
      tone z (p ^ (k + 1)) (voice w k) 0 := by
    refine sum_congr rfl fun i _ ↦ ?_
    rw [Nat.add_right_comm 0 _ i, cycle]
  rw [frozen] at spin
  have nz := hz.pow_ne_one_of_pos_of_lt (by positivity : p ^ k ≠ 0)
    (pow_lt_pow_right₀ hp (Nat.lt_succ_self k))
  exact (mul_eq_zero.mp (show (z ^ (p ^ k) - 1) *
    tone z (p ^ (k + 1)) (voice w k) 0 = 0 by
      rw [sub_mul, spin, one_mul, sub_self])).resolve_left (sub_ne_zero.mpr nz)

theorem visible_iff (hz : IsPrimitiveRoot z (p ^ (k + 1))) (w : Leaf p) :
    first z w (k + 1) ≠ 0 ↔ ∃ t : ℕ, agree (p ^ (k + 1)) (w * tag p t) (tag p p) := by
  constructor
  · intro live
    by_contra! off
    exact live (missed hz w off)
  · rintro ⟨t, h⟩
    rw [← rotates hz w t, same_reading _ h z, at_mark hz, mul_one]
    have hp := (Fact.out : Nat.Prime p).pos
    exact pow_ne_zero _ (hz.ne_zero (by positivity))

private theorem tag_mul (p a b : ℕ) : tag p a * tag p b = tag p (a + b) := by
  rw [tag, tag, tag, pow_add]

omit [Fact p.Prime] in
private theorem carry {a b : Leaf p} {M : ℕ} (h : agree M a b) (d : ℕ) :
    agree M (a * tag p d) (b * tag p d) := by
  rw [agree, ← sub_mul]
  exact dvd_mul_of_dvd_left h _

private theorem link {a b c : Leaf p} {M : ℕ}
    (h : agree M a b) (g : agree M b c) : agree M a c := by
  unfold agree at *
  rw [← sub_add_sub_cancel a b c]
  exact dvd_add h g

theorem rotor_iff (hz : IsPrimitiveRoot z (p ^ (k + 1))) (w : Leaf p) :
    first z w (k + 1) ≠ 0 ↔ ∃ a < p ^ (k + 1), agree (p ^ (k + 1)) w (tag p a) := by
  have hp := (Fact.out : Nat.Prime p).pos
  let M := p ^ (k + 1)
  have pos : 0 < M := pow_pos hp _
  rw [visible_iff hz]
  constructor
  · rintro ⟨t, arrive⟩
    let d := M - t % M
    have time : t + d ≡ 0 [MOD M] := by
      have r := (Nat.mod_lt t pos).le
      have modulo : t ≡ t % M [MOD M] := (Nat.mod_mod _ _).symm
      have eq : t % M + d = M := Nat.add_sub_of_le r
      exact (modulo.add_right d).trans (eq.symm ▸ Nat.modEq_zero_iff_dvd.mpr (dvd_refl M))
    have unit := (agreement (p := p) _ _ (k + 1)).mpr time
    have both := carry arrive d
    rw [mul_assoc, tag_mul, tag_mul] at both
    have undo : agree M w (w * tag p (t + d)) := by
      unfold agree
      rw [show w - w * tag p (t + d) = -((tag p (t + d) - tag p 0) * w) by
        rw [show tag p 0 = 1 by simp [tag]]; ring]
      exact dvd_neg.mpr (dvd_mul_of_dvd_left unit _)
    exact ⟨(p + d) % M, Nat.mod_lt _ pos,
      link (link undo both) (Core.RootRing.reduce p _ _)⟩
  · rintro ⟨a, low, h⟩
    let t := p ^ (k + 1) - a + p
    have both := carry h t
    rw [tag_mul, show a + t = p ^ (k + 1) + p by unfold t; omega] at both
    have eq : p ^ (k + 1) + p ≡ p [MOD p ^ (k + 1)] := by
      simp
    exact ⟨t, link both ((agreement _ _ _).mpr eq)⟩

/-- After one observation has resolved the degree, the polynomial is
on the rotor orbit exactly. A new origin at the next lift is impossible. -/
theorem resolved (hz : IsPrimitiveRoot z (p ^ (k + 1))) (w : Leaf p)
    (room : w.natDegree < p ^ (k + 1)) :
    first z w (k + 1) ≠ 0 ↔ ∃ a : ℕ, w = tag p a := by
  rw [rotor_iff hz]
  constructor
  · rintro ⟨a, small, same⟩
    refine ⟨a, ?_⟩
    ext i
    by_cases seen : i < p ^ (k + 1)
    · exact (agree_iff _ _).mp same i seen
    · rw [coeff_eq_zero_of_natDegree_lt (by omega : w.natDegree < i)]
      simp [tag, rotor, coeff_one_add_X_pow, Nat.choose_eq_zero_of_lt (by omega : a < i)]
  · rintro ⟨a, eq⟩
    have hp := (Fact.out : Nat.Prime p).pos
    exact ⟨a % p ^ (k + 1), Nat.mod_lt _ (by positivity), eq ▸ Core.RootRing.reduce p a (k + 1)⟩

theorem perpetuate (hz : IsPrimitiveRoot z (p ^ (k + 1))) {w : Leaf p}
    (room : w.natDegree < p ^ (k + 1)) (active : first z w (k + 1) ≠ 0) :
    ∀ j : ℕ, ∀ ξ : R, IsPrimitiveRoot ξ (p ^ (j + 1)) → first ξ w (j + 1) ≠ 0 := by
  obtain ⟨a, rfl⟩ := (resolved hz w room).mp active
  intro j ξ root
  have hp := (Fact.out : Nat.Prime p).pos
  exact (rotor_iff root _).mpr ⟨a % p ^ (j + 1), Nat.mod_lt _ (by positivity),
    Core.RootRing.reduce p a (j + 1)⟩

theorem phase_law (hz : IsPrimitiveRoot z (p ^ (k + 1))) (a : ℕ) :
    z ^ a * first z (tag p a) (k + 1) = z ^ p := by
  have h := rotates hz (tag p a) p
  have g := rotates hz (tag p p) a
  rw [tag_mul] at h
  rw [tag_mul, Nat.add_comm p a, at_mark hz] at g
  rw [← h, mul_left_comm, g, mul_one]

/-- One angular value of an actual input fixes the origin even
without an order convention at negative chart indices. -/
theorem unique_phase (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    {a b : ℕ} (small : a < p ^ (k + 1)) (tiny : b < p ^ (k + 1))
    (eq : first z (tag p a) (k + 1) = first z (tag p b) (k + 1)) :
    a = b := by
  have live := (Fact.out : Nat.Prime p).pos
  have nonzero : z ^ p ≠ 0 := pow_ne_zero _ (hz.ne_zero (by positivity))
  have hab := phase_law hz a
  rw [eq] at hab
  exact hz.pow_inj small tiny (mul_right_cancel₀ (right_ne_zero_of_mul (hab.trans_ne nonzero))
    (hab.trans (phase_law hz b).symm))

def both (z : R) (w : Leaf p) (K : ℕ) : R :=
  first z w K + first z (w * rotor (ZMod p) ^ 2) K

theorem paired (hz : IsPrimitiveRoot z (p ^ k)) (w : Leaf p) :
    z ^ 2 * both z w k = (z ^ 2 + 1) * first z w k := by
  unfold both
  change z ^ 2 * (first z w k + first z (w * tag p 2) k) = _
  rw [mul_add, rotates hz, add_mul, one_mul]

theorem pair_iff (hz : IsPrimitiveRoot z (p ^ (k + 1))) (big : 4 < p ^ (k + 1))
    (w : Leaf p) (room : w.natDegree < p ^ (k + 1)) :
    both z w (k + 1) ≠ 0 ↔ ∃ a : ℕ, w = tag p a := by
  have live := hz.ne_zero (by omega)
  rw [← resolved hz w room, ← mul_ne_zero_iff_left (pow_ne_zero 2 live),
    paired hz, mul_ne_zero_iff_left (visible_above_four hz big)]

/-- A finite sensor can have one exact invisible perturbation above
every jet through order M-1. At a conductor exceeding the degree the
two outputs can diverge, even with identical integral tangent. -/
def drift (s M : ℕ) : Leaf p := tag p s + X ^ M

theorem below (s M : ℕ) : agree M (drift (p := p) s M) (tag p s) := by
  simp [agree, drift]

theorem lose (hz : IsPrimitiveRoot z (p ^ (k + 1))) {s M : ℕ}
    (nonzero : 0 < s) (rise : s < M) (room : M < p ^ (k + 1)) :
    first z (drift (p := p) s M) (k + 1) = 0 := by
  have bound : (tag p s).natDegree ≤ s := by
    rw [tag, rotor, add_comm (1 : Leaf p) X, ← C_1, natDegree_pow, natDegree_X_add_C, mul_one]
  have deg : (drift (p := p) s M).natDegree = M := by
    rw [drift, natDegree_add_eq_right_of_natDegree_lt (by rw [natDegree_X_pow]; omega),
      natDegree_X_pow]
  by_contra active
  obtain ⟨a, eq⟩ := (resolved hz _ (deg.trans_lt room)).mp active
  have exactDegree : (tag p a).natDegree = a := by
    rw [tag, rotor, add_comm (1 : Leaf p) X, ← C_1, natDegree_pow, natDegree_X_add_C, mul_one]
  rw [eq, exactDegree] at deg
  subst a
  have atZero := congrArg (fun P : Leaf p ↦ P.eval (-1)) eq
  have hp : 0 < M := nonzero.trans rise
  simp [drift, tag, rotor, zero_pow nonzero.ne', zero_pow hp.ne'] at atZero

end
end Core.OrbitTone
