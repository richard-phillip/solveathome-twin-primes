import MoireRotate

/-!
# BriseSoleil

In this directory set `LEAN_PATH` to `.` and build the three modules in order:

    lean -o Beat.olean Beat.lean
    lean -o MoireRotate.olean MoireRotate.lean
    lean BriseSoleil.lean

To try the operators, put these expressions inside the BriseSoleil namespace:

    #eval scan (wheel 4) 1 30 2
    #eval lookahead 89 3 3

The wheel is the strict periodic test. Shadow uses proper multiples beginning
at twice the prime. They agree on the tail used by the scan (gap_iff_no_shadow).

The physical center is t, the upper address is q = t+1, and the cyclic array
uses zero-based indices. Part II.4 rules out a cover of the full period.
Part II.5 leaves window_child open. See the axiom audit below.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

/-!
## Part I. Construction
-/

/--
Divisor definition of primality, local so the file also runs without Mathlib.
-/
def Prime (p : ℕ) : Prop :=
  2 ≤ p ∧ ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p

theorem Prime.two_le {p : ℕ} (hp : Prime p) : 2 ≤ p :=
  hp.1

theorem prime_iff (p : ℕ) :
    Prime p ↔ 2 ≤ p ∧ ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p :=
  Iff.rfl

private theorem proper_factor {x : ℕ} (hx : 2 ≤ x) (h : ¬ Prime x) :
    ∃ d k : ℕ, 2 ≤ d ∧ 2 ≤ k ∧ x = d * k := by
  have bad : ¬ ∀ d : ℕ, d ∣ x → d = 1 ∨ d = x := fun all => h ⟨hx, all⟩
  obtain ⟨d, hd⟩ := Classical.not_forall.mp bad
  have div : d ∣ x := Classical.byContradiction fun no => hd fun e => False.elim (no e)
  obtain ⟨k, he⟩ := div
  have wrong := fun eq => hd (fun _ => eq)
  refine ⟨d, k, ?_, ?_, he⟩
  · cases d with
    | zero => simp at he; omega
    | succ d => exact Nat.succ_le_succ (show 1 ≤ d by
        cases d with
        | zero => exact False.elim (wrong (Or.inl rfl))
        | succ d => omega)
  · cases k with
    | zero => simp at he; omega
    | succ k =>
      by_cases h0 : k = 0
      · subst k
        rw [Nat.mul_one] at he
        exact False.elim (wrong (Or.inr he.symm))
      · omega

private theorem prime_factor {x : ℕ} (hx : 2 ≤ x) :
    ∃ r : ℕ, Prime r ∧ r ∣ x := by
  induction x using Nat.strongRecOn with
  | ind x ih =>
    by_cases h : Prime x
    · exact ⟨x, h, Nat.dvd_refl _⟩
    obtain ⟨d, k, hd, hk, e⟩ := proper_factor hx h
    have lt := Nat.mul_le_mul_left d hk
    obtain ⟨r, hr, div⟩ := ih d (by omega) hd
    exact ⟨r, hr, Nat.dvd_trans div ⟨k, e⟩⟩

private theorem small_factor {x : ℕ} (hx : 2 ≤ x) (h : ¬ Prime x) :
    ∃ r : ℕ, Prime r ∧ r ∣ x ∧ r * r ≤ x := by
  obtain ⟨d, k, hd, hk, rfl⟩ := proper_factor hx h
  by_cases le : d ≤ k
  · obtain ⟨r, hr, div⟩ := prime_factor hd
    have lb := Nat.le_of_dvd (by omega) div
    exact ⟨r, hr, Nat.dvd_mul_right_of_dvd div k, Nat.mul_le_mul lb (by omega)⟩
  · obtain ⟨r, hr, div⟩ := prime_factor hk
    have lb := Nat.le_of_dvd (by omega) div
    exact ⟨r, hr, Nat.dvd_mul_left_of_dvd div d, Nat.mul_le_mul (by omega) lb⟩

def TwinCenter (t : ℕ) : Prop :=
  Prime (t - 1) ∧ Prime (t + 1)

inductive Side where
  | minus
  | plus

def flank (t : ℕ) : Side → ℕ
  | .minus => t - 1
  | .plus => t + 1

/--
n denotes the prime value. Its composite shadow begins at the multiple 2n.
-/
def Casts (n t : ℕ) (side : Side) : Prop :=
  n ∣ flank t side ∧ 2 * n ≤ flank t side

theorem shadow_starts_at_two (n t : ℕ) (side : Side) (hn : Prime n) :
    Casts n t side ↔ ∃ k : ℕ, 2 ≤ k ∧ flank t side = n * k := by
  constructor
  · rintro ⟨⟨k, hk⟩, h⟩
    refine ⟨k, ?_, hk⟩
    have := hn.two_le
    apply Classical.byContradiction
    intro hsmall
    have hle := Nat.mul_le_mul_left n (show k ≤ 1 by omega)
    omega
  · rintro ⟨k, hk, he⟩
    exact ⟨⟨k, he⟩, by rw [he, Nat.mul_comm n k]; exact Nat.mul_le_mul_right n hk⟩

