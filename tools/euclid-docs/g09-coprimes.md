# G09 — coprimes

**Zone:** Blue (Euclid Witness Machine — Stacked Deck)  
**Diagram Subtitle:** `gcd(index, P) = 1`

## Equation

$$
\operatorname{coprimes}(P) = \{ \text{index} \in \{0, \dots, P - 1\} \mid \gcd(\text{index}, P) = 1 \}
$$

## Mathematical Context

Filters the fanned-out range `Z16` down to the **holes** of tile `P` — every index sharing no prime factor with `P`. Its cardinality is Euler's totient $\varphi(P) = \operatorname{Sol} \cdot P > 0$. In `PrimeDialytika`, the two-sided analogue is `openCenters P`, where both `k - 1` and `k + 1` are coprime to `P`.

## Formulations & Transpositions

### Tempo

```tempo
function select-coprimes
  from stream, naturals
  and-primorial p, natural
-> naturals
{
  filter stream where math.gcd from item and p == 1
}
```

### Python

```python
import math

def select_coprimes(stream: range, P: int) -> list[int]:  # G09
    return [index for index in stream if math.gcd(index, P) == 1]
```

### Rust

```rust
// G09: filter indices coprime to P
fn select_coprimes(stream: std::ops::Range<u64>, p: u64) -> Vec<u64> {
    stream.filter(|&idx| gcd(idx, p) == 1).collect()
}
```

### Lean 4

```lean
-- G09 via Nat.totient_eq_card_coprime in Infinitude.lean
Finset.filter (Nat.Coprime (actuate N).period) (Finset.range (actuate N).period)
```
