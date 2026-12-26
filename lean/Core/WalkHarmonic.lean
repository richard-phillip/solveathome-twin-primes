import Core.ChartPulse
import Mathlib.RingTheory.RootsOfUnity.PrimitiveRoots

/-!
# Recover the clock phase from the price increments

Measure one primitive harmonic over a single full cycle, with a fixed
depth cap. Lower digits and both constant charges disappear. Advancing
the starting site multiplies the harmonic by the inverse character.
-/

namespace Core.WalkHarmonic

open Finset Core.PrimePowerSubdivision Core.ChartWalk Core.DualOffset

noncomputable section

variable {R : Type*} [Field R] {z : R} {p K M : ℕ}

def tone (z : R) (M : ℕ) (f : ℕ → ℕ) (s : ℕ) : R :=
  ∑ t ∈ range M, (f (s + t) : R) * z ^ t

theorem turn (root : z ^ M = 1) {f : ℕ → ℕ}
    (period : ∀ s, f (s + M) = f s) (s : ℕ) :
    z * tone z M f (s + 1) = tone z M f s := by
  let g : ℕ → R := fun t ↦ (f (s + t) : R) * z ^ t
  have wrap : g M = g 0 := by simp [g, root, period]
  have h : (∑ t ∈ range M, g (t + 1)) = ∑ t ∈ range M, g t := by
    apply add_right_cancel (b := g 0)
    rw [← sum_range_succ', sum_range_succ, wrap]
  unfold tone
  rw [mul_sum]
  refine Eq.trans (sum_congr rfl ?_) h
  intro t _
  simp only [g, pow_succ, Nat.add_right_comm s 1 t, add_assoc]
  ring

theorem rotate (root : z ^ M = 1) {f : ℕ → ℕ}
    (period : ∀ s, f (s + M) = f s) (s n : ℕ) :
    z ^ n * tone z M f (s + n) = tone z M f s := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, mul_assoc, ← add_assoc, turn root period, ih]

theorem depth_period (p K n : ℕ) {L : ℕ} (le : K ≤ L) :
    markedDepth p K (n + p ^ L) = markedDepth p K n := by
  classical
  apply sum_congr rfl
  intro i hi
  have h : n + p ^ L ≡ n [MOD p ^ (i + 1)] := by
    have hp : p ^ (i + 1) ∣ p ^ L := pow_dvd_pow p (Nat.le_trans (mem_range.mp hi) le)
    simpa using (Nat.ModEq.refl n).add (Nat.modEq_zero_iff_dvd.mpr hp)
  have first := h.of_dvd (dvd_pow_self p (Nat.succ_ne_zero i))
  have eq : marked p i (n + p ^ L) ↔ marked p i n := by
    unfold Nat.ModEq at first h
    simp only [marked, localFlank, ← Nat.modEq_zero_iff_dvd, Nat.ModEq, first, h]
  simp only [eq]

theorem seed [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1))) :
    tone z (p ^ (K + 1)) (markedDepth p (K + 1)) p = 1 := by
  classical
  have hp := (Fact.out : Nat.Prime p).one_lt
  have vanish : tone z (p ^ (K + 1)) (markedDepth p K) p = 0 := by
    have eq := rotate hz.pow_eq_one (fun s ↦ depth_period p K s (Nat.le_succ K)) p (p ^ K)
    have back : tone z (p ^ (K + 1)) (markedDepth p K) (p + p ^ K) =
        tone z (p ^ (K + 1)) (markedDepth p K) p := by
      refine sum_congr rfl fun t _ ↦ ?_
      rw [Nat.add_right_comm p (p ^ K) t, depth_period p K _ le_rfl]
    rw [back] at eq
    have ne := hz.pow_ne_one_of_pos_of_lt (by positivity : p ^ K ≠ 0)
      (pow_lt_pow_right₀ hp (Nat.lt_succ_self K))
    exact (mul_eq_zero.mp (show (z ^ (p ^ K) - 1) *
      tone z (p ^ (K + 1)) (markedDepth p K) p = 0 by
        rw [sub_mul, eq, one_mul, sub_self])).resolve_left (sub_ne_zero.mpr ne)
  have last (t : ℕ) (ht : t < p ^ (K + 1)) : marked p K (p + t) ↔ t = 0 := by
    constructor
    · rintro ⟨hd,hu|he⟩
      · exact (hu hd).elim
      · have div := Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_left_cancel'
          p (by simpa using he : p + t ≡ p + 0 [MOD p ^ (K + 1)]))
        exact Nat.eq_zero_of_dvd_of_lt div ht
    · rintro rfl
      exact ⟨by simp, Or.inr (Nat.ModEq.refl _)⟩
  have decomp (t : ℕ) (ht : t ∈ range (p ^ (K + 1))) :
      (markedDepth p (K + 1) (p + t) : R) * z ^ t =
        (markedDepth p K (p + t) : R) * z ^ t + if t = 0 then 1 else 0 := by
    unfold markedDepth
    rw [sum_range_succ, last t (mem_range.mp ht)]
    split <;> simp_all only [Nat.cast_add, Nat.cast_one, add_zero,
      add_mul, one_mul, pow_zero]
  unfold tone at *
  rw [sum_congr rfl decomp, sum_add_distrib, vanish]
  simp [show 0 < p ^ (K + 1) by positivity]

