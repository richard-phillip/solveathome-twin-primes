import Mathlib.Data.Nat.Totient
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Core.Beat

/-!
🔐
# Euclid: Minimum Markov-Chain Transpilation of the Infinitude Proof

Euclid's proof of infinitely many primes in Elements 9.20 as a Markov Chain.
- `supply : ℚ` tracks surviving prime signal on the dual `period : ℕ` from the
  unit generator with period 1.
- Each prime `p` scales `supply` by a ratio of `(p-1)/p`.
- Each nonprime `p` leaves `supply` unchanged.
- Non-exhaustion (`0 < supply`) and `supply * period = φ(period)` force an
  unhit witness `> N`.
🔐
-/

namespace Euclid

/--
🔐
Markov state accumulated from `2 .. t`.
Result described in the Dialytika from folding ostinatos 2 through t, inclusive.
🔐
-/
structure MarkovState where
  /-- Distance of the observation head from the origin at the instant step -/
  t : ℕ
  /-- The prime signal remaining -/
  supply : ℚ
  /-- The length of the accumulated cycle -/
  period : ℕ

/--
🔐
Initial state on dual at `t = 1`, the "signal generator".
🔐
-/
def begin : MarkovState :=
  {
    t := 1,      -- begin at unity
    supply := 1, -- with complete prime signal
    period := 1  -- and a base frequency of one
  }

/--
🔐
Observe the primality (`Beat`) state of the next position.
🔐
-/
def observe (state : MarkovState) : Core.Beat × ℚ :=
  let next_position := state.t + 1
  if Nat.Prime next_position then
    (Core.Beat.primeNode, (1 : ℚ) / (next_position : ℚ))
  else
    (Core.Beat.composite, 0)

/--
🔐
Advance one Markov transition from the state observed at `t`.

                         scale signal by twin
               ┌────←──── shadow of harmonic  ←───☀️────┐
               |           factor  `n` at `t`         prime
               ↓                                        ↑
            /‾‾‾‾‾\                                      ?
Begin ────→  State  ─────────→  ↪️ Advance ──────────→  🔍 Observe
            \_____/                                     ?
               ↑                                        ↓
               |                                     Not prime
               └────←─────────── No change ←──────🌘────┘
🔐
-/
def advance
  (state : MarkovState)
  (observed : Core.Beat)
  (shadow : ℚ) : MarkovState :=
  let next_position := state.t + 1
  match observed with
  | .primeNode =>
    { t := next_position
      supply := (1 - shadow) * state.supply

      period := next_position * state.period }
  | .composite =>
    { state with t := next_position
    }
  | .complexRest | .primeRest =>
    { state with t := next_position
    }

/--
🔐
Set the Markov chain into action without end.
🔐
-/
def actuate : ℕ → MarkovState
  | 0 => begin
  | iteration + 1 =>
    let state := actuate iteration
    let (beat, shadow) := observe state
    advance state beat shadow

/--
## Core Imperator

