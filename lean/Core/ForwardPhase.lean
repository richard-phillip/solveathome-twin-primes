import Core.DualOffset

/-!
# A direction test on the roots of one compatible branch

At modulus M the point is represented by its angle numerator in [0,M).
Doubling the modulus has two possible lifts, in opposite half circles.
We use exact integer comparisons throughout. The cutoff for the phase test
may depend on the starting denominator.
-/

namespace Core.ForwardPhase

open Core.PrimePowerSubdivision Core.DualOffset

/-- Canonical coordinates for a point of the inverse limit. -/
structure Branch where
  val : ℕ → ℕ
  zero : val 0 = 0
  lt : ∀ n, 0 < n → val n < n
  reduce : ∀ n N, 0 < n → 0 < N → n ∣ N → val N % n = val n

def ofNat (m : ℕ) : Branch where
  val n := if n = 0 then 0 else m % n
  zero := rfl
  lt n hn := by simpa [hn.ne'] using Nat.mod_lt m hn
  reduce n N hn hN hd := by simpa [hn.ne', hN.ne'] using Nat.mod_mod_of_dvd m hd

@[simp] theorem ofNat_val (m n : ℕ) (hn : 0 < n) : (ofNat m).val n = m % n := by
  simp [ofNat, hn.ne']

/-- The initial ray d = 1 is shared by all rays through divisibility.
Their individual starting times can be arbitrarily different. -/
def forward (x : Branch) (B : ℕ) : Prop :=
  ∀ d : ℕ, 0 < d → ∃ K : ℕ, ∀ k ≥ K,
    B < x.val (d * 2 ^ k) ∧ 2 * x.val (d * 2 ^ k) < d * 2 ^ k

/-- On doubling, the lower half keeps the old representative. -/
theorem lower_lift (x : Branch) {n : ℕ} (hn : 0 < n) :
    2 * x.val (n * 2) < n * 2 ↔ x.val (n * 2) = x.val n := by
  have h := x.reduce n (n * 2) hn (by omega) (dvd_mul_right _ _)
  constructor
  · intro low
    rwa [Nat.mod_eq_of_lt (by omega : x.val (n * 2) < n)] at h
  · intro same
    rw [same]
    have := x.lt n hn
    omega

private theorem frozen (x : Branch) (B : ℕ) (h : forward x B) (d : ℕ) (hd : 0 < d) :
    ∃ K a : ℕ, B < a ∧ ∀ k ≥ K, x.val (d * 2 ^ k) = a := by
  obtain ⟨K, hk⟩ := h d hd
  refine ⟨K, x.val (d * 2 ^ K), (hk K le_rfl).1, ?_⟩
  intro k hge
  induction k, hge using Nat.le_induction with
  | base => rfl
  | succ k hle ih =>
    have low := (hk (k + 1) (by omega)).2
    rw [pow_succ, ← Nat.mul_assoc] at low ⊢
    exact ((lower_lift x (Nat.mul_pos hd (by positivity))).mp low).trans ih

/-- A compatible choice of roots represents one future natural exactly
when it eventually occupies the forward half above B on every ray. -/
theorem forward_iff (x : Branch) (B : ℕ) :
    forward x B ↔ ∃ m : ℕ, B < m ∧ ∀ d : ℕ, 0 < d → x.val d = m % d := by
  constructor
  · intro h
    obtain ⟨K, m, hm, spine⟩ := frozen x B h 1 (by decide)
    refine ⟨m, hm, ?_⟩
    intro d hd
    obtain ⟨L, a, _, ray⟩ := frozen x B h d hd
    let k := K + L + a
    have small : a < 2 ^ k := lt_of_le_of_lt (by unfold k; omega) (Nat.lt_pow_self (by decide))
    have same := x.reduce (2 ^ k) (d * 2 ^ k) (by positivity) (by positivity) (dvd_mul_left _ _)
    have root := spine k (by unfold k; omega)
    rw [one_mul] at root
    rw [ray k (by unfold k; omega), Nat.mod_eq_of_lt small, root] at same
    have proj := x.reduce d (d * 2 ^ k) hd (by positivity) (dvd_mul_right _ _)
    rw [ray k (by unfold k; omega), same] at proj
    exact proj.symm
  · rintro ⟨m, hm, repr⟩ d hd
    refine ⟨2 * m, ?_⟩
    intro k hk
    have big : 2 * m < d * 2 ^ k :=
      lt_of_lt_of_le (lt_of_le_of_lt hk (Nat.lt_pow_self (by decide)))
        (Nat.le_mul_of_pos_left _ hd)
    rw [repr _ (by positivity), Nat.mod_eq_of_lt (by omega : m < d * 2 ^ k)]
    exact ⟨hm, big⟩

/-- Which of the d rotations above the binary coordinate did we take? -/
def winding (x : Branch) (d k : ℕ) : ℕ := x.val (d * 2 ^ k) / 2 ^ k

theorem split_phase (x : Branch) {d : ℕ} (hd : 0 < d) (k : ℕ) :
    x.val (d * 2 ^ k) = x.val (2 ^ k) + 2 ^ k * winding x d k ∧ winding x d k < d := by
  have proj := x.reduce (2 ^ k) (d * 2 ^ k) (by positivity) (by positivity) (dvd_mul_left _ _)
  unfold winding
  constructor
  · rw [← proj, Nat.mod_add_div]
  · exact (Nat.div_lt_iff_lt_mul (by positivity)).mpr (x.lt _ (by positivity))

/-- Advancing the common input also advances each root with its own wrap. -/
def advance (x : Branch) (a : ℕ) : Branch where
  val n := if n = 0 then 0 else (x.val n + a) % n
  zero := rfl
  lt n hn := by simp [hn.ne', Nat.mod_lt _ hn]
  reduce n N hn hN hd := by
    simp only [if_neg hn.ne', if_neg hN.ne', Nat.mod_mod_of_dvd _ hd]
    have proj : x.val N ≡ x.val n [MOD n] := by
      show x.val N % n = x.val n % n
      rw [x.reduce n N hn hN hd, Nat.mod_eq_of_lt (x.lt n hn)]
    exact proj.add_right a

/-- Both flanks have exactly the same rotation label once +2 fits in
the binary cell. The visible change is confined to the inner phase. -/
theorem winding_offset (x : Branch) {d k : ℕ} (hd : 0 < d) (room : x.val (2 ^ k) + 2 < 2 ^ k) :
    winding (advance x 2) d k = winding x d k := by
  have pos : 0 < d * 2 ^ k := by positivity
  obtain ⟨split, small⟩ := split_phase x hd k
  have fits : x.val (d * 2 ^ k) + 2 < d * 2 ^ k := by
    calc
      _ = x.val (2 ^ k) + 2 + 2 ^ k * winding x d k := by rw [split]; omega
      _ < 2 ^ k + 2 ^ k * winding x d k := Nat.add_lt_add_right room _
      _ = 2 ^ k * (winding x d k + 1) := by ring
      _ ≤ d * 2 ^ k := by rw [Nat.mul_comm d]; exact Nat.mul_le_mul_left _ small
  change (if d * 2 ^ k = 0 then 0 else (x.val (d * 2 ^ k) + 2) % (d * 2 ^ k)) / 2 ^ k = _
  rw [if_neg pos.ne', Nat.mod_eq_of_lt fits, split, Nat.add_right_comm,
      Nat.add_mul_div_left _ _ (by positivity), Nat.div_eq_of_lt room, zero_add]

/-- Once the binary coordinate holds still the remaining rotation is
the inverse of doubling modulo any odd d. -/
theorem rotate (x : Branch) {d : ℕ} (hd : 0 < d) (odd : d.Coprime 2)
    (k : ℕ) (still : x.val (2 ^ (k + 1)) = x.val (2 ^ k)) :
    winding x d k ≡ 2 * winding x d (k + 1) [MOD d] := by
  have same : x.val (d * 2 ^ k) ≡ x.val (d * 2 ^ (k + 1)) [MOD d] := by
    unfold Nat.ModEq
    rw [x.reduce _ _ hd (by positivity) (dvd_mul_right _ _),
        x.reduce _ _ hd (by positivity) (dvd_mul_right _ _)]
  rw [(split_phase x hd k).1, (split_phase x hd (k + 1)).1, still, pow_succ,
      Nat.mul_assoc] at same
  exact Nat.ModEq.cancel_left_of_coprime (odd.pow_right k)
    (Nat.ModEq.add_left_cancel' _ same)

/-- Deeper refinement cannot repair a nonzero winding after the common
binary coordinate has stabilized. -/
theorem zero_winding_iff (x : Branch) {d : ℕ} (hd : 0 < d) (odd : d.Coprime 2)
    (k : ℕ) (still : x.val (2 ^ (k + 1)) = x.val (2 ^ k)) :
    winding x d k = 0 ↔ winding x d (k + 1) = 0 := by
  have h := rotate x hd odd k still
  constructor
  · intro hz
    rw [hz] at h
    have eq : winding x d (k + 1) ≡ 0 [MOD d] :=
      Nat.ModEq.cancel_left_of_coprime odd (by simpa using h.symm)
    exact Nat.eq_zero_of_dvd_of_lt (Nat.modEq_zero_iff_dvd.mp eq) (split_phase x hd _).2
  · intro hz
    rw [hz, mul_zero] at h
    exact Nat.eq_zero_of_dvd_of_lt (Nat.modEq_zero_iff_dvd.mp h) (split_phase x hd _).2

/-- The lower coordinate and its translate are evaluated on the same
branch. Each test reads only the prime power it can observe. -/
def compatiblePair (x : Branch) : Prop :=
  ∀ p k : ℕ, Nat.Prime p → pairWith And 2 (localFlank p k) (x.val (p ^ (k + 1)))

private theorem read_congr {p k a b : ℕ} (h : a ≡ b [MOD p ^ (k + 1)]) :
    localFlank p k a ↔ localFlank p k b := by
  unfold localFlank
  rw [h.dvd_iff (dvd_pow_self p (by omega : k + 1 ≠ 0))]
  exact or_congr_right ⟨h.symm.trans, h.trans⟩

private theorem read_offset (p k m : ℕ) :
    pairWith And 2 (localFlank p k) (m % (p ^ (k + 1))) ↔
      pairWith And 2 (localFlank p k) m := by
  have h : m % (p ^ (k + 1)) ≡ m [MOD p ^ (k + 1)] := Nat.mod_mod _ _
  exact and_congr (read_congr h) (read_congr (h.add_right 2))

/-- This equivalence isolates the open existence input. -/
theorem forward_pair_iff (B : ℕ) :
    (∃ x : Branch, compatiblePair x ∧ forward x B) ↔
      ∃ m : ℕ, B < m ∧ pairWith And 2 exposed m := by
  constructor
  · rintro ⟨x, hx, hf⟩
    obtain ⟨m, hm, repr⟩ := (forward_iff x B).mp hf
    refine ⟨m, hm, (expose_pair m).mpr ?_⟩
    intro T k p hp _
    have hit := hx p k hp
    rw [repr _ (pow_pos hp.pos _), read_offset] at hit
    exact (local_readout p k m).mp hit
  · rintro ⟨m, hm, hit⟩
    refine ⟨ofNat m, ?_, (forward_iff _ _).mpr ⟨m, hm, ofNat_val m⟩⟩
    intro p k hp
    rw [ofNat_val m _ (pow_pos hp.pos _)]
    exact (read_offset p k m).mpr ((local_readout p k m).mpr
      ((expose_pair m).mp hit p k p hp le_rfl))

/-- Only the existential direction test remains to be supplied on each tail. -/
theorem late_phase_iff :
    (∀ B : ℕ, ∃ x : Branch, compatiblePair x ∧ forward x B) ↔
      ∀ B : ℕ, ∃ m : ℕ, B < m ∧ Nat.Prime m ∧ Nat.Prime (m + 2) := by
  rw [← forward_returns_iff]
  exact forall_congr' forward_pair_iff

/-- The backward unit and its +2 translate are units at every prime. -/
def backwardUnit : Branch where
  val n := n - 1
  zero := rfl
  lt _ hn := by omega
  reduce n N hn hN hd := by
    have h : N - 1 ≡ n - 1 [MOD n] := by
      apply Nat.ModEq.add_right_cancel' 1
      rw [Nat.sub_add_cancel (by omega : 1 ≤ N), Nat.sub_add_cancel hn]
      exact (Nat.modEq_zero_iff_dvd.mpr hd).trans
        (Nat.modEq_zero_iff_dvd.mpr (dvd_refl n)).symm
    change (N - 1) % n = (n - 1) % n at h
    rwa [Nat.mod_eq_of_lt (by omega : n - 1 < n)] at h

theorem backward_passes : compatiblePair backwardUnit := by
  intro p k hp
  let M := p ^ (k + 1)
  have hM : 0 < M := pow_pos hp.pos _
  have div : p ∣ M := dvd_pow_self p (by omega : k + 1 ≠ 0)
  have h₁ : ¬ p ∣ M - 1 := by
    intro h
    have bad := Nat.dvd_sub div h
    rw [show M - (M - 1) = 1 by omega] at bad
    exact hp.not_dvd_one bad
  have h₂ : ¬ p ∣ M - 1 + 2 := by
    intro h
    have bad := Nat.dvd_sub h div
    rw [show M - 1 + 2 - M = 1 by omega] at bad
    exact hp.not_dvd_one bad
  exact ⟨Or.inl h₁, Or.inl h₂⟩

theorem backward_fails (B : ℕ) : ¬ forward backwardUnit B := by
  intro hf
  obtain ⟨K, hK⟩ := hf 1 (by decide)
  have h := (hK (K + 1) (by omega)).2
  have big : K + 1 < 2 ^ (K + 1) := Nat.lt_pow_self (by decide)
  change 2 * (1 * 2 ^ (K + 1) - 1) < 1 * 2 ^ (K + 1) at h
  omega

end Core.ForwardPhase