theorem one_row [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1))) (n : ℕ) :
    z ^ n * tone z (p ^ (K + 1)) (markedDepth p (K + 1)) (p + n) = 1 := by
  rw [rotate hz.pow_eq_one (fun s ↦ depth_period p (K + 1) s le_rfl), seed hz]

theorem two_rows [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1))) (n : ℕ) :
    z ^ (n + 2) * tone z (p ^ (K + 1)) (twinDepth p (K + 1)) (p + n) = z ^ 2 + 1 := by
  have add : tone z (p ^ (K + 1)) (twinDepth p (K + 1)) (p + n) =
      tone z (p ^ (K + 1)) (markedDepth p (K + 1)) (p + n) +
      tone z (p ^ (K + 1)) (markedDepth p (K + 1)) (p + (n + 2)) := by
    unfold tone twinDepth
    rw [← sum_add_distrib]
    refine sum_congr rfl fun t _ ↦ ?_
    rw [Nat.cast_add, add_mul, show p + n + t + 2 = p + (n + 2) + t by omega]
  rw [add, mul_add, one_row hz (n + 2), pow_add, mul_comm (z ^ n), mul_assoc, one_row hz n,
    mul_one]

theorem phase_unique [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1)))
    (visible : z ^ 2 + 1 ≠ 0) (a b : ℕ)
    (ha : a < p ^ (K + 1)) (hb : b < p ^ (K + 1)) :
    tone z (p ^ (K + 1)) (twinDepth p (K + 1)) (p + a) =
      tone z (p ^ (K + 1)) (twinDepth p (K + 1)) (p + b) ↔ a = b := by
  refine ⟨?_, fun h ↦ by rw [h]⟩
  intro eq
  have h := two_rows hz a
  rw [eq] at h
  have live := right_ne_zero_of_mul (h.trans_ne visible)
  have same := mul_right_cancel₀ live (h.trans (two_rows hz b).symm)
  rw [pow_add, pow_add] at same
  have hp := (Fact.out : Nat.Prime p).ne_zero
  exact hz.pow_inj ha hb (mul_right_cancel₀ (pow_ne_zero 2 (hz.ne_zero (pow_ne_zero _ hp))) same)

/-- Move a single signed harmonic back to the smaller input and
restrict it down the tower. The translation always uses the same z. -/
def phase (z E : R) (p K t : ℕ) : R :=
  (z ^ t * ((z ^ 2 + 1) / E)) ^ (p ^ K)

theorem phase_eq [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1)))
    {s : ℕ} (above : p < s)
    {E : R} (visible : z ^ 2 + 1 ≠ 0)
    (read : z ^ (s - p + 2) * E = z ^ 2 + 1) (t : ℕ) :
    phase z E p K t = (z ^ (p ^ K)) ^ (s + t + 2) := by
  have live := right_ne_zero_of_mul (read.trans_ne visible)
  unfold phase
  rw [← read, mul_div_cancel_right₀ _ live, ← pow_add, ← pow_mul, ← pow_mul]
  have high : p ^ K * (s + t + 2) = p ^ K * (t + (s - p + 2)) + p ^ (K + 1) := by
    rw [pow_succ, ← mul_add, show s + t + 2 = t + (s - p + 2) + p by omega]
  rw [high, pow_add, hz.pow_eq_one, mul_one, Nat.mul_comm]

