import Core.CommonClock
import Core.JetAngle
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Data.Nat.Log

/-!
# From one ring value through local price harmonics to one angular response

No primality oracle for the observed sites enters the instrument.
All primes used to set up the clocks are below the starting index.
One energy reading per odd root and a binary tangent give a single
outgoing pulse. The jet contraction supplies lag two. Only the
verification of the detector interprets the outcome on natural sites.
-/

namespace Core.PhaseJet

open Core.OffsetJet Core.JetAngle Core.WalkHarmonic Core.RootRing Core.DualChild
open Core.PrimePowerSubdivision Core.DualArc Polynomial Finset

noncomputable section

def probe (p : ℕ) := Complex.exp (2 * Real.pi * Complex.I / ↑(p ^ (1 + 1) : ℕ))

/-- Subdivision tests on a single ring input. -/
def depthWave (p : ℕ) (v : ℤ[X]) (i : ℕ) : ℕ :=
  listenPair p 2 ((v * rotor ℤ ^ i).map (Int.castRingHom (ZMod p)))

def amplitude (p : ℕ) (v : ℤ[X]) : ℂ :=
  tone (probe p) (p ^ (1 + 1)) (depthWave p v) 0

def advance (v : ℤ[X]) (d : ℕ) := v * rotor ℤ ^ d

/-- Periodicity is internal to the local ring. The observation can be
fed any polynomial, even one that does not encode an integer time. -/
theorem local_cycle (p : ℕ) [Fact p.Prime] (v : ℤ[X]) (n : ℕ) :
    depthWave p v (n + p ^ (1 + 1)) = depthWave p v n := by
  have stable (w : (ZMod p)[X]) :
      digits p 2 (w * tag p (n + p ^ (1 + 1))) = digits p 2 (w * tag p n) := by
    classical
    unfold digits
    refine sum_congr rfl fun j hj ↦ ?_
    have le : j + 1 ≤ 1 + 1 := mem_range.mp hj
    have bridge : (X : (ZMod p)[X]) ^ (p ^ (j + 1)) ∣
        w * tag p (n + p ^ (1 + 1)) - w * tag p n := by
      rw [← mul_sub, refine, add_sub_cancel_left, ← mul_assoc]
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (pow_dvd_pow _ (pow_le_pow_right₀
        (Fact.out : Nat.Prime p).one_le le)) _) _
    have same : Core.JetTransport.agree (p ^ (j + 1)) (w * tag p (n + p ^ (1 + 1))) (tag p p) ↔
        Core.JetTransport.agree (p ^ (j + 1)) (w * tag p n) (tag p p) := by
      unfold Core.JetTransport.agree
      rw [← dvd_add_right (c := w * tag p n - tag p p) bridge, sub_add_sub_cancel]
    simp only [same]
  unfold depthWave listenPair
  simp only [Polynomial.map_mul, change_ring]
  rw [mul_right_comm _ (tag p (n + _)), mul_right_comm _ (tag p n), stable, stable]

theorem amplitude_shift {p : ℕ} [Fact p.Prime] (v : ℤ[X]) (d : ℕ) :
    probe p ^ d * amplitude p (advance v d) = amplitude p v := by
  have pp := (Fact.out : Nat.Prime p).pos
  have hz : IsPrimitiveRoot (probe p) (p ^ (1 + 1)) :=
    Complex.isPrimitiveRoot_exp _ (by positivity)
  have eq : amplitude p (advance v d) = tone (probe p) (p ^ (1 + 1)) (depthWave p v) (0 + d) := by
    unfold amplitude tone
    refine sum_congr rfl fun i _ ↦ ?_
    rw [depthWave, depthWave, advance, zero_add, zero_add, mul_assoc, pow_add]
  rw [eq, rotate hz.pow_eq_one (local_cycle p v)]
  rfl

