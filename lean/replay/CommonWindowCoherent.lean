import Mathlib.Data.Nat.ChineseRemainder
import Mathlib.Data.Nat.ModEq
import Mathlib.NumberTheory.Multiplicity
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import New.Congruences.Lifting.ExponentLattices
import New.Congruences.Lifting.SidePoints

/-!
# A gap-two telescope in the community RH local chart

The coverage condition of the original finite operator lemma is retained.
This source checks only local implications. It contains no global inference about primes.
-/

section MarkedDepthCheck

/-!
A finite count of the marked branch at one prime. The step index k tests
precision k + 1. The chart comparison uses the nonzero offset from the mark.
-/

namespace Core.PrimePowerSubdivision

/-- On positive offsets both RH editions use the integer valuation.
Keeping the cast here makes the precision interface independent of the
Mathlib change from padicValNat to natural-number multiplicity. -/
noncomputable abbrev offsetOrder (p n : ℕ) : ℕ := padicValInt p (n : ℤ)


/-- `k = 0` corresponds to modulus `p`; subsequent depths add p-adic digits. -/
def localFlank (p k m : ℕ) : Prop :=
  ¬ p ∣ m ∨ m ≡ p [MOD p ^ (k + 1)]

open Finset

/-- The branch counted at the mark. Units survive at every precision for a
different reason. Keep the offset untruncated, including m < p. -/
def marked (p k m : ℕ) : Prop := p ∣ m ∧ localFlank p k m

theorem marked_iff {p : ℕ} [Fact p.Prime] (k m : ℕ) :
    marked p k m ↔ m = p ∨ k < padicValInt p ((m : ℤ) - p) := by
  have h : marked p k m ↔ p ≡ m [MOD p ^ (k + 1)] := by
    constructor
    · rintro ⟨hd, hu | he⟩
      · exact (hu hd).elim
      · exact he.symm
    · intro he
      have h₁ := he.of_dvd (dvd_pow_self p (Nat.succ_ne_zero k))
      exact ⟨Nat.modEq_zero_iff_dvd.mp
        (h₁.symm.trans (Nat.modEq_zero_iff_dvd.mpr (dvd_refl p))), Or.inr he.symm⟩
  rw [h, Nat.modEq_iff_dvd, Nat.cast_pow, padicValInt_dvd_iff]
  simp only [sub_eq_zero, Nat.cast_inj, Nat.lt_iff_add_one_le]

/-- Number of positive precisions through K that retain a divisible flank. -/
noncomputable def markedDepth (p K m : ℕ) : ℕ := by
  classical
  exact ∑ k ∈ range K, if marked p k m then 1 else 0

/-- A finite depth cap is essential at the self-factor, where the compact
proof uses the convention v_p(0) = 0. -/
theorem depth_eq {p : ℕ} [Fact p.Prime] (K m : ℕ) :
    markedDepth p K m =
      if m = p then K else min K (padicValInt p ((m : ℤ) - p)) := by
  classical
  induction K with
  | zero => simp [markedDepth]
  | succ K ih =>
    unfold markedDepth at *
    rw [sum_range_succ, ih, marked_iff]
    split_ifs <;> omega

/-- Positive offsets below the first omitted power lose no digits to the cap. -/
theorem depth_offset {p : ℕ} [Fact p.Prime] {n K : ℕ} (hn : 0 < n) (h : n < p ^ (K + 1)) :
    markedDepth p K (p + n) = offsetOrder p n := by
  have hv : offsetOrder p n ≤ K := by
    rw [offsetOrder, padicValInt.of_nat]
    by_contra! he
    exact (Nat.not_le.mpr h) (Nat.le_of_dvd hn ((padicValNat_dvd_iff_le hn.ne').mpr he))
  rw [depth_eq]
  simp only [show p + n ≠ p by omega, ↓reduceIte]
  rw [Nat.cast_add, add_sub_cancel_left,
    min_eq_right hv]

/-- Summing over the nonzero offsets 1,...,N recovers the factorial
valuation used in the compact proof. No ramification hypothesis is needed. -/
theorem depth_factorial {p : ℕ} [Fact p.Prime] {N K : ℕ} (hN : N < p ^ (K + 1)) :
    (∑ i ∈ range N, markedDepth p K (p + (i + 1))) = offsetOrder p N.factorial := by
  induction N with
  | zero => simp [offsetOrder]
  | succ n ih =>
    rw [sum_range_succ, ih (by omega), depth_offset (Nat.succ_pos n) hN,
      Nat.factorial_succ]
    simp only [offsetOrder, padicValInt.of_nat]
    rw [padicValNat.mul (Nat.succ_ne_zero n) (Nat.factorial_ne_zero n), add_comm]

/-- For an odd prime, the marked multiplier D(z) = z² - 1 gains exactly
one digit per centered power step. The condition z > 1 excludes zero offset.
This measures the orbit of one input, not loss of candidates in a window. -/
theorem orbit_depth {p z : ℕ} [hp : Fact p.Prime] (hodd : Odd p)
    (hz : 1 < z) (hmark : p ∣ z ^ 2 - 1) (t : ℕ) :
    offsetOrder p ((z ^ (p ^ t)) ^ 2 - 1) = offsetOrder p (z ^ 2 - 1) + t := by
  have hgt : 1 < z ^ 2 := one_lt_pow₀ hz (by decide)
  have hunit : ¬ p ∣ z ^ 2 := by
    intro hd
    have h₁ : p ∣ 1 := by
      have e := Nat.dvd_sub hd hmark
      rwa [Nat.sub_sub_self hgt.le] at e
    exact hp.out.ne_one (Nat.dvd_one.mp h₁)
  rw [pow_right_comm]
  simpa only [offsetOrder, padicValInt.of_nat, one_pow, padicValNat.prime_pow] using
    padicValNat.pow_sub_pow hodd hgt hmark hunit (pow_ne_zero t hp.out.ne_zero)

section CompactCost

/-- Scalar formula from grh-compact, New.Lift.ExponentLattices. The compact
adapter checks the specialization to an actual chart by definition. -/
noncomputable def stepCost (p d a : ℕ) (n : ℤ) : ℕ := padicValInt p n + (d + 3 * a)

variable {p : ℕ} [Fact p.Prime] (d : ℕ)

/-- Remove the constant chart contribution by comparing with exponent zero.
The self-factor has a separate depth rule, so require a nonzero offset. -/
theorem markedDepth_eq_cost (a K m : ℕ) (hne : m ≠ p) :
    markedDepth p K m = min K (stepCost p d a ((m : ℤ) - p) - stepCost p d a 0) := by
  simp [depth_eq, hne, stepCost]

/-- Reindex any depth step with the compact exponent law. The predicate
can retain every chart-specific witness and congruence in the conclusion. -/
theorem transport_depth_step {a K m : ℕ} (hne : m ≠ p)
    (hK : padicValInt p ((m : ℤ) - p) ≤ K)
    {step : ℤ → ℕ → Prop} (realize : ∀ n, n ≠ 0 → step n (stepCost p d a n)) :
    step ((m : ℤ) - p) (markedDepth p K m + stepCost p d a 0) := by
  have hn : (m : ℤ) - p ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hne)
  have he : markedDepth p K m + stepCost p d a 0 = stepCost p d a ((m : ℤ) - p) := by
    simp only [depth_eq, hne, ↓reduceIte, min_eq_right hK, stepCost, padicValInt.zero, zero_add]
  rw [he]
  exact realize _ hn

/-- Positive offsets only. At an unramified chart and a = 0 this is the
factorial sum inside the compact low-jump calculation. -/
theorem interval_cost (a : ℕ) {K N : ℕ} (hN : N < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, stepCost p d a ((i : ℤ) + 1)) =
      offsetOrder p N.factorial + N * stepCost p d a 0 := by
  have step (i : ℕ) (hi : i ∈ Finset.range N) :
      stepCost p d a ((i : ℤ) + 1) = markedDepth p K (p + (i + 1)) + stepCost p d a 0 := by
    rw [depth_offset (Nat.succ_pos i) (lt_of_le_of_lt (Finset.mem_range.mp hi) hN),
      ← Nat.cast_one (R := ℤ), ← Nat.cast_add, stepCost, offsetOrder]
    simp [stepCost]
  rw [Finset.sum_congr rfl step, Finset.sum_add_distrib, depth_factorial hN,
    Finset.sum_const, Finset.card_range, smul_eq_mul]

/-- Along a marked centered-power orbit the two indices contribute
separately. At fixed chart index the gain is t. Moving the chart by b
contributes another 3b, independently of the precision of the flank. -/
theorem orbit_cost {z : ℕ} (hodd : Odd p) (hz : 1 < z) (hmark : p ∣ z ^ 2 - 1)
    (a b t : ℕ) :
    stepCost p d (a + b) (↑((z ^ (p ^ t)) ^ 2 - 1 : ℕ)) =
      stepCost p d a (↑(z ^ 2 - 1 : ℕ)) + t + 3 * b := by
  simp only [stepCost, offsetOrder, orbit_depth hodd hz hmark, Nat.mul_add]
  omega

end CompactCost

end Core.PrimePowerSubdivision

end MarkedDepthCheck

section TwinDepthCheck

/-!
# One compact depth exponent for the two flanks of a fixed gap

Here m is the smaller flank. For a prime p use the same m and m+2 at
all precisions. At odd p only one offset can be divisible by p. Removing
the self-factor cases lets us use the compact chart's nonzero step.
-/

namespace Core.PrimePowerSubdivision

noncomputable def twinDepth (p K m : ℕ) : ℕ :=
  markedDepth p K m + markedDepth p K (m + 2)

/-- The product keeps both offsets signed, including below the cutoff. -/
def twinExponent (p m : ℕ) : ℤ :=
  ((m : ℤ) - p) * ((↑(m + 2) : ℤ) - p)

variable {p : ℕ} [hp : Fact p.Prime] {m K : ℕ}

omit hp in
theorem twinExponent_ne (hlo : m ≠ p) (hhi : m + 2 ≠ p) :
    twinExponent p m ≠ 0 := by
  exact mul_ne_zero (sub_ne_zero.mpr (by exact_mod_cast hlo))
    (sub_ne_zero.mpr (by exact_mod_cast hhi))

/-- At an odd prime at most one side can incur positive depth. -/
theorem at_most_one (ho : Odd p) (m : ℕ) :
    padicValInt p ((m : ℤ) - p) = 0 ∨ padicValInt p ((↑(m + 2) : ℤ) - p) = 0 := by
  have htwo : ¬ (p : ℤ) ∣ 2 := by
    have h : ¬ p ∣ 2 := by
      intro hd
      have hle := Nat.le_of_dvd (by decide : 0 < 2) hd
      have hge := hp.out.two_le
      obtain ⟨r, hr⟩ := ho
      omega
    exact_mod_cast h
  by_cases hd : (p : ℤ) ∣ (m : ℤ) - p
  · right
    apply padicValInt.eq_zero_of_not_dvd
    intro he
    apply htwo
    have hs := dvd_sub he hd
    rw [show ((↑(m + 2) : ℤ) - p) - ((m : ℤ) - p) = 2 by omega] at hs
    exact hs
  · exact Or.inl (padicValInt.eq_zero_of_not_dvd hd)

/-- A single capped valuation, with no independence assumption between flanks. -/
theorem twinDepth_eq (ho : Odd p) (hlo : m ≠ p) (hhi : m + 2 ≠ p) (K : ℕ) :
    twinDepth p K m = min K (padicValInt p (twinExponent p m)) := by
  have h₁ : (m : ℤ) - p ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hlo)
  have h₂ : (↑(m + 2) : ℤ) - p ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hhi)
  simp only [twinDepth, depth_eq, hlo, hhi, ↓reduceIte, twinExponent, padicValInt.mul h₁ h₂]
  rcases at_most_one ho m with h | h <;> simp only [h, min_zero, zero_add, add_zero]