def Shadow (cutoff t : ℕ) : Prop :=
  ∃ p : ℕ, Prime p ∧ p ≤ cutoff ∧ ∃ side : Side, Casts p t side

/--
Subtract all non-twins from the infinite dual, retaining the same center.
-/
def Remainder (t : ℕ) : Prop :=
  ∀ cutoff : ℕ, ¬ Shadow cutoff t

theorem remainder_iff_twin {t : ℕ} (ht : 3 ≤ t) :
    Remainder t ↔ TwinCenter t := by
  have test (side : Side) : Prime (flank t side) ↔
      ∀ p : ℕ, Prime p → ¬ Casts p t side := by
    have hm : 2 ≤ flank t side := by cases side <;> simp [flank] <;> omega
    constructor
    · intro prime p hp hit
      have eq := prime.2 p hit.1
      have := hp.two_le
      have := hit.2
      omega
    · intro h
      apply Classical.byContradiction
      intro bad
      obtain ⟨p, hp, div, sq⟩ := small_factor hm bad
      exact h p hp ⟨div, Nat.le_trans (Nat.mul_le_mul_right p hp.two_le) sq⟩
  constructor
  · intro h
    exact ⟨(test .minus).mpr fun p hp hit => h p ⟨p, hp, (Nat.le_refl _), .minus, hit⟩,
      (test .plus).mpr fun p hp hit => h p ⟨p, hp, (Nat.le_refl _), .plus, hit⟩⟩
  · rintro ⟨lo, hi⟩ _ ⟨p, hp, _, side, hit⟩
    cases side with
    | minus => exact (test .minus).mp lo p hp hit
    | plus => exact (test .plus).mp hi p hp hit

/-!
## Part II.1. Unit generator and harmonic lift
-/

def generator (k : ℕ) : ℕ :=
  k + 1

theorem unit_phase (k : ℕ) :
    generator k % 1 = 0 :=
  Nat.mod_one _

theorem beyond (T : ℕ) :
    ∃ k : ℕ, T < generator k :=
  ⟨T, Nat.lt_succ_self _⟩

/--
A sampled harmonic, abstract over its target so the file needs no analysis library.
For a circle frequency ξ the samples are exp(2πiξt).
-/
structure Harmonic (A : Type) [Mul A] where
  sample : ℕ → A
  shift : ∀ t d, sample (t + d) = sample t * sample d

def bohr {A : Type} [Mul A] (ξ : Harmonic A) (t : ℕ) : A :=
  ξ.sample t

theorem harmonic_shift {A : Type} [Mul A] (ξ : Harmonic A) (t d : ℕ) :
    bohr ξ (t + d) = bohr ξ t * bohr ξ d :=
  ξ.shift t d

def dc : Harmonic ℕ :=
  ⟨fun _ => 1, fun _ _ => rfl⟩

/-!
## Part II.2–3. Arbitrary T, exhaustion and finite lookahead
-/

/--
Assume the infinite shadow exhausts every center beyond the chosen bound.
The cutoff is allowed to depend on the center.
-/
def Exhausted (T : ℕ) : Prop :=
  ∀ t : ℕ, T < t → 3 ≤ t → ∃ cutoff : ℕ, Shadow cutoff t

theorem exhausted_of_no_hit (T : ℕ) (noHit : ¬ ∃ t > T, TwinCenter t) :
    Exhausted T := by
  intro t ht h3
  apply Classical.byContradiction
  intro clear
  have rest : Remainder t := fun cutoff hit => clear ⟨cutoff, hit⟩
  exact noHit ⟨t, ht, (remainder_iff_twin h3).mp rest⟩

/--
Stage n has processed divisors through n+1. Each extra stage is one
lookahead step. A composite step leaves the same set of gaps.
-/
def Gap (n t : ℕ) : Prop :=
  beatAt (wheel n) (t + 1) = .complexRest

/--
The generator enters at 1. Incoming fold n+2 strikes the upper address
q and the lower address q−2 simultaneously.
-/
theorem fold_gap (n t : ℕ) (ht : 2 ≤ t) :
    Gap (n + 1) t ↔ Gap n t ∧ ¬ (n + 2) ∣ t + 1 ∧ ¬ (n + 2) ∣ t - 1 := by
  simp only [Gap, beatAt, Nat.add_sub_cancel, wheel, step, fold, Beat.fold_eq_complexRest_iff]
  have hd := dual_clear (n + 2) t (by omega) ht
  have old := wheel_states n t
  have fresh := dual_states (n + 2) t
  cases old <;> cases fresh <;> simp_all