theorem amplitude_origin {p s : ℕ} [Fact p.Prime] (above : p < s) :
    probe p ^ (s - p + 2) * amplitude p (rotor ℤ ^ s) = probe p ^ 2 + 1 := by
  have hp := (Fact.out : Nat.Prime p).pos
  have root : IsPrimitiveRoot (probe p) (p ^ (1 + 1)) :=
    Complex.isPrimitiveRoot_exp _ (by positivity)
  have eq : amplitude p (rotor ℤ ^ s) =
      tone (probe p) (p ^ (1 + 1)) (twinDepth p 2) (p + (s - p)) := by
    unfold amplitude tone
    refine sum_congr rfl fun i _ ↦ ?_
    rw [depthWave, ← pow_add, change_ring, two_digits, Nat.add_sub_of_le above.le, zero_add]
  rw [eq, two_rows root]

/-- Restrict one observed tone to the character of conductor p.
Compare with the same oscillator rotated by the forward offset.
A missing reference is silent. In particular the value of field
division at a zero denominator may never create an apparent opening. -/
def clear (p : ℕ) (v : ℤ[X]) (t : ℕ) : Prop :=
  amplitude p v ≠ 0 ∧
    phase (probe p) (amplitude p v) p 1 t ≠ (probe p ^ (p ^ 1)) ^ 2

theorem clear_iff {s p : ℕ} (hp : p.Prime) (odd : p ≠ 2) (above : p < s) (t : ℕ) :
    clear p (rotor ℤ ^ s) t ↔ ¬ p ∣ s + t := by
  haveI : Fact p.Prime := ⟨hp⟩
  have root : IsPrimitiveRoot (probe p) (p ^ (1 + 1)) :=
    Complex.isPrimitiveRoot_exp _ (by have := hp.pos; positivity)
  have big : 4 < p ^ (1 + 1) := by
    have h3 : 3 ≤ p := by have := hp.two_le; omega
    exact lt_of_lt_of_le (by decide : 4 < 3 ^ (1 + 1)) (Nat.pow_le_pow_left h3 _)
  have live := visible_above_four root big
  have nz := root.ne_zero (by have := hp.pos; positivity)
  unfold clear
  have active := right_ne_zero_of_mul ((amplitude_origin above).trans_ne live)
  rw [and_iff_right active, phase_eq root above live (amplitude_origin above), pow_add, ne_eq,
    mul_eq_right₀ (pow_ne_zero _ (pow_ne_zero _ nz)), ← pow_mul,
    root.pow_eq_one_iff_dvd, pow_succ p 1, mul_dvd_mul_iff_left (by have := hp.pos; positivity)]

def binary (v : ℤ[X]) (t : ℕ) : Bit :=
  (direction (rotor Bit) ((v * rotor ℤ ^ t).map (Int.castRingHom Bit))).coeff 0

theorem binary_read (s t : ℕ) :
    binary (rotor ℤ ^ s) t = ((s + t : ℕ) : Bit) := by
  rw [binary, ← pow_add, change_ring, tag, direction, derivative_pow]
  simp [rotor, derivative_add, coeff_mul, coeff_one_add_X_pow]

def entry (T : ℕ) (v : ℤ[X]) (t : ℕ) : Prop :=
  binary v t ≠ 0 ∧ ∀ p, Nat.Prime p → p ≤ T → p ≠ 2 → clear p v t

theorem lag_one_input (T : ℕ) (v : ℤ[X]) (t : ℕ) :
    entry T (advance v 2) t ↔ entry T v (t + 2) := by
  have left : binary (advance v 2) t = binary v (t + 2) := by
    unfold binary advance
    rw [pow_add, mul_assoc, mul_comm (rotor ℤ ^ 2)]
  have right (p : ℕ) (hp : p.Prime) : clear p (advance v 2) t ↔ clear p v (t + 2) := by
    haveI : Fact p.Prime := ⟨hp⟩
    have pp := hp.pos
    have root : IsPrimitiveRoot (probe p) (p ^ (1 + 1)) :=
      Complex.isPrimitiveRoot_exp _ (by positivity)
    have live := root.ne_zero (by positivity)
    have eq : amplitude p (advance v 2) = amplitude p v / probe p ^ 2 := by
      rw [eq_div_iff (pow_ne_zero _ live), mul_comm, amplitude_shift]
    unfold clear phase
    rw [eq, ne_eq, div_eq_zero_iff, or_iff_left (pow_ne_zero _ live), div_div_eq_mul_div, pow_add]
    ring_nf
  unfold entry
  rw [left]
  refine and_congr Iff.rfl (forall_congr' fun p ↦ forall_congr' fun hp ↦ ?_)
  simp only [right p hp]

