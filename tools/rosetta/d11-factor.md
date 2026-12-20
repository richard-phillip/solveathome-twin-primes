# D11 — Factor

**Zone:** Blue / Winning Search Inset  
**Diagram Subtitle:** `n = r + 2P; 2..d..n+1 | n !mod d`

## Equation

$$
n = r + 2P, \qquad \operatorname{Factor}(r, P) = \{ d \in \mathbb{N} \mid 2 \le d < n + 1 \land n \bmod d = 0 \}
$$

## Mathematical Context

Forms the witness candidate `n = r + 2P` (two tile periods past `r`, guaranteeing `n >= 2` even when `P = 1, r = 0`) and searches every natural `d` from `2` up to `n` (`2..d..n+1`) for exact divisors (`n !mod d`). Because `gcd(r + 2P, P) = gcd(r, P) = 1`, no prime in `{p}` can divide `n`.

## Formulations & Transpositions

### Tempo

```tempo
function factor
  from r, natural
  and-primorial p, natural
-> naturals
{
  store r + 2 * p into n.
  math.range from 2 to n + 1 into candidates.
  filter candidates where n mod item == 0
}
```

### Python

```python
def factor(r: int, P: int) -> list[int]:  # D11
    n = r + 2 * P
    return [d for d in range(2, n + 1) if n % d == 0]
```

### Rust

```rust
// D11: divisors d in [2, n] of n = r + 2P
fn factor(r: u64, p: u64) -> Vec<u64> {
    let n = r + 2 * p;
    (2..=n).filter(|&d| n % d == 0).collect()
}
```

### Lean 4

```lean
-- D11: coprimality of n = r + 2P with P in Infinitude.lean
have hcop : (actuate N).period.Coprime (residue + 2 * (actuate N).period) :=
  (Nat.coprime_add_mul_right_right (actuate N).period residue 2).mpr in_coprimes.2
```