theorem gap_iff (n t : ℕ) (ht : 2 ≤ t) :
    Gap n t ↔ ∀ d : ℕ, 2 ≤ d → d ≤ n + 1 → ¬ d ∣ t + 1 ∧ ¬ d ∣ t - 1 := by
  induction n with
  | zero =>
    constructor
    · intro _ d h l; omega
    · intro _; rfl
  | succ n ih =>
    rw [fold_gap _ _ ht, ih]
    constructor
    · intro h d hd hle
      by_cases he : d = n + 2
      · subst d; exact h.2
      · exact h.1 d hd (by omega)
    · intro h
      exact ⟨fun d hd hle => h d hd (by omega), h (n + 2) (by omega) (by omega)⟩

/--
On this tail neither flank can equal a processed factor.
-/
theorem gap_iff_no_shadow (n t : ℕ) (ht : n + 3 ≤ t) :
    Gap n t ↔ ¬ Shadow (n + 1) t := by
  rw [gap_iff n t (by omega)]
  constructor
  · rintro h ⟨p, hp, hle, s, cast⟩
    cases s with
    | minus => exact (h p hp.two_le hle).2 cast.1
    | plus => exact (h p hp.two_le hle).1 cast.1
  · intro clear d hd hle
    obtain ⟨r, hp, hr⟩ := prime_factor hd
    have hpd := Nat.le_of_dvd (show 0 < d by omega) hr
    have avoid (s : Side) : ¬ d ∣ flank t s := by
      intro div
      have hlt : r < flank t s := by cases s <;> simp [flank] <;> omega
      obtain ⟨k, hk⟩ := Nat.dvd_trans hr div
      have hk2 : 2 ≤ k := by
        apply Classical.byContradiction
        intro hsmall
        have := Nat.mul_le_mul_left r (show k ≤ 1 by omega)
        omega
      exact clear ⟨r, hp, by omega, s,
        (shadow_starts_at_two _ _ _ hp).mpr ⟨k, hk2, hk⟩⟩
    exact ⟨avoid .plus, avoid .minus⟩

/--
Trial division is finite. The proposition above keeps its divisor formulation.
-/
def isPrime (p : ℕ) : Bool :=
  (2 ≤ p) && (List.range p).all (fun d => decide (2 ≤ d → ¬ d ∣ p))

theorem isPrime_iff (p : ℕ) :
    isPrime p = true ↔ Prime p := by
  simp only [isPrime, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.mem_range]
  constructor
  · rintro ⟨hp, test⟩
    refine ⟨hp, fun d hd => ?_⟩
    have := Nat.le_of_dvd (by omega : 0 < p) hd
    by_cases h : 2 ≤ d ∧ d < p
    · exact False.elim (test d h.2 h.1 hd)
    · by_cases he : d = 0
      · subst d; simp at hd; omega
      · omega
  · rintro ⟨hp, divisors⟩
    exact ⟨hp, fun d lt hd hit => by have := divisors d hit; omega⟩

/--
The old period is repeated only for incoming primes.
-/
def period : ℕ → ℕ
  | 0 => 1
  | n + 1 => if isPrime (n + 2) then period n * (n + 2) else period n

theorem period_pos (n : ℕ) :
    0 < period n := by
  induction n with
  | zero => exact Nat.zero_lt_one
  | succ n ih =>
    rw [period]
    split
    · exact Nat.mul_pos ih (by omega)
    · exact ih

theorem period_contains (n p : ℕ) (hp : Prime p) (hle : p ≤ n + 1) :
    p ∣ period n := by
  have := hp.two_le
  induction n with
  | zero => omega
  | succ n ih =>
    rw [period]
    by_cases e : p = n + 2
    · subst p
      rw [if_pos ((isPrime_iff _).mpr hp)]
      exact Nat.dvd_mul_left _ _
    · split
      · exact Nat.dvd_mul_right_of_dvd (ih (by omega)) _
      · exact ih (by omega)

theorem fresh_period (n p : ℕ) (hp : Prime p) (fresh : n + 1 < p) :
    Nat.Coprime p (period n) := by
  induction n with
  | zero => exact Nat.coprime_one_right p
  | succ n ih =>
    rw [period]
    split
    · apply (ih (by omega)).mul_right
      have h := hp.2 _ (Nat.gcd_dvd_left p (n + 2))
      have := Nat.le_of_dvd (show 0 < n + 2 by omega) (Nat.gcd_dvd_right p (n + 2))
      unfold Nat.Coprime
      omega
    · exact ih (by omega)

private theorem shifted_flank (t k m : ℕ) (ht : 2 ≤ t) (s : Side) :
    flank (t + k * m) s = flank t s + k * m := by
  cases s <;> simp [flank] <;> omega

