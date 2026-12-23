import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Sqrt
import Mathlib.Tactic.Ring
import Mathlib.Data.Nat.ModEq
import Mathlib.FieldTheory.Finite.Basic

/-!
# Prime-power subdivision with self-factor exceptions

The natural-line sweep uses one residue test per prime. The second index here
is the precision of a p-adic congruence. A flank divisible by p is provisionally
retained if it is congruent to p itself at the current precision. Increasing
precision distinguishes that singleton from every other multiple of p.
-/

namespace Core.PrimePowerSubdivision

/-- `k = 0` corresponds to modulus `p`; subsequent depths add p-adic digits. -/
def localFlank (p k m : ℕ) : Prop :=
  ¬ p ∣ m ∨ m ≡ p [MOD p ^ (k + 1)]

def localTwin (p k q : ℕ) : Prop :=
  localFlank p k q ∧ localFlank p k (q - 2)

/-- A finite rectangle in the prime-cutoff and precision directions. -/
def rectangleOpen (T k q : ℕ) : Prop :=
  ∀ p : ℕ, Nat.Prime p → p ≤ T → localTwin p k q

theorem localFlank_mono {p k l m : ℕ} (hkl : k ≤ l) :
    localFlank p l m → localFlank p k m := by
  rintro (h | h)
  · exact Or.inl h
  · exact Or.inr (h.of_dvd (pow_dvd_pow p (by omega : k + 1 ≤ l + 1)))

theorem rectangleOpen_mono {T U k l q : ℕ} (hTU : T ≤ U) (hkl : k ≤ l) :
    rectangleOpen U l q → rectangleOpen T k q := by
  intro h p hp hle
  obtain ⟨hhi, hlo⟩ := h p hp (hle.trans hTU)
  exact ⟨localFlank_mono hkl hhi, localFlank_mono hkl hlo⟩

/-- Once the modulus exceeds both values, the exceptional branch is exact. -/
theorem localFlank_iff_of_lt {p k m : ℕ} (hp : p < p ^ (k + 1))
    (hm : m < p ^ (k + 1)) :
    localFlank p k m ↔ ¬ p ∣ m ∨ m = p := by
  simp [localFlank, Nat.ModEq, Nat.mod_eq_of_lt hp, Nat.mod_eq_of_lt hm]

