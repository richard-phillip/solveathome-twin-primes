import Core.JetTransport
import Core.WalkHarmonic

/-!
# One angular value in a ring at each root

Use the multiplication 1+X on all prime towers. A marked branch is
agreement with (1+X)^p after truncation. At each precision +2 acts on
the single input before the unchanged local read. The untruncated
linear coefficient over the integers separately gives the chart degree.
-/

namespace Core.RootRing

open Core.OffsetJet Core.JetTransport Core.DualOffset Core.PrimePowerSubdivision Polynomial Finset

noncomputable section

variable {p : ℕ}

def tag (p m : ℕ) : (ZMod p)[X] := rotor (ZMod p) ^ m

theorem translate (p m : ℕ) :
    tag p (m + 2) = tag p m * rotor (ZMod p) ^ 2 := by
  exact shift_harmonic _ 2 m

theorem refine (p m k : ℕ) [Fact p.Prime] :
    tag p (m + p ^ k) = tag p m + X ^ (p ^ k) * tag p m := by
  rw [tag, tag, pow_add, rotor, add_pow_char_pow _ _ p, one_pow, mul_add, mul_one, mul_comm]

theorem reduce (p m k : ℕ) [Fact p.Prime] :
    agree (p ^ k) (tag p m) (tag p (m % p ^ k)) := by
  let n := m % p ^ k
  have steps (j : ℕ) : agree (p ^ k) (tag p (n + p ^ k * j)) (tag p n) := by
    induction j with
    | zero => simp [agree]
    | succ j ih =>
      unfold agree at *
      rw [Nat.mul_succ, ← Nat.add_assoc, refine, add_sub_right_comm]
      exact dvd_add ih (dvd_mul_right _ _)
  have h := steps (m / p ^ k)
  unfold n at h
  rw [Nat.mod_add_div] at h
  exact h

theorem separate {a b : ℕ} [Fact p.Prime] (k : ℕ) (ha : a < p ^ k) (hb : b < p ^ k)
    (h : agree (p ^ k) (tag p a) (tag p b)) : a = b := by
  have he := (agree_iff _ _).mp h
  rcases lt_trichotomy a b with less | eq | more
  · have eq := he b hb
    simp [tag, rotor, coeff_one_add_X_pow, Nat.choose_eq_zero_of_lt less] at eq
  · exact eq
  · have eq := he a ha
    simp [tag, rotor, coeff_one_add_X_pow, Nat.choose_eq_zero_of_lt more] at eq

theorem agreement [Fact p.Prime] (m n k : ℕ) :
    agree (p ^ k) (tag p m) (tag p n) ↔ m ≡ n [MOD p ^ k] := by
  have hp : 0 < p ^ k := pow_pos (Fact.out : Nat.Prime p).pos _
  have left := (agree_iff _ _).mp (reduce p m k)
  have right := (agree_iff _ _).mp (reduce p n k)
  constructor
  · intro h
    apply separate k (Nat.mod_lt m hp) (Nat.mod_lt n hp)
    rw [agree_iff]
    intro j hj
    rw [← left j hj, ← right j hj, (agree_iff _ _).mp h j hj]
  · intro eq
    rw [agree_iff]
    intro j hj
    rw [left j hj, right j hj, show m % p ^ k = n % p ^ k from eq]

theorem mark [Fact p.Prime] (m k : ℕ) :
    agree (p ^ (k + 1)) (tag p m) (tag p p) ↔ marked p k m := by
  rw [agreement]
  constructor
  · intro same
    have unit := same.of_dvd (dvd_pow_self p (Nat.succ_ne_zero k))
    exact ⟨(unit.dvd_iff (dvd_refl p)).mpr (dvd_refl p), Or.inr same⟩
  · rintro ⟨hd,hu|he⟩
    · exact (hu hd).elim
    · exact he

/-- The price is a sum of orders observed on one rooted input.
The second observation uses the same root and the same marking. -/
def digits (p K : ℕ) (v : (ZMod p)[X]) : ℕ := by
  classical
  exact ∑ j ∈ range K, if agree (p ^ (j + 1)) v (tag p p) then 1 else 0

theorem single [Fact p.Prime] (m K : ℕ) : digits p K (tag p m) = markedDepth p K m := by
  classical
  unfold digits markedDepth
  simp only [mark]

def listenPair (p K : ℕ) (v : (ZMod p)[X]) : ℕ :=
  digits p K v + digits p K (v * rotor (ZMod p) ^ 2)

theorem two_digits [Fact p.Prime] (m K : ℕ) :
    listenPair p K (tag p m) = twinDepth p K m := by
  rw [listenPair, ← translate, single, single, twinDepth]

theorem price_from_one [Fact p.Prime] {V W : Type*} [AddCommMonoid W]
    (F : Core.ChartWalk.Frame V W p) (δ : ℕ) (law : ∀ a n, F.price a n = stepCost p δ a n)
    {m : ℕ} (above : p < m) (k : ℕ) :
    Core.WalkHarmonic.cap p (k + 1)
      (Core.ChartWalk.total F (Core.ChartWalk.tick ((m : ℤ) - p)) - Core.ChartPulse.baseline F) =
        listenPair p (k + 1) (tag p m) := by
  rw [Core.WalkHarmonic.raw_price F δ law above, Nat.add_sub_cancel_left, two_digits,
    Core.WalkHarmonic.cap_raw above _ (Nat.succ_pos k)]

/-- Keep the signed degree before reducing a coefficient modulo p.
At a self-factor use the separate mark readout. -/
def degreeAt (p : ℕ) (v : ℤ[X]) : ℤ := (v - rotor ℤ ^ p).coeff 1

theorem degreeAt_rotor (p m : ℕ) :
    degreeAt p (rotor ℤ ^ m) = (m : ℤ) - p := by
  simp [degreeAt, rotor, coeff_one_add_X_pow]

def inputTick (p : ℕ) (v : ℤ[X]) : Finset Core.ChartWalk.Cell :=
  {⟨0, degreeAt p v⟩, ⟨1, degreeAt p (v * rotor ℤ ^ 2)⟩}

theorem input_tick (p m : ℕ) :
    inputTick p (rotor ℤ ^ m) = Core.ChartWalk.tick ((m : ℤ) - p) := by
  rw [inputTick, ← pow_add, degreeAt_rotor, degreeAt_rotor,
    show ((↑(m + 2) : ℤ) - p) = (m : ℤ) - p + 2 by push_cast; ring]
  rfl

theorem change_ring (p m : ℕ) :
    ((rotor ℤ ^ m).map (Int.castRingHom (ZMod p))) = tag p m := by
  simp [rotor, tag]

/-- The filtered response and the marked readout take *the same*
integral polynomial. The exponent m is only used to certify the domain. -/
theorem common_input [Fact p.Prime] {V W : Type*} [AddCommMonoid W]
    (F : Core.ChartWalk.Frame V W p) (δ : ℕ) (law : ∀ a n, F.price a n = stepCost p δ a n)
    {v : ℤ[X]} {m : ℕ} (one : v = rotor ℤ ^ m) (above : p < m) (k : ℕ) :
    Core.WalkHarmonic.cap p (k + 1)
      (Core.ChartWalk.total F (inputTick p v) - Core.ChartPulse.baseline F) =
        listenPair p (k + 1) (v.map (Int.castRingHom (ZMod p))) := by
  rw [one, input_tick, change_ring]
  exact price_from_one F δ law above k

end
end Core.RootRing