theorem periodic_gap (n t k : ℕ) (ht : n + 3 ≤ t) :
    Gap n (t + k * period n) ↔ Gap n t := by
  rw [gap_iff_no_shadow n _ (by omega), gap_iff_no_shadow n _ ht]
  have eq : Shadow (n + 1) (t + k * period n) ↔ Shadow (n + 1) t := by
    have casts (p : ℕ) (hp : Prime p) (hle : p ≤ n + 1) (s : Side) :
        Casts p (t + k * period n) s ↔ Casts p t s := by
      have div := Nat.dvd_mul_left_of_dvd (period_contains n p hp hle) k
      have high : p < flank t s := by cases s <;> simp [flank] <;> omega
      unfold Casts
      rw [shifted_flank _ _ _ (by omega), Nat.dvd_add_left div]
      constructor
      · rintro ⟨d, _⟩
        obtain ⟨a, ha⟩ := d
        have ha2 : 2 ≤ a := by
          apply Classical.byContradiction
          intro low
          have := Nat.mul_le_mul_left p (show a ≤ 1 by omega)
          omega
        exact (shadow_starts_at_two _ _ _ hp).mpr ⟨a, ha2, ha⟩
      · rintro ⟨d, h⟩
        exact ⟨d, by omega⟩
    constructor
    · rintro ⟨p, hp, le, s, cast⟩
      exact ⟨p, hp, le, s, (casts p hp le s).mp cast⟩
    · rintro ⟨p, hp, le, s, cast⟩
      exact ⟨p, hp, le, s, (casts p hp le s).mpr cast⟩
  rw [eq]

/-!
## Part II.4. One full period, branches and spectral remainder
-/

/--
The first period past T where the strict periodic mask applies.
-/
def origin (T n : ℕ) : ℕ :=
  max (T + 1) (n + 3)

abbrev Branch (n : ℕ) :=
  Fin (period n)

def center (T n : ℕ) (b : Branch n) : ℕ :=
  origin T n + b.val

theorem center_bounds (T n : ℕ) (b : Branch n) :
    T < center T n b ∧ n + 3 ≤ center T n b ∧ center T n b < origin T n + period n := by
  have := b.isLt
  unfold center origin
  omega

def Incomplete (T n : ℕ) : Prop :=
  ∃ b : Branch n, Gap n (center T n b)

/--
Every full period has a slot whose physical center is a multiple of the period.
-/
theorem period_center (T n : ℕ) :
    ∃ b : Branch n, period n ∣ center T n b := by
  let m := period n
  let a := origin T n - 1
  have ha : origin T n = a + 1 := by unfold a origin; omega
  have hm : 0 < m := period_pos n
  have hmod := Nat.mod_lt a hm
  let b : Branch n := ⟨m - 1 - a % m, by change m - 1 - a % m < m; omega⟩
  refine ⟨b, a / m + 1, ?_⟩
  have h := Nat.mod_add_div a m
  change origin T n + (m - 1 - a % m) = m * (a / m + 1)
  rw [Nat.mul_add, Nat.mul_one]
  omega

/--
A processed prime divides the period. A strike on either flank of a
period multiple would therefore make that prime divide one.
-/
theorem strike_bound {T n p : ℕ} {b : Branch n} {s : Side}
    (multiple : period n ∣ center T n b) (hp : Prime p) (hle : p ≤ n + 1)
    (hit : Casts p (center T n b) s) :
    p ≤ 1 := by
  have div := Nat.dvd_trans (period_contains n p hp hle) multiple
  have big := (center_bounds T n b).2.1
  have one : p ∣ 1 := by
    cases s with
    | plus =>
      have strike : p ∣ center T n b + 1 := hit.1
      exact (Nat.dvd_add_right div).mp strike
    | minus =>
      have strike : p ∣ center T n b - 1 := hit.1
      have := Nat.dvd_sub div strike
      rwa [show center T n b - (center T n b - 1) = 1 by omega] at this
  exact Nat.le_of_dvd (by decide) one

theorem finite_gap (T n : ℕ) :
    Incomplete T n := by
  obtain ⟨b, multiple⟩ := period_center T n
  refine ⟨b, (gap_iff_no_shadow _ _ (center_bounds T n b).2.1).mpr ?_⟩
  rintro ⟨p, hp, hle, s, hit⟩
  have := strike_bound multiple hp hle hit
  have := hp.two_le
  omega

/--
Project the paired mask onto one harmonic. At frequency zero each gap has value one.
-/
def signal {A : Type} [Mul A] [OfNat A 0] (T n : ℕ) (b : Branch n) (ξ : Harmonic A) : A :=
  if wheel n (center T n b) = .complexRest then bohr ξ (center T n b) else 0