/-- With enough precision, summing the two counts puts the whole
nonzero-exponent cost, including its baseline, on one integer argument. -/
theorem twin_cost (d a : ℕ) (ho : Odd p) (hlo : m ≠ p) (hhi : m + 2 ≠ p)
    (hK : padicValInt p (twinExponent p m) ≤ K) :
    twinDepth p K m + stepCost p d a 0 = stepCost p d a (twinExponent p m) := by
  rw [twinDepth_eq ho hlo hhi, min_eq_right hK]
  simp only [stepCost, padicValInt.zero, zero_add]

/-- Exact transport of a gap-two observation through a nonzero local depth
step. The budget K must see the whole valuation, including the first branch. -/
theorem transport_twin_step (d a : ℕ) (ho : Odd p) (hlo : m ≠ p) (hhi : m + 2 ≠ p)
    (hK : padicValInt p (twinExponent p m) ≤ K)
    {step : ℤ → ℕ → Prop} (realize : ∀ n, n ≠ 0 → step n (stepCost p d a n)) :
    step (twinExponent p m) (twinDepth p K m + stepCost p d a 0) := by
  rw [twin_cost d a ho hlo hhi hK]
  exact realize _ (twinExponent_ne hlo hhi)

/-- At center p+1+z the two signed offsets multiply to z²−1. -/
theorem twinExponent_center (p z : ℕ) (hz : 1 < z) :
    twinExponent p (p + (z - 1)) = (↑(z ^ 2 - 1 : ℕ) : ℤ) := by
  have h : 1 ≤ z ^ 2 := Nat.one_le_pow 2 z (by omega)
  unfold twinExponent
  rw [Nat.cast_sub h, Nat.cast_add, Nat.cast_add, Nat.cast_add,
    Nat.cast_sub (by omega : 1 ≤ z)]
  push_cast
  ring