theorem localFlank_all_depths_iff {p m : ℕ} (hp : 2 ≤ p) :
    (∀ k : ℕ, localFlank p k m) ↔ ¬ p ∣ m ∨ m = p := by
  constructor
  · intro h
    let k := max m p
    have hpow : k + 1 < p ^ (k + 1) := Nat.lt_pow_self (by omega)
    have hm : m < p ^ (k + 1) := lt_trans (by dsimp [k]; omega) hpow
    have hp' : p < p ^ (k + 1) := lt_trans (by dsimp [k]; omega) hpow
    exact (localFlank_iff_of_lt hp' hm).mp (h k)
  · rintro (h | rfl) k
    · exact Or.inl h
    · exact Or.inr (Nat.ModEq.refl _)

theorem localFlank_of_prime {p k m : ℕ} (hp : Nat.Prime p) (hm : Nat.Prime m) :
    localFlank p k m := by
  by_cases h : p ∣ m
  · have heq := (Nat.dvd_prime_two_le hm hp.two_le).mp h
    subst m
    exact Or.inr (Nat.ModEq.refl p)
  · exact Or.inl h

theorem rectangleOpen_of_twin {T k q : ℕ}
    (hlo : Nat.Prime (q - 2)) (hhi : Nat.Prime q) : rectangleOpen T k q := by
  intro p hp _
  exact ⟨localFlank_of_prime hp hhi, localFlank_of_prime hp hlo⟩

private theorem prime_of_localFlanks {m T k : ℕ} (hm : 2 ≤ m)
    (hT : m.sqrt ≤ T) (hprec : m < 2 ^ (k + 1))
    (h : ∀ p : ℕ, Nat.Prime p → p ≤ T → localFlank p k m) : Nat.Prime m := by
  refine Nat.prime_def_le_sqrt.mpr ⟨hm, ?_⟩
  intro t ht hts htd
  obtain ⟨p, hp, hpt⟩ := Nat.exists_prime_and_dvd (by omega : t ≠ 1)
  have hple : p ≤ t := Nat.le_of_dvd (by omega) hpt
  have hpd : p ∣ m := hpt.trans htd
  have hpm : p < m := lt_of_le_of_lt (hple.trans hts) (Nat.sqrt_lt_self hm)
  have hmod : m < p ^ (k + 1) := lt_of_lt_of_le hprec (Nat.pow_le_pow_left hp.two_le _)
  have hlocal := h p hp (hple.trans (hts.trans hT))
  rcases (localFlank_iff_of_lt (hpm.trans hmod) hmod).mp hlocal with hnot | heq
  · exact hnot hpd
  · omega

/-- At any height whose factor cutoff reaches the square root and whose
precision exceeds the height, the rectangle gives exact twin primality. -/
theorem rectangleOpen_iff_twin_of_height {T k q : ℕ} (hq : 5 ≤ q)
    (hT : q.sqrt ≤ T) (hprec : q < 2 ^ (k + 1)) :
    rectangleOpen T k q ↔ Nat.Prime (q - 2) ∧ Nat.Prime q := by
  constructor
  · intro h
    refine ⟨prime_of_localFlanks (T := T) (by omega) ?_ (lt_of_le_of_lt (Nat.sub_le q 2) hprec) ?_,
      prime_of_localFlanks (by omega) hT hprec ?_⟩
    · exact (Nat.sqrt_le_sqrt (Nat.sub_le q 2)).trans hT
    · intro p hp hle
      exact (h p hp hle).2
    · intro p hp hle
      exact (h p hp hle).1
  · rintro ⟨hlo, hhi⟩
    exact rectangleOpen_of_twin hlo hhi

/-- The ordinary strict natural-line character, stated directly as divisibility
tests so this contribution does not require the earlier fork's ostinato implementation. -/
def strictOpen (T q : ℕ) : Prop :=
  ∀ t : ℕ, 2 ≤ t → t ≤ T → ¬ t ∣ q ∧ ¬ t ∣ (q - 2)

theorem strictOpen_iff_prime_tests (T q : ℕ) :
    strictOpen T q ↔ ∀ p : ℕ, Nat.Prime p → p ≤ T → ¬ p ∣ q ∧ ¬ p ∣ (q - 2) := by
  constructor
  · intro h p hp hle
    exact h p hp.two_le hle
  · intro h t ht hle
    obtain ⟨p, hp, hpt⟩ := Nat.exists_prime_and_dvd (by omega : t ≠ 1)
    have hple : p ≤ t := Nat.le_of_dvd (by omega) hpt
    obtain ⟨hhi, hlo⟩ := h p hp (hple.trans hle)
    exact ⟨fun hd => hhi (hpt.trans hd), fun hd => hlo (hpt.trans hd)⟩

/-- The ordinary square-root character detects primality of the two flanks. -/
theorem strictOpen_sqrt_iff_twin {q : ℕ} (hq : 5 ≤ q) :
    strictOpen q.sqrt q ↔ Nat.Prime (q - 2) ∧ Nat.Prime q := by
  have hslt : q.sqrt < q - 2 := by
    apply Nat.sqrt_lt.mpr
    have hmul : 2 * (q - 2) < (q - 2) * (q - 2) :=
      Nat.mul_lt_mul_of_pos_right (by omega) (by omega)
    omega
  constructor
  · intro h
    refine ⟨Nat.prime_def_le_sqrt.mpr ⟨by omega, ?_⟩,
      Nat.prime_def_le_sqrt.mpr ⟨by omega, ?_⟩⟩
    · intro t ht hle
      exact (h t ht (hle.trans (Nat.sqrt_le_sqrt (Nat.sub_le q 2)))).2
    · intro t ht hle
      exact (h t ht hle).1
  · rintro ⟨hlo, hhi⟩ t ht hle
    constructor
    · intro hd
      have heq := (Nat.dvd_prime_two_le hhi ht).mp hd
      omega
    · intro hd
      have heq := (Nat.dvd_prime_two_le hlo ht).mp hd
      omega

/-- The refined diagonal agrees with the ordinary natural-line observation. -/
theorem rectangleOpen_sqrt_iff_strictOpen {k q : ℕ} (hq : 5 ≤ q)
    (hprec : q < 2 ^ (k + 1)) :
    rectangleOpen q.sqrt k q ↔ strictOpen q.sqrt q := by
  rw [rectangleOpen_iff_twin_of_height hq le_rfl hprec, strictOpen_sqrt_iff_twin hq]

/-- A fixed natural candidate survives every prime and precision precisely
when both its flanks are prime. This is an observation theorem at one q. -/
theorem all_rectangles_iff_twin {q : ℕ} (hq : 5 ≤ q) :
    (∀ T k : ℕ, rectangleOpen T k q) ↔ Nat.Prime (q - 2) ∧ Nat.Prime q := by
  constructor
  · intro h
    apply (rectangleOpen_iff_twin_of_height hq (le_refl q.sqrt) ?_).mp (h q.sqrt q)
    exact lt_trans (Nat.lt_succ_self q) (Nat.lt_pow_self (by decide))
  · rintro ⟨hlo, hhi⟩ T k
    exact rectangleOpen_of_twin hlo hhi

/-- The two marked points are `c - 1` and `c + 1`. At prime p, use c = p + 1. -/
def centeredPower (c : ℤ) (n : ℕ) (x : ℤ) : ℤ :=
  c + (x - c) ^ n

theorem centeredPower_comp (c x : ℤ) (m n : ℕ) :
    centeredPower c m (centeredPower c n x) = centeredPower c (n * m) x := by
  unfold centeredPower
  rw [add_sub_cancel_left, pow_mul]

theorem centeredPower_comm (c x : ℤ) (m n : ℕ) :
    centeredPower c m (centeredPower c n x) = centeredPower c n (centeredPower c m x) := by
  rw [centeredPower_comp, centeredPower_comp, Nat.mul_comm]

theorem centeredPower_upper (c : ℤ) (n : ℕ) :
    centeredPower c n (c + 1) = c + 1 := by
  simp [centeredPower]

theorem centeredPower_lower (c : ℤ) {n : ℕ} (hn : Odd n) :
    centeredPower c n (c - 1) = c - 1 := by
  rw [centeredPower, show c - 1 - c = -1 by ring, hn.neg_one_pow]
  ring

/-- At a prime, the centered power has the required Frobenius reduction. -/
theorem centeredPower_mod_prime (c x : ℤ) {p : ℕ} (hp : Nat.Prime p) :
    centeredPower c p x ≡ x [ZMOD p] := by
  have h := (Int.ModEq.pow_prime_eq_self hp (x - c)).add_left c
  simpa [centeredPower] using h

theorem centeredPower_congr {c x y d : ℤ} (n : ℕ) (h : x ≡ y [ZMOD d]) :
    centeredPower c n x ≡ centeredPower c n y [ZMOD d] := by
  exact ((h.sub (Int.ModEq.refl c)).pow n).add_left c

/-- At odd p the local Frobenius lift preserves every exceptional cylinder,
at all precisions, because it fixes the two marked points. -/
theorem centeredPower_exception_cylinders {p : ℕ} (hp : Nat.Prime p) (h2 : p ≠ 2)
    {x d : ℤ} (h : x ≡ p [ZMOD d] ∨ x ≡ (p : ℤ) + 2 [ZMOD d]) :
    centeredPower ((p : ℤ) + 1) p x ≡ p [ZMOD d] ∨
      centeredPower ((p : ℤ) + 1) p x ≡ (p : ℤ) + 2 [ZMOD d] := by
  rcases h with hlo | hhi
  · left
    have hfix : centeredPower ((p : ℤ) + 1) p p = p := by
      simpa using centeredPower_lower ((p : ℤ) + 1) (hp.odd_of_ne_two h2)
    simpa [hfix] using centeredPower_congr (c := (p : ℤ) + 1) p hlo
  · right
    have hfix : centeredPower ((p : ℤ) + 1) p ((p : ℤ) + 2) = (p : ℤ) + 2 := by
      rw [show (p : ℤ) + 2 = ((p : ℤ) + 1) + 1 by ring, centeredPower_upper]
    simpa [hfix] using centeredPower_congr (c := (p : ℤ) + 1) p hhi

end Core.PrimePowerSubdivision
