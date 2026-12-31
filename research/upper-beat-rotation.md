# Upper twin beats in the advancing window

<!-- ledger
id: Q-upper-beat-rotation
status: PARTIAL
todo: none
parity: residue-only
question: Can a rotation per primorial move a periodic upper twin slot into the certified front while keeping the same integer witness?
verdict: A simultaneous rotation preserves the exact certified set after decoding. A free relative shift can put any slot under a cursor. At period 30 beat 1 contains upper twins 31 and 61 but also composite 91. Lean checks the full-period gap and the transfer from any certified child to the least survivor. The zero-shift front count on unbounded stages remains OPEN.
-->

A stage can show a full wheel of candidates and miss the interval
that can certify them. The unresolved part is a supply of actual
integers in that interval at growing cutoffs. This note checks what
a change of origin can do for that question. It uses the finite
coverage argument of [the sweep review](natural-line-sweep-review.md)
and the [zone reduction](history/staging/zonegap-02-reduction.md) §1,
with its opener moved forward two. The [viewer](../view-primes/README.md)
lets the reader change that origin.

## Address one pair, including the carry

Write a twin pair as \((q-2,q)\), with midpoint \(c=q-1\). The
centered test at a prime \(r\) excludes \(c\equiv\pm1\bmod r\).
Index by the **upper** prime and the exclusions become
\(q\equiv0,2\bmod r\). The two classes agree at 2. This is the
shifted-factor convention in [NaturalLine](../lean/Core/NaturalLine.lean).
Dialytika's score uses these same classes in the sibling checkout at
\(\texttt{generators/math/src/score/ostinato.rs}\). The
[standalone beat check](../lean/Diet.lean) tests both ends at the
absolute upper address. The [fold equivalence](../lean/UpperBeat.lean#L11) identifies this test with
the natural fold through the same rank.

At prime cutoff \(p\), let \(M=p\#=\prod_{r\le p,\ r\ {\rm prime}}r\).
With display shift \(d\), set

\[
 k=\left\lfloor\frac{q-1+d}{M}\right\rfloor,\qquad
 b=1+((q-1+d)\bmod M),\qquad q=kM+b-d.
\]

Cycle zero starts at beat 1 for \(d=0\). The beat is one-based.
For a one-based cycle number use \(k+1\) at the original origin.
A centered display uses \(d=-1\). Choosing \(d\equiv1-q\bmod M\)
lands the upper flank at beat 1. When the lower flank is needed, apply
the formula to \(q-2\) independently. Example at \(M=30\), \(d=0\):
29 is in cycle 0 at beat 29 and 31 is in cycle 1 at beat 1.
The pair crosses the seam. Its center is 30.

A child at the next prime \(r\) has the larger address
\((\lfloor k/r\rfloor, b+(k\bmod r)M)\) when \(d\) stays fixed.
If the shift changes by \(h\), redivide \(b-1+h\) by \(M\), add the
quotient to \(k\), then lift the resulting beat and cycle. This
is ordinary Euclidean division even for negative shifts. Compare
the carry in [DualOffset](../lean/Core/DualOffset.lean). Every local
coordinate must read the same integer. Keeping the beat and discarding
the cycle changes that integer by a multiple of \(M\).

The [Lean address check](../lean/Diet.lean) verifies recovery for
signed turns and the beat bounds at every positive period.
\(\texttt{turn_invariant}\) proves invariance of occupied natural
square bands. \(\texttt{cofinal_iff}\) proves the equivalence for
unbounded bands even when the period and turn depend on the cutoff.
The result uses the existing natural-line band theorem. It does not
establish either side of that equivalence. The finite viewer groups
several natural bands between successive primes and also shows the
earlier certified positions on the same wheel.

## What the front certifies

Let \(r\) be the next prime after \(p\), and put
\(A_p(q)=[\gcd(q(q-2),M)=1]\). For \(p\ge2,\ q\ge5\) use the front
\(H_p=\{q:p+2<q<r^2\}\). Both flanks exceed \(p\), so a prime cannot
be struck by itself. Any composite flank has a prime divisor below
\(r\), hence at most \(p\). Thus \(A_p(q)=1\) on the front exactly
for twin pairs. For a natural cutoff \(T\) the simpler upper bound
\(q<(T+1)^2\) also works. The viewer uses the next-prime improvement.
The certified range depends on absolute size. Additional primality
tests can certify individual points outside it.

At \(5\#=30\) the odd beat must be \(1\bmod3\), and the forbidden
residues modulo 5 remove beats 7 and 25 from \(1,7,13,19,25\).
The front is \(8\le q<49\).

| Pair | Midpoint | Cycle | Upper beat | In the front |
|---|---:|---:|---:|---|
| 11, 13 | 12 | 0 | 13 | yes |
| 17, 19 | 18 | 0 | 19 | yes |
| 29, 31 | 30 | 1 | 1 | yes |
| 41, 43 | 42 | 1 | 13 | yes |
| 59, 61 | 60 | 2 | 1 | beyond, prime by direct check |
| 89, 91 | 90 | 3 | 1 | beyond, \(91=7\cdot13\) |

Using 2, 3, 5 rejects every remaining integer in the front. Prime
cutoff 7 removes 91. At cutoff 5 its rotation to the coordinate of
31 cannot change this factorization. One early coincidence in the
picture is real: for \(M=30\), the first return \(M+1=31\) lies
below \(7^2\). At \(M=210\) that return is already beyond \(11^2\),
and \(211-2=209=11\cdot19\).

## What a rotation must preserve

On the integer line let \(R_d f(x)=f(x-d)\). Write
\(F_p=1_{H_p}\). The certified overlap is finite and satisfies

\[
 N_p=\sum_{x\in\mathbb Z} R_d F_p(x)\, R_d A_p(x)
     =\sum_{q\in H_p} A_p(q).
\]

Substitute \(x=q+d\), using the actual integers. This holds separately
for every stage even for shifts selected from the data. If working on
one wheel, use the multiplicities of the window projected onto each
beat, then recover each cycle before reporting a witness.

Rotating just the mask gives \(C_p(d)=\sum_{q\in H_p}A_p(q-d)\).
Every slot can land under any chosen point with the appropriate shift.
The average over \(d\bmod M\) is
\(|H_p|\,\prod_{2<\ell\le p}(\ell-2)/M\) by the Chinese remainder
theorem, with the product over primes.
Indeed, every fixed q sees the full period once. The mean
does not give the value at zero. For example 25 is in the front
at 30, and \(A_5(25-12)=A_5(13)=1\), while \(25=5^2\).
A relative turn by any multiple of \(M\) preserves all processed
divisibilities and leaves the original front count unchanged.

## A concrete sufficient strategy

1. Select prime cutoffs tending to infinity. At each cutoff retain
   each beat's actual lift, including both flanks and all carries.
2. Before inspecting twin labels, specify a proposed return rule
   and an integer subwindow \(J_p\subseteq H_p\). In the original
   coordinates require \(B_p=\sum_{q\in J_p}A_p(q)\ge1\) on an
   unbounded subsequence. An independent proof of this step is open.
3. A possible sufficient estimate for nonempty windows is
   \(B_p-|J_p|\rho_p> -|J_p|\rho_p\) where
   \(\rho_p=\prod_{2<\ell\le p}(\ell-2)/M\). This is just the
   target written as a discrepancy. A genuine saving would bound
   the deficit by \((1-\eta)|J_p|\rho_p\) for some fixed \(\eta>0\)
   along unbounded stages. The mean over rotations alone supplies
   no such saving.
4. A hit gives twin primes by the front lemma. Because \(q-2>p\),
   the hits must escape every fixed bound. Conversely, unbounded
   pairs supply unbounded front hits: take the largest prime at
   most \(\sqrt q\) and use \(q-2>\sqrt q\) for \(q\ge5\).
   One can count only the new bands \(p^2\le q<r^2\), intersected
   with the front. Infinitely many occupied bands suffice. The
   stronger requirement of a hit at every natural square stage
   fails already on \([81,100)\) as recorded in the sweep review.

For every fixed stage there are positive-density periodic survivors.
A single positive integer offset that is a multiple of all periods
would have every prime as a divisor, which is impossible. A rule
periodic in the stage index is a different assertion. If it merely
rotates the chart it still preserves the sum above. If it proposes
a sequence of new integer lifts, their survival and size require a
new estimate. The primorial through \(p\) is squarefree, with
\(\log(p\#)=\sum_{\ell\le p,\ \ell\ {\rm prime}}\log\ell\).
The next-prime front has order \(p^2\) by Bertrand's postulate.
Its fraction of the wheel tends to zero, even using the elementary
period bound in the sweep review. That fraction alone says nothing
about whether the original window has a hit.

**Checks and revisit condition.** The viewer's Rust tests compare
the first eight wheels to trial division and decode signed turns,
including wrapping. They test the period-30 positives and the false
positive at 91. A test for a proposed successor rule must log the
absolute q, sieve cutoff and actual divisor of any failed flank.
The arithmetic input to revisit is an independent bound for the
unrotated window or a construction of unbounded certified returns.
The graph's diffusion signal has no role in the certificate.

## Centered subdivision and exhaustion

[BriseSoleil](../lean/BriseSoleil/BriseSoleil.lean) uses the local two-bit
[Beat](../lean/BriseSoleil/Beat.lean). [MoireRotate](../lean/BriseSoleil/MoireRotate.lean)
combines the open bits of the two flanks at center $t$ and upper beat $q=t+1$.
For a fixed bound $T$, the wheel scans
one period starting at $\max(T+1,p+1)$ before folding in prime $p$.
Each child adds a multiple of the old period. The rule chooses the least
surviving integer across all children, rotates it to residue zero and
decodes it with the carry.

**Lean-checked for a complete period.** Choose a slot whose center is a
multiple of the old period. Every processed prime divides the center.
If a cover assigns a strike on either flank there, the assigned prime
divides one. Thus `supply_inequalities` gives $2\le p\le 1$ for that
same assignment. This rules out a full cover for every $T,n$ without
assuming exhaustion. The argument gives no upper bound on the location
of the gap relative to the next prime's square.

For input width $L$ and displacement $d$, the valid scan reads $L-d$
addresses with natural subtraction. Padding the input to $L+d$ restores
all $L$ outputs. At $d=2$ the upper addresses of the first period of
width $L$ run from $3$ through $L+2$. The one-based address $q$ reads
array index $q-1$. The cyclic operator uses the shift modulo its period.

**Lean-checked implication.** If a live child has physical center $u$, the
least live center $t$ of that fold satisfies $t\le u$. Thus $u+1<r^2$
implies $t+1<r^2$ for every prime $r>p$. The lemma `leftmost_above`
supplies the lower edge. The two control examples after `twin_primes`
check a miss at cutoff 5 and a hit at cutoff 7 for the same starting bound.

**OPEN.** The sole `sorry` is in `window_child`. For arbitrary $T$, under
the assumption that all centers above $T$ are eventually struck, it asks
for some prime fold with a surviving child whose upper flank lies below
the next prime's square. `finite_lookahead` takes that witness as input.
A full-period gap alone gives no such size bound.

In `lean/BriseSoleil/`, set `LEAN_PATH` to `.` and build the beat with
`lean -o Beat.olean Beat.lean`. Build [MoireRotate](../lean/BriseSoleil/MoireRotate.lean)
with `lean -o MoireRotate.olean MoireRotate.lean`. Run `lean BriseSoleil.lean`
for the wheel checks and axiom audit. The final declaration depends on `sorryAx`.