theorem spectral_remainder (T n : ℕ) :
    Incomplete T n ↔ ∃ b : Branch n, signal T n b dc ≠ 0 := by
  have same (b : Branch n) : signal T n b dc ≠ 0 ↔ Gap n (center T n b) := by
    simp [signal, Gap, beatAt, bohr, dc]
  exact ⟨fun ⟨b, h⟩ => ⟨b, (same b).mpr h⟩, fun ⟨b, h⟩ => ⟨b, (same b).mp h⟩⟩

/--
One logical branch of a purported full cover assigns a prime and a side
to each position in the period. Overlaps allow multiple assignments.
-/
structure CoverBranch (T n : ℕ) where
  factor : Branch n → ℕ
  side : Branch n → Side
  prime : ∀ b, Prime (factor b)
  processed : ∀ b, factor b ≤ n + 1
  hit : ∀ b, Casts (factor b) (center T n b) (side b)

/--
Both inequalities refer to the very same slot and assigned factor in a cover.
The slot is chosen before inspecting any assignment.
-/
structure BranchInequalities (T n : ℕ) where
  slot : Branch n
  multiple : period n ∣ center T n slot
  first_holds : ∀ branch : CoverBranch T n, 2 ≤ branch.factor slot
  second_holds : ∀ branch : CoverBranch T n, branch.factor slot ≤ 1

theorem supply_inequalities (T n : ℕ) :
    Nonempty (BranchInequalities T n) := by
  obtain ⟨b, multiple⟩ := period_center T n
  exact ⟨⟨b, multiple, fun branch => (branch.prime b).two_le,
    fun branch => strike_bound multiple (branch.prime b) (branch.processed b) (branch.hit b)⟩⟩

theorem incomplete_shadow (T n : ℕ) :
    Incomplete T n := by
  obtain ⟨bounds⟩ := supply_inequalities T n
  apply Classical.byContradiction
  intro full
  have hit (b : Branch n) : Shadow (n + 1) (center T n b) := by
    apply Classical.byContradiction
    intro clear
    exact full ⟨b, (gap_iff_no_shadow n _ (center_bounds T n b).2.1).mpr clear⟩
  let p := fun b => (hit b).choose
  have spec := fun b => (hit b).choose_spec
  let side := fun b => (spec b).2.2.choose
  let branch : CoverBranch T n :=
    ⟨p, side, fun b => (spec b).1, fun b => (spec b).2.1, fun b => (spec b).2.2.choose_spec⟩
  have lower := bounds.first_holds branch
  have upper := bounds.second_holds branch
  omega

/-!
## Part II.5. Finish the period, fold the next prime, rotate and certify
-/

def liftCenter (T n : ℕ) (b : Branch n) (k : Fin (n + 2)) : ℕ :=
  center T n b + k.val * period n

theorem lift_gap (T n : ℕ) (b : Branch n) (k : Fin (n + 2)) :
    Gap n (liftCenter T n b k) ↔ Gap n (center T n b) := by
  exact periodic_gap n _ k.val (center_bounds T n b).2.1

/--
Two different children cannot be struck on the same flank by the new prime.
-/
theorem unique_strike (T n : ℕ) (hp : Prime (n + 2)) (b : Branch n)
    (i j : Fin (n + 2)) (s : Side)
    (hi : n + 2 ∣ flank (liftCenter T n b i) s)
    (hj : n + 2 ∣ flank (liftCenter T n b j) s) : i = j := by
  let p := n + 2
  have cop := fresh_period n p hp (by unfold p; omega)
  have ht := (center_bounds T n b).2.1
  unfold liftCenter at hi hj
  rw [shifted_flank _ _ _ (by omega)] at hi hj
  have small (a c : ℕ) (ha : a < p) (hc : c < p)
      (da : p ∣ flank (center T n b) s + a * period n)
      (dc : p ∣ flank (center T n b) s + c * period n) : a ≤ c := by
    have div := Nat.dvd_sub da dc
    rw [Nat.add_sub_add_left, ← Nat.mul_sub_right_distrib] at div
    have h := cop.dvd_of_dvd_mul_right div
    by_cases pos : 0 < a - c
    · have := Nat.le_of_dvd pos h; omega
    · omega
  exact Fin.ext (Nat.le_antisymm (small _ _ i.isLt j.isLt hi hj)
    (small _ _ j.isLt i.isLt hj hi))