/-- A finite local depth schedule saturates once. The orbit moves both
flanks together and the depth cap is applied after the exact gain. -/
theorem orbit_twin_depth {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K t : ℕ) :
    twinDepth p K (p + (z ^ (p ^ t) - 1)) = min K (offsetOrder p (z ^ 2 - 1) + t) := by
  have hz' := one_lt_pow₀ hz (pow_ne_zero t hp.out.ne_zero)
  rw [twinDepth_eq ho (by omega) (by omega), twinExponent_center _ _ hz']
  exact congrArg (min K) (orbit_depth ho hz hd t)

/-- Across any run of t orbit steps, the number of additional marked
digits seen before the cap is the smaller of t and the remaining budget. -/
theorem twin_telescope {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K t : ℕ) :
    twinDepth p K (p + (z ^ (p ^ t) - 1)) - twinDepth p K (p + (z - 1)) =
      min t (K - offsetOrder p (z ^ 2 - 1)) := by
  have start := orbit_twin_depth ho hz hd K 0
  simp only [pow_zero, pow_one, add_zero] at start
  rw [orbit_twin_depth ho hz hd, start]
  omega

/-- The arithmetic step and the chart index remain independent even when
the same centered power acts on both flanks. The input of the local Galois
step is the signed product at the final pair, not either flank on its own. -/
theorem telescope_cost {z : ℕ} (d : ℕ) (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    stepCost p d (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1))) =
      twinDepth p K (p + (z - 1)) + stepCost p d a 0 + t + 3 * b := by
  have hstart := orbit_twin_depth ho hz hd K 0
  simp only [pow_zero, pow_one, add_zero, min_eq_right hK] at hstart
  have hz' := one_lt_pow₀ hz (pow_ne_zero t hp.out.ne_zero)
  rw [twinExponent_center _ _ hz', orbit_cost d ho hz hd, hstart]
  simp only [stepCost, offsetOrder, padicValInt.zero, zero_add]

/-- The chart step has exactly the exponent above. This lemma leaves the
chart-specific data in the predicate supplied by the imported theorem. -/
theorem transport_orbit_step {z : ℕ} (d : ℕ) (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K)
    {step : ℤ → ℕ → Prop} (realize : ∀ n, n ≠ 0 → step n (stepCost p d (a + b) n)) :
    step (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + stepCost p d a 0 + t + 3 * b) := by
  have hz' := one_lt_pow₀ hz (pow_ne_zero t hp.out.ne_zero)
  rw [← telescope_cost d ho hz hd K a b t hK]
  exact realize _ (twinExponent_ne (by omega) (by omega))

/-- Above both self-factors, a shared precision budget for the larger flank
also covers the signed product. No bound on the size of that product is needed. -/
theorem prec_of_height (ho : Odd p) (hlo : p < m) (hhi : m + 2 < p ^ (K + 1)) :
    padicValInt p (twinExponent p m) ≤ K := by
  have one (x : ℕ) (hx : p < x) (hx' : x ≤ m + 2) :
      padicValInt p ((x : ℤ) - p) ≤ K := by
    have hs : (x : ℤ) - p = ((x - p : ℕ) : ℤ) := (Nat.cast_sub hx.le).symm
    rw [hs, padicValInt.of_nat]
    by_contra! hbad
    have hd := (padicValNat_dvd_iff_le (Nat.sub_ne_zero_of_lt hx)).mpr hbad
    have hle := Nat.le_of_dvd (Nat.sub_pos_of_lt hx) hd
    change p ^ (K + 1) ≤ x - p at hle
    omega
  have hn : (m : ℤ) - p ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hlo.ne')
  have hn' : (↑(m + 2) : ℤ) - p ≠ 0 :=
    sub_ne_zero.mpr (by exact_mod_cast (show m + 2 ≠ p by omega))
  rw [twinExponent, padicValInt.mul hn hn']
  have hl := one m hlo (by omega)
  have hr := one (m + 2) (by omega) le_rfl
  rcases at_most_one ho m with h | h <;> omega

/-- Paired window at a common height. Shifting the second sum by two
leaves exactly the factorial boundary. The first two integers are p-units. -/
theorem twin_depth_window (ho : Odd p) {N : ℕ} (hN : N + 2 < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, twinDepth p K (p + (i + 1))) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial := by
  let f := fun i => markedDepth p K (p + (i + 1))
  have htwo : ¬ p ∣ 2 := by
    intro hd
    have hle := Nat.le_of_dvd (by decide : 0 < 2) hd
    have hge := hp.out.two_le
    obtain ⟨r, hr⟩ := ho
    omega
  have initial : ∑ i ∈ Finset.range 2, f i = 0 := by
    rw [show 2 = 1 + 1 by rfl, Finset.sum_range_succ, Finset.sum_range_one]
    dsimp only [f]
    rw [depth_offset (by decide) (by omega), depth_offset (by decide) (by omega)]
    have ht : ¬ (p : ℤ) ∣ 2 := by exact_mod_cast htwo
    simp [offsetOrder, ht, hp.out.ne_one]
  have shifted : (∑ i ∈ Finset.range N, f (2 + i)) = offsetOrder p (N + 2).factorial := by
    have h := depth_factorial (p := p) (K := K) hN
    rw [Nat.add_comm N 2, Finset.sum_range_add, initial, zero_add] at h
    simpa only [Nat.add_comm 2 N] using h
  have point (i : ℕ) : twinDepth p K (p + (i + 1)) = f i + f (2 + i) := by
    unfold twinDepth f
    rw [show p + (i + 1) + 2 = p + (2 + i + 1) by omega]
  simp_rw [point]
  rw [Finset.sum_add_distrib, shifted]
  exact congrArg (· + offsetOrder p (N + 2).factorial)
    (depth_factorial (K := K) (p := p) (N := N) (by omega))

/-- Price the N ordered inputs in the chart. This counts multiplicities.
It does not assert that a family of N operators can be composed. -/
theorem twin_cost_window (d a : ℕ) (ho : Odd p) {N : ℕ} (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, stepCost p d a (twinExponent p (p + (i + 1)))) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * stepCost p d a 0 := by
  have point (i : ℕ) (hi : i ∈ Finset.range N) :
      stepCost p d a (twinExponent p (p + (i + 1))) =
        twinDepth p K (p + (i + 1)) + stepCost p d a 0 := by
    have hi' := Finset.mem_range.mp hi
    exact (twin_cost d a ho (by omega) (by omega) (prec_of_height ho (by omega) (by omega))).symm
  rw [Finset.sum_congr rfl point, Finset.sum_add_distrib,
    twin_depth_window ho (by omega), Finset.sum_const, Finset.card_range, smul_eq_mul]

/-- A centered power skips filtration degrees. One application at the
signed product reaches its successor, strictly before the next product. -/
theorem orbit_degree_gap {z : ℕ} (hz : 1 < z) :
    twinExponent p (p + (z - 1)) + 1 < twinExponent p (p + (z ^ p - 1)) := by
  have h := hp.out.two_le
  have hz' := one_lt_pow₀ hz hp.out.ne_zero
  have hpow : z ^ 2 ≤ z ^ p := Nat.pow_le_pow_right (by omega) h
  have hgap : z ^ 2 + 1 < (z ^ p) ^ 2 := by
    nlinarith [Nat.mul_le_mul_right (z ^ p) hz']
  rw [twinExponent_center _ _ hz, twinExponent_center _ _ hz']
  have gap : (z ^ 2 - 1) + 1 < (z ^ p) ^ 2 - 1 := by
    have hpos := Nat.one_le_pow 2 z (by omega)
    omega
  exact_mod_cast gap

/-- Total charge for a consecutive strip of filtration degrees. The
lower endpoint is M+1. One valuation at M+1 alone cannot price the strip. -/
theorem strip_cost (d a : ℕ) {M r : ℕ} (h : M + r < p ^ (K + 1)) :
    (∑ i ∈ Finset.range r, stepCost p d a (↑(M + i) + 1)) + offsetOrder p M.factorial =
      offsetOrder p (M + r).factorial + r * stepCost p d a 0 := by
  have total := interval_cost (p := p) d a h
  rw [Finset.sum_range_add, interval_cost (p := p) (K := K) d a (by omega : M < p ^ (K + 1)),
    Nat.add_mul] at total
  omega

end Core.PrimePowerSubdivision

end TwinDepthCheck

section TwinScheduleCheck

/-!
# Finite sets of chart indices from one integer interval

At the fixed index a take the inputs m = p+1,...,p+N. The indexed product
is strictly increasing. Passing to a finset therefore charges every input
once, while the resulting set omits at least one degree between any two.
-/

namespace Core.PrimePowerSubdivision

open Finset

/-- Use the dependent pair type of the depth lemma in the shortened proof. -/
def pairIndex (p a i : ℕ) : (Σ _ : ℕ, ℤ) :=
  ⟨a, twinExponent p (p + (i + 1))⟩

def pairSteps (p a N : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  (range N).image (pairIndex p a)

theorem pairIndex_degree (p a i : ℕ) :
    (pairIndex p a i).2 = ((i : ℤ) + 1) * ((i : ℤ) + 3) := by
  simp only [pairIndex, twinExponent, Nat.cast_add, Nat.cast_one, Nat.cast_ofNat]
  ring

theorem pairIndex_gap (p a : ℕ) {i j : ℕ} (h : i < j) :
    (pairIndex p a i).2 + 1 < (pairIndex p a j).2 := by
  rw [pairIndex_degree, pairIndex_degree]
  have hij : (i : ℤ) + 1 ≤ j := by omega
  nlinarith [show (0 : ℤ) ≤ i by omega]

theorem pairIndex_injective (p a : ℕ) : Function.Injective (pairIndex p a) := by
  intro i j he
  have h := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) he
  change (pairIndex p a i).2 = (pairIndex p a j).2 at h
  rcases lt_trichotomy i j with lt | eq | gt
  · have := pairIndex_gap p a lt
    omega
  · exact eq
  · have := pairIndex_gap p a gt
    omega

/-- No two successive degrees belong to this image, even in distinct rows. -/
theorem pairSteps_no_succ {p a N b : ℕ} {n : ℤ} (hn : ⟨b, n⟩ ∈ pairSteps p a N) :
    (⟨b, n + 1⟩ : Σ _ : ℕ, ℤ) ∉ pairSteps p a N := by
  intro hn'
  obtain ⟨i, _, hi⟩ := mem_image.mp hn
  obtain ⟨j, _, hj⟩ := mem_image.mp hn'
  have h₁ : (pairIndex p a i).2 = n := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) hi
  have h₂ : (pairIndex p a j).2 = n + 1 := congrArg (fun q : Σ _ : ℕ, ℤ => q.2) hj
  rcases lt_trichotomy i j with lt | rfl | gt
  · have := pairIndex_gap p a lt
    omega
  · omega
  · have := pairIndex_gap p a gt
    omega

/-- Any integer interval covered at one fixed chart index has length at most one. -/
theorem pairSteps_cover_bound {p a N b : ℕ} {lo hi : ℤ}
    (cover : ∀ n : ℤ, lo ≤ n → n < hi → (⟨b, n⟩ : Σ _ : ℕ, ℤ) ∈ pairSteps p a N) :
    hi ≤ lo + 1 := by
  by_contra! h
  exact pairSteps_no_succ (cover lo le_rfl (by omega)) (cover (lo + 1) (by omega) h)

/-- The paired window cost as the exact sum required by the multi-step lemma. -/
theorem pairSteps_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ) (ho : Odd p)
    (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ q ∈ pairSteps p a N, stepCost p d q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * stepCost p d a 0 := by
  rw [pairSteps, sum_image (pairIndex_injective p a).injOn]
  exact twin_cost_window (p := p) (K := K) d a ho hN

end Core.PrimePowerSubdivision

end TwinScheduleCheck

section PairCoverCheck

/-!
# Add a single successor to each gap-two degree

At degree (i+1)(i+3), the missing next degree is (i+2)^2.
The augmented schedule pays for both rows at the same chart index.
-/

namespace Core.PrimePowerSubdivision

open Finset

def nextIndex (p a i : ℕ) : (Σ _ : ℕ, ℤ) := ⟨a, (pairIndex p a i).2 + 1⟩

def nextSteps (p a N : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  (range N).image (nextIndex p a)

def pairCover (p a N : ℕ) := pairSteps p a N ∪ nextSteps p a N

theorem nextDegree (p a i : ℕ) :
    (nextIndex p a i).2 = ↑((i + 2 : ℕ) ^ 2) := by
  change (pairIndex p a i).2 + 1 = _
  rw [pairIndex_degree]
  push_cast
  ring

theorem nextIndex_injective (p a : ℕ) : Function.Injective (nextIndex p a) := by
  intro i j he
  have eq := congrArg (fun x : Σ _ : ℕ, ℤ => x.2) he
  change (pairIndex p a i).2 + 1 = (pairIndex p a j).2 + 1 at eq
  rcases lt_trichotomy i j with h | rfl | h
  · have := pairIndex_gap p a h
    omega
  · rfl
  · have := pairIndex_gap p a h
    omega

theorem rows_disjoint (p a N : ℕ) : Disjoint (pairSteps p a N) (nextSteps p a N) := by
  rw [disjoint_left]
  intro q h h'
  obtain ⟨i, hi, rfl⟩ := mem_image.mp h'
  exact pairSteps_no_succ (show (⟨a, (pairIndex p a i).2⟩ : Σ _ : ℕ, ℤ) ∈ pairSteps p a N from
    mem_image.mpr ⟨i, hi, rfl⟩) h

/-- Each paired degree and its successor cover a full two-step interval. -/
theorem pairCover_two {p a N i : ℕ} (hi : i < N) (n : ℤ)
    (lo : (pairIndex p a i).2 ≤ n) (high : n < (pairIndex p a i).2 + 2) :
    (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∈ pairCover p a N := by
  rw [pairCover, mem_union]
  rcases (show n = (pairIndex p a i).2 ∨ n = (pairIndex p a i).2 + 1 by omega) with rfl | rfl
  · exact Or.inl (mem_image.mpr ⟨i, mem_range.mpr hi, rfl⟩)
  · exact Or.inr (mem_image.mpr ⟨i, mem_range.mpr hi, rfl⟩)

/-- Integer values are cast after squaring, so no offset is truncated. -/
theorem nextSteps_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ)
    (hN : N + 1 < p ^ (K + 1)) :
    (∑ q ∈ nextSteps p a N, stepCost p d q.1 q.2) =
      2 * offsetOrder p (N + 1).factorial + N * stepCost p d a 0 := by
  have v : (∑ i ∈ range N, offsetOrder p (i + 2)) = offsetOrder p (N + 1).factorial := by
    have h := depth_factorial (p := p) (K := K) hN
    rw [Nat.add_comm N 1, sum_range_add, sum_range_one, depth_offset (by decide) (by omega)] at h
    have h1 : offsetOrder p 1 = 0 := by simp [offsetOrder]
    rw [h1, zero_add] at h
    rw [Nat.add_comm 1 N] at h
    rw [← h]
    exact sum_congr rfl fun i hi => by
      rw [show 1 + i + 1 = i + 2 by omega, depth_offset (by omega) (by have := mem_range.mp hi; omega)]
  have one (i : ℕ) :
      stepCost p d (nextIndex p a i).1 (nextIndex p a i).2 =
        2 * offsetOrder p (i + 2) + stepCost p d a 0 := by
    rw [nextDegree, sq]
    change stepCost p d a _ = _
    simp only [stepCost, offsetOrder, padicValInt.of_nat, padicValInt.zero, zero_add]
    rw [padicValNat.mul (by omega) (by omega), two_mul]
  rw [nextSteps, sum_image (nextIndex_injective p a).injOn]
  simp_rw [one]
  rw [sum_add_distrib, ← mul_sum, v, sum_const, card_range, smul_eq_mul]

theorem pairCover_cost {p K N : ℕ} [Fact p.Prime] (d a : ℕ) (ho : Odd p)
    (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ q ∈ pairCover p a N, stepCost p d q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        2 * offsetOrder p (N + 1).factorial + 2 * N * stepCost p d a 0 := by
  rw [pairCover, sum_union (rows_disjoint p a N), pairSteps_cost d a ho hN,
    nextSteps_cost (K := K) d a (by omega), two_mul N, Nat.add_mul]
  omega

end Core.PrimePowerSubdivision

end PairCoverCheck

section CoreAuditCheck

open Core.PrimePowerSubdivision

#print axioms Core.PrimePowerSubdivision.marked_iff
#print axioms Core.PrimePowerSubdivision.depth_eq
#print axioms Core.PrimePowerSubdivision.depth_offset
#print axioms Core.PrimePowerSubdivision.depth_factorial
#print axioms Core.PrimePowerSubdivision.orbit_depth

#print axioms Core.PrimePowerSubdivision.markedDepth_eq_cost
#print axioms Core.PrimePowerSubdivision.transport_depth_step
#print axioms Core.PrimePowerSubdivision.interval_cost
#print axioms Core.PrimePowerSubdivision.orbit_cost

-- The self-factor survives all K tests.
example {p : ℕ} [Fact p.Prime] (K : ℕ) : markedDepth p K p = K := by
  simp [depth_eq]

-- A proper multiple agrees through two precisions and fails at the third.
example : markedDepth 5 3 30 = 2 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have h : padicValInt 5 ((30 : ℤ) - 5) = 2 := by
    have hlo := (padicValInt_dvd_iff (p := 5) 2 ((30 : ℤ) - 5)).mp (by decide)
    have hhi := mt (padicValInt_dvd_iff (p := 5) 3 ((30 : ℤ) - 5)).mpr (by decide)
    have hne : (30 : ℤ) - 5 ≠ 0 := by decide
    omega
  rw [depth_eq]
  rw [show (↑(30 : ℕ) : ℤ) - ↑(5 : ℕ) = (30 : ℤ) - 5 by decide, h]
  decide

-- At p = 5 the orbit begins at 24, so 24² - 1 = 575 has valuation two.
example : offsetOrder 5 ((24 ^ (5 ^ 2)) ^ 2 - 1) = 4 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  rw [orbit_depth (by decide) (by decide) (by decide)]
  simp only [offsetOrder, padicValInt.of_nat]
  have hlo := (padicValNat_dvd_iff_le (p := 5) (n := 2)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mp (by decide)
  have hhi := mt (padicValNat_dvd_iff_le (p := 5) (n := 3)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mpr (by decide)
  omega

end CoreAuditCheck

section TwinAuditCheck

open Core.PrimePowerSubdivision

#print axioms Core.PrimePowerSubdivision.twinExponent_ne
#print axioms Core.PrimePowerSubdivision.at_most_one
#print axioms Core.PrimePowerSubdivision.twinDepth_eq
#print axioms Core.PrimePowerSubdivision.twin_cost
#print axioms Core.PrimePowerSubdivision.transport_twin_step
#print axioms Core.PrimePowerSubdivision.twinExponent_center
#print axioms Core.PrimePowerSubdivision.orbit_twin_depth
#print axioms Core.PrimePowerSubdivision.twin_telescope
#print axioms Core.PrimePowerSubdivision.telescope_cost
#print axioms Core.PrimePowerSubdivision.transport_orbit_step

#print axioms Core.PrimePowerSubdivision.prec_of_height

-- At 2 both flanks can be marked. The single-cap formula would lose a digit.
example : twinDepth 2 1 4 = 2 ∧ min 1 (padicValInt 2 (twinExponent 2 4)) ≠ 2 := by
  let _ : Fact (Nat.Prime 2) := ⟨by decide⟩
  have h (m : ℕ) (hd : 2 ∣ m) : markedDepth 2 1 m = 1 := by
    have hm : marked 2 0 m := by
      refine ⟨hd, Or.inr ?_⟩
      simp only [pow_one, zero_add]
      exact (Nat.modEq_zero_iff_dvd.mpr hd).trans
        (Nat.modEq_zero_iff_dvd.mpr (dvd_refl 2)).symm
    simp only [markedDepth, Finset.range_one, Finset.sum_singleton, hm, ↓reduceIte]
  constructor
  · rw [twinDepth, h 4 (by decide), h (4 + 2) (by decide)]
  · omega

-- At m = p the depth survives even though the exponent is zero.
example {p : ℕ} [Fact p.Prime] (K : ℕ) :
    K ≤ twinDepth p K p ∧ twinExponent p p = 0 := by
  simp [twinDepth, depth_eq, twinExponent]

-- p = 5, z = 24: the initial product is 575. A cap of 3 sees only
-- one of two orbit gains, while the actual valuation increases to 4.
example : twinDepth 5 3 (5 + (24 ^ (5 ^ 2) - 1)) -
    twinDepth 5 3 (5 + (24 - 1)) = 1 := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  rw [twin_telescope (by decide) (by decide) (by decide)]
  simp only [offsetOrder, padicValInt.of_nat]
  have hlo := (padicValNat_dvd_iff_le (p := 5) (n := 2)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mp (by decide)
  have hhi := mt (padicValNat_dvd_iff_le (p := 5) (n := 3)
    (by decide : 24 ^ 2 - 1 ≠ 0)).mpr (by decide)
  omega
#print axioms Core.PrimePowerSubdivision.twin_depth_window
#print axioms Core.PrimePowerSubdivision.twin_cost_window
#print axioms Core.PrimePowerSubdivision.orbit_degree_gap
#print axioms Core.PrimePowerSubdivision.strip_cost

end TwinAuditCheck

section ScheduleAuditCheck

#print axioms Core.PrimePowerSubdivision.pairIndex_degree
#print axioms Core.PrimePowerSubdivision.pairIndex_gap
#print axioms Core.PrimePowerSubdivision.pairIndex_injective
#print axioms Core.PrimePowerSubdivision.pairSteps_no_succ
#print axioms Core.PrimePowerSubdivision.pairSteps_cover_bound
#print axioms Core.PrimePowerSubdivision.pairSteps_cost

end ScheduleAuditCheck

section CoverAuditCheck

#print axioms Core.PrimePowerSubdivision.nextDegree
#print axioms Core.PrimePowerSubdivision.nextIndex_injective
#print axioms Core.PrimePowerSubdivision.rows_disjoint
#print axioms Core.PrimePowerSubdivision.pairCover_two
#print axioms Core.PrimePowerSubdivision.nextSteps_cost
#print axioms Core.PrimePowerSubdivision.pairCover_cost

end CoverAuditCheck

section CommunityDepthCheck

/-!
Direct application at the community project's local depth lemma.
No final analytic theorem is imported. This file uses the checkout's
own toolchain, independently of the compact module names.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart

open Period

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

theorem telescope_cost_def (a : ℕ) (n : ℤ) :
    k.cost a n = stepCost p k.differentBound a n := rfl

/-- Carry the original record, including the Galois action and the untilt
equation. The extra divisibility reindexes the cost at the same witnesses. -/
def RealizedAt (a : ℕ) (n : ℤ) (charge : ℕ) : Prop :=
  ∃ (g : k.galMonoid) (ω : Ainfˣ) (υ X : Ainf),
    IsDepthStep (k := k) a n g ω υ X ∧
    (k.frobE a).val ∣ υ * X - p ^ charge

theorem realize_cost (a : ℕ) (n : ℤ) (hn : n ≠ 0) :
    RealizedAt (k := k) a n (stepCost p k.differentBound a n) := by
  obtain ⟨g, ω, υ, X, h⟩ := exists_isDepthStep (k := k) a hn
  exact ⟨g, ω, υ, X, h, h.frobE_dvd_mul_sub_pow⟩

theorem exists_twin_step (a K m : ℕ) (ho : Odd p) (hl : m ≠ p) (hr : m + 2 ≠ p)
    (hK : padicValInt p (twinExponent p m) ≤ K) :
    RealizedAt (k := k) a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact transport_twin_step (step := RealizedAt (k := k) a) k.differentBound a ho hl hr hK (realize_cost (k := k) a)

/-- A single height bound on the larger flank suffices for both offsets. -/
theorem exists_twin_step_of_height (a K m : ℕ) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) :
    RealizedAt (k := k) a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact exists_twin_step (k := k) a K m ho hl.ne' (by omega) (prec_of_height ho hl hr)

theorem exists_orbit_step {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    RealizedAt (k := k) (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + k.cost a 0 + t + 3 * b) := by
  exact transport_orbit_step (step := RealizedAt (k := k) (a + b)) k.differentBound ho hz hd K a b t hK
    (realize_cost (k := k) (a + b))

/-- Sum the charges over ordered inputs, with repetitions, at a fixed chart. -/
theorem cost_pair_window (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    (∑ i ∈ Finset.range N, k.cost a (twinExponent p (p + (i + 1)))) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * k.cost a 0 := by
  exact twin_cost_window (p := p) (K := K) k.differentBound a ho hN

/-- Consecutive filtration degrees include every intermediate charge. -/
theorem cost_strip (a K M r : ℕ) (h : M + r < p ^ (K + 1)) :
    (∑ i ∈ Finset.range r, k.cost a (↑(M + i) + 1)) + offsetOrder p M.factorial =
      offsetOrder p (M + r).factorial + r * k.cost a 0 := by
  exact strip_cost (p := p) (K := K) k.differentBound a h

end New.Lift.KummerChart

end CommunityDepthCheck

section CommunityLiftCheck

/-!
Use the p-adic observation in the actual filtration conclusion. The degree
n is the input to the Hodge filtration. Its valuation only prices the step.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.JumpLattice

open Period Matrix algebraMap

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : Coeffs} {L : JumpLattice O}

/-- The upstream one-stage conclusion with the price displayed separately. -/
def RaisesAt (L : JumpLattice O) (a : ℕ) (n : ℤ) (e : ℕ) : Prop :=
  ∃ (t : k.galMonoid) (υ : Ainf), ∀ x ∈ L.kisinLoc, ∀ μ ∈ L.forms,
    ∀ c : localFieldOf k.subgroup, valueAt a μ x - c ∈ hodgeFil n →
      valueAt a μ (L.depthStepOperator e υ ![t] x) - p ^ e • (c : BdR) ∈ hodgeFil (n + 1)

theorem raises_at_cost (a : ℕ) (n : ℤ) (hn : n ≠ 0) :
    RaisesAt L a n (stepCost p k.differentBound a n) := by
  exact exists_valueAt_depthStepOperator_sub_smul_mem (L := L) a hn

theorem raises_at_pair (a K m : ℕ) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) :
    RaisesAt L a (twinExponent p m) (twinDepth p K m + k.cost a 0) := by
  exact transport_twin_step (step := RaisesAt L a) k.differentBound a ho hl.ne' (by omega)
    (prec_of_height ho hl hr) (raises_at_cost (L := L) a)

/-- This advances the terminal filtration degree by one. The orbit length t
contributes to the charge. The bound K only needs to cover the initial depth. -/
theorem raises_at_orbit {z : ℕ} (ho : Odd p) (hz : 1 < z) (hd : p ∣ z ^ 2 - 1)
    (K a b t : ℕ) (hK : offsetOrder p (z ^ 2 - 1) ≤ K) :
    RaisesAt L (a + b) (twinExponent p (p + (z ^ (p ^ t) - 1)))
      (twinDepth p K (p + (z - 1)) + k.cost a 0 + t + 3 * b) := by
  exact transport_orbit_step (step := RaisesAt L (a + b)) k.differentBound ho hz hd K a b t hK
    (raises_at_cost (L := L) (a + b))

end New.Lift.KummerChart.JumpLattice

end CommunityLiftCheck

section CommunityWindowCheck

/-!
# Use the exact p-adic window in the community composition theorem

The chosen degrees price the same ordered gap-two window at one chart
index. Keep the upstream coverage premise explicit. Its successor test
bounds every covered interval, including those at unselected indices.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- An actual chart operator on the upstream lattice, conditional on the
original interval-coverage premise for the filtration improvement. -/
theorem exists_pair_operator (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        N * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃lo : ℕ → ℤ → ℤ⦄ ⦃x : S.extensionLattice.kisinLoc⦄, x ∈ S.deepElements i lo →
        ∀ hi : ℕ → ℤ → ℤ,
          (∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), ∀ n : ℤ,
            lo b u ≤ n → n < hi b u → ⟨b, n⟩ ∈ pairSteps p a N) →
          A x ∈ S.deepElements i hi := by
  have price : (∑ q ∈ pairSteps p a N, k.cost q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + N * k.cost a 0 :=
    pairSteps_cost (p := p) (K := K) k.differentBound a ho hN
  rw [← price]
  exact S.exists_isOperatorOfCost_and_mem_deepElements (pairSteps p a N)

/-- The hypothesis retained above allows at most a one-degree rise for
each jump. It cannot justify a two-degree rise with this set alone. -/
theorem pair_cover_bound {a N : ℕ} {i : k.Letter} {lo hi : ℕ → ℤ → ℤ}
    (cover : ∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), ∀ n : ℤ,
      lo b u ≤ n → n < hi b u → ⟨b, n⟩ ∈ pairSteps p a N)
    (b : ℕ) (u : ℤ) (hu : u ∈ S.jumpSet (i.stepBack b)) :
    hi b u ≤ lo b u + 1 :=
  pairSteps_cover_bound (cover b u hu)

/-- Every active interval starts at a selected pair and requires at most
two consecutive degrees. Each indexed center contributes its successor once. -/
theorem exists_two_step_operator (a K N : ℕ) (ho : Odd p) (hN : p + N + 2 < p ^ (K + 1)) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (offsetOrder p N.factorial + offsetOrder p (N + 2).factorial +
        2 * offsetOrder p (N + 1).factorial + 2 * N * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃lo : ℕ → ℤ → ℤ⦄ ⦃x : S.extensionLattice.kisinLoc⦄, x ∈ S.deepElements i lo →
        ∀ hi : ℕ → ℤ → ℤ,
          (∀ b : ℕ, ∀ u ∈ S.jumpSet (i.stepBack b), lo b u < hi b u →
            b = a ∧ ∃ j < N, lo b u = (pairIndex p a j).2 ∧ hi b u ≤ lo b u + 2) →
          A x ∈ S.deepElements i hi := by
  have price : (∑ q ∈ pairCover p a N, k.cost q.1 q.2) =
      offsetOrder p N.factorial + offsetOrder p (N + 2).factorial + 2 * offsetOrder p (N + 1).factorial + 2 * N * k.cost a 0 :=
    pairCover_cost (p := p) (K := K) k.differentBound a ho hN
  obtain ⟨A, hp, he⟩ := S.exists_isOperatorOfCost_and_mem_deepElements (pairCover p a N)
  rw [price] at hp
  refine ⟨A, hp, ?_⟩
  intro i lo x hx hi cover
  apply he hx hi
  intro b u hu n hl hr
  obtain ⟨rfl, j, hj, start, stop⟩ := cover b u hu (by omega)
  exact pairCover_two hj n (by omega) (by omega)

end New.Lift.KummerChart.PairingSide

end CommunityWindowCheck

section CommunityDepthAuditCheck

#print axioms New.Lift.KummerChart.telescope_cost_def
#print axioms New.Lift.KummerChart.realize_cost
#print axioms New.Lift.KummerChart.exists_twin_step
#print axioms New.Lift.KummerChart.exists_orbit_step
#print axioms New.Lift.KummerChart.exists_twin_step_of_height
#print axioms New.Lift.KummerChart.cost_pair_window
#print axioms New.Lift.KummerChart.cost_strip

end CommunityDepthAuditCheck

section CommunityLiftAuditCheck

#print axioms New.Lift.KummerChart.JumpLattice.raises_at_cost
#print axioms New.Lift.KummerChart.JumpLattice.raises_at_pair
#print axioms New.Lift.KummerChart.JumpLattice.raises_at_orbit

end CommunityLiftAuditCheck

section CommunityWindowAuditCheck

#print axioms New.Lift.KummerChart.PairingSide.exists_pair_operator
#print axioms New.Lift.KummerChart.PairingSide.pair_cover_bound
#print axioms New.Lift.KummerChart.PairingSide.exists_two_step_operator

end CommunityWindowAuditCheck


section LocalPairCheck

/-!
# Consecutive degrees for one input above the self-factors

Keep m fixed and change p. At an occupied odd prime the second degree
costs only the baseline because the product has residue zero there.
-/

namespace Core.PrimePowerSubdivision

open Finset

def localPair (p a m : ℕ) : Finset (Σ _ : ℕ, ℤ) :=
  {⟨a, twinExponent p m⟩, ⟨a, twinExponent p m + 1⟩}

/-- One of the two offsets is in the zero class mod p. -/
theorem pair_input_dvd {p m : ℕ} (h : p ∣ m ∨ p ∣ m + 2) :
    (p : ℤ) ∣ twinExponent p m := by
  unfold twinExponent
  rcases h with h | h
  · exact dvd_mul_of_dvd_left (dvd_sub (by exact_mod_cast h) (dvd_refl _)) _
  · exact dvd_mul_of_dvd_right (dvd_sub (by exact_mod_cast h) (dvd_refl _)) _

variable {p K m : ℕ} [hp : Fact p.Prime]

/-- The second stage costs no further p-adic digit on an occupied branch. -/
theorem successor_unit (h : p ∣ m ∨ p ∣ m + 2) :
    padicValInt p (twinExponent p m + 1) = 0 := by
  apply padicValInt.eq_zero_of_not_dvd
  intro hd
  have one := dvd_sub hd (pair_input_dvd h)
  rw [add_sub_cancel_left] at one
  have : p ∣ 1 := by exact_mod_cast one
  exact hp.out.ne_one (Nat.dvd_one.mp this)

/-- At the chosen row the entire length-two interval is in the finite set. -/
theorem localPair_covers (p a m : ℕ) (n : ℤ)
    (hl : twinExponent p m ≤ n) (hr : n < twinExponent p m + 2) :
    (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∈ localPair p a m := by
  rcases (show n = twinExponent p m ∨ n = twinExponent p m + 1 by omega) with rfl | rfl <;>
    simp [localPair]

/-- At a chart index a the fixed-input price is the observed depth plus
two copies of the chart baseline. The same m can be used at other primes. -/
theorem localPair_cost (d a : ℕ) (ho : Odd p) (hl : p < m)
    (hr : m + 2 < p ^ (K + 1)) (h : p ∣ m ∨ p ∣ m + 2) :
    (∑ q ∈ localPair p a m, stepCost p d q.1 q.2) =
      twinDepth p K m + 2 * stepCost p d a 0 := by
  have hn : (⟨a, twinExponent p m⟩ : Σ _ : ℕ, ℤ) ∉ ({⟨a, twinExponent p m + 1⟩} : Finset (Σ _ : ℕ, ℤ)) := by
    simp
  have first := twin_cost d a ho hl.ne' (by omega : m + 2 ≠ p) (prec_of_height ho hl hr)
  have second : stepCost p d a (twinExponent p m + 1) = stepCost p d a 0 := by
    simp only [stepCost, successor_unit h, padicValInt.zero]
  rw [localPair, sum_insert hn, sum_singleton]
  change stepCost p d a (twinExponent p m) + stepCost p d a (twinExponent p m + 1) = _
  rw [← first, second, two_mul, add_assoc]

end Core.PrimePowerSubdivision

end LocalPairCheck


section SharedDegreeCheck

/-!
# A common degree for the finite vector of local valuations

A degree can be shared even though the centered products differ. This
assembles local costs only. It supplies neither a common Galois group
nor an arithmetic realization of the initial chart profiles.
-/

namespace Core.PrimePowerSubdivision

open Finset

/-- Encode a nonnegative profile on a finite set of primes by one natural number. -/
def packDegree (P : Finset ℕ) (f : ℕ → ℕ) : ℕ := ∏ q ∈ P, q ^ f q

theorem packDegree_pos {P : Finset ℕ} (pr : ∀ q ∈ P, Nat.Prime q) (f : ℕ → ℕ) :
    0 < packDegree P f :=
  Nat.pos_of_ne_zero (Finset.prod_ne_zero_iff.mpr (fun q hq ↦ pow_ne_zero _ (pr q hq).ne_zero))

theorem packDegree_val {p : ℕ} [hp : Fact p.Prime] (P : Finset ℕ) (f : ℕ → ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) :
    offsetOrder p (packDegree P f) = if p ∈ P then f p else 0 := by
  induction P using Finset.induction_on with
  | empty =>
    simp [packDegree, offsetOrder]
  | @insert q P hq ih =>
    have hq' := pr q (mem_insert_self q P)
    have hP : ∀ r ∈ P, Nat.Prime r := fun r hr ↦ pr r (mem_insert_of_mem hr)
    have hpos := packDegree_pos hP f
    rw [packDegree, prod_insert hq]
    change offsetOrder p (q ^ f q * packDegree P f) = _
    have hadd : offsetOrder p (q ^ f q * packDegree P f) =
        offsetOrder p (q ^ f q) + offsetOrder p (packDegree P f) := by
      have left : (↑(q ^ f q) : ℤ) ≠ 0 := by
        exact_mod_cast (pow_ne_zero (f q) hq'.ne_zero)
      have right : (↑(packDegree P f) : ℤ) ≠ 0 := by exact_mod_cast hpos.ne'
      rw [offsetOrder, Nat.cast_mul, padicValInt.mul left right]
    rw [hadd, ih hP]
    by_cases eq : p = q
    · subst q
      have power : offsetOrder p (p ^ f p) = f p := by
        unfold offsetOrder
        have lower := (padicValInt_dvd_iff (p := p) (f p) (↑(p ^ f p))).mp
          (by rw [Nat.cast_pow])
        have upper : ¬ (p : ℤ) ^ (f p + 1) ∣ ↑(p ^ f p) := by
          have h : ¬ p ^ (f p + 1) ∣ p ^ f p :=
            Nat.not_dvd_of_pos_of_lt (pow_pos hp.out.pos _) (pow_lt_pow_right₀ hp.out.one_lt (Nat.lt_succ_self _))
          exact_mod_cast h
        rw [padicValInt_dvd_iff] at upper
        omega
      simp [power, hq]
    · have hn : ¬ p ∣ q ^ f q := by
        intro h
        exact eq ((Nat.prime_dvd_prime_iff_eq hp.out hq').mp (hp.out.dvd_of_dvd_pow h))
      have unit : offsetOrder p (q ^ f q) = 0 := by
        apply padicValInt.eq_zero_of_not_dvd
        exact_mod_cast hn
      simp [unit, eq]

/-- At every index p the same effective pair m,m+2 defines the input digits. -/
noncomputable def sharedDegree (P : Finset ℕ) (K m : ℕ) : ℕ :=
  packDegree P (fun q ↦ twinDepth q K m)

theorem sharedDegree_price {p : ℕ} [hp : Fact p.Prime] {P : Finset ℕ}
    (pr : ∀ q ∈ P, Nat.Prime q) (hpP : p ∈ P) (K m d a : ℕ) :
    stepCost p d a (↑(sharedDegree P K m) : ℤ) =
      twinDepth p K m + stepCost p d a 0 := by
  have hc := packDegree_val (p := p) P (fun q ↦ twinDepth q K m) pr
  rw [if_pos hpP] at hc
  simp only [stepCost, sharedDegree, offsetOrder, padicValInt.zero, zero_add] at hc ⊢
  rw [hc]

/-- If a layer is present then the common degree is divisible by its prime.
All other prime factors of the package are units at p. -/
theorem sharedDegree_mark {p : ℕ} {P : Finset ℕ} (hpP : p ∈ P)
    (K m : ℕ) (ht : 0 < twinDepth p K m) :
    p ∣ sharedDegree P K m := by
  exact dvd_trans (dvd_pow_self p ht.ne')
    (Finset.dvd_prod_of_mem (fun q ↦ q ^ twinDepth q K m) hpP)

theorem sharedDegree_succ {p : ℕ} [hp : Fact p.Prime] {P : Finset ℕ} (hpP : p ∈ P)
    (K m : ℕ) (ht : 0 < twinDepth p K m) :
    padicValInt p (↑(sharedDegree P K m) + 1) = 0 := by
  apply padicValInt.eq_zero_of_not_dvd
  intro hd
  have hy : (p : ℤ) ∣ (sharedDegree P K m : ℤ) := by
    exact_mod_cast sharedDegree_mark hpP K m ht
  have one := dvd_sub hd hy
  rw [add_sub_cancel_left] at one
  have : p ∣ 1 := by exact_mod_cast one
  exact hp.out.ne_one (Nat.dvd_one.mp this)

/-- All odd primes seeing the window within the height bound recover
the original scalar law at one degree. -/
theorem sharedDegree_exact {p : ℕ} [Fact p.Prime] {P : Finset ℕ} {K m : ℕ}
    (pr : ∀ q ∈ P, Nat.Prime q) (hpP : p ∈ P) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) (d a : ℕ) :
    stepCost p d a (↑(sharedDegree P K m)) = stepCost p d a (twinExponent p m) := by
  rw [sharedDegree_price pr hpP]
  exact twin_cost d a ho hl.ne' (by omega) (prec_of_height ho hl hr)

/-- Both offsets stay at the same integer when precision increases.
The exception m=p persists at every cap. -/
theorem twinDepth_mono {p : ℕ} [Fact p.Prime] (K t m : ℕ) :
    twinDepth p K m ≤ twinDepth p (K + t) m := by
  simp only [twinDepth, depth_eq]
  split_ifs <;> omega

/-- One rectangular refinement. First add the new digits at the old primes,
then insert the new primes at full precision. The bands overlap only when
the disjointness hypothesis is omitted. -/
theorem sharedDegree_rectangle (P Q : Finset ℕ) (h : Disjoint P Q)
    (pr : ∀ q ∈ P, Nat.Prime q) (K t m : ℕ) :
    sharedDegree (P ∪ Q) (K + t) m =
      sharedDegree P K m *
        packDegree P (fun q ↦ twinDepth q (K + t) m - twinDepth q K m) *
        sharedDegree Q (K + t) m := by
  unfold sharedDegree packDegree
  rw [prod_union h, ← prod_mul_distrib]
  congr 1
  apply prod_congr rfl
  intro q hq
  let : Fact q.Prime := ⟨pr q hq⟩
  rw [← pow_add, Nat.add_sub_of_le (twinDepth_mono (p := q) K t m)]

/-- A fixed prime in the old set sees precisely the new digits and the
Frobenius-index charge. Width contributes no extra p-adic valuation. -/
theorem sharedDegree_telescope {p : ℕ} [Fact p.Prime] {P Q : Finset ℕ}
    (pr : ∀ q ∈ P ∪ Q, Nat.Prime q) (h : p ∈ P) (K t m d a b : ℕ) :
    stepCost p d (a + b) ↑(sharedDegree (P ∪ Q) (K + t) m) =
      stepCost p d a ↑(sharedDegree P K m) +
        (twinDepth p (K + t) m - twinDepth p K m) + 3 * b := by
  have sub : ∀ q ∈ P, Nat.Prime q := fun q hq ↦ pr q (mem_union_left _ hq)
  rw [sharedDegree_price pr (mem_union_left Q h), sharedDegree_price sub h]
  have mono := twinDepth_mono (p := p) K t m
  simp only [stepCost, padicValInt.zero, zero_add]
  omega

end Core.PrimePowerSubdivision

end SharedDegreeCheck


section SharedSuccessorCheck

/-!
# One interval including the unmarked primes

The product degree prices the first jump at every tested prime. At a prime
with zero marked depth its successor may nevertheless have positive cost
above baseline. One extra precision digit chooses both residues at once.
-/

namespace Core.PrimePowerSubdivision

/-- One more digit fixes the valuation exactly, including at depth zero.
At an odd prime the successor has residue 1 or 2. -/
theorem exact_pair_of_digit {p n t : ℕ} [hp : Fact p.Prime] (ho : 2 < p)
    (h : n ≡ p ^ t [MOD p ^ (t + 1)]) :
    0 < n ∧ offsetOrder p n = t ∧ padicValInt p ((n : ℤ) + 1) = 0 := by
  have low : p ^ t ∣ n :=
    Nat.modEq_zero_iff_dvd.mp ((h.of_dvd (pow_dvd_pow p (Nat.le_succ t))).trans
      (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)))
  have high : ¬ p ^ (t + 1) ∣ n := by
    intro hd
    have bad := Nat.modEq_zero_iff_dvd.mp (h.symm.trans (Nat.modEq_zero_iff_dvd.mpr hd))
    exact Nat.not_dvd_of_pos_of_lt (pow_pos hp.out.pos t)
      (pow_lt_pow_right₀ hp.out.one_lt (Nat.lt_succ_self _)) bad
  have hn : n ≠ 0 := fun e ↦ high (e.symm ▸ dvd_zero _)
  refine ⟨Nat.pos_of_ne_zero hn, ?_, ?_⟩
  · have a := (padicValInt_dvd_iff (p := p) t (n : ℤ)).mp (by exact_mod_cast low)
    have b := mt (padicValInt_dvd_iff (p := p) (t + 1) (n : ℤ)).mpr (by exact_mod_cast high)
    unfold offsetOrder
    omega
  · apply padicValInt.eq_zero_of_not_dvd
    intro hd
    have hnat : p ∣ n + 1 := by exact_mod_cast hd
    have hres := (h.of_dvd (dvd_pow_self p (Nat.succ_ne_zero t))).add_right 1
    have bad := Nat.modEq_zero_iff_dvd.mp (hres.symm.trans (Nat.modEq_zero_iff_dvd.mpr hnat))
    by_cases ht : t = 0
    · rw [ht, pow_zero] at bad
      exact Nat.not_dvd_of_pos_of_lt (by decide) ho bad
    · have one := Nat.dvd_sub bad (dvd_pow_self p ht)
      rw [Nat.add_sub_cancel_left] at one
      exact hp.out.ne_one (Nat.dvd_one.mp one)

/-- For every finite set of odd primes encode any depth function in a
single positive starting degree. Every successor charge is the baseline.
The residue choice is finite and supplies no bound on the arithmetic count. -/
theorem common_pair_degree (P : Finset ℕ) (pr : ∀ p ∈ P, Nat.Prime p)
    (odd : ∀ p ∈ P, 2 < p) (f : ℕ → ℕ) (extra : ℕ) :
    ∃ n : ℕ, 0 < n ∧ n ≤ (∏ p ∈ P, p ^ (f p + 1 + extra)) ∧ ∀ p ∈ P,
      offsetOrder p n = f p ∧ padicValInt p ((n : ℤ) + 1) = 0 ∧
        n ≡ p ^ f p [MOD p ^ (f p + 1 + extra)] := by
  by_cases empty : P = ∅
  · subst P
    exact ⟨1, by decide, by simp, by simp⟩
  let s := fun p ↦ p ^ (f p + 1 + extra)
  have nz : ∀ p ∈ P, s p ≠ 0 := fun p hp ↦ pow_ne_zero _ (pr p hp).ne_zero
  have co : Set.Pairwise (↑P : Set ℕ) (fun p q ↦ Nat.Coprime (s p) (s q)) := by
    intro p hp q hq ne
    exact Nat.coprime_pow_primes _ _ (pr p hp) (pr q hq) ne
  let w := Nat.chineseRemainderOfFinset (fun p ↦ p ^ f p) s P nz co
  let n := w.val
  have bound : n < ∏ p ∈ P, s p :=
    Nat.chineseRemainderOfFinset_lt_prod (fun p ↦ p ^ f p) s nz co
  have each : ∀ p ∈ P, 0 < n ∧ offsetOrder p n = f p ∧ padicValInt p ((n : ℤ) + 1) = 0 := by
    intro p hp
    letI : Fact p.Prime := ⟨pr p hp⟩
    exact exact_pair_of_digit (odd p hp)
      ((w.property p hp).of_dvd (pow_dvd_pow p (Nat.le_add_right _ extra)))
  obtain ⟨p, hp⟩ := Finset.nonempty_iff_ne_empty.mpr empty
  exact ⟨n, (each p hp).1, bound.le, fun q hq ↦ ⟨(each q hq).2.1, (each q hq).2.2, w.property q hq⟩⟩

end Core.PrimePowerSubdivision

end SharedSuccessorCheck


section LocalPairAuditCheck

#print axioms Core.PrimePowerSubdivision.pair_input_dvd
#print axioms Core.PrimePowerSubdivision.successor_unit
#print axioms Core.PrimePowerSubdivision.localPair_covers
#print axioms Core.PrimePowerSubdivision.localPair_cost

open Core.PrimePowerSubdivision

-- A shared input with a composite upper flank passes both price tests.
-- At 3 and 5 the two active degrees differ although the height cap is common.
example (d a : ℕ) :
    (∑ q ∈ localPair 3 a 13, stepCost 3 d q.1 q.2) =
      1 + 2 * stepCost 3 d a 0 ∧
    (∑ q ∈ localPair 5 a 13, stepCost 5 d q.1 q.2) =
      1 + 2 * stepCost 5 d a 0 ∧ ¬ Nat.Prime (13 + 2) := by
  let _ : Fact (Nat.Prime 3) := ⟨by decide⟩
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have val3 : padicValInt 3 (twinExponent 3 13) = 1 := by
    rw [show twinExponent 3 13 = 120 by decide]
    have h₁ := (padicValInt_dvd_iff (p := 3) 1 (120 : ℤ)).mp (by decide)
    have h₂ := mt (padicValInt_dvd_iff (p := 3) 2 (120 : ℤ)).mpr (by decide)
    have ne : (120 : ℤ) ≠ 0 := by decide
    omega
  have val5 : padicValInt 5 (twinExponent 5 13) = 1 := by
    rw [show twinExponent 5 13 = 80 by decide]
    have h₁ := (padicValInt_dvd_iff (p := 5) 1 (80 : ℤ)).mp (by decide)
    have h₂ := mt (padicValInt_dvd_iff (p := 5) 2 (80 : ℤ)).mpr (by decide)
    have ne : (80 : ℤ) ≠ 0 := by decide
    omega
  rw [localPair_cost (p := 3) (K := 2) d a (by decide) (by decide) (by decide) (by decide),
    localPair_cost (p := 5) (K := 2) d a (by decide) (by decide) (by decide) (by decide),
    twinDepth_eq (p := 3) (by decide) (by decide) (by decide), val3,
    twinDepth_eq (p := 5) (by decide) (by decide) (by decide), val5]
  exact ⟨rfl, rfl, by decide⟩

end LocalPairAuditCheck


section SharedAuditCheck

#print axioms Core.PrimePowerSubdivision.packDegree_pos
#print axioms Core.PrimePowerSubdivision.packDegree_val
#print axioms Core.PrimePowerSubdivision.sharedDegree_price
#print axioms Core.PrimePowerSubdivision.sharedDegree_mark
#print axioms Core.PrimePowerSubdivision.sharedDegree_succ
#print axioms Core.PrimePowerSubdivision.sharedDegree_exact
#print axioms Core.PrimePowerSubdivision.twinDepth_mono
#print axioms Core.PrimePowerSubdivision.sharedDegree_rectangle
#print axioms Core.PrimePowerSubdivision.sharedDegree_telescope

end SharedAuditCheck


section SuccessorAuditCheck

#print axioms Core.PrimePowerSubdivision.exact_pair_of_digit
#print axioms Core.PrimePowerSubdivision.common_pair_degree

end SuccessorAuditCheck


section CommunityLocalPairCheck

/-!
At any chart for an occupied odd prime, the input m determines both integer
offsets. The profile uses a single selected row. The conclusion keeps the
initial lattice membership assumption visible, now with explicit profiles.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- The degree on the selected row is constant across its jumps. -/
def markedRow (a : ℕ) (n : ℤ) : ℕ → ℤ → ℤ :=
  fun b _ ↦ if b = a then n else 0

/-- The same integer m may be used in separate charts. The existence of
an arithmetic input in the initial deep submodule remains a separate premise. -/
theorem exists_local_pair_raise (a K m : ℕ) (ho : Odd p) (hl : p < m)
    (hr : m + 2 < p ^ (K + 1)) (h : p ∣ m ∨ p ∣ m + 2) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (twinExponent p m)) →
        A x ∈ S.deepElements i (markedRow a (twinExponent p m + 2)) := by
  have price : (∑ q ∈ localPair p a m, k.cost q.1 q.2) =
      twinDepth p K m + 2 * k.cost a 0 :=
    localPair_cost k.differentBound a ho hl hr h
  obtain ⟨A, hc, hs⟩ := S.exists_isOperatorOfCost_and_mem_deepElements (localPair p a m)
  rw [price] at hc
  refine ⟨A, hc, ?_⟩
  intro i x hx
  apply hs hx
  intro b u _ n low high
  by_cases eq : b = a
  · subst b
    simp only [markedRow, if_true] at low high
    exact localPair_covers p a m n low high
  · simp only [markedRow, if_neg eq] at low high
    omega

end New.Lift.KummerChart.PairingSide

end CommunityLocalPairCheck


section CommunityLocalPairAuditCheck

#print axioms New.Lift.KummerChart.PairingSide.exists_local_pair_raise

end CommunityLocalPairAuditCheck


section CommunitySharedCheck

/-!
# One positive integer degree for several chart specializations
The same D is chosen before specialization to one component. No claim
identifies vectors or additive operators belonging to different lattices.
-/

open Core.PrimePowerSubdivision

namespace New.Lift.KummerChart.PairingSide

open Period Finset

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- Both prices and the full jump interval determine the operator.
Different primes may use different lattices with the same r. -/
theorem exists_priced_pair_raise (r K m a : ℕ)
    (hfirst : offsetOrder p r = twinDepth p K m)
    (hsucc : padicValInt p ((r : ℤ) + 1) = 0) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (r : ℤ)) →
        A x ∈ S.deepElements i (markedRow a ((r : ℤ) + 2)) := by
  let n : ℤ := ↑(r)
  let I : Finset (Σ _ : ℕ, ℤ) := {⟨a, n⟩, ⟨a, n + 1⟩}
  have hn : (⟨a, n⟩ : Σ _ : ℕ, ℤ) ∉ ({⟨a, n + 1⟩} : Finset (Σ _ : ℕ, ℤ)) := by simp
  have ab : k.cost a (n + 1) = k.cost a 0 := by
    simp only [n, cost, hsucc, padicValInt.zero]
  have price : (∑ q ∈ I, k.cost q.1 q.2) = twinDepth p K m + 2 * k.cost a 0 := by
    rw [show I = {⟨a, n⟩, ⟨a, n + 1⟩} by rfl, sum_insert hn, sum_singleton]
    change k.cost a n + k.cost a (n + 1) = _
    have ha : k.cost a n = twinDepth p K m + k.cost a 0 := by
      have v : padicValInt p (r : ℤ) = twinDepth p K m := hfirst
      simp only [n, cost, v, padicValInt.zero, zero_add]
    rw [ha, ab, two_mul, add_assoc]
  obtain ⟨A, hc, hs⟩ := S.exists_isOperatorOfCost_and_mem_deepElements I
  rw [price] at hc
  refine ⟨A, hc, ?_⟩
  intro i x hx
  apply hs hx
  intro b u _ j low high
  by_cases eq : b = a
  · subst b
    simp [markedRow] at low high
    have hh : j = (r : ℤ) ∨ j = (r : ℤ) + 1 := by omega
    rcases hh with rfl | rfl <;> simp [I, n]
  · simp [markedRow, eq] at low high
    omega

/-- At a positive depth the product degree already realizes both prices. -/
theorem exists_shared_pair_raise (P : Finset ℕ) (K m a : ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) (hp : p ∈ P)
    (ht : 0 < twinDepth p K m) :
    ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
      S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
      ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
        x ∈ S.deepElements i (markedRow a (sharedDegree P K m : ℤ)) →
        A x ∈ S.deepElements i (markedRow a ((sharedDegree P K m : ℤ) + 2)) := by
  apply S.exists_priced_pair_raise (sharedDegree P K m) K m a
  · unfold sharedDegree
    rw [packDegree_val _ _ pr, if_pos hp]
  · exact sharedDegree_succ hp K m ht


/-- Quantifiers matter here. Fix one m and choose the same degree before
choosing p, a chart over p, or the Frobenius row. Local operators still
depend on those choices. The input membership remains an implication. -/
theorem exists_degree_for_all_charts (P : Finset ℕ) (K m extra : ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) (odd : ∀ q ∈ P, 2 < q) :
    ∃ r : ℕ, 0 < r ∧ r ≤ (∏ q ∈ P, q ^ (twinDepth q K m + 1 + extra)) ∧
      (∀ p ∈ P, r ≡ p ^ twinDepth p K m [MOD p ^ (twinDepth p K m + 1 + extra)]) ∧
      ∀ (p : ℕ), p ∈ P →
      ∀ [ThePrime p] [Γ : GroupOverGp p] (k : KummerChart Γ)
        (O : k.Coeffs) (S : PairingSide O) (a : ℕ),
        ∃ A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc,
          S.IsOperatorOfCost (twinDepth p K m + 2 * k.cost a 0) A ∧
          ∀ ⦃i : k.Letter⦄ ⦃x : S.extensionLattice.kisinLoc⦄,
            x ∈ S.deepElements i (markedRow a (r : ℤ)) →
            A x ∈ S.deepElements i (markedRow a ((r : ℤ) + 2)) := by
  obtain ⟨r, hr, height, profile⟩ := common_pair_degree P pr odd (fun q ↦ twinDepth q K m) extra
  refine ⟨r, hr, height, fun p hp ↦ (profile p hp).2.2, ?_⟩
  intro p hp _ Γ k O S a
  exact S.exists_priced_pair_raise r K m a (profile p hp).1 (profile p hp).2.1

end New.Lift.KummerChart.PairingSide

namespace New.Lift.KummerChart

open Period

variable {p : ℕ} [P : ThePrime p] [Γ : GroupOverGp p] [k : KummerChart Γ]

/-- A nonzero degree at every prime in the finite set, including
empty rows and self-factors. Only the price depends on the local depth. -/
theorem exists_shared_step {P : Finset ℕ} (pr : ∀ q ∈ P, Nat.Prime q) (hp : p ∈ P)
    (K m a : ℕ) :
    RealizedAt (k := k) a (sharedDegree P K m : ℤ) (twinDepth p K m + k.cost a 0) := by
  have hn : (sharedDegree P K m : ℤ) ≠ 0 := by
    exact_mod_cast (packDegree_pos pr (fun q ↦ twinDepth q K m)).ne'
  change RealizedAt (k := k) a (sharedDegree P K m : ℤ)
    (twinDepth p K m + stepCost p k.differentBound a 0)
  rw [← sharedDegree_price pr hp K m k.differentBound a]
  exact realize_cost (k := k) a _ hn

end New.Lift.KummerChart

end CommunitySharedCheck


section CommunitySharedAuditCheck

#print axioms New.Lift.KummerChart.PairingSide.exists_priced_pair_raise
#print axioms New.Lift.KummerChart.PairingSide.exists_shared_pair_raise
#print axioms New.Lift.KummerChart.exists_shared_step
#print axioms New.Lift.KummerChart.PairingSide.exists_degree_for_all_charts

end CommunitySharedAuditCheck


section CommunityScalarCheck

/-!
# A fixed linear encoding of both flanks loses the gap-two input

This test uses the actual initial and target submodules. At an odd prime
the difference of the flank multipliers is a unit. Profiles and the map
are fixed while testing the integer. Tests with moving profiles are outside
the equivalence below.
-/

namespace New.Lift.KummerChart.PairingSide

open Period

/-- The input m and m+2 cannot encode selectivity in a single fixed
submodule by taking multiples of a single vector. -/
theorem both_multiples_iff {p : ℕ} [hp : Fact p.Prime] (ho : Odd p)
    {V : Type*} [AddCommGroup V] [Module ℤ_[p] V] (U : Submodule ℤ_[p] V)
    (x : V) (m : ℕ) :
    m • x ∈ U ∧ (m + 2) • x ∈ U ↔ x ∈ U := by
  constructor
  · rintro ⟨h, h'⟩
    have h2 : (2 : ℕ) • x ∈ U := by
      simpa only [add_smul, add_sub_cancel_left] using U.sub_mem h' h
    have hcop : p.Coprime 2 := by
      rw [Nat.Prime.coprime_iff_not_dvd hp.out]
      intro hd
      obtain ⟨r, hr⟩ := ho
      have := hp.out.two_le
      have := Nat.le_of_dvd (by decide : 0 < 2) hd
      omega
    have hu : IsUnit (↑(2 : ℕ) : ℤ_[p]) :=
      PadicInt.isUnit_iff.mpr (PadicInt.norm_natCast_eq_one_iff.mpr hcop)
    obtain ⟨w, hw⟩ := hu
    have hwx : (w : ℤ_[p]) • x ∈ U := by
      rw [hw, Nat.cast_ofNat, two_smul]
      rwa [two_smul] at h2
    have cancel := U.smul_mem ((w⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) hwx
    simpa only [← mul_smul, Units.inv_mul, one_smul] using cancel
  · intro hx
    exact ⟨U.toAddSubmonoid.nsmul_mem hx _, U.toAddSubmonoid.nsmul_mem hx _⟩

variable {p : ℕ} [ThePrime p] [Γ : GroupOverGp p] {k : KummerChart Γ}
  {O : k.Coeffs} (S : PairingSide O)

/-- Even after applying the same additive operator, membership at both
flanks is exactly the test at the original vector. -/
theorem fixed_profile_iff (ho : Odd p) (i : k.Letter) (o : ℕ → ℤ → ℤ)
    (A : S.extensionLattice.kisinLoc →+ S.extensionLattice.kisinLoc) (x : S.extensionLattice.kisinLoc) (m : ℕ) :
    A (m • x) ∈ S.deepElements i o ∧ A ((m + 2) • x) ∈ S.deepElements i o ↔
      A x ∈ S.deepElements i o := by
  rw [map_nsmul, map_nsmul]
  exact both_multiples_iff ho (S.deepElements i o) (A x) m

end New.Lift.KummerChart.PairingSide

end CommunityScalarCheck


section CommunityScalarAuditCheck

#print axioms New.Lift.KummerChart.PairingSide.both_multiples_iff
#print axioms New.Lift.KummerChart.PairingSide.fixed_profile_iff

end CommunityScalarAuditCheck


section DegreeLimitCheck

/-!
# Finite and simultaneous two-step prices have different quantifiers

The same positive degree cannot price every odd prime at the pair (5,7).
A witness for a finite rectangle must move when its prime bound grows.
-/

namespace Core.PrimePowerSubdivision

private theorem power_of_two_of_no_odd_divisor (n : ℕ) (hn : 0 < n)
    (h : ∀ p : ℕ, Nat.Prime p → 2 < p → ¬ p ∣ n) :
    ∃ e : ℕ, n = 2 ^ e := by
  induction n using Nat.strong_induction_on
  rename_i n ih
  by_cases one : n = 1
  · exact ⟨0, by simpa using one⟩
  obtain ⟨p, hp, hd⟩ := Nat.exists_prime_and_dvd one
  have eq : p = 2 := by
    have ge := hp.two_le
    by_contra ne
    exact h p hp (by omega) hd
  subst p
  obtain ⟨b, rfl⟩ := hd
  obtain ⟨e, he⟩ := ih b (by omega) (by omega)
    (fun q hq odd dvd ↦ h q hq odd (dvd.trans (dvd_mul_left _ _)))
  exact ⟨e + 1, by rw [he, pow_succ, mul_comm]⟩

/-- If 5 divides the first degree and 3 does not, some odd prime
divides the second degree. Powers of two have a four-cycle modulo 15. -/
theorem successor_has_odd_divisor {r : ℕ} (h₅ : 5 ∣ r) (h₃ : ¬ 3 ∣ r) :
    ∃ p : ℕ, Nat.Prime p ∧ 2 < p ∧ p ∣ r + 1 := by
  by_contra! h
  obtain ⟨e, he⟩ := power_of_two_of_no_odd_divisor (r + 1) (Nat.succ_pos _) h
  have orbit : ∀ j : ℕ, 2 ^ j % 15 = 1 ∨ 2 ^ j % 15 = 2 ∨
      2 ^ j % 15 = 4 ∨ 2 ^ j % 15 = 8 := by
    intro j
    induction j with
    | zero => decide
    | succ j ih =>
      rw [pow_succ]
      omega
  have hit := orbit e
  rw [← he] at hit
  omega

private theorem order_zero_iff {p n : ℕ} [Fact p.Prime] (hn : 0 < n) :
    offsetOrder p n = 0 ↔ ¬ p ∣ n := by
  have test : p ∣ n ↔ (n : ℤ) = 0 ∨ 1 ≤ offsetOrder p n := by
    have a := padicValInt_dvd_iff (p := p) 1 (n : ℤ)
    rw [pow_one] at a
    change p ∣ n ↔ (n : ℤ) = 0 ∨ 1 ≤ padicValInt p (n : ℤ)
    rw [← a]
    norm_cast
  omega

/-- The first digit is present exactly at a multiple, including the
prime itself. The statement is independent of all subsequent digits. -/
theorem depth_positive_iff {p K m : ℕ} [Fact p.Prime] (hK : 0 < K) :
    0 < markedDepth p K m ↔ p ∣ m := by
  have first : marked p 0 m ↔ p ∣ m := by
    refine ⟨fun h ↦ h.1, fun hd ↦ ⟨hd, Or.inr ?_⟩⟩
    rw [show (0 : ℕ) + 1 = 1 by rfl, pow_one]
    exact (Nat.modEq_zero_iff_dvd.mpr hd).trans
      (Nat.modEq_zero_iff_dvd.mpr (dvd_refl p)).symm
  rw [depth_eq, ← first, marked_iff]
  split_ifs <;> omega

/-- A whole class of fixed lower flanks has the obstruction, including
values strictly larger than both tested primes. Only the first two
entries at 3 and 5 and unit successors through B are required. -/
theorem price_escapes_width {r K B m : ℕ} (hr : 0 < r) (hK : 0 < K)
    (res : m % 15 = 5)
    (h₃ : offsetOrder 3 r = twinDepth 3 K m)
    (h₅ : offsetOrder 5 r = twinDepth 5 K m)
    (units : ∀ q : ℕ, Nat.Prime q → 2 < q → q ≤ B →
      padicValInt q ((r : ℤ) + 1) = 0) :
    ∃ q : ℕ, Nat.Prime q ∧ B < q ∧ q ≤ r + 1 ∧ q ∣ r + 1 := by
  let _ : Fact (Nat.Prime 3) := ⟨by decide⟩
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have h3 : ¬ 3 ∣ r := by
    apply (order_zero_iff (p := 3) hr).mp
    rw [h₃, twinDepth]
    have l := depth_positive_iff (p := 3) (m := m) hK
    have u := depth_positive_iff (p := 3) (m := m + 2) hK
    omega
  have h5 : 5 ∣ r := by
    by_contra hu
    have hz := (order_zero_iff (p := 5) hr).mpr hu
    rw [h₅, twinDepth] at hz
    have large := (depth_positive_iff (p := 5) (m := m) hK).mpr (by omega)
    omega
  obtain ⟨q, hq, ho, hd⟩ := successor_has_odd_divisor h5 h3
  refine ⟨q, hq, ?_, Nat.le_of_dvd (by omega) hd, hd⟩
  by_contra! hle
  let _ : Fact q.Prime := ⟨hq⟩
  have hz : offsetOrder q (r + 1) = 0 := by
    rw [offsetOrder, Nat.cast_add, Nat.cast_one, units q hq ho hle]
  exact (order_zero_iff (p := q) (Nat.succ_pos r)).mp hz hd

/-- Capping both observations back to K recovers the old local entry.
Only one marked branch can be nonempty because an odd prime cannot
divide both flanks. The self-factor still contributes the full cap. -/
theorem pair_cap_restrict {p K L m : ℕ} [hp : Fact p.Prime] (ho : 2 < p) (kl : K ≤ L) :
    min K (twinDepth p L m) = twinDepth p K m := by
  have digit (x : ℕ) : min K (markedDepth p L x) = markedDepth p K x := by
    rw [depth_eq, depth_eq]
    split_ifs <;> omega
  have left := digit m
  have right := digit (m + 2)
  unfold twinDepth
  by_cases h : 0 < L
  · have a := depth_positive_iff (p := p) (m := m) h
    have b := depth_positive_iff (p := p) (m := m + 2) h
    have sep : ¬ (p ∣ m ∧ p ∣ m + 2) := by
      rintro ⟨hl, hr⟩
      have ht := Nat.dvd_sub hr hl
      rw [Nat.add_sub_cancel_left] at ht
      exact Nat.not_dvd_of_pos_of_lt (by decide) ho ht
    omega
  · omega

/-- Increase both width and precision at the original m. Reducing either
CRT representative to the old K digits gives the same residue. The extra
digit used to price the successor may change at the cap. -/
theorem shared_digits_agree {P Q : Finset ℕ} {K L m r s : ℕ}
    (sub : P ⊆ Q) (pr : ∀ p ∈ Q, Nat.Prime p) (odd : ∀ p ∈ Q, 2 < p)
    (kl : K ≤ L)
    (hr : ∀ p ∈ P, r ≡ p ^ twinDepth p K m [MOD p ^ (twinDepth p K m + 1 + K)])
    (hs : ∀ p ∈ Q, s ≡ p ^ twinDepth p L m [MOD p ^ (twinDepth p L m + 1 + L)]) :
    ∀ p ∈ P, r ≡ s [MOD p ^ K] := by
  intro p hp
  letI : Fact p.Prime := ⟨pr p (sub hp)⟩
  have low := (hr p hp).of_dvd (pow_dvd_pow p (by omega : K ≤ twinDepth p K m + 1 + K))
  have high := (hs p (sub hp)).of_dvd (pow_dvd_pow p (by omega : K ≤ twinDepth p L m + 1 + L))
  refine low.trans (Nat.ModEq.trans ?_ high.symm)
  have cap := pair_cap_restrict (m := m) (odd p (sub hp)) kl
  by_cases e : twinDepth p L m ≤ K
  · rw [min_eq_right e] at cap
    rw [cap]
  · have eq : twinDepth p K m = K := by omega
    rw [eq]
    exact (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)).trans
      (Nat.modEq_zero_iff_dvd.mpr (pow_dvd_pow p (by omega))).symm

/-- Finite CRT degrees cannot stabilize to one positive natural degree
with these exact first and second jump charges at every odd prime. -/
theorem no_fixed_degree_five_seven {K : ℕ} (hK : 0 < K) :
    ¬ ∃ r : ℕ, 0 < r ∧ ∀ p : ℕ, Nat.Prime p → 2 < p →
      offsetOrder p r = twinDepth p K 5 ∧ padicValInt p ((r : ℤ) + 1) = 0 := by
  rintro ⟨r, hr, hp⟩
  obtain ⟨q, _, hi, lo, _⟩ := price_escapes_width (B := r + 1) (m := 5) hr hK (by decide)
    (hp 3 (by decide) (by decide)).1 (hp 5 (by decide) (by decide)).1
    (fun p pr odd _ ↦ (hp p pr odd).2)
  exact (Nat.not_lt.mpr lo) hi

end Core.PrimePowerSubdivision

end DegreeLimitCheck


section EscapeAuditCheck

#print axioms Core.PrimePowerSubdivision.successor_has_odd_divisor
#print axioms Core.PrimePowerSubdivision.depth_positive_iff
#print axioms Core.PrimePowerSubdivision.pair_cap_restrict
#print axioms Core.PrimePowerSubdivision.shared_digits_agree
#print axioms Core.PrimePowerSubdivision.price_escapes_width
#print axioms Core.PrimePowerSubdivision.no_fixed_degree_five_seven

end EscapeAuditCheck
