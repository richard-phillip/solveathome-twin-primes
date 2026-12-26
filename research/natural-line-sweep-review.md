# Natural-line twin fold, consecutive input and coverage

<!-- ledger
id: Q-natural-line-sweep
status: ANSWERED
todo: none
parity: residue-only. Finite periodic divisibility conditions on both flanks, with no prime-pair distribution estimate.
question: Does the natural-line accumulator certify that the next fold processes the next successive natural factor, and what coverage does that guarantee?
verdict: PROVEN in Lean for the consecutive sweep from state0. The public transition requires NextNaturalFactor, advances that certificate, has exact finite-stage coverage, exact CRT lift bijection and per-subdivision hit/miss counts, squarefree period and openCount step recurrences, and general all-stage scalar conservation (sol * period = openCount); the dual character at each candidate's square-root cutoff is equivalent to twin primality. Unrestricted scalar conservation is refuted by a legal old-API sequence 6,2. Unbounded square-root-stage survivors remain OPEN.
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
- `naturalState_sqrt_rank` identifies the stage `sqrt(q) - 1` with
  the exact cutoff `sqrt(q)`. For every `q ≥ 5`,
  `naturalState_sqrt_rest_iff_twin_prime` proves that the dual
  character at this observation stage is open iff both `q - 2`
  and `q` are prime. Any composite flank has a divisor at most
  its own square root, and hence at most `sqrt(q)`. A prime flank
  exceeds the cutoff at these positions.
  `naturalState_square_band_rest_iff_twin_prime` states the same
  observation rule for each subdivision's band
  `T² ≤ q < (T + 1)²`.

The original hand-specified period-2 and period-6 states agree with
the first two stages. `state6_next_input_iff` admits exactly `t = 4`
from the period-6 state. The concrete period-30 state is the fourth
stage, and the sixth-factor check holds at the fifth stage.

## Scope and remaining proof obligation

The all-stage conservation equation `sol * L = openCount` is now
formalized in [NaturalLine.lean](../lean/Core/NaturalLine.lean) as
`naturalState_conservation` (with corollary `foldTwinStep_conservation`
and positivity corollary `naturalState_openCount_pos`), together with:

- `lifted_bijective_mod_prime`: exact CRT lift bijection on `Fin p ↦ ZMod p`
  when `p` is prime and coprime to `L`;
- `prime_step_lift_counts`: for every prior `complexRest` residue `b` at a
  certified prime step `p`, the `p` lifts `b + k * L` split into exactly
  `1` hit and `1` `complexRest` (`p = 2`), or `2` hits and `p - 2`
  `complexRest` (`p ≥ 3`);
- `openCount_eq_card_fin` and `period_density_eq_of_dvd`: multiplicative
  density preservation over any positive multiple of `o.period`;
- `naturalState_composite_step_beatAt_eq`: composite steps leave every beat
  `q ≥ 1` unchanged (including `1` and `2`);
- `naturalState_period_step` and `naturalState_openCount_step`: the
  minimized period is squarefree, multiplies by `p` on prime steps and is
  unchanged on composites; `openCount` multiplies by `1` at `p = 2`, by
  `p - 2` at odd primes `p ≥ 3`, and is unchanged on composites.

The concrete conservation equations remain checked as before.

For every fixed candidate `q ≥ 3`, the full sweep eventually
processes `t = q` and hits that beat. Finite-stage unboundedness
has a cutoff-dependent witness. A separate Lean check proved
`0 < (naturalState (q - 1)).sol` together with
`(naturalState (q - 1)).ost.beatAt q = Beat.hit` for every
`q ≥ 3`, using the actual coverage theorem at factor q.
To certify a twin pair solely by
sieving all factors through `T ≥ 2`, it would suffice to find an
open `q > T + 2` with `q < (T + 1)²`. In that interval each
composite flank would have a prime divisor at most T. Obtaining
such witnesses above every bound remains open.

Equivalently, after the square-root character theorem, the remaining
assertion is that above every bound B there is a `q ≥ 5` with
`q > B` whose beat is open in `naturalState (q.sqrt - 1)`.
The construction identifies that state for each q; the finite-stage
unboundedness theorem quantifies over each fixed exposure depth.

### Concrete check at observation cutoff 9

The actual sweep has positive scalar and arbitrarily large open
positions at cutoff 9. Its observation band `81 ≤ q < 100` is
nevertheless empty. The following assertion checked in a separate
Lean module importing `Core.NaturalLine` uses the existing machinery.

