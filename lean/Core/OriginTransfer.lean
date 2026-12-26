import Core.JetWitness

/-!
# What old signed readings determine at a fresh clock

Two settings are deliberately separated. For true monomials a
completed conductor product already fixes the time, if an independent
height bound is supplied. For unrestricted perturbations, even knowing
the entire old waveform does not force a pulse at a new clock.
-/

namespace Core.OriginTransfer

open Polynomial Core.PhaseJet Core.RootRing Core.OrbitTone Core.OffsetJet Core.JetAngle
open Core.WalkHarmonic Core.JetTransport

noncomputable section

variable {R : Type*} [Field R] {z : R} {p k : ℕ}

/-- The actual measured tape from the one-input detector folds to
the sum of the two orbit responses, even on off-orbit test signals. -/
theorem measured (p : ℕ) (v : ℤ[X]) :
    amplitude p v = both (probe p) (v.map (Int.castRingHom (ZMod p))) 2 := by
  let w := v.map (Int.castRingHom (ZMod p))
  have each (t : ℕ) : depthWave p v t =
      voice w 2 t + voice (w * rotor (ZMod p) ^ 2) 2 t := by
    unfold depthWave listenPair voice
    rw [Polynomial.map_mul, change_ring, mul_right_comm]
  unfold amplitude both first tone
  simp only [each, Nat.cast_add, add_mul, Finset.sum_add_distrib, w]

theorem admit_root [Fact p.Prime] (odd : p ≠ 2) (v : ℤ[X]) :
    amplitude p v ≠ 0 ↔ ∃ a < p ^ 2, agree (p ^ 2)
      (v.map (Int.castRingHom (ZMod p))) (tag p a) := by
  have hp := (Fact.out : Nat.Prime p).two_le
  have hz : IsPrimitiveRoot (probe p) (p ^ (1 + 1)) :=
    Complex.isPrimitiveRoot_exp _ (by positivity)
  have strong := visible_above_four hz (by
    have h : 3 ≤ p := by omega
    exact lt_of_lt_of_le (by decide : 4 < 3 ^ (1 + 1)) (Nat.pow_le_pow_left h _))
  rw [measured, ← rotor_iff hz, ← mul_ne_zero_iff_left (pow_ne_zero 2 (hz.ne_zero (by positivity))),
    paired hz, mul_ne_zero_iff_left strong]

/-- For the binary arm the exceptional amplitude at the fourth clock
vanishes on the entire angular ring, not only on integer rotors. -/
theorem absent_four (v : ℤ[X]) : amplitude 2 v = 0 := by
  have hz : IsPrimitiveRoot (probe 2) 4 := Complex.isPrimitiveRoot_exp _ (by decide)
  apply mul_left_cancel₀ (pow_ne_zero 2 (hz.ne_zero (by decide)))
  rw [measured, paired (k := 2) (p := 2) hz, blind_four hz, zero_mul, mul_zero]

