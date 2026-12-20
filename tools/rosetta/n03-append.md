# N03 — Append

**Zone:** Pink (Generator & Analysis on the Dual)  
**Diagram Subtitle:** `adjoin prime t to {p}`

## Equation

$$
\{p\}' = \{p\} \cup \{t\}, \qquad t \text{ prime},\ t \nmid P
$$

## Mathematical Context

Executed when `composite?` (`C01`) is `false`. Records the newly observed prime `t` into `{p}` (`P04`) and notifies `Shade` (`S08`) to scale `Sol` by `1 - 1/t`. In the moiré framework, `Append` initiates a new fold $T_x \mapsto T_t$.

## Formulations & Transpositions

### Tempo

```tempo
function append-prime
  from t, natural
  and-to primes, naturals
-> naturals
{
  primes.with t
}
```

### Python

```python
def append_prime(t: int, primes: list[int]) -> list[int]:  # N03
    return [*primes, t]
```

### Rust

```rust
// N03: append newly observed prime t to {p}
fn append_prime(t: u64, primes: &mut Vec<u64>) {
    primes.push(t);
}
```

### Lean 4

```lean
-- N03 + W15 + S08: on primeNode, fold next_position into period and scale supply
| .primeNode =>
  { t := next_position
    supply := (1 - shadow) * state.supply
    period := next_position * state.period }
```