/--
Odd primes have two strike classes. Three children suffice to witness a gap.
At 2 the two strikes coincide, so one of the two children survives.
-/
theorem surviving_child (T n : ℕ) (hp : Prime (n + 2)) (b : Branch n)
    (live : Gap n (center T n b)) :
    ∃ k : Fin (n + 2), Gap (n + 1) (liftCenter T n b k) := by
  apply Classical.byContradiction
  intro dead
  have ht (k : Fin (n + 2)) : 2 ≤ liftCenter T n b k := by
    have := (center_bounds T n b).2.1
    unfold liftCenter
    omega
  have strike (k : Fin (n + 2)) : ∃ s : Side, n + 2 ∣ flank (liftCenter T n b k) s := by
    by_cases h : n + 2 ∣ liftCenter T n b k + 1
    · exact ⟨.plus, h⟩
    by_cases l : n + 2 ∣ liftCenter T n b k - 1
    · exact ⟨.minus, l⟩
    exact False.elim (dead ⟨k, (fold_gap n _ (ht k)).mpr ⟨(lift_gap T n b k).mpr live, h, l⟩⟩)
  let i : Fin (n + 2) := ⟨0, by omega⟩
  let j : Fin (n + 2) := ⟨1, by omega⟩
  have neq : i ≠ j := by simp [i, j]
  obtain ⟨s, hs⟩ := strike i
  obtain ⟨u, hu⟩ := strike j
  have diff : s ≠ u := by
    intro same
    subst u
    exact neq (unique_strike T n hp b i j s hs hu)
  by_cases even : n = 0
  · subst n
    have plus (k : Fin 2) (v : Side) (h : 2 ∣ flank (liftCenter T 0 b k) v) :
        2 ∣ flank (liftCenter T 0 b k) .plus := by
      have := ht k
      cases v <;> simp [flank] at * <;> omega
    exact neq (unique_strike T 0 hp b i j .plus (plus i s hs) (plus j u hu))
  · let k : Fin (n + 2) := ⟨2, by omega⟩
    obtain ⟨v, hv⟩ := strike k
    have a : v ≠ s := by
      intro same
      subst v
      have := congrArg Fin.val (unique_strike T n hp b k i s hv hs)
      simp [k, i] at this
    have c : v ≠ u := by
      intro same
      subst v
      have := congrArg Fin.val (unique_strike T n hp b k j u hv hu)
      simp [k, j] at this
    cases s <;> cases u <;> cases v <;> simp_all

abbrev Child (n : ℕ) :=
  Branch n × Fin (n + 2)

def physical (T n : ℕ) (c : Child n) : ℕ :=
  liftCenter T n c.1 c.2

def Leftmost (T n t : ℕ) : Prop :=
  (∃ c : Child n, physical T n c = t) ∧ Gap (n + 1) t ∧
    ∀ c : Child n, Gap (n + 1) (physical T n c) → t ≤ physical T n c

theorem leftmost_above {T n t : ℕ} (chosen : Leftmost T n t) :
    T < t ∧ n + 2 + 1 < t := by
  obtain ⟨c, rfl⟩ := chosen.1
  have h := center_bounds T n c.1
  have ht : center T n c.1 ≤ physical T n c := Nat.le_add_right _ _
  have clear := (gap_iff (n + 1) _ (by omega : 2 ≤ physical T n c)).mp chosen.2.1
  have avoid := (clear (n + 2) (by omega) (Nat.le_refl _)).2
  have ne : physical T n c - 1 ≠ n + 2 := fun eq => avoid (by rw [eq]; exact Nat.dvd_refl _)
  omega

/--
Enumeration of a complete fold in physical coordinates.
-/
theorem child_range (T n t : ℕ) :
    (∃ c : Child n, physical T n c = t) ↔
      origin T n ≤ t ∧ t < origin T n + period n * (n + 2) := by
  let m := period n
  have hm : 0 < m := period_pos n
  constructor
  · rintro ⟨⟨b,k⟩, rfl⟩
    have hi := Nat.mul_le_mul_left m (show k.val + 1 ≤ n + 2 from k.isLt)
    rw [Nat.mul_add, Nat.mul_one, Nat.mul_comm m k.val] at hi
    have lo := b.isLt
    change origin T n ≤ origin T n + b.val + k.val * m ∧
      origin T n + b.val + k.val * m < origin T n + m * (n + 2)
    change b.val < m at lo
    omega
  · rintro ⟨lo, hi⟩
    let i := t - origin T n
    have bound : i < m * (n + 2) := by change t - origin T n < period n * (n + 2); omega
    let b : Branch n := ⟨i % m, Nat.mod_lt _ hm⟩
    let k : Fin (n + 2) := ⟨i / m, Nat.div_lt_of_lt_mul bound⟩
    refine ⟨(b,k), ?_⟩
    change origin T n + i % m + i / m * m = t
    rw [Nat.mul_comm (i / m), Nat.add_assoc, Nat.mod_add_div, Nat.add_sub_of_le lo]

/--
The first input is the lower flank of the first center. Padding two beats
keeps exactly p complete copies of the old period, including the last pair.
-/
def liveCenters (T n : ℕ) : List ℕ :=
  let upper := paddedRange (origin T n - 1) (period n * (n + 2)) 2
  (upper.filter (fun q => beatAt (wheel (n + 1)) q == .complexRest)).map (· - 1)

def leftmost? (T n : ℕ) : Option ℕ :=
  (liveCenters T n).min?

