# W15 — Multiply

**Zone:** Blue (Euclid Witness Machine)  
**Diagram Subtitle:** `fold {p} into P`

## Equation

$$
P = 1; \qquad \forall p \in \{p\},\ P \leftarrow P \cdot p
$$

## Mathematical Context

Reduces the stacked deck `{p}` (`P04`) into the single scalar primorial `P` (`M05`) by multiplying from `1`. In `Ostinato.foldLeft`, this matches `span = lcm(P, p) = p * P` when a prime `p` coprime to `P` enters the fold.

## Formulations & Transpositions

### Tempo

```tempo
function multiply
  from primes, naturals
-> natural
{
  fold primes by natural.mul from 1
}
```

### Python

```python
def multiply(primes: list[int]) -> int:  # W15
    P = 1
    for p in primes:
        P *= p
    return P
```

### Rust

```rust
// W15: fold {p} by multiplication
fn multiply(primes: &[u64]) -> u128 {
    primes.iter().fold(1u128, |acc, &p| acc * p as u128)
}
```

### Lean 4

```lean
-- W15: multiplicative accumulator update in Infinitude.advance
period := next_position * state.period
```
