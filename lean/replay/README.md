# Replay the gap-two telescope

Each file is a self-contained snapshot of the local proofs and axiom
queries. The original modular sources live in [Core](../Core) and
[compact](../compact). The community file also checks the depth and
two-jump operator theorems, conditional on starting membership. See
[the scope and obstruction](../../research/prime-power-subdivision.md#58-one-degree-across-width-and-depth).

From the repository's `lean/` directory, with Elan installed, run the
arithmetic check on the repository toolchain.

```sh
lake exe cache get
lake env lean replay/SharedArithmeticCoherent.lean
```

For the community chart, start in `lean/` again. The
[source check](../compact/official.sh) pins the checkout at
`cd181234705059a5719c24808d66945e79a23cab`. Use that checkout's own Lean and Mathlib.

```sh
./compact/official.sh source
cd .lake/community-rh
lake exe cache get
lake build +New.Congruences.Lifting.ExponentLattices +New.Congruences.Lifting.SidePoints
lake env lean ../../replay/CommonWindowCoherent.lean
```

## Local audit

| Input | Lean | Axiom queries | Warnings |
|---|---|---:|---:|
| [SharedArithmeticCoherent](SharedArithmeticCoherent.lean) | v4.32.2 | 57 | 0 |
| [SharedArithmeticCoherent](SharedArithmeticCoherent.lean) | v4.35.0 | 57 | 3 |
| [CommonWindowCoherent](CommonWindowCoherent.lean) | v4.38.0-rc2 | 77 | 17 |

Every listed run exited successfully. The axiom reports used only
`propext`, `Classical.choice` and `Quot.sound`. The compact check covered
the arithmetic. The full compact chart build stopped at its compute
cutoff. Resume it from `lean/` with `./compact/check.sh chart`.

### SHA-256 of the checked inputs

```
4cf5316a75e58a59524e938ab9abade9e3013afdc27179ff9c9038c98a4a8cc7  SharedArithmeticCoherent.lean
48b2df45f5c286744317453595cd9cb7a1971c7cc79e35fbc136a6e4551e953e  CommonWindowCoherent.lean
```