```lean
import Core.NaturalLine

open Core Core.NaturalLine Core.Ostinato

theorem actual_empty_observation_band :
    0 < (naturalState 8).sol ∧
    (∀ B : ℕ, ∃ q : ℕ, B < q ∧
      (naturalState 8).ost.beatAt q = Beat.complexRest) ∧
    (∀ q : ℕ, 9 * 9 ≤ q → q < 10 * 10 →
      (naturalState 8).ost.beatAt q ≠ Beat.complexRest) := by
  refine ⟨iterate_foldTwinStep_sol_pos 8, ?_, ?_⟩
  · intro B
    rcases naturalState_unbounded_candidates 8 B with ⟨q, hq, hrest, _⟩
    exact ⟨q, by omega, hrest⟩
  · intro q hlo hhi hrest
    have hcover := (naturalState_rest_iff 8 (by omega : 3 ≤ q)).mp hrest
    have h2 := hcover 2 (by decide) (by decide)
    have h3 := hcover 3 (by decide) (by decide)
    have h5 := hcover 5 (by decide) (by decide)
    have h7 := hcover 7 (by decide) (by decide)
    have h6 : acc6.beatAt q = Beat.complexRest :=
      (acc6_rest_iff_not_dvd (by omega)).mpr ⟨h2.1, h3.1, h2.2, h3.2⟩
    have hmod := (acc6_rest_iff (by omega)).mp h6
    have hcases : q = 85 ∨ q = 91 ∨ q = 97 := by omega
    rcases hcases with rfl | rfl | rfl
    · exact h5.1 (by decide)
    · exact h7.1 (by decide)
    · exact h5.2 (by decide)
```

This refutes the assertion that positive scalar and finite-stage
unboundedness force an open beat in every observation band. At cutoff
9, the only possible representatives after the factors 2 and 3 are
85, 91, and 97. The factors 5, 7, and the shifted factor 5 respectively
hit those positions. The existence of one empty band leaves the
question of unbounded occupied bands open.

### Scalar and completion of spectral exposure

The historical character theorem `observe_primeTwin_iff` in
`lean/gemini/Core/PrimeDialytika.lean` at commit `7deb6ea` classifies
the two observed flanks exactly. In that same implementation,
`observe` computes the shadow from `state.beatAtTPlus1` (the
incoming single prime). `advance` stores the observed twin character
and updates supply using that shadow. The invariant
`prepare_invariants` equates supply times period to the count of
coprime open centers. The present `foldTwinStepRaw` implements this
scalar recurrence with the two rotated residues 0 and 2.

The scalar's fixed-exposure density interpretation also has a direct
counting derivation in the current construction. For a prime next
factor p, the established gcd test gives coprimality with the incoming
period L. Each open representative has p distinct lifts in period
Lp, and the lifts visit every residue modulo p exactly once. The
two shadows exclude one lift for p=2 and two lifts for p>2.
Their retained fractions give the multiplier in `twinSolFactor`.
For a composite next factor both shadows are absorbed, so the
fraction is preserved. A compressed repeating cycle has the same
fraction of open beats as its repetitions over a common multiple
of the periods. Thus the conservation equation follows inductively from the input density 1.
This all-stage equality is now formalized in
[NaturalLine.lean](../lean/Core/NaturalLine.lean) (`naturalState_conservation`).

The following stronger check uses only individual positions and their
spectral exposure, without choosing an observation interval. At any
given stage n and bound B there is a currently open position q above B
which is hit at its own complete exposure:

```lean
theorem future_exposure_hits (n B : ℕ) :
    ∃ q p : ℕ, B < q ∧ 5 ≤ q ∧ Nat.Prime p ∧ n + 1 < p ∧
      p ∣ q ∧ p * p ≤ q ∧
      (naturalState n).ost.beatAt q = Beat.complexRest ∧
      (naturalState (q.sqrt - 1)).ost.beatAt q = Beat.hit
```

This proposition was proved and type-checked in a separate importing
Lean module. Choose any prime p at least n+2 by
`Nat.exists_infinite_primes`. By `naturalState_period_prime_iff`,
p is coprime to the current period L. Inverting L modulo p gives
a phase k₀ with `1 + k₀ * L ≡ 0 (mod p)`. Adding multiples of p
to k₀ preserves this congruence and lets the actual open phase
repeat beyond both B and p². The position is open by
`naturalState_beat_one_rest` and `beatAt_add_period`. Since
`p ≤ sqrt(q)` and p divides q, `naturalState_rest_iff` excludes
the position at its completed exposure. The binary-character law
`naturalState_only_hit_or_rest` makes that beat a hit.