def lit (z E : R) (p K t : ℕ) : Prop :=
  phase z E p K t ≠ 1 ∧ phase z E p K t ≠ (z ^ (p ^ K)) ^ 2

theorem lit_iff [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1)))
    {s : ℕ} (above : p < s)
    {E : R} (visible : z ^ 2 + 1 ≠ 0)
    (read : z ^ (s - p + 2) * E = z ^ 2 + 1) (t : ℕ) :
    lit z E p K t ↔ ¬ p ∣ s + t ∧ ¬ p ∣ s + t + 2 := by
  have h (a : ℕ) : (z ^ (p ^ K)) ^ a = 1 ↔ p ∣ a := by
    have pp := (Fact.out : Nat.Prime p).pos
    rw [← pow_mul, hz.pow_eq_one_iff_dvd, pow_succ, mul_dvd_mul_iff_left (by positivity)]
  unfold lit
  rw [phase_eq hz above visible read, ne_eq, h, pow_add]
  have hh : (z ^ (p ^ K)) ^ 2 ≠ 0 := by
    have hp := (Fact.out : Nat.Prime p).ne_zero
    exact pow_ne_zero _ (pow_ne_zero _ (hz.ne_zero (pow_ne_zero _ hp)))
  rw [and_comm, ne_eq, mul_eq_right₀ hh, h]

theorem visible_above_four (hz : IsPrimitiveRoot z M) (big : 4 < M) :
    z ^ 2 + 1 ≠ 0 := by
  intro h
  have sq := eq_neg_of_add_eq_zero_left h
  exact hz.pow_ne_one_of_pos_of_lt (by decide : 4 ≠ 0) big (by
    rw [show 4 = 2 * 2 by decide, pow_mul, sq, neg_one_sq])

theorem blind_four (hz : IsPrimitiveRoot z 4) : z ^ 2 + 1 = 0 := by
  have h : (z ^ 2 - 1) * (z ^ 2 + 1) = 0 := by
    rw [mul_comm, ← sq_sub_sq, ← pow_mul, show (2 : ℕ) * 2 = 4 by decide, hz.pow_eq_one, one_pow, sub_self]
  exact (mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr
    (hz.pow_ne_one_of_pos_of_lt (by decide : 2 ≠ 0) (by decide)))

/-- At 2 the rows share one digit when both arguments are even.
Above that level they cannot both retain a mark. -/
def cap (p k e : ℕ) : ℕ := min (if p = 2 then k + 1 else k) e

noncomputable def raw (p m : ℕ) : ℕ :=
  padicValInt p ((m : ℤ) - p) + padicValInt p ((↑(m + 2) : ℤ) - p)

theorem cap_raw [Fact p.Prime] {m : ℕ} (above : p < m) (k : ℕ) (pos : 0 < k) :
    cap p k (raw p m) = twinDepth p k m := by
  unfold cap raw twinDepth
  rw [depth_eq, depth_eq, if_neg (by omega : m ≠ p), if_neg (by omega : m + 2 ≠ p)]
  by_cases two : p = 2
  · subst p
    have digit (j : ℕ) (hj : 2 < j) (a : ℕ) :
        a < padicValInt 2 ((j : ℤ) - 2) ↔ marked 2 a j := by
      rw [marked_iff, Nat.cast_ofNat]
      omega
    have one (j : ℕ) (hj : 2 < j) :
        0 < padicValInt 2 ((j : ℤ) - 2) ↔ 2 ∣ j := by
      rw [digit j hj]
      simp [marked, localFlank, Nat.ModEq, Nat.dvd_iff_mod_eq_zero]
      omega
    have low := one m above
    have high := one (m + 2) (by omega)
    have stop : ¬(1 < padicValInt 2 ((m : ℤ) - 2) ∧
        1 < padicValInt 2 ((↑(m + 2) : ℤ) - 2)) := by
      rw [digit m above, digit (m + 2) (by omega)]
      rintro ⟨⟨a,b|c⟩,⟨d,e|f⟩⟩
      · exact b a
      · exact b a
      · exact e d
      · simp [Nat.ModEq] at c f
        omega
    simp only [Nat.cast_ofNat, ↓reduceIte]
    omega
  · rw [if_neg two]
    rcases at_most_one ((Fact.out : Nat.Prime p).odd_of_ne_two two) m with h | h <;> omega

