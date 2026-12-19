# E06 — Sol: Prime Signal

**Zone:** Yellow (single-twin primoire)  
**Diagram Subtitle:** `phi(P) / P`

## Equation

$$
\operatorname{Sol} = \prod_{p \in \{p\}} \left(1 - \frac{1}{p}\right) = \frac{\varphi(P)}{P} > 0
$$

## Mathematical Context

Stores the surviving fraction of open holes per primorial tile (`supply` in Lean). The theorem `totient_conservation` proves `Sol * P = phi(P)`. Together with `0 < Sol` (`supply_positive`) and `0 < P`, this statically certifies `0 < phi(P)` — guaranteeing that `coprimes` (`G09`) is non-empty without ever testing `Sol` at runtime.

## Formulations & Transpositions

### Tempo

```tempo
* E06: Prime Signal = phi(P) / P
sol, real
```

### Python

```python
sol: Fraction = Fraction(1, 1)  # E06: Sol = phi(P) / P
```

### Rust

```rust
let sol: f64 = 1.0; // E06: surviving hole density phi(P) / P
```

### Lean 4

```lean
∧ 0 < step.supply
∧ step.supply * (step.period : ℚ) = ((step.period.totient : ℕ) : ℚ)
```