def emit (T : ℕ) (v : ℤ[X]) (t : ℕ) : Bit := by
  classical
  exact if 2 ≤ t ∧ entry T v t then 1 else 0

theorem open_iff {s T : ℕ} (past : T < s) (two : 2 ≤ T) (t : ℕ) :
    entry T (rotor ℤ ^ s) t ↔ ∀ p, Nat.Prime p → p ≤ T → ¬ p ∣ s + t := by
  unfold entry
  rw [binary_read, ne_eq, ZMod.natCast_eq_zero_iff]
  constructor
  · rintro ⟨odd,rest⟩ p hp cutoff
    by_cases b : p = 2
    · exact b.symm ▸ odd
    · exact (clear_iff hp b (cutoff.trans_lt past) t).mp (rest p hp cutoff b)
  · intro h
    exact ⟨h 2 Nat.prime_two two, fun p hp ht odd ↦
      (clear_iff hp odd (ht.trans_lt past) t).mpr (h p hp ht)⟩

def event (s T k : ℕ) : Tape :=
  response (emit T (rotor ℤ ^ s)) k

theorem ray {s T k : ℕ} (past : T < s) (two : 2 ≤ T) (pos : 0 < k)
    (high : (s + 2 ^ k).sqrt ≤ T) (m : ℕ) :
    (listen (emit T (rotor ℤ ^ s)) k).coeff m ≠ 0 ↔
      2 ≤ m ∧ m + 2 < 2 ^ k ∧ Nat.Prime (s + m) ∧ Nat.Prime (s + m + 2) := by
  have gate (a : ℕ) : emit T (rotor ℤ ^ s) a ≠ 0 ↔ 2 ≤ a ∧ entry T (rotor ℤ ^ s) a := by
    classical
    simp [emit]
  have dark (a : ℕ) (h : a < 2) : emit T (rotor ℤ ^ s) a = 0 := by
    classical
    simp [emit, not_le.mpr h]
  rw [digit _ (dark 0 (by decide)) (dark 1 (by decide)) pos]
  by_cases small : m + 2 < 2 ^ k
  · have sq := Nat.sqrt_le_sqrt (by omega : s + m + 2 ≤ s + 2 ^ k)
    have pair : ((∀ p, Nat.Prime p → p ≤ T → ¬ p ∣ s + m) ∧
        ∀ p, Nat.Prime p → p ≤ T → ¬ p ∣ s + m + 2) ↔
        Nat.Prime (s + m) ∧ Nat.Prime (s + m + 2) := by
      let L := s + m + 2
      have room : L < 2 ^ (L + 1) := lt_trans (Nat.lt_succ_self L)
        (Nat.lt_pow_self (by decide))
      have cmp (j : ℕ) (low : s ≤ j) (hi : j ≤ L) :
          (∀ p, Nat.Prime p → p ≤ T → ¬ p ∣ j) ↔ Core.DualArc.channel T L j := by
        unfold Core.DualArc.channel
        apply forall_congr' fun p ↦ forall_congr' fun hp ↦ forall_congr' fun ht ↦ ?_
        have hp : Nat.Prime p := hp
        have ht : p ≤ T := ht
        have full := (lt_of_le_of_lt hi room).trans_le (Nat.pow_le_pow_left hp.two_le _)
        rw [localFlank_iff_of_lt (by omega) full, or_iff_left (by omega)]
      have canon := rectangleOpen_iff_twin_of_height (T := T) (k := L)
        (by omega : 5 ≤ s + m + 2) (sq.trans high) room
      rw [Nat.add_sub_cancel, ← Core.DualArc.channel_pair] at canon
      rw [cmp (s + m) (by omega) (by unfold L; omega), cmp (s + m + 2) (by omega) le_rfl]
      exact canon
    rw [if_pos small, mul_ne_zero_iff, gate, gate, open_iff past two, open_iff past two,
      ← Nat.add_assoc, ← pair]
    simp only [small, show 2 ≤ m + 2 by omega, true_and, and_assoc]
  · simp [small]