/-- The raw shifted amplitudes rotate even when the common input
polynomial is no longer a pure angular translation. -/
theorem commutator [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (w : Leaf p) (d : ℕ) :
    z ^ d * both z (w * tag p d) (k + 1) = both z w (k + 1) := by
  unfold both
  rw [mul_add, mul_right_comm w (tag p d) (rotor (ZMod p) ^ 2),
    rotates hz, rotates hz]

theorem old_echo [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    {a b : ℕ} (matchTime : a ≡ b [MOD p ^ (k + 1)]) :
    both z (tag p a) (k + 1) = both z (tag p b) (k + 1) := by
  have hp := (Fact.out : Nat.Prime p).pos
  have live := hz.ne_zero (by positivity)
  apply mul_left_cancel₀ (pow_ne_zero 2 live)
  rw [paired hz, paired hz, same_reading _ ((agreement a b _).mpr matchTime)]

/-- A signed value at a single primitive root detects the elapsed
displacement modulo its conductor whenever the lag does not cancel it. -/
theorem marked_echo_iff [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) (a b : ℕ) :
    both z (tag p a) (k + 1) = both z (tag p b) (k + 1) ↔ a ≡ b [MOD p ^ (k + 1)] := by
  refine ⟨fun h ↦ ?_, old_echo hz⟩
  have eq := congrArg (z ^ 2 * ·) h
  rw [paired hz, paired hz] at eq
  have reduced := mul_left_cancel₀ visible eq
  have pos := (Fact.out : Nat.Prime p).pos
  have period : 0 < p ^ (k + 1) := pow_pos pos _
  rw [same_reading _ (Core.RootRing.reduce p a _) z,
    same_reading _ (Core.RootRing.reduce p b _) z] at reduced
  exact unique_phase hz (Nat.mod_lt _ period) (Nat.mod_lt _ period) reduced

/-- The same motion can be processed on each row with its one variable. -/
theorem lag_pair (p a t : ℕ) :
    tag p (a + t + 2) = tag p a * tag p t * rotor (ZMod p) ^ 2 := by
  simp only [tag, pow_add, mul_assoc]

theorem old_packet : event 9 5 3 = event 1809 5 3 := by
  have pass (j : ℕ) : entry 5 (rotor ℤ ^ 9) j ↔ entry 5 (rotor ℤ ^ 1809) j := by
    rw [open_iff (by decide) (by decide), open_iff (by decide) (by decide)]
    have multiple : ∀ q ≤ 5, q.Prime → q ∣ 1800 := by decide
    refine forall_congr' fun q ↦ forall_congr' fun hq ↦ forall_congr' fun bound ↦ ?_
    rw [show 1809 + j = 9 + j + 1800 by omega, Nat.dvd_add_left (multiple q bound hq)]
  have eq : emit 5 (rotor ℤ ^ 9) = emit 5 (rotor ℤ ^ 1809) := by
    classical
    funext i
    simp only [emit, pass]
  rw [event, event, eq]

theorem completed_difference :
    (∃ j : ℕ, 1 < j ∧ (event 9 7 3).coeff j ≠ 0) ∧
      ¬ (∃ j : ℕ, 1 < j ∧ (event 1809 7 3).coeff j ≠ 0) := by
  constructor
  · have high : Nat.sqrt (9 + 2 ^ 3) ≤ 7 :=
      Nat.le_of_lt (Nat.sqrt_lt.mpr (by decide))
    rw [angular_test (by decide) (by decide) (by decide) high]
    exact ⟨2, by decide⟩
  · intro h
    have lower (g : Tape) : (∃ j : ℕ, 1 < j ∧ g.coeff j ≠ 0) ↔ 1 < g.natDegree := by
      rw [← not_le, natDegree_le_iff_coeff_eq_zero]
      push Not
      rfl
    rw [event, lower, same_order, ← lower] at h
    obtain ⟨m,hi,hit⟩ := h
    have cut (t : ℕ) (lt : t < 2) : emit 7 (rotor ℤ ^ 1809) t = 0 := by
      classical
      simp [emit, lt.not_ge]
    rw [digit _ (cut _ (by decide)) (cut _ (by decide)) (by decide)] at hit
    have on (j : ℕ) (h : emit 7 (rotor ℤ ^ 1809) j ≠ 0) :
        ∀ p, Nat.Prime p → p ≤ 7 → ¬ p ∣ 1809 + j := by
      have h' : entry 7 (rotor ℤ ^ 1809) j := by
        by_contra empty
        simp [emit,empty] at h
      exact (open_iff (by decide) (by decide) j).mp h'
    split at hit
    · rename_i fits
      have low := on m (left_ne_zero_of_mul hit)
      have top := on (m + 2) (right_ne_zero_of_mul hit)
      have bound : m ≤ 5 := by omega
      interval_cases m
      · exact top 7 (by decide) le_rfl (by decide)
      · exact low 2 (by decide) (by decide) (by decide)
      · exact top 3 (by decide) (by decide) (by decide)
      · exact low 2 (by decide) (by decide) (by decide)
    · exact hit rfl

theorem common_history : ∀ p ≤ 5, Nat.Prime p →
    (∀ e ≤ 2, 9 ≡ 1809 [MOD p ^ (e + 1)]) ∨
    (p ≠ 2 ∧ ∀ e ≤ 1, 9 ≡ 1809 [MOD p ^ (e + 1)]) := by decide

theorem new_history : ¬ 9 ≡ 1809 [MOD 7] := by decide

/-- A full residue observation with a supplied height limit resolves
a monomial. Once the origin has been recovered the same lag readout is
available at every other prime, including previously unobserved ones. -/
theorem transfer_on_monomials [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) {a b : ℕ}
    (small : a < p ^ (k + 1)) (tiny : b < p ^ (k + 1))
    (same : both z (tag p a) (k + 1) = both z (tag p b) (k + 1)) :
    ∀ T j, event a T j = event b T j := by
  have residue := (marked_echo_iff hz visible _ _).mp same
  have eq := (agreement a b (k + 1) (p := p)).mpr residue
  have common := separate (k + 1) small tiny eq
  rw [common]
  exact fun _ _ ↦ rfl

/-- A shared integral time signal. Work on the time axis before Z=1+X.
Each atom may be absent or present. Only after this choice is the
ring value reduced. -/
def bits (P : ℤ[X]) := ∀ i : ℕ, P.coeff i = 0 ∨ P.coeff i = 1

def feed (p : ℕ) (P : ℤ[X]) : Leaf p :=
  (P.map (Int.castRingHom (ZMod p))).comp (rotor (ZMod p))

theorem pure_time (p m : ℕ) : feed p (X ^ m) = tag p m := by
  rw [feed, Polynomial.map_pow, map_X, pow_comp, X_comp]
  rfl

theorem unrotate (p : ℕ) (P : ℤ[X]) :
    (feed p P).comp (X - 1) = P.map (Int.castRingHom (ZMod p)) := by
  rw [feed, comp_assoc, rotor, add_comp, one_comp, X_comp,
    ← add_sub_assoc, add_sub_cancel_left, comp_X]

theorem duration (p : ℕ) [Fact p.Prime] (P : ℤ[X]) :
    (feed p P).natDegree ≤ P.natDegree := by
  rw [feed, natDegree_comp, rotor, add_comm (1 : Leaf p) X,
    ← C_1, natDegree_X_add_C, mul_one]
  exact natDegree_map_le

/-- There is no separate degree guess at the new clocks. A single
resolved live tone of a binary integral word forces one actual atom
at the common input and all the subsequent phases of that same atom. -/
theorem one_to_all [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (P : ℤ[X]) (sparse : bits P) (degree : P.natDegree < p ^ (k + 1))
    (live : first z (feed p P) (k + 1) ≠ 0) :
    ∃ m, P = X ^ m ∧ m < p ^ (k + 1) ∧ ∀ q : ℕ, q.Prime →
      ∀ j : ℕ, ∀ ξ : R, IsPrimitiveRoot ξ (q ^ (j + 1)) →
        ξ ^ m * first ξ (feed q P) (j + 1) = ξ ^ q := by
  have room := (duration p P).trans_lt degree
  obtain ⟨a, eq⟩ := (resolved hz _ room).mp live
  have pure : P = X ^ a := by
    have reflected := unrotate p P
    rw [eq, tag, pow_comp, rotor, add_comp, one_comp, X_comp,
      ← add_sub_assoc, add_sub_cancel_left] at reflected
    ext i
    have check := congrArg (fun f : Leaf p ↦ f.coeff i) reflected
    simp only [coeff_map, coeff_X_pow] at check ⊢
    rcases sparse i with zero | unit
    · rw [zero]
      simp [zero] at check
      simp [check]
    · rw [unit]
      simp [unit] at check
      simp [check]
  have h := degree
  rw [pure, natDegree_X_pow] at h
  refine ⟨a, pure, h, ?_⟩
  intro q hq j ξ root
  haveI : Fact q.Prime := ⟨hq⟩
  rw [pure, pure_time, phase_law root]

/-- Missing high order in the model can cause a previously live reading
to vanish. This holds even if the linear charge and both row clocks
at the old precision are supplied to the observer. -/
theorem first_unseen [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (visible : z ^ 2 + 1 ≠ 0) (s : ℕ) (origin : 0 < s) (small : s < p ^ (k + 1))
    {ξ : R} (fresh : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) (next : 4 < p ^ (k + 1 + 1)) :
    let w := drift (p := p) s (p ^ (k + 1))
    both z w (k + 1) = both z (tag p s) (k + 1) ∧
    both z w (k + 1) ≠ 0 ∧
    both ξ w (k + 1 + 1) = 0 ∧ both ξ (tag p s) (k + 1 + 1) ≠ 0 := by
  dsimp only
  have hp := (Fact.out : Nat.Prime p).one_lt
  have far := pow_lt_pow_right₀ hp (Nat.lt_succ_self (k + 1))
  have old := same_reading _ (below (p := p) s (p ^ (k + 1))) z
  have atNext := lose fresh origin small far
  have high := visible_above_four fresh next
  have live := fresh.ne_zero (by omega)
  have phase := phase_law fresh s
  have stay : first ξ (tag p s) (k + 1 + 1) ≠ 0 :=
    right_ne_zero_of_mul (phase.trans_ne (pow_ne_zero _ live))
  refine ⟨?_, ?_, ?_, ?_⟩
  · apply mul_left_cancel₀ (pow_ne_zero 2 (hz.ne_zero (by positivity)))
    rw [paired hz, old, paired hz]
  · intro zero
    have bright : first z (tag p s) (k + 1) ≠ 0 :=
      right_ne_zero_of_mul ((phase_law hz s).trans_ne
        (pow_ne_zero _ (hz.ne_zero (by positivity))))
    have test := paired hz (drift (p := p) s (p ^ (k + 1)))
    rw [zero, old, mul_zero] at test
    exact mul_ne_zero visible bright test.symm
  · apply mul_left_cancel₀ (pow_ne_zero 2 live)
    rw [paired fresh, atNext, mul_zero, mul_zero]
  · intro h
    exact mul_ne_zero high stay (by rw [← paired fresh, h, mul_zero])

end
end Core.OriginTransfer
