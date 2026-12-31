# Checking one twin beat

From this directory, run `lean Diet.lean` with the pinned Lean toolchain.
This bypasses Lake and uses only Lean's built-in `Init`. In PowerShell
with a repository-local Windows toolchain, the equivalent command is
`& (Get-Item .lake/local-toolchain/*/bin/lean.exe).FullName Diet.lean`.

[Diet](Diet.lean) reads `(q-2, q)` at q. After rank r its complex rest
means q is at least 5 and neither number has a divisor from 2 through r.
The pair (29, 31) lands on beat 1 of cycle 1 at period 30.
Beat 91 has the same residue and closes at 7.

## Lake targets

| Command | Check |
| --- | --- |
| `lake build` | Diet only |
| `lake build UpperBeat` | [Agreement with the full fold](UpperBeat.lean) and the signed address results |
| `lake build Core` | The full [research library](Core.lean) |

Lake resolves the project's pinned Mathlib dependency. On a fresh checkout
set `$env:MATHLIB_NO_CACHE_ON_UPDATE = "1"` in PowerShell or
`export MATHLIB_NO_CACHE_ON_UPDATE=1` in a POSIX shell before updating
dependencies. For the [arithmetic replay](replay/README.md), the
[cache helper](compact/arithmetic-cache.sh) requests only the four
Mathlib imports and their dependencies. The optional chart builds have
separate pinned workspaces.
