# Natural-line twin fold, consecutive input and coverage

<!-- ledger
id: Q-natural-line-sweep
status: ANSWERED
todo: none
parity: residue-only. Finite periodic divisibility conditions on both flanks, with no prime-pair distribution estimate.
question: Does the natural-line accumulator certify that the next fold processes the next successive natural factor, and what coverage does that guarantee?
verdict: PROVEN in Lean for the consecutive sweep from state0. The public transition requires NextNaturalFactor, advances that certificate, and has exact finite-stage coverage; the next factor is coprime to the period iff prime. Unrestricted scalar conservation is refuted by a legal old-API sequence 6,2. General scalar conservation for the corrected sweep is not yet formalized here, and twin-prime infinitude is OPEN.
-->

## Review and correction

The original transition accepted any accumulator and any `t ≥ 2`.
Its scalar multiplier was 1 whenever `gcd(L,t) ≠ 1`.
That branch requires the incoming shadow to be covered already.

**Refuted at the old unrestricted scope.** Start from `state0` and fold
`t = 6` first. The surviving residues modulo 6 are 1, 3, 4, 5,
giving period 6, count 4 and tracked density 2/3. Next fold
`t = 2`. The surviving beats are the odd integers, giving period 2
and count 1. The scalar remains 2/3 since `gcd(6,2) = 2`.
The incoming conservation equation was true and the outgoing equation
would require 4/3 = 1. The two states and this inequality were
checked in Lean against the original implementation.

The corrected [Lean source](../lean/Core/NaturalLine.lean) defines
`naturalState n` by starting with `state0` and performing exactly
`n` twin folds in order. `NextNaturalFactor s t` requires a stage
`n` with `s = naturalState n` and `t = n + 2`. It is the
precondition of the public `foldTwinStep`. The elementary two-fold
operation is private. The theorem `foldTwinStep_next` preserves the
certificate at `t + 1`. The theorem `nextNaturalFactor_rank` proves
that `t` is the successor of the accumulator's recorded rank.

## Checked finite-stage consequences

- `naturalState_rest_iff` proves that, for `q ≥ 3`, an open beat
  at stage `n` is equivalent to neither flank being divisible by
  any integer in `[2,n+1]`. The proof inducts on the sweep and
  uses the exact beatwise law for the separated folds.
- `naturalState_composite_step_rest_iff` proves that a composite
  next factor adds no hits to these candidates. Its least prime
  factor was processed earlier.
- `naturalState_period_prime_iff` proves that a prime divides the
  minimized period exactly when it is at most `n+1`. One direction
  uses period divisibility by the lcm at each fold. For the other,
  beat 1 is open and recurs every period. If a processed prime did
  not divide the period, modular inversion would give a hit at an
  integer at least 3 in that same residue, a contradiction.
- `nextNaturalFactor_coprime_iff_prime` then proves the gcd test at
  the incoming factor. `foldTwinStep_composite_sol` proves that the
  scalar is unchanged for composite inputs certified by the sweep.
- `naturalState_unbounded_candidates` proves arbitrarily large
  surviving candidates at every fixed finite stage, by periodic
  repetition of beat 1. The scalar is positive at every stage by
  `iterate_foldTwinStep_sol_pos`.

The original hand-specified period-2 and period-6 states agree with
the first two stages. `state6_next_input_iff` admits exactly `t = 4`
from the period-6 state. The concrete period-30 state is the fourth
stage, and the sixth-factor check holds at the fifth stage.

## Scope and remaining proof obligation

The all-stage conservation equation
`sol * L = openCount` remains to be formalized for the corrected
sweep. The coprime-step density calculation needs the CRT count of
allowed lifts and preservation of density under period compression.
The concrete conservation equations are checked.

For every fixed candidate `q ≥ 3`, the full sweep eventually
processes `t = q` and hits that beat. Finite-stage unboundedness
has a cutoff-dependent witness. To certify a twin pair solely by
sieving all factors through `T ≥ 2`, it would suffice to find an
open `q > T + 2` with `q < (T + 1)²`. In that interval each
composite flank would have a prime divisor at most T. Obtaining
such witnesses above every bound remains open.

Validation: `lake env lean Core/NaturalLine.lean` and
`lake build Core` from `lean/` passed. A separate importing module
checked the certified transitions 4 and 5 from `state6`, the
certificate for the following input 6, and the negation of
`NextNaturalFactor state6 5`. The new stage, rank and coverage
theorems give explicit falsification checks against a skipped input,
an uncovered composite shadow or a missing processed prime in the
period.