theorem live_iff (T n t : ℕ) :
    t ∈ liveCenters T n ↔ (∃ c : Child n, physical T n c = t) ∧ Gap (n + 1) t := by
  have ha : 1 ≤ origin T n := by unfold origin; omega
  rw [child_range]
  simp only [liveCenters, List.mem_map, List.mem_filter, paddedRange, valid_iff, beq_iff_eq]
  constructor
  · rintro ⟨q, ⟨bounds, live⟩, eq⟩
    have he : q = t + 1 := by omega
    rw [he] at live
    exact ⟨⟨by omega, by omega⟩, live⟩
  · rintro ⟨⟨lo, hi⟩, gap⟩
    exact ⟨t + 1, ⟨⟨by omega, by omega⟩, gap⟩, Nat.add_sub_cancel _ _⟩

theorem leftmost_iff (T n t : ℕ) :
    leftmost? T n = some t ↔ Leftmost T n t := by
  rw [leftmost?, List.min?_eq_some_iff, live_iff]
  constructor
  · rintro ⟨⟨hc, live⟩, least⟩
    exact ⟨hc, live, fun c gap => least _ ((live_iff _ _ _).mpr ⟨⟨c, rfl⟩, gap⟩)⟩
  · rintro ⟨hc, live, least⟩
    refine ⟨⟨hc, live⟩, ?_⟩
    intro x hx
    obtain ⟨⟨c, rfl⟩, gap⟩ := (live_iff _ _ _).mp hx
    exact least c gap

theorem leftmost_exists (T n : ℕ) (hp : Prime (n + 2)) (gaps : Incomplete T n) :
    ∃ t : ℕ, Leftmost T n t := by
  obtain ⟨b, gap⟩ := gaps
  obtain ⟨k, live⟩ := surviving_child T n hp b gap
  have mem := (live_iff T n _).mpr ⟨⟨(b, k), rfl⟩, live⟩
  cases eq : (liveCenters T n).min? with
  | none => rw [List.min?_eq_none_iff.mp eq] at mem; contradiction
  | some t => exact ⟨t, (leftmost_iff _ _ _).mp eq⟩