This proves that every finite surviving signal includes unboundedly
many positions exposed as hits later in the same sweep. It leaves
the unboundedness of positions that remain open at their own
complete exposure OPEN. The initial dual pairs have separation 2
by their definition. The input's `gen_unbounded` and `state0`
give the infinite candidate domain, and the character theorem
certifies whether each such pair consists of primes.

The same phenomenon holds for a fixed infinite input family of
square positions. Two additional Lean checks established

- for every n and B, some a≥3 satisfies a²>B and the beat at a²
  is open in `naturalState n`;
- for every a≥3, the beat at a² is a hit after its own square-root
  exposure.

For the first assertion, choose a congruent to 1 modulo the actual
period L. Then a² is congruent to 1 modulo L and inherits the
open beat 1. For the second, a divides a² and is within its
completed exposure. These are assertions about the same dual
folds restricted to a fixed subset of the input coordinates.

There is also an exact density statement for the full dual signal.
Let A be the set of actual twin-prime upper coordinates and S_T the
periodic open set after processing T. The natural density of A is
zero, since A is contained in the primes. To see the latter without
an asymptotic theorem, for any fixed finite prime prefix, all
larger primes avoid its zero residues. Their upper density is
bounded by the product of (1−1/p) over the prefix. The reciprocal
product through y is at least the harmonic sum through y, by
unique factorization and expansion of its geometric factors.
Hence the product tends to zero. It follows that S_T with A removed
has exactly the same natural density as S_T itself, namely sol_T
by the finite-stage residue count. By the square-root character
theorem, except for the finitely many positions below 5 this
remaining set consists of positions hit at completed exposure.
Thus the positive scalar at any fixed stage is compatible with
the whole of its density coming from positions that will be hit
at their own exposure. This conclusion concerns density and
does not decide the cardinality of A.

### Advancing to the observation head

The head assertion was checked in a temporary module using the
actual sweep. For any q≥5, at `s = naturalState (q.sqrt - 1)`
the recorded cutoff is q.sqrt, `0 < s.sol`, the beat at q is
open iff the two flanks are prime, and for every B there is an
open r>max(B,q) in s. This conjunction follows from the rank,
scalar positivity, character and unbounded-candidate theorems.

In the concrete run, 49 is open after factor 3. Advancing through
4, 5, 6 and 7 reaches its completed exposure. At that state Lean
checks `sol = 1/14`, the hit at 49, and unbounded open signal
beyond 49. Position 61 is open at its completed exposure and
certifies (59,61). The head can continue even when its current
character is a hit. The unboundedness of successful characters
along the advancing head remains open.

### Shared rotational return

Finite-prefix reconvergence follows from the period arithmetic and
was checked in a separate Lean module. For any cutoff N and any
factor 2≤t≤N, both `factor t` and its `shift2` return to the same
phase after an offset of N!, since t divides N!. The same offset
is a multiple of the accumulated period at any stage with rank at
most N. This latter statement follows by induction from period
divisibility by the lcm of incoming periods, using
`foldStep_period_dvd_lcm` and `Nat.factorial_dvd_factorial`.
In particular, for every m≤n the beat at
`1 + (n+1).factorial` is open at stage m, by the shared open
phase represented by beat 1.

There is no positive offset K that is a multiple of the accumulated
period at every depth. Lean checks this using a prime p>K and
`naturalState_period_prime_iff` at stage p−1. Its period is
divisible by p, which precludes division of K by that period.
Thus the common return exists at every finite prefix, and the
return times depend on the growing prefix. The shared origin and
finite-stage nonexhaustion are compatible with this changing
return. No theorem of unbounded completed twin observations follows
from the finite-prefix return property alone.

### Angular resolution at the advancing head

Write L_T for the accumulated period through factor T, and take
zero-based rotational coordinate
`theta_T(q) = ((q - 1) % L_T) / L_T`. The adjacent phase has
displacement `1/L_T`. Lean checks that at every T≥2 beat 1 is
open and beat 2 is hit, so the shared open identity gives no
uniform positive angular neighborhood of open beats.

