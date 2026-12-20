# P04 — primes ({p})

**Zone:** Blue / Pink Boundary (Stacked Input Deck)  
**Diagram Subtitle:** `prime factors <= t`

## Equation

$$
\{p\} = \{ p \in \mathbb{P} \mid p \le t \}
$$

## Mathematical Context

Stacked collection of primes folded so far. Classical Euclid needs only any finite set of primes (such as three arbitrary primes) to obtain a new prime $q \notin \{p\}$. Because the pink `+1` loop builds `{p}` exhaustively up through `t`, the Euclid witness guarantees `t < q` and anchors the moiré Crystallization Lemma below $p_{\text{next}}^2$.

## Formulations & Transpositions

### Tempo

```tempo
* P04: stacked deck of primes <= t
primes, naturals
```

### Python

```python
primes: list[int] = []  # P04: {p}, prime factors <= t
```

### Rust

```rust
let primes: Vec<u64> = Vec::new(); // P04: {p}
```

### Lean 4

```lean
-- P04 is maintained implicitly in Infinitude.lean via prepare_invariants:
(∀ p, Nat.Prime p → p ≤ step.t → p ∣ step.period)
```
