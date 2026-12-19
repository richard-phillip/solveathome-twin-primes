# S08 — Shade

**Zone:** Yellow (single-twin primoire)  
**Diagram Subtitle:** `Sol *= 1 - 1/t`

## Equation

$$
\operatorname{Sol}' = \operatorname{Sol} \cdot \left(1 - \frac{1}{t}\right) \qquad \left(\text{odd twin Dialytika: } 1 - \frac{2}{t}\right)
$$

## Mathematical Context

Applies the incoming prime's spectral shadow `1/t` (removing multiples of `t`, a `1/t` fraction of the tile) to scale the surviving spectral transmittance `Sol` (`E06`). Since `t >= 2`, `1 - 1/t > 0`, preserving strict positivity `0 < Sol` at every finite step (in `PrimeDialytika`, `p = 2` uses `1/2` and odd primes `p >= 3` use `1 - 2/p > 0`).

## Formulations & Transpositions

### Tempo

```tempo
function shade
  from sol, real
  and-prime t, natural
-> real
{
  sol * (1.0 - 1.0 / real t)
}
```

### Python

```python
from fractions import Fraction

def shade(sol: Fraction, t: int) -> Fraction:  # S08
    return sol * (1 - Fraction(1, t))
```

### Rust

```rust
// S08: scale surviving spectral transmittance on prime t >= 2
fn shade(sol: f64, t: u64) -> f64 {
    sol * (1.0 - 1.0 / (t as f64))
}
```

### Lean 4

```lean
-- S08 in Euclid/Infinitude.lean
supply := (1 - shadow) * state.supply  -- shadow = 1 / next_position
```
