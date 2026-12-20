# V12 — factors

**Zone:** Blue / Winning Search Inset (Stacked Deck)  
**Diagram Subtitle:** `d | r + 2P`

## Equation

$$
\operatorname{factors}(n) = \{ d \ge 2 \mid d \mid (r + 2P) \}
$$

## Mathematical Context

The non-empty stacked deck of nontrivial divisors of `n = r + 2P` emitted by `Factor` (`D11`). Since `n >= 2`, `n` itself is always a member, so `factors` is never empty and its minimum element `K13` is necessarily prime.

## Formulations & Transpositions

### Tempo

```tempo
* V12: stacked deck of divisors d | r + 2P
factors, naturals
```

### Python

```python
factors: list[int] = factor(r, P)  # V12: divisors d | r + 2P
```

### Rust

```rust
let factors: Vec<u64> = factor(r, primorial); // V12
```

### Lean 4

```lean
-- V12: divisor witness via Nat.minFac_dvd
Nat.minFac_dvd (residue + 2 * (actuate N).period)
```
