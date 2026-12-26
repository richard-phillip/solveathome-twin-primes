import Core.DualChild
import Mathlib.Tactic.NormNum.Prime

/-!
# A single integral shift action for arbitrary binary words

On the time polynomial Z read the odd part without dividing by two.
Move its exponent by an even displacement before entering any local
chart. This is additive. The restriction to the binary coordinate
recovers the moving square-zero operator on odd monomials.
-/

namespace Core.CommonClock

open Core.DualChild Core.OffsetJet Core.RootRing Core.PrimePowerSubdivision Polynomial

noncomputable section

variable {R : Type*} [CommRing R]

def send (d m : ℕ) := if m % 2 = 1 then m + d else m

def move (d : ℕ) (f : R[X]) : R[X] :=
  f.sum fun i a ↦ monomial (send d i) a

theorem add (d : ℕ) (f g : R[X]) :
    move d (f + g) = move d f + move d g := by
  exact sum_add_index f g _ (fun _ ↦ by simp) (fun _ _ _ ↦ by simp)

theorem on_cell (d m : ℕ) (a : R) :
    move d (monomial m a) = monomial (send d m) a := by
  exact sum_monomial_index _ _ (by simp)

theorem on_power (d m : ℕ) :
    move d ((X : R[X]) ^ m) = X ^ send d m := by
  rw [X_pow_eq_monomial, on_cell, monomial_one_right_eq_X_pow]

theorem compose {d : ℕ} (even : 2 ∣ d) (b : ℕ) (f : R[X]) :
    move b (move d f) = move (d + b) f := by
  induction f using Polynomial.induction_on' with
  | add f g hf hg => rw [add, add, add, hf, hg]
  | monomial m a =>
    rw [on_cell, on_cell, on_cell, show send b (send d m) = send (d + b) m by
      unfold send; split_ifs <;> omega]

/-- Commutation is linear at full precision over any coefficient ring.
There is no condition on the signal or on the displacement. -/
theorem lag (d : ℕ) (f : R[X]) :
    move d (X ^ 2 * f) = X ^ 2 * move d f := by
  induction f using Polynomial.induction_on' with
  | add f g hf hg => rw [mul_add, add, add, mul_add, hf, hg]
  | monomial m a =>
    have high (i : ℕ) : (X : R[X]) ^ 2 * monomial i a = monomial (2 + i) a := by
      rw [← C_mul_X_pow_eq_monomial, ← C_mul_X_pow_eq_monomial, mul_left_comm, pow_add]
    rw [high, on_cell, on_cell, high, show send d (2 + m) = 2 + send d m by
      unfold send; split_ifs <;> omega]

/-- A fixed period need not be selected. The other branch at each
level adds an independent even bit to both flanks of one odd input. -/
theorem on_child {R : Type*} [CommRing R] [CharP R 2] (k m : ℕ) (odd : Odd m) :
    (move (2 ^ k) ((X : R[X]) ^ m)).comp (rotor R) =
      child (2 ^ k) (rotor R ^ m) := by
  rw [on_power, pow_comp, X_comp, odd_site k m odd]
  simp only [send, if_pos (Nat.odd_iff.mp odd)]