The head's angle does approach that identity. A checked period
bound, valid for T≥8, is `T*T*T < 64 * L_T`. Apply Bertrand's
postulate (Mathlib's `Nat.bertrand`) to floor(T/2), floor(T/4)
and floor(T/8). The three distinct resulting primes exceed T/2,
T/4 and T/8 respectively and are at most T. Each divides L_T by
the prime-support theorem, and coprimality makes their product
divide L_T. This yields the cubic bound.

At the completed exposure of q, T=floor(sqrt(q)), so q<(T+1)².
For sufficiently large T this is below L_T. Therefore the head
angle tends to zero, with an upper bound of order 1/T, while its
distance in grid cells from the identity is exactly q−1:
`theta_T(q) = (q - 1) * (1/L_T)`. The latter equality was also
checked in Lean whenever q≤L_T.

These facts coexist with hit characters approaching the shared
identity. Take q=T² for T≥3. Its exposure depth is T and its
divisibility by T gives a hit, as in the checked fixed-square
family assertions. Its head angle is less than 64/T for large T.
The collapse of the absolute head angle therefore supplies no
uniform open-phase guarantee at the moving resolution. This
checks the proposed convergence-to-identity mechanism specifically;
it leaves the existence of arbitrarily late open heads OPEN.

### Component cycles and distribution across scalar changes

The equal phase distribution within a complete subdivision is
exact. When the next factor p is prime and the incoming period is
L, the certified gcd test makes p coprime to L. For every old
representative r the map

    k ∈ Fin p  ↦  (r + k * L) mod p

is bijective. This was checked in Lean against the current
`NextNaturalFactor` interface, reusing the argument of the
historical `lifted_bijective_mod_prime`. Thus the sequence of
lifts cycles through every incoming factor phase once. The two
shades remove one lift when p=2 and two distinct lifts when p>2.

The missing distribution claim concerns the actual advancing head
as the scalar changes. Write s_t for the scalar after processing
factor t (s_1=1), and I_t(q) for the 0/1 open character at that
stage. At a prime p define

    delta_p = s_(p-1) - s_p
    H_p(q) = I_(p-1)(q) - I_p(q).

H_p is the character of the positions newly shaded at p. Complete
common cycles give mean delta_p exactly. Composite steps have
zero H and zero delta. At the advancing observation coordinate q,
the exposure through floor(sqrt(q)) is complete. Set

    C(X) = sum_{q=5..X} I_floor(sqrt(q))(q)
    S(X) = sum_{q=5..X} s_floor(sqrt(q))
    E(X) = sum_{prime p <= sqrt(X)}
                sum_{q=max(5,p*p)..X} (H_p(q) - delta_p).

Telescoping the character and scalar across each exposure and
interchanging finite sums gives the exact identity

    C(X) = S(X) - E(X).

This is first-hit accounting on the advancing head, in the
vocabulary of the existing fold-ledger telescopes. An independent
exact rational test verified the indexing and identity at
X=100, 1,000 and 10,000 using the proved divisibility character.
Full common cycles cancel in E; the head's actual samples leave
incomplete-cycle discrepancies at the differing factor periods.
Even a single term can have positive residual: at q=9 the
factor-3 shade removes that position, while its mean loss is 1/3.

The nominal signal has a rigorous divergent lower bound needing
only the scalar update. For T≥2,

    s_T >= 1 / (T * (T - 1)).

The base is s_2=1/2. Each incoming t≥3 has multiplier at least
(t−2)/t (equality for a new prime, multiplier 1 for a covered
composite). Multiplying this bound telescopes. The induction was
checked in Lean. Since floor(sqrt(q))²≤q, this gives
s_floor(sqrt(q))≥1/q and hence S(X) tends to infinity.

**Sufficient distribution assertion, OPEN:** for some fixed
epsilon>0 on an unbounded set of X,

    E(X) <= (1 - epsilon) * S(X).

It implies C(X)≥epsilon*S(X) and therefore unbounded certified
twin observations. Equal distribution with an aggregate error
o(S(X)) would be stronger than necessary. The component-cycle
bijection does not bound the sum of actual head discrepancies
through the growing collection of periods.

Validation: `lake env lean Core/NaturalLine.lean` and
`lake build Core` from `lean/` passed. A separate importing module
checked the certified transitions 4 and 5 from `state6`, the
certificate for the following input 6, and the negation of
`NextNaturalFactor state6 5`. The new stage, rank and coverage
theorems give explicit falsification checks against a skipped input,
an uncovered composite shadow or a missing processed prime in the
period.