/-- The only condition in the tail test is non-vanishing of one
coefficient of one dual observation. Its two levels are allowed
to depend on the tail. -/
theorem angular_test {s T k : ℕ} (past : T < s) (two : 2 ≤ T) (pos : 0 < k)
    (high : (s + 2 ^ k).sqrt ≤ T) :
    (∃ j : ℕ, 1 < j ∧ (event s T k).coeff j ≠ 0) ↔
      ∃ m : ℕ, 2 ≤ m ∧ m + 2 < 2 ^ k ∧ Nat.Prime (s + m) ∧ Nat.Prime (s + m + 2) := by
  have lower (a : Tape) : (∃ j : ℕ, 1 < j ∧ a.coeff j ≠ 0) ↔ 1 < a.natDegree := by
    rw [← not_le, natDegree_le_iff_coeff_eq_zero]
    push Not
    rfl
  rw [event, lower, same_order, ← lower]
  simp only [ray past two pos high]
  exact exists_congr fun m ↦ by
    have h : 1 < m ↔ 2 ≤ m := by omega
    rw [h, ← and_assoc, and_self]

def packet (d : ℕ) : Tape :=
  event (2 ^ d) (Nat.sqrt (3 * 2 ^ d)) (d + 1)

theorem packet_iff {d : ℕ} (start : 2 ≤ d) :
    (∃ j : ℕ, 1 < j ∧ (packet d).coeff j ≠ 0) ↔
    ∃ n : ℕ, 2 ^ d + 2 ≤ n ∧ n + 2 < 3 * 2 ^ d ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  have width : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) start
  have widthEq : 2 ^ d + 2 ^ (d + 1) = 3 * 2 ^ d := by rw [pow_succ]; ring
  have past : (3 * 2 ^ d).sqrt < 2 ^ d := Nat.sqrt_lt.mpr
    (Nat.mul_lt_mul_of_pos_right (by omega) (by positivity))
  have two : 2 ≤ (3 * 2 ^ d).sqrt := Nat.le_sqrt.mpr (by omega)
  rw [packet, angular_test past two (by omega) (by rw [widthEq])]
  constructor
  · rintro ⟨m, guard, room, live⟩
    exact ⟨2 ^ d + m, by omega, by omega, live⟩
  · rintro ⟨n, guard, room, live⟩
    obtain ⟨m, eq⟩ := Nat.exists_eq_add_of_le (show 2 ^ d ≤ n by omega)
    subst n
    exact ⟨m, by omega, by omega, live⟩

theorem one_later_packet :
    (∀ B : ℕ, ∃ d j : ℕ, B < d ∧ 1 < j ∧ (packet d).coeff j ≠ 0) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · intro future B
    obtain ⟨d, j, late, live⟩ := future (B + 2)
    obtain ⟨n, lo, _, hit⟩ := (packet_iff (by omega : 2 ≤ d)).mp ⟨j, live⟩
    have : d < 2 ^ d := Nat.lt_pow_self (by decide)
    exact ⟨n, by omega, hit⟩
  · intro future B
    obtain ⟨n, bound, hit⟩ := future (2 ^ (B + 2) + 2)
    let d := Nat.log 2 (n - 2)
    have start : 0 < 2 ^ (B + 2) := by positivity
    have lo : 2 ^ d ≤ n - 2 := Nat.pow_log_le_self _ (by omega)
    have hi : n - 2 < 2 ^ (d + 1) := Nat.lt_pow_succ_log_self (by decide) _
    have late : B + 2 ≤ d := by
      by_contra! bad
      have := Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : d + 1 ≤ B + 2)
      omega
    have wide : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : 2 ≤ d)
    rw [pow_succ] at hi
    obtain ⟨j, awake⟩ := (packet_iff (by omega : 2 ≤ d)).mpr ⟨n, by omega, by omega, hit⟩
    exact ⟨d, j, by omega, awake⟩

end
end Core.PhaseJet
