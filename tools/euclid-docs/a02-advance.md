# A02 — Advance

**Zone:** Pink (Generator & Analysis on the Dual)  
**Diagram Subtitle:** `t -> t + 1 (composite bypass)`

## Equation

$$
t' = t + 1, \qquad P' = P, \qquad \operatorname{Sol}' = \operatorname{Sol}
$$

## Mathematical Context

Executed when `composite?` (`C01`) is `true`. Increments position `t -> t + 1` while leaving `{p}`, `P`, and `Sol` invariant. In Ostinato terminology (`decomposeRightPair`), a composite incoming period shares a common factor with `P`, so `span = lcm(P, d) = P` (`subdivisions = 1`) creates zero new gaps (**composite inertia**).

## Formulations & Transpositions

### Tempo

```tempo
function advance
  from state, euclid-state
-> euclid-state
{
  new euclid-state from state
    t: state.t + 1
}
```

### Python

```python
def advance(t: int) -> int:  # A02
    return t + 1
```

### Rust

```rust
// A02: clockwise composite bypass
fn advance(t: u64) -> u64 {
    t + 1
}
```

### Lean 4

```lean
| .composite =>
  { state with t := next_position }
```
