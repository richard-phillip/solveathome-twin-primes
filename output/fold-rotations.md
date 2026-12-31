# Fold Rotations: Cyclic Shifts of the Incoming Prime Mask (`p = 5, 7, 11, 13`)

> Companion Markdown to [fold-5-rotations.svg](fold-5-rotations.svg), [fold-7-rotations.svg](fold-7-rotations.svg), [fold-11-rotations.svg](fold-11-rotations.svg), and [fold-13-rotations.svg](fold-13-rotations.svg).
> Calibration: **Measured** (exact finite arithmetic on each $M \times p$ fold grid). See [upper-beat-rotation.md](../research/upper-beat-rotation.md) for the mathematical scope and open target.

## How we are trying different rotations

At each fold step $M \text{ fold left } p$ (where $M = p_{\text{prev}}\#$ is the accumulated base primorial wheel and $p$ is the incoming prime):

1. **Fix the accumulator (`ACC`)**: Keep the $M$-wheel columns $b \in [3, M + 2]$ with $\gcd(b(b-2), M) = 1$ fixed across $p$ stacked rows $i \in \{0, \dots, p-1\}$. Every cell holds its actual upper-twin integer address $q = iM + b$, representing the pair $(q-2, q)$.
2. **Rotate only the incoming prime (`INC`)**: Take prime $p$'s two-tooth sieve mask and shift it **left** by $s \in \{0, 1, \dots, p-1\} \pmod{p}$, preserving the shadow onset at $2p$:
   - **Upper tooth** (`🟥`): strikes when $q + s \equiv 0 \pmod{p}$ and $q + s \ge 2p$ (upper residue $q \equiv -s \pmod{p}$).
   - **Lower tooth** (`🟧`): strikes when $(q - 2) + s \equiv 0 \pmod{p}$ and $(q - 2) + s \ge 2p$ (upper residue $q \equiv 2 - s \pmod{p}$).
   - Stepping $s \to s + 1$ marches both teeth **1 slot left** on $\mathbb{Z}/p\mathbb{Z}$ and wraps around.
3. **Scope of the test (what this is *not*)**:
   - This tests **only the $p$ cyclic shifts** of the incoming prime $p$ against a fixed `ACC` wheel — **not** an arbitrary permutation of wheel columns, **not** independent shifts of earlier primes, and **not** a simultaneous rotation of `ACC` + `INC` + window (which preserves the certified set after decoding; see [upper-beat-rotation.md](../research/upper-beat-rotation.md)).
4. **What each shift $s$ measures**:
   - **Effective range** ($q \le p^2 + 2$): Dialytika's certified rollout window at $s = 0$.
   - `eff` / `Δeff`: survivors in $q \le p^2 + 2$ and difference from actual ($s = 0$).
   - `false` (`🟠`): composites in $q \le p^2 + 2$ left open because $p$'s shifted mask missed $p^2$ (note: `s=2` still strikes $q \equiv 0 \pmod{p}$ with its lower tooth `🟧`, so `s=2` has `false=0` at $p=5, 7, 13$; at $p=11$, $121-2=119=7\cdot 17$ was already removed by `ACC`, so `false=0` for all $s$).
   - `killed` (`❌`): true twin primes across the **entire** $p$-row fold grid struck by the shifted mask.
   - **Shadow-onset seam ($\ge 2p$)**: At $p = 5$ ($q = 7, q-2 = 5$) and $p = 11$ ($q = 13, q-2 = 11$), $s = 0$ spares one extra cell because $p$ does not cast a shadow at $1 \cdot p$; for $s \ge 1$, every congruent cell in the fold has shifted value $\ge 2p$. At $p = 7$ and $p = 13$, all `ACC` cells already satisfy $q - 2 > p$, so total survivors across the full fold are invariant over all $s$.

## Legend

### Rotating comb mod $p$ (beat indicator)

| Indicator | Meaning | Upper-flank residue hit mod $p$ |
|:---:|---|---|
| `🟥` | Upper flank tooth (`q`) | $q \equiv -s \pmod{p}$ |
| `🟧` | Lower flank tooth (`q-2`) | $q \equiv 2 - s \pmod{p}$ |
| `⬜` | Open beat (no strike by $p$) | all other residues |

### Fold cell states

| Indicator | SVG label | Meaning |
|:---:|---|---|
| `🟡` | prior cert | True twin already certified before $p$ ($q \le p_{\text{prev}}^2 + 2$), survives |
| `🟨` | new cert | True twin newly certified at $p$ ($p_{\text{prev}}^2 + 2 < q \le p^2 + 2$), survives |
| `🟩` | later twin | True twin beyond $p^2 + 2$, survives |
| `🟦` | open | Composite beyond $p^2 + 2$, survives |
| `🟥` | hit by $p$ | Composite struck by shifted $p$ |
| `❌` | true twin killed (`−`) | True twin prime struck by shifted $p$ |
| `🟠` | false composite open (`★`) | Composite in effective range $q \le p^2 + 2$ left open by shifted $p$ |

Header markers on effective-range columns: `*` = true twin prime, `!` = composite ($q = p^2$ here).

## Cross-stage summary

| Fold | `ACC` period $M$ | Cols | Full grid | Eff range | `s=0` eff | `eff` across $s$ | Shifts with `false > 0` | `killed` range ($s > 0$) | Full surv ($s=0$ / $s>0$) | SVG |
|---|---:|---:|---:|---|---:|---:|---:|---:|---|---|
| `6 fold left 5` | 6 | 1 | 5 | $q \le 27$ (4 cells) | 3/4 | 2–3/4 | 3/5 | 1–2 | 4 / 3 of 5 | [svg](fold-5-rotations.svg) |
| `30 fold left 7` | 30 | 3 | 21 | $q \le 51$ (5 cells) | 4/5 | 3–5/5 | 5/7 | 3–6 | 15 / 15 of 21 | [svg](fold-7-rotations.svg) |
| `210 fold left 11` | 210 | 15 | 165 | $q \le 123$ (8 cells) | 8/8 | 5–8/8 | 0/11 | 8–17 | 136 / 135 of 165 | [svg](fold-11-rotations.svg) |
| `2310 fold left 13` | 2310 | 135 | 1755 | $q \le 171$ (10 cells) | 9/10 | 7–10/10 | 11/13 | 44–91 | 1485 / 1485 of 1755 | [svg](fold-13-rotations.svg) |

---

## 6 fold left 5 — all 5 cyclic shifts of prime 5

- **Fixed `ACC`**: 6-wheel (1 column: `+7`), stacked across 5 rows (5 cells total).
- **Rotating `INC`**: prime 5 shifted left by $s \in \{0, \dots, 4\} \pmod{5}$ (shadow $\ge 10$).
- **Effective range**: $q \le 27$ (4 cells; prior certified through $q \le 11$).
- **Visual SVG**: [fold-5-rotations.svg](fold-5-rotations.svg)

### Prime 5 rotating beat mask (mod 5)

| Shift | 0 | 1 | 2 | 3 | 4 | `q` hits mod 5 (`🟥`, `🟧`) |
|---|:---:|:---:|:---:|:---:|:---:|---|
| **`s=0`** (actual) | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | `q ≡ 0, 2` |
| `s=1` (`←1`) | ⬜ | 🟧 | ⬜ | ⬜ | 🟥 | `q ≡ 4, 1` |
| `s=2` (`←2`) | 🟧 | ⬜ | ⬜ | 🟥 | ⬜ | `q ≡ 3, 0` |
| `s=3` (`←3`) | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | `q ≡ 2, 4` |
| `s=4` (`←4`) | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | `q ≡ 1, 3` |

### Effective range $q \le 27$ across all 5 shifts

| Shift | `7`* | `13`* | `19`* | `25`! | `eff` | `Δeff` | `false` | `killed` (full) | `surv` (full) |
|---|:---:|:---:|:---:|:---:|---:|---:|---:|---:|---:|
| **`s=0`** | 🟡 | 🟨 | 🟨 | 🟥 | 3/4 | +0 | 0 | 0 | 4/5 |
| `s=1` | 🟡 | 🟨 | ❌ | 🟠 | 3/4 | +0 | 1 | 2 | 3/5 |
| `s=2` | 🟡 | ❌ | 🟨 | 🟥 | 2/4 | -1 | 0 | 1 | 3/5 |
| `s=3` | ❌ | 🟨 | ❌ | 🟠 | 2/4 | -1 | 1 | 2 | 3/5 |
| `s=4` | 🟡 | ❌ | 🟨 | 🟠 | 3/4 | +0 | 1 | 2 | 3/5 |

### Complete 1×5 fold grid across all 5 shifts

| Row start | `q` | Pair | True? | In eff? | `s=0` (actual) | `s=1` | `s=2` | `s=3` | `s=4` |
|---:|---:|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 0 | `7` | (5, 7) | * | yes | 🟡 | 🟡 | 🟡 | ❌ | 🟡 |
| 6 | `13` | (11, 13) | * | yes | 🟨 | 🟨 | ❌ | 🟨 | ❌ |
| 12 | `19` | (17, 19) | * | yes | 🟨 | ❌ | 🟨 | ❌ | 🟨 |
| 18 | `25` | (23, 25) | ! | yes | 🟥 | 🟠 | 🟥 | 🟠 | 🟠 |
| 24 | `31` | (29, 31) | * | no | 🟩 | ❌ | 🟩 | 🟩 | ❌ |

---

## 30 fold left 7 — all 7 cyclic shifts of prime 7

- **Fixed `ACC`**: 30-wheel (3 columns: `+13, +19, +31`), stacked across 7 rows (21 cells total).
- **Rotating `INC`**: prime 7 shifted left by $s \in \{0, \dots, 6\} \pmod{7}$ (shadow $\ge 14$).
- **Effective range**: $q \le 51$ (5 cells; prior certified through $q \le 27$).
- **Visual SVG**: [fold-7-rotations.svg](fold-7-rotations.svg)

### Prime 7 rotating beat mask (mod 7)

| Shift | 0 | 1 | 2 | 3 | 4 | 5 | 6 | `q` hits mod 7 (`🟥`, `🟧`) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---|
| **`s=0`** (actual) | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 0, 2` |
| `s=1` (`←1`) | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | `q ≡ 6, 1` |
| `s=2` (`←2`) | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | `q ≡ 5, 0` |
| `s=3` (`←3`) | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | `q ≡ 4, 6` |
| `s=4` (`←4`) | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | `q ≡ 3, 5` |
| `s=5` (`←5`) | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | `q ≡ 2, 4` |
| `s=6` (`←6`) | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | `q ≡ 1, 3` |

### Effective range $q \le 51$ across all 7 shifts

| Shift | `13`* | `19`* | `31`* | `43`* | `49`! | `eff` | `Δeff` | `false` | `killed` (full) | `surv` (full) |
|---|:---:|:---:|:---:|:---:|:---:|---:|---:|---:|---:|---:|
| **`s=0`** | 🟡 | 🟡 | 🟨 | 🟨 | 🟥 | 4/5 | +0 | 0 | 0 | 15/21 |
| `s=1` | ❌ | 🟡 | 🟨 | ❌ | 🟠 | 3/5 | -1 | 1 | 4 | 15/21 |
| `s=2` | 🟡 | ❌ | 🟨 | 🟨 | 🟥 | 3/5 | -1 | 0 | 3 | 15/21 |
| `s=3` | ❌ | 🟡 | 🟨 | 🟨 | 🟠 | 4/5 | +0 | 1 | 6 | 15/21 |
| `s=4` | 🟡 | ❌ | ❌ | 🟨 | 🟠 | 3/5 | -1 | 1 | 6 | 15/21 |
| `s=5` | 🟡 | 🟡 | 🟨 | 🟨 | 🟠 | 5/5 | +1 | 1 | 3 | 15/21 |
| `s=6` | 🟡 | 🟡 | ❌ | ❌ | 🟠 | 3/5 | -1 | 1 | 4 | 15/21 |

### Complete 3×7 fold grid across all 7 shifts

| Row start | Col | `q` | Pair | True? | Eff? | `s=0` | `s=1` | `s=2` | `s=3` | `s=4` | `s=5` | `s=6` |
|---:|---:|---:|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 0 | `+13` | `13` | (11, 13) | * | yes | 🟡 | ❌ | 🟡 | ❌ | 🟡 | 🟡 | 🟡 |
| 0 | `+19` | `19` | (17, 19) | * | yes | 🟡 | 🟡 | ❌ | 🟡 | ❌ | 🟡 | 🟡 |
| 0 | `+31` | `31` | (29, 31) | * | yes | 🟨 | 🟨 | 🟨 | 🟨 | ❌ | 🟨 | ❌ |
| 30 | `+13` | `43` | (41, 43) | * | yes | 🟨 | ❌ | 🟨 | 🟨 | 🟨 | 🟨 | ❌ |
| 30 | `+19` | `49` | (47, 49) | ! | yes | 🟥 | 🟠 | 🟥 | 🟠 | 🟠 | 🟠 | 🟠 |
| 30 | `+31` | `61` | (59, 61) | * |  | 🟩 | 🟩 | ❌ | 🟩 | ❌ | 🟩 | 🟩 |
| 60 | `+13` | `73` | (71, 73) | * |  | 🟩 | 🟩 | 🟩 | 🟩 | ❌ | 🟩 | ❌ |
| 60 | `+19` | `79` | (77, 79) | ! |  | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 | 🟥 | 🟦 |
| 60 | `+31` | `91` | (89, 91) | ! |  | 🟥 | 🟦 | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 |
| 90 | `+13` | `103` | (101, 103) | * |  | 🟩 | 🟩 | ❌ | 🟩 | ❌ | 🟩 | 🟩 |
| 90 | `+19` | `109` | (107, 109) | * |  | 🟩 | 🟩 | 🟩 | ❌ | 🟩 | ❌ | 🟩 |
| 90 | `+31` | `121` | (119, 121) | ! |  | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 | 🟥 | 🟦 |
| 120 | `+13` | `133` | (131, 133) | ! |  | 🟥 | 🟦 | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 |
| 120 | `+19` | `139` | (137, 139) | * |  | 🟩 | ❌ | 🟩 | ❌ | 🟩 | 🟩 | 🟩 |
| 120 | `+31` | `151` | (149, 151) | * |  | 🟩 | 🟩 | 🟩 | ❌ | 🟩 | ❌ | 🟩 |
| 150 | `+13` | `163` | (161, 163) | ! |  | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 | 🟥 | 🟦 |
| 150 | `+19` | `169` | (167, 169) | ! |  | 🟦 | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 | 🟥 |
| 150 | `+31` | `181` | (179, 181) | * |  | 🟩 | ❌ | 🟩 | ❌ | 🟩 | 🟩 | 🟩 |
| 180 | `+13` | `193` | (191, 193) | * |  | 🟩 | 🟩 | 🟩 | ❌ | 🟩 | ❌ | 🟩 |
| 180 | `+19` | `199` | (197, 199) | * |  | 🟩 | 🟩 | 🟩 | 🟩 | ❌ | 🟩 | ❌ |
| 180 | `+31` | `211` | (209, 211) | ! |  | 🟦 | 🟥 | 🟦 | 🟦 | 🟦 | 🟦 | 🟥 |

---

## 210 fold left 11 — all 11 cyclic shifts of prime 11

- **Fixed `ACC`**: 210-wheel (15 columns: `+13, +19, +31, +43, +61, +73, +103, +109, +139, +151, +169, +181, +193, +199, +211`), stacked across 11 rows (165 cells total).
- **Rotating `INC`**: prime 11 shifted left by $s \in \{0, \dots, 10\} \pmod{11}$ (shadow $\ge 22$).
- **Effective range**: $q \le 123$ (8 cells; prior certified through $q \le 51$).
- **Visual SVG**: [fold-11-rotations.svg](fold-11-rotations.svg)

### Prime 11 rotating beat mask (mod 11)

| Shift | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | `q` hits mod 11 (`🟥`, `🟧`) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---|
| **`s=0`** (actual) | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 0, 2` |
| `s=1` (`←1`) | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | `q ≡ 10, 1` |
| `s=2` (`←2`) | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | `q ≡ 9, 0` |
| `s=3` (`←3`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | `q ≡ 8, 10` |
| `s=4` (`←4`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | `q ≡ 7, 9` |
| `s=5` (`←5`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | `q ≡ 6, 8` |
| `s=6` (`←6`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | `q ≡ 5, 7` |
| `s=7` (`←7`) | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 4, 6` |
| `s=8` (`←8`) | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 3, 5` |
| `s=9` (`←9`) | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 2, 4` |
| `s=10` (`←10`) | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 1, 3` |

### Effective range $q \le 123$ across all 11 shifts

| Shift | `13`* | `19`* | `31`* | `43`* | `61`* | `73`* | `103`* | `109`* | `eff` | `Δeff` | `false` | `killed` (full) | `surv` (full) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---:|---:|---:|---:|---:|
| **`s=0`** | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟨 | 🟨 | 8/8 | +0 | 0 | 0 | 136/165 |
| `s=1` | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | 🟨 | 🟨 | ❌ | 6/8 | -2 | 0 | 16 | 135/165 |
| `s=2` | 🟡 | 🟡 | ❌ | 🟡 | 🟨 | 🟨 | 🟨 | 🟨 | 7/8 | -1 | 0 | 8 | 135/165 |
| `s=3` | 🟡 | ❌ | 🟡 | ❌ | 🟨 | 🟨 | 🟨 | ❌ | 5/8 | -3 | 0 | 17 | 135/165 |
| `s=4` | 🟡 | 🟡 | ❌ | 🟡 | 🟨 | ❌ | 🟨 | 🟨 | 6/8 | -2 | 0 | 15 | 135/165 |
| `s=5` | 🟡 | ❌ | 🟡 | 🟡 | ❌ | 🟨 | 🟨 | 🟨 | 6/8 | -2 | 0 | 14 | 135/165 |
| `s=6` | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | ❌ | 🟨 | 🟨 | 7/8 | -1 | 0 | 13 | 135/165 |
| `s=7` | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | ❌ | 🟨 | 6/8 | -2 | 0 | 14 | 135/165 |
| `s=8` | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟨 | 🟨 | 8/8 | +0 | 0 | 13 | 135/165 |
| `s=9` | ❌ | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | ❌ | 🟨 | 6/8 | -2 | 0 | 10 | 135/165 |
| `s=10` | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟨 | 🟨 | 8/8 | +0 | 0 | 15 | 135/165 |

### Full 15×11 fold breakdown by shift

| Shift | `🟡` prior | `🟨` new | `🟩` later twin | `🟦` open | `🟥` hit comp | `❌` twin killed | `🟠` false eff | Eff-range changes vs `s=0` |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **`s=0`** | 4 | 4 | 60 | 68 | 29 | 0 | 0 | — |
| `s=1` | 3 | 3 | 46 | 83 | 14 | 16 | 0 | ❌ `43`, ❌ `109` |
| `s=2` | 3 | 4 | 53 | 75 | 22 | 8 | 0 | ❌ `31` |
| `s=3` | 2 | 3 | 46 | 84 | 13 | 17 | 0 | ❌ `19`, ❌ `43`, ❌ `109` |
| `s=4` | 3 | 3 | 47 | 82 | 15 | 15 | 0 | ❌ `31`, ❌ `73` |
| `s=5` | 3 | 3 | 48 | 81 | 16 | 14 | 0 | ❌ `19`, ❌ `61` |
| `s=6` | 4 | 3 | 48 | 80 | 17 | 13 | 0 | ❌ `73` |
| `s=7` | 4 | 2 | 48 | 81 | 16 | 14 | 0 | ❌ `61`, ❌ `103` |
| `s=8` | 4 | 4 | 47 | 80 | 17 | 13 | 0 | — |
| `s=9` | 3 | 3 | 52 | 77 | 20 | 10 | 0 | ❌ `13`, ❌ `103` |
| `s=10` | 4 | 4 | 45 | 82 | 15 | 15 | 0 | — |

---

## 2310 fold left 13 — all 13 cyclic shifts of prime 13

- **Fixed `ACC`**: 2310-wheel (135 columns, offsets `+19` .. `+2311`), stacked across 13 rows (1755 cells total).
- **Rotating `INC`**: prime 13 shifted left by $s \in \{0, \dots, 12\} \pmod{13}$ (shadow $\ge 26$).
- **Effective range**: $q \le 171$ (10 cells; prior certified through $q \le 123$).
- **Visual SVG**: [fold-13-rotations.svg](fold-13-rotations.svg)

### Prime 13 rotating beat mask (mod 13)

| Shift | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | `q` hits mod 13 (`🟥`, `🟧`) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---|
| **`s=0`** (actual) | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 0, 2` |
| `s=1` (`←1`) | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | `q ≡ 12, 1` |
| `s=2` (`←2`) | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | `q ≡ 11, 0` |
| `s=3` (`←3`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | `q ≡ 10, 12` |
| `s=4` (`←4`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | `q ≡ 9, 11` |
| `s=5` (`←5`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | `q ≡ 8, 10` |
| `s=6` (`←6`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | `q ≡ 7, 9` |
| `s=7` (`←7`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 6, 8` |
| `s=8` (`←8`) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 5, 7` |
| `s=9` (`←9`) | ⬜ | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 4, 6` |
| `s=10` (`←10`) | ⬜ | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 3, 5` |
| `s=11` (`←11`) | ⬜ | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 2, 4` |
| `s=12` (`←12`) | ⬜ | 🟥 | ⬜ | 🟧 | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | `q ≡ 1, 3` |

### Effective range $q \le 171$ across all 13 shifts

| Shift | `19`* | `31`* | `43`* | `61`* | `73`* | `103`* | `109`* | `139`* | `151`* | `169`! | `eff` | `Δeff` | `false` | `killed` (full) | `surv` (full) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---:|---:|---:|---:|---:|
| **`s=0`** | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟥 | 9/10 | +0 | 0 | 0 | 1485/1755 |
| `s=1` | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟨 | 🟨 | 🟠 | 9/10 | +0 | 1 | 77 | 1485/1755 |
| `s=2` | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟥 | 9/10 | +0 | 0 | 46 | 1485/1755 |
| `s=3` | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟨 | 🟨 | 🟠 | 9/10 | +0 | 1 | 78 | 1485/1755 |
| `s=4` | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | 🟠 | 8/10 | -1 | 1 | 91 | 1485/1755 |
| `s=5` | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟡 | 🟨 | ❌ | 🟠 | 8/10 | -1 | 1 | 85 | 1485/1755 |
| `s=6` | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | 🟠 | 8/10 | -1 | 1 | 90 | 1485/1755 |
| `s=7` | ❌ | 🟡 | 🟡 | 🟡 | ❌ | 🟡 | 🟡 | 🟨 | ❌ | 🟠 | 7/10 | -2 | 1 | 81 | 1485/1755 |
| `s=8` | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | 🟨 | 🟠 | 8/10 | -1 | 1 | 90 | 1485/1755 |
| `s=9` | ❌ | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟠 | 8/10 | -1 | 1 | 82 | 1485/1755 |
| `s=10` | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | 🟨 | 🟨 | 🟠 | 8/10 | -1 | 1 | 85 | 1485/1755 |
| `s=11` | 🟡 | 🟡 | ❌ | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟠 | 9/10 | +0 | 1 | 44 | 1485/1755 |
| `s=12` | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 | 🟨 | 🟨 | 🟠 | 10/10 | +1 | 1 | 81 | 1485/1755 |

### Full 135×13 fold breakdown by shift

| Shift | `🟡` prior | `🟨` new | `🟩` later twin | `🟦` open | `🟥` hit comp | `❌` twin killed | `🟠` false eff | Eff-range changes vs `s=0` |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| **`s=0`** | 7 | 2 | 456 | 1020 | 270 | 0 | 0 | — |
| `s=1` | 6 | 2 | 380 | 1096 | 193 | 77 | 1 | ❌ `103`, 🟠 `169` |
| `s=2` | 7 | 2 | 410 | 1066 | 224 | 46 | 0 | — |
| `s=3` | 6 | 2 | 379 | 1097 | 192 | 78 | 1 | ❌ `103`, 🟠 `169` |
| `s=4` | 6 | 1 | 367 | 1110 | 179 | 91 | 1 | ❌ `61`, ❌ `139`, 🟠 `169` |
| `s=5` | 6 | 1 | 373 | 1104 | 185 | 85 | 1 | ❌ `73`, ❌ `151`, 🟠 `169` |
| `s=6` | 6 | 1 | 368 | 1109 | 180 | 90 | 1 | ❌ `61`, ❌ `139`, 🟠 `169` |
| `s=7` | 5 | 1 | 378 | 1100 | 189 | 81 | 1 | ❌ `19`, ❌ `73`, ❌ `151`, 🟠 `169` |
| `s=8` | 5 | 2 | 368 | 1109 | 180 | 90 | 1 | ❌ `31`, ❌ `109`, 🟠 `169` |
| `s=9` | 5 | 2 | 376 | 1101 | 188 | 82 | 1 | ❌ `19`, ❌ `43`, 🟠 `169` |
| `s=10` | 5 | 2 | 373 | 1104 | 185 | 85 | 1 | ❌ `31`, ❌ `109`, 🟠 `169` |
| `s=11` | 6 | 2 | 413 | 1063 | 226 | 44 | 1 | ❌ `43`, 🟠 `169` |
| `s=12` | 7 | 2 | 375 | 1100 | 189 | 81 | 1 | 🟠 `169` |