/--
Bounded lookahead reuses only its explicit arguments. Stage n folds in n+2.
-/
def lookahead (T start depth : ℕ) : List (ℕ × ℕ) :=
  (List.range' start depth).filterMap fun n =>
    if isPrime (n + 2) then (leftmost? T n).map (fun t => (n + 2, t)) else none

/--
Each returned entry is the physical minimum at the indicated prime fold.
The input depth counts ranks, so a composite step consumes a rank without a row.
-/
theorem lookahead_iff (T start depth p t : ℕ) :
    (p,t) ∈ lookahead T start depth ↔
      ∃ n : ℕ, start ≤ n ∧ n < start + depth ∧ p = n + 2 ∧ Prime p ∧ Leftmost T n t := by
  rw [lookahead, List.mem_filterMap]
  constructor
  · rintro ⟨n, mem, found⟩
    obtain ⟨i, hi, eq⟩ := List.mem_range'.mp mem
    rw [Nat.one_mul] at eq
    split at found
    · rename_i yes
      obtain ⟨x, hx, pair⟩ := Option.map_eq_some_iff.mp found
      cases pair
      exact ⟨n, by omega, by omega, rfl, (isPrime_iff _).mp yes, (leftmost_iff _ _ _).mp hx⟩
    · contradiction
  · rintro ⟨n, lo, hi, rfl, hp, least⟩
    refine ⟨n, List.mem_range'.mpr ⟨n - start, by omega, by simp; omega⟩, ?_⟩
    rw [if_pos ((isPrime_iff _).mpr hp), (leftmost_iff _ _ _).mpr least]
    rfl

/--
Both flanks exceed p and the upper flank is below the next prime's square.
-/
def Window (p t : ℕ) : Prop :=
  p + 1 < t ∧ ∀ r : ℕ, Prime r → p < r → t + 1 < r * r

theorem certify {p t : ℕ} (hp : 2 ≤ p) (w : Window p t) (g : Gap (p - 1) t) :
    TwinCenter t := by
  have above := w.1
  have clear := (gap_iff (p - 1) t (by omega)).mp g
  have test (s : Side) : Prime (flank t s) := by
    have hsize : 2 ≤ flank t s ∧ flank t s ≤ t + 1 := by
      cases s <;> simp [flank] <;> omega
    apply Classical.byContradiction
    intro composite
    obtain ⟨r, hr, hit, lo⟩ := small_factor hsize.1 composite
    have bound : r ≤ p := by
      apply Classical.byContradiction
      intro big
      have hi := w.2 r hr (by omega)
      omega
    have free := clear r hr.two_le (by omega)
    cases s with
    | minus => exact free.2 hit
    | plus => exact free.1 hit
  exact ⟨test .minus, test .plus⟩

/--
The incoming prime is p = n+2. The window reads the decoded center.
-/
def Visit (T : ℕ) : Prop :=
  ∃ n : ℕ, Prime (n + 2) ∧ ∃ t : ℕ, Leftmost T n t ∧
    Window (n + 2) (recover (period (n + 1)) (align (period (n + 1)) t))

/--
At one prime fold, some child survives below the square of the next prime.
The child need not minimize the center. The origin supplies the lower edge.
-/
def WindowChild (T : ℕ) : Prop :=
  ∃ n : ℕ, Prime (n + 2) ∧ ∃ c : Child n,
    Gap (n + 1) (physical T n c) ∧
    ∀ r : ℕ, Prime r → n + 2 < r → physical T n c + 1 < r * r

/--
OPEN: under the exhaustion assumption, find a surviving child inside the
physical window for the given T. The fold may depend on T.
-/
theorem window_child (T : ℕ) (exhaust : Exhausted T) :
    WindowChild T := by
  sorry

/--
The minimum in the same fold inherits the upper bound of any surviving child.
-/
theorem finite_lookahead (T : ℕ) (found : WindowChild T)
    (sweep : ∀ n : ℕ, Prime (n + 2) → ∃ t : ℕ, Leftmost T n t) :
    ∃ n : ℕ, Prime (n + 2) ∧ ∃ t : ℕ, Leftmost T n t ∧
      ∀ r : ℕ, Prime r → n + 2 < r → t + 1 < r * r := by
  obtain ⟨n, hp, c, live, bound⟩ := found
  obtain ⟨t, chosen⟩ := sweep n hp
  have least := chosen.2.2 c live
  refine ⟨n, hp, t, chosen, ?_⟩
  intro r hr above
  exact Nat.lt_of_le_of_lt (Nat.succ_le_succ least) (bound r hr above)

theorem rotate_into_window (T : ℕ) (found : WindowChild T)
    (gaps : ∀ n : ℕ, ∃ b : Branch n, signal T n b dc ≠ 0) : Visit T := by
  have sweep (n : ℕ) (hp : Prime (n + 2)) : ∃ t : ℕ, Leftmost T n t :=
    leftmost_exists T n hp ((spectral_remainder T n).mpr (gaps n))
  obtain ⟨n, hp, t, chosen, inRange⟩ := finite_lookahead T found sweep
  refine ⟨n, hp, t, chosen, ?_⟩
  rw [recover_align]
  exact ⟨(leftmost_above chosen).2, inRange⟩

theorem visit_gives_twin (T : ℕ) (visit : Visit T) :
    ∃ t > T, TwinCenter t := by
  obtain ⟨n, hp, t, chosen, window⟩ := visit
  rw [recover_align] at window
  exact ⟨t, (leftmost_above chosen).1, certify hp.two_le window chosen.2.1⟩

/--
Conditional on window_child, the one open step.
-/
theorem twin_primes :
    ∀ T : ℕ, ∃ t > T, TwinCenter t := by
  intro T
  apply Classical.byContradiction
  intro noHit
  have exhaust := exhausted_of_no_hit T noHit
  have gaps := fun n => (spectral_remainder T n).mp (incomplete_shadow T n)
  exact noHit (visit_gives_twin T (rotate_into_window T (window_child T exhaust) gaps))

/-!
## Finite lookahead check
-/

example : lookahead 89 3 3 = [(5,90), (7,102)] := by
  decide

-- The first lookahead row survives but is already beyond the next square.
example : Leftmost 89 3 90 ∧ ¬ Window 5 90 := by
  constructor
  · exact (leftmost_iff _ _ _).mp (by decide)
  · intro claim
    have := claim.2 7 ((isPrime_iff _).mp (by decide)) (by decide)
    omega

-- The following prime fold has an actual gap below the next square.
example : Leftmost 89 5 102 ∧ Window 7 102 := by
  constructor
  · exact (leftmost_iff _ _ _).mp (by decide)
  · refine ⟨by decide, ?_⟩
    intro r hr h
    have next : 11 ≤ r := by
      by_cases hr' : r < 11
      · have cases' : r = 8 ∨ r = 9 ∨ r = 10 := by omega
        rcases cases' with rfl | rfl | rfl <;>
          rw [← isPrime_iff] at hr <;> contradiction
      · omega
    have := Nat.mul_le_mul next next
    omega

end BriseSoleil

#print axioms BriseSoleil.supply_inequalities
#print axioms BriseSoleil.incomplete_shadow
#print axioms BriseSoleil.finite_gap
#print axioms BriseSoleil.leftmost_exists
#print axioms BriseSoleil.lookahead_iff
#print axioms BriseSoleil.finite_lookahead
#print axioms BriseSoleil.rotate_into_window
#print axioms BriseSoleil.visit_gives_twin
#print axioms BriseSoleil.window_child
#print axioms BriseSoleil.twin_primes
