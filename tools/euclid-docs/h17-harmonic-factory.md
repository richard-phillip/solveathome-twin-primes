# H17 — Harmonic Factory

**Zone:** Pink (Generator & Analysis on the Dual)  
**Diagram Subtitle:** `divisor query on t`

## Equation

$$
\operatorname{HarmonicFactory}(t) = \{ d \in \mathbb{N} \mid 2 \le d \le t,\ d \mid t \}
$$

## Mathematical Context

Queries `t` (`T00`) for its nontrivial divisors (`>= 2`). In the continuous moiré picture (`pseudocode.md` Def. 14), the Harmonic Factory is the global superposition of harmonic oscillators `factor d` at phase $\psi_d(t) = e^{2\pi i t / d}$; `t` is struck (`hit`) iff some oscillator $2 \le d < t$ divides `t`.

## Formulations & Transpositions

### Tempo

```tempo
function harmonic-factory
  from t, natural
-> naturals
{
  math.divisors of t
}
```

### Python

```python
def harmonic_factory(t: int) -> list[int]:  # H17
    return [d for d in range(2, t + 1) if t % d == 0]
```

### Rust

```rust
// H17: nontrivial divisors >= 2 of t
fn harmonic_factory(t: u64) -> Vec<u64> {
    (2..=t).filter(|&d| t % d == 0).collect()
}
```

### Lean 4

```lean
-- H17: primality / divisor observation on destination = state.t + 1
def observe (state : MarkovState) : Core.Beat × ℚ :=
  let next_position := state.t + 1
  if Nat.Prime next_position then
    (Core.Beat.primeNode, (1 : ℚ) / (next_position : ℚ))
  else
    (Core.Beat.composite, 0)
```