Markov non-exhaustion (`0 < supply`),
wheel conservation (`supply * period = φ(period)`),
and exact prime coverage of `2 .. iteration + 1`.
-/
theorem prepare_invariants (iteration : ℕ) :
    let step := actuate iteration
    step.t = iteration + 1
      ∧ 0 < step.supply
      ∧ 0 < step.period
      ∧ step.supply * (step.period : ℚ) = ((step.period.totient : ℕ) : ℚ)
      ∧ (∀ p, Nat.Prime p → p ≤ step.t → p ∣ step.period)
      ∧ (∀ p, Nat.Prime p → p ∣ step.period → p ≤ step.t) :=
  by induction iteration with
  | zero =>
    refine ⟨
      rfl,                           -- step count in Lean reflexivity syntax
      by norm_num [actuate, begin],  -- positive supply
      by decide,                     -- positive period
      by norm_num [actuate, begin],  -- supply * period = φ
      ?_,                            -- primes divide period
      ?_                             -- converse bound
    ⟩
    · intro p prime less_or_equal_to_one
      have := prime.two_le
      change p ≤ 1 at less_or_equal_to_one
      omega
    · intro p prime p_divides_one
      exfalso
      exact prime.not_dvd_one p_divides_one
  | succ prev prev_inv =>
    rcases prev_inv with ⟨
      iteration,            -- step count
      supply,               -- positive supply
      period,               -- positive period
      totient_conservation, -- supply * period = φ
      prime_divides_period, -- primes divide period
      converse_bound        -- no prime > t divides period
    ⟩
    unfold actuate observe
    dsimp only
    rw [iteration]
    by_cases prime_next : Nat.Prime (prev + 2)
    · simp only [prime_next, ↓reduceIte, advance, iteration]
      have shadow_lt_one : (1 : ℚ) / ((prev + 2 : ℕ) : ℚ) < 1 :=
        (div_lt_one (by positivity)).mpr
          (by exact_mod_cast prime_next.one_lt)

      have not_dvd_period :
        ¬ (prev + 2)
        ∣ (actuate prev).period
        := fun hdvd =>
        absurd (
          converse_bound (prev + 2) prime_next hdvd
        ) (by omega)
      have coprime_period :
        Nat.Coprime
        (prev + 2)
        (actuate prev).period
        :=
        prime_next.coprime_iff_not_dvd.mpr not_dvd_period
      refine ⟨
        trivial,                                           -- step count
        mul_pos (sub_pos.mpr shadow_lt_one) supply,        -- positive supply
        Nat.mul_pos prime_next.pos period,                 -- positive period
        ?_,                                                -- supply * period = φ
        ?_,                                                -- primes divide period
        ?_                                                 -- converse bound
      ⟩
      · rw [
          Nat.totient_mul
          coprime_period,
          Nat.totient_prime
          prime_next
        ]
        push_cast [Nat.Prime.one_le prime_next]
        rw [← totient_conservation]
        have hm0 : ((prev : ℚ) + 2) ≠ 0 := by positivity
        field_simp
        ring
      · intro p hpp hle
        rcases Nat.eq_or_lt_of_le hle with rfl | hlt
        · exact dvd_mul_right _ _
        · exact dvd_mul_of_dvd_right (prime_divides_period p hpp (by omega)) _
      · intro p hpp hdvd
        rcases hpp.dvd_mul.mp hdvd with h1 | h2
        · exact Nat.le_of_dvd prime_next.pos h1
        · exact le_trans (converse_bound p hpp h2) (by omega)
    · simp only [
        prime_next,
        ↓reduceIte,
        advance,
        iteration
      ]
      refine ⟨
        trivial,              -- step count
        supply,               -- positive supply
        period,               -- positive period
        totient_conservation, -- supply * period = φ
        ?_,                   -- primes divide period
        ?_                    -- converse bound
      ⟩
      · intro p hpp hle
        rcases Nat.eq_or_lt_of_le hle with rfl | hlt
        · exact absurd hpp prime_next
        · exact prime_divides_period p hpp (by omega)
      · intro p hpp hdvd
        exact le_trans (converse_bound p hpp hdvd) (by omega)

/--
## The Proof

Positive surviving Markov supply (`0 < supply`) forces a non-empty set of
coprime residues in `Finset.range period`, yielding a prime `> N`.
-/
theorem euclid_infinitude (N : ℕ) : ∃ p, Nat.Prime p ∧ N < p := by
  rcases prepare_invariants N with ⟨
    iteration_eq,         -- step count
    supply_positive,      -- positive supply
    period_positive,      -- positive period
    totient_conservation, -- supply * period = φ
    prime_divides_period, -- primes divide period
    _                     -- converse unused
  ⟩
  have totient_pos : 0 < (actuate N).period.totient := by
    exact_mod_cast (
      totient_conservation ▸ mul_pos supply_positive
        (by exact_mod_cast period_positive)
        :
        (0 : ℚ) < (((actuate N).period.totient : ℕ) : ℚ)
    )
  rw [
    Nat.totient_eq_card_coprime,
    Finset.card_pos
  ] at totient_pos

  -- Unpack existential into witness `residue` and proof `in_coprimes`.
  rcases totient_pos with ⟨
    residue,
    in_coprimes
  ⟩

  -- Rewrite `in_coprimes` in place using only `filter` and `range` lemmas.
  simp only [
    Finset.mem_filter,
    Finset.mem_range
  ] at in_coprimes

  -- `: T := proof` proves `hcop`; `.mpr` is `←` of `iff`, `.2` is right `∧`.
  have hcop : (actuate N).period.Coprime (residue + 2 * (actuate N).period) :=
    (
      Nat.coprime_add_mul_right_right
      (actuate N).period
      residue
      2
    ).mpr in_coprimes.2

  /-
  Define `factor` as the least prime factor of
  `residue + 2 * (actuate N).period`.
  -/
  set factor := (residue + 2 * (actuate N).period).minFac
  have factor_prime : Nat.Prime factor := Nat.minFac_prime (by omega)
  have factor_gt : N < factor := by
    by_contra hle
    exact factor_prime.not_dvd_one
      (hcop.symm ▸ Nat.dvd_gcd (Nat.minFac_dvd _) (
        prime_divides_period factor factor_prime (by omega)
      ))
  exact ⟨
    factor,
    factor_prime,
    factor_gt
  ⟩

end Euclid
