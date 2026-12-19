# Minimal Prime Moiré Loop

Visual architecture: [euclid-moire.svg](../lean/euclid-moire.svg)  
Verified Lean 4 source: [PrimeMoireLoop.lean](../lean/gemini/Euclid/PrimeMoireLoop.lean)

---

## Core Relations & Calibration

$$
P = \prod_{p \in \{p\}} p, \qquad n^+ = P + 1, \qquad n^- = P - 1
$$

$$
\text{Twin}(P) \iff \text{Prime}(n^+) \land \text{Prime}(n^-) \qquad (\text{AND join})
$$

$$
\text{RemoveShadow}(p): \quad \mathrm{Sol}' = \mathrm{Sol} \cdot \left(1 - \delta_p\right), \quad
\delta_p = \begin{cases} 1/2 & p = 2, \\ 2/p & p \ge 3 \end{cases}
$$

- **Proven (Ostinato Non-Exhaustion):** Because $0 < 1 - \delta_p$ for every prime $p \ge 2$ and $\mathrm{Sol} \cdot P = |\mathrm{openCenters}(P)|$ at every step of the $t = 2 \to \infty$ Markov loop (`markov_loop_invariant`), we have $0 < |\mathrm{openCenters}(P)|$ for every finite fold (`ostinato_open_squares_never_covered`). No finite or unbounded sweep from $2$ upward can cover all open centers of the ostinato tile, yielding arbitrarily large centers whose flanks $t \pm 1$ have least prime divisors $> N$ (`unbounded_coprime_open_squares`).
- **Open:** Whether the `AND` join (`Prime(n^+) ∧ Prime(n^-)`, or `.primeTwin` at $t \pm 1$) fires infinitely often (twin prime infinitude) remains **OPEN**.

---

## Concrete Trace (`t = 2 .. 11`, verified via `#eval run_moire_trace 10`)

| `t` | `P` (`M05`) | `n⁻ = P−1` | `n⁺ = P+1` | `AND` (Twin) | `OR` | `Sol` | `|openCenters(P)|` |
|---:|---:|---:|---:|:---:|:---:|:---:|---:|
| `2` | `2` | `1` | `3` | `false` | `true` | `1/2` | `1` |
| `3` | `6` | `5` | `7` | **`true`** | `true` | `1/6` | `1` |
| `4` | `6` | `5` | `7` | `true` | `true` | `1/6` | `1` |
| `5` | `30` | `29` | `31` | **`true`** | `true` | `1/10` | `3` |
| `6` | `30` | `29` | `31` | `true` | `true` | `1/10` | `3` |
| `7` | `210` | `209 = 11·19` | `211` | `false` | `true` | `1/14` | `15` |
| `8–10` | `210` | `209` | `211` | `false` | `true` | `1/14` | `15` |
| `11` | `2310` | `2309` | `2311` | **`true`** | `true` | `9/154` | `135` |

---

## Polyglot Implementation

### Tempo

```tempo
𒁄 Minimal Prime Moire & Twin Markov Loop
use tempo/math.

plex moire-state {
  * T00: position 2 -> infinity
  t, natural
  * P04: primes <= t
  primes, naturals
  * M05: ostinato period P
  period, natural
  * E06: open-square supply > 0
  sol, real
}

* U04+ & U04-: symmetric flank candidates around P
function add-unity from p, natural -> natural { p + 1 }
function sub-unity from p, natural -> natural { p - 1 }

* J_AND: certified twin pair when both flanks are prime
function twin-join from p, natural -> boolean {
  math.is-prime (add-unity p) and math.is-prime (sub-unity p)
}

* J_OR + S08: remove prime shadow from open-square supply
function remove-shadow from sol, real and-prime p, natural -> real {
  store (if p == 2 then 0.5 else 2.0 / real p) into shadow.
  (1.0 - shadow) * sol
}

function step-moire from state, moire-state -> moire-state {
  store state.t + 1 into next-t.
  if math.is-prime next-t then
    new moire-state from state
      t: next-t
      primes: state.primes.with next-t
      period: next-t * state.period
      sol: remove-shadow state.sol next-t
  else
    new moire-state from state
      t: next-t
}
```

