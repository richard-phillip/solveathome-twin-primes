import Core.PrimeDialytika

/-!
# Prime Moire Loop (Minimal Twin & Open-Square Markov Formulation)

Minimal vertical Lean 4 companion for the Prime Moire Markov loop:
- Advances `t = 2 -> infinity` via `Core.PrimeDialytika.actuate`.
- From primorial period `P` (`M05`), forms both `add_unity` (`P + 1`)
  and `sub_unity` (`P - 1`).
- `twin_join` (`AND`): `Nat.Prime (P + 1) ∧ Nat.Prime (P - 1)`.
- `either_prime_or` (`OR`): `Nat.Prime (P + 1) ∨ Nat.Prime (P - 1)`
  (and on incoming prime `p` in the `2..infinity` loop, removes
  the prime shadow `1/2` at `p = 2` or `2/p` at odd `p >= 3`).
- `ostinato_open_squares_never_covered`: proves for every finite
  iteration `N`, `0 < (openCenters (actuate N).period).card` and
  `supply * period = (openCenters period).card` (Markov non-exhaustion).

Calibration: non-exhaustion of open centers and unbounded coprime
flanks (`dialytika_coprime_flanks`) are proven below; global infinitude
of twin primes (`AND` firing infinitely often) remains OPEN.
-/

namespace Euclid

namespace PrimeMoireLoop

/--
`U04+` (Add Unity): right flank candidate `P + 1`.
-/
def add_unity
  (period : ℕ) :
  ℕ :=
  period + 1

/--
`U04-` (Subtract Unity): left flank candidate `P - 1`.
-/
def sub_unity
  (period : ℕ) :
  ℕ :=
  period - 1

/--
`AND` Join: both `P + 1` and `P - 1` are prime (`Twin`).
-/
def twin_join
  (period : ℕ) :
  Prop :=
  Nat.Prime (add_unity period)
  ∧ Nat.Prime (sub_unity period)

/--
`OR` Condition: either `P + 1` or `P - 1` is prime.
-/
def either_prime_or
  (period : ℕ) :
  Prop :=
  Nat.Prime (add_unity period)
  ∨ Nat.Prime (sub_unity period)

/--
Every `AND` twin immediately satisfies the `OR` condition.
-/
theorem twin_implies_or
  (period : ℕ)
  (h_twin : twin_join period) :
  either_prime_or period := by
  exact
    Or.inl h_twin.1

/--
Incoming prime `p >= 2` shadow fraction removed from the ostinato:
`1/2` at `p = 2` (since `+1 ≡ -1 mod 2`), and `2/p` for odd `p >= 3`.
-/
def prime_shadow
  (p : ℕ) :
  ℚ :=
  if p == 2 then
    (1 : ℚ) / 2
  else
    (2 : ℚ) / (p : ℚ)

/--
`S08` (Remove Shadow / Shade):
attenuates surviving open-square supply by `1 - prime_shadow p`.
-/
def remove_shadow
  (sol : ℚ)
  (p : ℕ) :
  ℚ :=
  (1 - prime_shadow p) * sol

/--
For every prime `p`, removing its shadow strictly preserves positivity:
`0 < 1 - prime_shadow p`.
-/
theorem shadow_factor_pos
  (p : ℕ)
  (hp : Nat.Prime p) :
  0 < 1 - prime_shadow p := by
  unfold prime_shadow
  by_cases h2 : p = 2
  · subst h2
    norm_num
  · have hb : (p == 2) = false :=
      beq_false_of_ne h2
    have hge3 : 3 ≤ p := by
      have := hp.two_le
      omega
    simp only [
      hb,
      Bool.false_eq_true,
      ↓reduceIte
    ]
    have hp_pos : (0 : ℚ) < (p : ℚ) := by
      positivity
    have h2lt : (2 : ℚ) < (p : ℚ) := by
      exact_mod_cast
        (show 2 < p by omega)
    rw [sub_pos, div_lt_one hp_pos]
    exact h2lt

/--
Markov Conservation (`t = 2 -> infinity`):
At every step `step`, surviving `supply` is strictly positive and
satisfies `supply * period = (openCenters period).card`.
-/
theorem markov_loop_invariant
  (step : ℕ) :
  let state :=
    Core.PrimeDialytika.actuate step
  state.t = step + 1
    ∧ 0 < state.supply
    ∧ 0 < state.period
    ∧ state.supply * (state.period : ℚ)
      = ((Core.PrimeDialytika.openCenters
          state.period).card : ℚ) := by
  rcases
    Core.PrimeDialytika.prepare_invariants step
  with ⟨
    ht,
    hsup,
    hper,
    hcons,
    _,
    _,
    _,
    _
  ⟩
  exact ⟨
    ht,
    hsup,
    hper,
    hcons
  ⟩

/--
Non-Exhaustion of Open Squares:
As the Markov chain advances `2 .. infinity`, every finite fold
leaves at least one open square `(openCenters period).card > 0`
unshaded in the ostinato.
-/
theorem ostinato_open_squares_never_covered
  (step : ℕ) :
  0 < (Core.PrimeDialytika.openCenters
    (Core.PrimeDialytika.actuate step).period).card := by
  rcases
    markov_loop_invariant step
  with ⟨
    _,
    hsup,
    hper,
    hcons
  ⟩
  have hpos :
    (0 : ℚ)
    < ((Core.PrimeDialytika.openCenters
        (Core.PrimeDialytika.actuate step).period).card : ℚ) := by
    rw [← hcons]
    exact
      mul_pos
        hsup
        (by exact_mod_cast hper)
  exact_mod_cast hpos

/--
Unbounded Open-Square Flank Witness:
At every step `N`, non-exhaustion guarantees a center `t` (`N < t + 1`)
whose left and right flanks `t - 1`, `t + 1` have least prime factors `> N`.
(Note: this certifies coprime open squares, not twin primality.)
-/
theorem unbounded_coprime_open_squares
  (N : ℕ) :
  ∃ t : ℕ,
    N < t + 1
    ∧ Nat.Prime (t - 1).minFac
    ∧ N < (t - 1).minFac
    ∧ Nat.Prime (t + 1).minFac
    ∧ N < (t + 1).minFac := by
  exact
    Core.PrimeDialytika.dialytika_coprime_flanks
      N

/--
Concrete witness trace up to step `N`: returns
`(t, P, N_minus, N_plus, twin_AND, either_OR, sol, open_squares_card)`.
-/
def run_moire_trace
  (steps : ℕ) :
  List (ℕ × ℕ × ℕ × ℕ × Bool × Bool × ℚ × ℕ) :=
  (List.range steps).map fun k =>
    let st :=
      Core.PrimeDialytika.actuate (k + 1)
    let p := st.period
    let np := decide (Nat.Prime (p + 1))
    let nm := decide (Nat.Prime (p - 1))
    let tw := np && nm
    let orf := np || nm
    let oc :=
      (Core.PrimeDialytika.openCenters p).card
    (
      st.t,
      p,
      p - 1,
      p + 1,
      tw,
      orf,
      st.supply,
      oc
    )

#eval run_moire_trace 10

end PrimeMoireLoop

end Euclid
