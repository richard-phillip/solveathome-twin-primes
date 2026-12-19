# Z16 — Enumerate

**Zone:** Blue (Euclid Witness Machine)  
**Diagram Subtitle:** `0..index..P-1`

## Equation

$$
\operatorname{Enumerate}(P) = [0, 1, 2, \dots, P - 1]
$$

## Mathematical Context

Expands the scalar primorial `P` (`M05`) into a stream of residue indices `index` over one full tile period `[0, P)`, producing a `1 -> many` fan-out into `coprimes` (`G09`). This explicitly binds the loop variable `index` filtered by `G09`.

## Formulations & Transpositions

### Tempo

```tempo
function enumerate-range
  to p, natural
-> naturals
{
  math.range from 0 to p
}
```

### Python

```python
def enumerate_range(P: int) -> range:  # Z16
    return range(0, P)
```

### Rust

```rust
// Z16: enumerate residue indices across one tile [0, P)
fn enumerate_range(p: u64) -> std::ops::Range<u64> {
    0..p
}
```

### Lean 4

```lean
-- Z16 in Euclid/Infinitude.lean
Finset.range (actuate N).period
```