---

### Python

```python
from fractions import Fraction
import math


def is_prime(n: int) -> bool:
    if n < 2:
        return False
    return all(n % d != 0 for d in range(2, math.isqrt(n) + 1))


def add_unity(P: int) -> int:   # U04+
    return P + 1


def sub_unity(P: int) -> int:   # U04-
    return P - 1


def twin_join(P: int) -> bool:  # AND
    return is_prime(add_unity(P)) and is_prime(sub_unity(P))


def either_or(P: int) -> bool:  # OR
    return is_prime(add_unity(P)) or is_prime(sub_unity(P))


def remove_shadow(sol: Fraction, p: int) -> Fraction:  # S08
    shadow = Fraction(1, 2) if p == 2 else Fraction(2, p)
    return (1 - shadow) * sol


def open_centers(P: int) -> list[int]:                 # G09
    return [
        k for k in range(P)
        if math.gcd(k - 1, P) == 1 and math.gcd(k + 1, P) == 1
    ]


def run_moire(max_t: int) -> None:
    P = 1
    sol = Fraction(1, 1)
    for t in range(2, max_t + 1):
        if is_prime(t):
            P *= t
            sol = remove_shadow(sol, t)
        assert sol > 0 and sol * P == len(open_centers(P)) > 0
        print(t, P, twin_join(P), either_or(P), sol, len(open_centers(P)))
```

---

### Rust

```rust
fn is_prime(n: u64) -> bool {
    n >= 2 && (2..).take_while(|d| d * d <= n).all(|d| n % d != 0)
}

fn add_unity(p: u64) -> u64 { p + 1 } // U04+
fn sub_unity(p: u64) -> u64 { p - 1 } // U04-

fn twin_join(p: u64) -> bool { // AND
    is_prime(add_unity(p)) && is_prime(sub_unity(p))
}

fn either_or(p: u64) -> bool { // OR
    is_prime(add_unity(p)) || is_prime(sub_unity(p))
}

// Exact rational (num, den) update guaranteeing sol > 0 forever
fn remove_shadow(sol_num: u128, sol_den: u128, p: u64) -> (u128, u128) {
    let (mul_n, mul_d) = if p == 2 { (1u128, 2u128) } else { ((p - 2) as u128, p as u128) };
    (sol_num * mul_n, sol_den * mul_d)
}

fn step_moire(t_limit: u64) {
    let (mut P, mut s_n, mut s_d) = (1u128, 1u128, 1u128);
    for t in 2..=t_limit {
        if is_prime(t) {
            P *= t as u128;
            (s_n, s_d) = remove_shadow(s_n, s_d, t);
        }
        assert!(s_n > 0); // open squares never covered: s_n / s_d > 0
    }
}
```

---

### Lean 4 (Vertical Style — Verified in [PrimeMoireLoop.lean](../lean/gemini/Euclid/PrimeMoireLoop.lean))

```lean
def add_unity
  (period : ℕ) :
  ℕ :=
  period + 1

def sub_unity
  (period : ℕ) :
  ℕ :=
  period - 1

def twin_join
  (period : ℕ) :
  Prop :=
  Nat.Prime (add_unity period)
  ∧ Nat.Prime (sub_unity period)

def either_prime_or
  (period : ℕ) :
  Prop :=
  Nat.Prime (add_unity period)
  ∨ Nat.Prime (sub_unity period)

def prime_shadow
  (p : ℕ) :
  ℚ :=
  if p == 2 then
    (1 : ℚ) / 2
  else
    (2 : ℚ) / (p : ℚ)

def remove_shadow
  (sol : ℚ)
  (p : ℕ) :
  ℚ :=
  (1 - prime_shadow p) * sol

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
```
