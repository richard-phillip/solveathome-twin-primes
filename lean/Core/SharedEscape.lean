import Core.TwinDepth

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