/-- In the binary chart the same displacement changes the first
unobserved bit. A shift fixes all old primary readings precisely at
the conductors dividing its displacement. -/
theorem old_clock {p m d e : ℕ} [Fact p.Prime] (odd : Odd m) :
    Core.JetTransport.agree (p ^ e)
      ((move d ((X : (ZMod p)[X]) ^ m)).comp (rotor (ZMod p))) (tag p m) ↔ p ^ e ∣ d := by
  rw [on_power, pow_comp, X_comp, send, if_pos (Nat.odd_iff.mp odd)]
  change Core.JetTransport.agree (p ^ e) (tag p (m + d)) (tag p m) ↔ _
  rw [agreement]
  exact ⟨fun h ↦ Nat.modEq_zero_iff_dvd.mp
    (Nat.ModEq.add_left_cancel' m (by simpa using h)),
    fun h ↦ by simpa using (Nat.ModEq.refl m).add (Nat.modEq_zero_iff_dvd.mpr h)⟩

/-- A transfer can cross a silent intermediate site. The two rows and
the time label all come from the lower input 3. -/
theorem through_silence (R : Type*) [CommRing R] :
    let seed := (X : R[X]) ^ 3
    let middle := move (2 ^ 6) seed
    let later := move (2 ^ 10) middle
    middle = X ^ 67 ∧ ¬ Nat.Prime (67 + 2) ∧
    later = X ^ 1091 ∧
    move (2 ^ 10) (move (2 ^ 6) (X ^ 2 * seed)) = X ^ 1093 ∧
    Nat.Prime 1091 ∧ Nat.Prime 1093 := by
  dsimp only
  rw [lag, lag, on_power, show send (2 ^ 6) 3 = 67 by decide,
    on_power, show send (2 ^ 10) 67 = 1091 by decide, ← pow_add]
  exact ⟨rfl, by decide, rfl, rfl, by norm_num, by norm_num⟩

/-- An arbitrary family of old clocks can be held exactly when its
supplied conductors divide a common displacement. Here one can choose
a common multiple on any tail. This is a finite-clock return only. -/
theorem repeat_old {m : ℕ} (odd : Odd m) (T k B : ℕ) :
    ∃ d : ℕ, 2 ∣ d ∧ B < d ∧ ∀ p : ℕ, Nat.Prime p → p ≤ T →
      Core.JetTransport.agree (p ^ k)
        ((move d ((X : (ZMod p)[X]) ^ m)).comp (rotor (ZMod p))) (tag p m) := by
  let d := (2 * (B + 1)) * T.factorial ^ k
  have big : 2 * (B + 1) ≤ d := Nat.le_mul_of_pos_right _ (pow_pos (Nat.factorial_pos T) k)
  refine ⟨d, dvd_mul_of_dvd_left (dvd_mul_right _ _) _, by omega, ?_⟩
  intro p hp ht
  haveI : Fact p.Prime := ⟨hp⟩
  exact (old_clock odd).mpr (dvd_mul_of_dvd_right (pow_dvd_pow_of_dvd
    (Nat.dvd_factorial hp.pos ht) k) _)

/-- If the same block of digits is repeatedly appended at scales
1,b,b²,..., its increments have the form D*b^t. This also captures
sampling at a periodically repeated completed state after a prefix.
The first prime then divides a strictly later output. -/
theorem repeated_block {m b D : ℕ} (prime : Nat.Prime m) (cop : ¬ m ∣ b)
    (forward : 0 < D) (u : ℕ → ℕ) (first : u 0 = m)
    (rule : ∀ n, u (n + 1) = u n + D * b ^ n) :
    ∃ n : ℕ, 0 < n ∧ m ∣ u n ∧ m < u n ∧ ¬ Nat.Prime (u n) := by
  haveI : Fact m.Prime := ⟨prime⟩
  have bpos : 0 < b := by
    by_contra! zero
    rw [Nat.eq_zero_of_le_zero zero] at cop
    exact cop (dvd_zero _)
  let h := m - 1
  have scale : (↑b : ZMod m) ^ h = 1 :=
    ZMod.pow_card_sub_one_eq_one (by simpa [ZMod.natCast_eq_zero_iff] using cop)
  have block (j : ℕ) :
      (↑(u (j * h)) : ZMod m) = j * (↑(u h) : ZMod m) := by
    induction j with
    | zero => simp [first]
    | succ j ih =>
      have across (i : ℕ) :
          (↑(u (j * h + i)) : ZMod m) = j * (↑(u h) : ZMod m) + (↑(u i) : ZMod m) := by
        induction i with
        | zero => simp [first, ih]
        | succ i step =>
          rw [← Nat.add_assoc, rule, rule]
          push_cast
          rw [step, pow_add, Nat.mul_comm j h, pow_mul, scale, one_pow, one_mul, add_assoc]
      rw [Nat.succ_mul, across h, Nat.cast_succ, add_mul, one_mul]
  have div : m ∣ u (m * h) :=
    (ZMod.natCast_eq_zero_iff _ m).mp (by rw [block, ZMod.natCast_self, zero_mul])
  have pos : 0 < m * h := Nat.mul_pos prime.pos (by unfold h; have := prime.two_le; omega)
  have growing : StrictMono u := strictMono_nat_of_lt_succ fun n ↦ by
    rw [rule]
    exact Nat.lt_add_of_pos_right (Nat.mul_pos forward (pow_pos bpos _))
  have big := growing pos
  rw [first] at big
  exact ⟨m * h, pos, div, big, Nat.not_prime_of_dvd_of_lt div prime.one_lt big⟩

/-- Feed the moved value to the same local frame at every p. -/
theorem after_move {p m d : ℕ} [Fact p.Prime] {V W : Type*} [AddCommMonoid W]
    (F : Core.ChartWalk.Frame V W p) (δ : ℕ) (law : ∀ a n, F.price a n = stepCost p δ a n)
    (odd : Odd m) (above : p < m + d) (k : ℕ) :
    let v := (move d ((X : ℤ[X]) ^ m)).comp (rotor ℤ)
    Core.WalkHarmonic.cap p (k + 1)
      (Core.ChartWalk.total F (inputTick p v) - Core.ChartPulse.baseline F) =
        listenPair p (k + 1) (v.map (Int.castRingHom (ZMod p))) := by
  apply common_input F δ law _ above k
  rw [on_power, pow_comp, X_comp, send, if_pos (Nat.odd_iff.mp odd)]

end
end Core.CommonClock
