import Core.MarkedDepth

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
