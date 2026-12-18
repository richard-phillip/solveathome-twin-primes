import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Positivity
import Core.BeatDialytika

/-!
🔐
# PrimeDyalitika: Minimum Markov-Chain Transpilation of the Two-Beat Ostinato

The centered PrimeDyalitika ostinato as a three-headed Markov Chain.
- `supply : ℚ` tracks surviving twin signal on the dual `period : ℕ` from the
  unit generator with period 1.
- At destination `t + 1`, the left and right heads test `t` and `t + 2`.
  The center head actualizes `primeTwin` exactly when both flanks are prime.
- Each incoming prime `p = t + 1` hits beats `-1` and `+1` modulo `p`.
  Its shadow is `1/2` at `2`, where the hits coincide, and `2/p` at odd primes.
- Non-exhaustion (`0 < supply`) holds at every finite step.
🔐
-/

namespace Core.PrimeDyalitika

/--
🔐
Markov state accumulated by observing centers `2 .. t`.
The accumulated period uses the primes through `t`.
🔐
-/
structure MarkovState where
  /-- Distance of the observation head from the origin at the instant step -/
  t : ℕ
  /-- The twin signal remaining -/
  supply : ℚ
  /-- The length of the accumulated cycle -/
  period : ℕ
  /-- The beat of the most recently observed center -/
  beat : Core.BeatDialytika := Core.BeatDialytika.new .complexRest .complexRest

/--
🔐
Initial state on dual at `t = 1`, the "signal generator".
🔐
-/
def begin : MarkovState :=
  {
    t := 1,      -- begin at unity
    supply := 1, -- with complete twin signal
    period := 1  -- and a base frequency of one
  }

private def primeThroughSqrt (position : ℕ) : Bool :=
  decide (2 ≤ position ∧ ∀ d < position.sqrt + 1, 2 ≤ d → ¬ d ∣ position)

private theorem primeThroughSqrt_iff (position : ℕ) :
    primeThroughSqrt position = true ↔ Nat.Prime position := by
  rw [primeThroughSqrt, decide_eq_true_eq, Nat.prime_def_le_sqrt]
  exact and_congr_right fun _ =>
    ⟨fun h d hd hle => h d (Nat.lt_succ_of_le hle) hd,
     fun h d hlt hd => h d hd (Nat.le_of_lt_succ hlt)⟩

/--
🔐
Observe the `BeatDialytika` state at the destination and its harmonic shadow.
Test both ±1 flanks using the exclusive divisor bound `sqrt(position) + 1`.
🔐
-/
def observe (state : MarkovState) : Core.BeatDialytika × ℚ :=
  let destination := state.t + 1
  let leftBeat :=
    if primeThroughSqrt state.t then Core.Beat.primeNode else Core.Beat.composite
  let rightBeat :=
    if primeThroughSqrt (destination + 1) then Core.Beat.primeNode else Core.Beat.composite
  let beat := Core.BeatDialytika.new leftBeat rightBeat
  if Nat.Prime destination then
    (
      beat,
      (if destination = 2
          then (1 : ℚ)
          else 2
      ) / (destination : ℚ)
    )
  else
    (beat, 0)

theorem observe_primeTwin_iff (state : MarkovState) :
    (observe state).1.state = .primeTwin ↔ Nat.Prime state.t ∧ Nat.Prime (state.t + 1 + 1) := by
  by_cases prime_destination : Nat.Prime (state.t + 1) <;>
    by_cases left_prime : Nat.Prime state.t <;>
    by_cases right_prime : Nat.Prime (state.t + 1 + 1) <;>
    simp [observe, prime_destination, primeThroughSqrt_iff, left_prime, right_prime]

/--
🔐
Advance one Markov transition from the state observed at `t`.

             ┌─────────────────────────────────────────────────────────←no 🌘─┐
             |                              |                                ↑
             |                            no 🌘                               ↑
             |                            /‾‾‾‾‾\                             ↑
             |                           ✅certify     apply                  ↑
             |←─────────────────────────    twin  ←───shadow ───yes─☀️─prime 🔍┐
             |                            \_____/      `t+1`                  ↑
             |                                ↑                               ↑
             |                                ↑                               ↑
             |                               scale                     scale  ↑
             |                           by shadow                 by shadow  ↑
             |                            of `t+1`                   of `t-1` ↑
             |                                ↑                               ↑
             |                                ↑                               ↑
             |                            yes ☀️                          yes ☀️
             |                                ↑                               ↑
             ↓─←─ no change ←─────no 🌘←── prime 🔍 ----------- no 🌘--- prime 🔍
             |                                  Rt↑                       Lt? ↑
          /‾‾‾‾‾\                                                             ↑
Begin ──→  State  ─────────────→  ↪️ Advance ───────────→ Observe:────────────┘
          \_____/
🔐
-/
def advance
  (state : MarkovState)
  (observed : Core.BeatDialytika)
  (shadow : ℚ) : MarkovState :=
  let next_position := state.t + 1
  if shadow = 0 then
    { state with t := next_position
                 beat := observed }
  else
    { t := next_position
      supply := (1 - shadow) * state.supply

      period := next_position * state.period
      beat := observed }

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

Markov non-exhaustion (`0 < supply`) and
exact prime coverage of `2 .. iteration + 1`.
-/
theorem prepare_invariants (iteration : ℕ) :
    let step := actuate iteration
    step.t = iteration + 1
      ∧ 0 < step.supply
      ∧ 0 < step.period
      ∧ (∀ p, Nat.Prime p → p ≤ step.t → p ∣ step.period)
      ∧ (∀ p, Nat.Prime p → p ∣ step.period → p ≤ step.t) :=
  by induction iteration with
  | zero =>
    refine ⟨
      rfl,                           -- step count in Lean reflexivity syntax
      by norm_num [actuate, begin],  -- positive supply
      by decide,                     -- positive period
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
      prime_divides_period, -- primes divide period
      converse_bound        -- no prime > t divides period
    ⟩
    unfold actuate observe
    dsimp only
    rw [iteration]
    by_cases prime_next : Nat.Prime (prev + 2)
    · have shadow_pos :
          0 < (if prev + 2 = 2 then (1 : ℚ) else 2) / ((prev + 2 : ℕ) : ℚ) := by
        split_ifs <;> positivity
      simp only [prime_next, ↓reduceIte, advance, iteration, ne_of_gt shadow_pos]
      have shadow_lt_one :
          (if prev + 2 = 2 then (1 : ℚ) else 2) / ((prev + 2 : ℕ) : ℚ) < 1 := by
        have position_pos : (0 : ℚ) < ((prev + 2 : ℕ) : ℚ) := by positivity
        apply (div_lt_one position_pos).mpr
        split_ifs with position_two
        · exact_mod_cast (by omega : 1 < prev + 2)
        · exact_mod_cast (by omega : 2 < prev + 2)
      refine ⟨
        trivial,                                           -- step count
        mul_pos (sub_pos.mpr shadow_lt_one) supply,        -- positive supply
        Nat.mul_pos prime_next.pos period,                 -- positive period
        ?_,                                                -- primes divide period
        ?_                                                 -- converse bound
      ⟩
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
        ?_,                   -- primes divide period
        ?_                    -- converse bound
      ⟩
      · intro p hpp hle
        rcases Nat.eq_or_lt_of_le hle with rfl | hlt
        · exact absurd hpp prime_next
        · exact prime_divides_period p hpp (by omega)
      · intro p hpp hdvd
        exact le_trans (converse_bound p hpp hdvd) (by omega)


end Core.PrimeDyalitika