theorem raw_price [Fact p.Prime] {V W : Type*} [AddCommMonoid W]
    (F : Frame V W p) (δ : ℕ) (law : ∀ a n, F.price a n = stepCost p δ a n)
    {m : ℕ} (above : p < m) :
    total F (tick ((m : ℤ) - p)) = Core.ChartPulse.baseline F + raw p m := by
  have hp := (Fact.out : Nat.Prime p).two_le
  have bound : m + 2 < p ^ (m + 1 + 1) := Nat.lt_pow_self hp
  rw [tick_price F δ law above bound]
  have heq : twinDepth p (m + 1) m = raw p m := by
    have read (j : ℕ) (hj : p < j) (le : j < p ^ (m + 1 + 1)) :
        markedDepth p (m + 1) j = padicValInt p ((j : ℤ) - p) := by
      obtain ⟨n, eq⟩ := Nat.exists_eq_add_of_le hj.le
      subst j
      rw [depth_offset (by omega) (by omega : n < p ^ (m + 1 + 1))]
      simp [offsetOrder]
    rw [twinDepth, read m above (by omega), read (m + 2) (by omega) bound]
    rfl
  rw [heq]
  rfl

/-- Recover the primitive harmonic from one walk, at any precision.
Even when the starting integer exceeds the period, the sum of the two
raw charges determines the cap. No upper height bound. -/
theorem projected [Fact p.Prime] (hz : IsPrimitiveRoot z (p ^ (K + 1)))
    {V W : Type*} [AddCommMonoid W] (F : Frame V W p) (δ : ℕ)
    (law : ∀ a n, F.price a n = stepCost p δ a n)
    (base : Profile) (D : ℕ)
    (floor : ∀ a ≤ 1, ∀ u, F.jump a u → -(D : ℤ) ≤ base a u)
    {s : ℕ} (above : p < s) (x : V) (hx : x ∈ F.layer base)
    (anchor : Core.ChartPulse.faithful (F.project x)) :
    ∃ y : ℕ → V, ∃ e : ℕ → ℕ,
      (∀ t : ℕ, y t ∈ F.layer (rows base ((s : ℤ) - p + t))) ∧
      (∀ t j : ℕ,
        (F.project (y (t + 1)) = p ^ (Core.ChartPulse.baseline F + j) • F.project (y t) ↔
          j = e t)) ∧
      z ^ (s - p + 2) * tone z (p ^ (K + 1)) (cap p (K + 1) ∘ e) 0 = z ^ 2 + 1 := by
  obtain ⟨_, y, live, _, project⟩ := from_seed F base D floor ((s : ℤ) - p) x hx
  let e := fun t ↦ raw p (s + t)
  refine ⟨y, e, live, ?_, ?_⟩
  · intro t j
    have hp : 1 < p := (Fact.out : Nat.Prime p).one_lt
    have now : Core.ChartPulse.faithful (F.project (y t)) := by
      rw [project, landing]
      exact Core.ChartPulse.faithful_mul
        (Core.ChartPulse.faithful_mul anchor (by positivity)) (by positivity)
    have step : F.project (y (t + 1)) =
        p ^ (Core.ChartPulse.baseline F + e t) • F.project (y t) := by
      rw [project, project, sum_range_succ,
        show (s : ℤ) - p + t = ((↑(s + t) : ℤ) - p) by push_cast; ring,
        raw_price F δ law (by omega : p < s + t),
        Nat.add_comm _ (Core.ChartPulse.baseline F + _), pow_add, mul_smul]
    rw [step]
    refine ⟨fun equal ↦ ?_, fun equal ↦ by rw [equal]⟩
    have := (pow_right_strictMono₀ hp).injective (now equal)
    omega
  · have eq : tone z (p ^ (K + 1)) (cap p (K + 1) ∘ e) 0 =
        tone z (p ^ (K + 1)) (twinDepth p (K + 1)) (p + (s - p)) := by
      unfold tone
      refine sum_congr rfl fun t _ ↦ ?_
      simp only [Function.comp_apply, Nat.zero_add, Nat.add_sub_of_le above.le, e]
      rw [cap_raw (by omega : p < s + t) _ (Nat.succ_pos K)]
    rw [eq, two_rows hz]

