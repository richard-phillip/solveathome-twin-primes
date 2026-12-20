# C01 — composite?

**Zone:** Pink (Generator & Analysis on the Dual)  
**Diagram Subtitle:** `single logical branch`

## Equation

$$
\operatorname{composite?}(t) \iff \exists d \in \mathbb{N},\ 2 \le d < t \land d \mid t \iff |\operatorname{HarmonicFactory}(t)| > 1
$$

## Mathematical Context

The sole boolean branch in the control chain. Given divisors `d >= 2` from `Harmonic Factory` (`H17`), `t` is composite (`true`) iff there is at least one divisor strictly smaller than `t` (so `divisors.length > 1` when `t >= 2`). On `true`, control routes clockwise to `Advance` (`A02`); on `false`, `t` is prime and routes up to `Append` (`N03`).

## Formulations & Transpositions

### Tempo

```tempo
function is-composite
  from divisors, naturals
-> boolean
{
  divisors.length > 1
}
```

### Python

```python
def is_composite(divisors: list[int]) -> bool:  # C01
    return len(divisors) > 1
```

### Rust

```rust
// C01: true when a proper divisor >= 2 exists
fn is_composite(divisors: &[u64]) -> bool {
    divisors.len() > 1
}
```

### Lean 4

```lean
-- C01: branches on Nat.Prime (state.t + 1)
-- true (composite)  -> leave supply and period unchanged
-- false (prime)    -> scale supply and multiply period
```
