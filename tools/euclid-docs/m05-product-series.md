# M05 — Product Series (P = ∏p)

**Zone:** Blue (Euclid Witness Machine — Key Group Anchor)  
**Diagram Subtitle:** `the primorial P`

## Equation

$$
P = \prod_{p \in \{p\}} p = t\#
$$

## Mathematical Context

The primorial `P` — the repeating **tile width** $|T_x| = x\#$ in `moire-primes.md` and `object.period` (`l`) in `Ostinato`. All of Euclid's downstream witness construction (`Enumerate`, `coprimes`, `r`, and `Factor`) keys directly to `P`.

## Formulations & Transpositions

### Tempo

```tempo
* M05: primorial P = prod(primes)
primorial, natural
```

### Python

```python
P: int = multiply(primes)  # M05: primorial P
```

### Rust

```rust
let primorial: u128 = multiply(&primes); // M05
```

### Lean 4

```lean
  /-- The length of the accumulated cycle -/
  period : ℕ  -- M05: P = prod {p}
```