/-- Only one amplitude and one character at each prime are carried on
the common time axis. The conductor may vary independently with p. -/
structure Reading (R : Type*) [Field R] (p s : ℕ) where
  K : ℕ
  z : R
  E : R
  root : IsPrimitiveRoot z (p ^ (K + 1))
  visible : z ^ 2 + 1 ≠ 0
  read : z ^ (s - p + 2) * E = z ^ 2 + 1

def onTime {s : ℕ} (r : Reading R p s) (t : ℕ) := lit r.z r.E p r.K t

theorem onTime_iff [Fact p.Prime] {s : ℕ} (r : Reading R p s) (above : p < s) (t : ℕ) :
    onTime r t ↔ ¬ p ∣ s + t ∧ ¬ p ∣ s + t + 2 :=
  lit_iff r.root above r.visible r.read t

theorem onTime_period [Fact p.Prime] {s : ℕ} (r : Reading R p s)
    (above : p < s) (t j : ℕ) (div : p ∣ j) :
    onTime r (t + j) ↔ onTime r t := by
  rw [onTime_iff r above, onTime_iff r above, ← Nat.add_assoc s t j,
    Nat.add_right_comm (s + t) j 2, Nat.dvd_add_left div, Nat.dvd_add_left div]

def together (s T : ℕ) (r : ∀ p, Nat.Prime p → p ≤ T → Reading R p s) (t : ℕ) :=
  ∀ p hp ht, onTime (r p hp ht) t

/-- Fixed width is recurrent. Time need not advance one full turn at
each primary depth. The clock has already been restricted to order p. -/
theorem repeat_fixed {s T : ℕ} (r : ∀ p, Nat.Prime p → p ≤ T → Reading R p s)
    (above : T < s) {t : ℕ} (once : together s T r t) :
    ∀ B : ℕ, ∃ u : ℕ, B < u ∧ together s T r u := by
  intro B
  let j := (B + 1) * T.factorial
  have big : B + 1 ≤ j := Nat.le_mul_of_pos_right _ (Nat.factorial_pos T)
  refine ⟨t + j, by omega, ?_⟩
  intro p hp ht
  haveI : Fact p.Prime := ⟨hp⟩
  exact (onTime_period (r p hp ht) (by omega) t j
    (dvd_mul_of_dvd_right (Nat.dvd_factorial hp.pos ht) _)).mpr (once p hp ht)

/-- An observation past the seed is complete as soon as the same
time lies in the natural height range of the entire family. -/
theorem completed {s T : ℕ} (r : ∀ p, Nat.Prime p → p ≤ T → Reading R p s)
    (above : T < s) (start : 3 ≤ s) {t : ℕ} (height : (s + t + 2).sqrt ≤ T) :
    together s T r t ↔ Nat.Prime (s + t) ∧ Nat.Prime (s + t + 2) := by
  let k := s + t + 2
  have prec : s + t + 2 < 2 ^ (k + 1) :=
    lt_trans (Nat.lt_succ_self k) (Nat.lt_pow_self (by decide))
  have test := rectangleOpen_iff_twin_of_height (k := k) (by omega : 5 ≤ s + t + 2) height prec
  rw [Nat.add_sub_cancel] at test
  rw [← test, ← Core.DualArc.channel_pair]
  change _ ↔ Core.DualArc.channel T k (s + t) ∧ Core.DualArc.channel T k (s + t + 2)
  constructor
  · intro fire
    constructor
    · intro p hp ht
      haveI : Fact p.Prime := ⟨hp⟩
      exact Or.inl ((onTime_iff _ (by omega) t).mp (fire p hp ht)).1
    · intro p hp ht
      haveI : Fact p.Prime := ⟨hp⟩
      exact Or.inl ((onTime_iff _ (by omega) t).mp (fire p hp ht)).2
  · rintro ⟨left, right⟩ p hp ht
    haveI : Fact p.Prime := ⟨hp⟩
    have small : s + t + 2 < p ^ (k + 1) :=
      prec.trans_le (Nat.pow_le_pow_left hp.two_le _)
    apply (onTime_iff _ (by omega) t).mpr
    have low := (localFlank_iff_of_lt (by omega) (by omega : s + t < p ^ (k + 1))).mp
      (left p hp ht)
    have high := (localFlank_iff_of_lt (by omega) small).mp (right p hp ht)
    exact ⟨low.resolve_right (by omega), high.resolve_right (by omega)⟩

end
end Core.WalkHarmonic
