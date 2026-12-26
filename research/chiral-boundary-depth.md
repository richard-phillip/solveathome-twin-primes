# Chiral boundary, higher conductors and the depth of subdivision

<!-- ledger
id: Q-chiral-boundary-depth
status: PARTIAL
todo: SHT
parity: Exact fractional-part and finite Fourier algebra, with coprime CRT controls. No inequality for diagonal prime-pair occupancy is derived.
question: What does the phase view's chiral boundary actually delimit, and does refinement in the modulus exponent introduce information beyond the existing width-only fold?
verdict: The boundary is an exact half-phase threshold in a floor-difference/carry formula, with infinitely many repeated thresholds. At depth e on n^e and (n-1)^e the first threshold moves to t=(n(n-1))^e/(2(n^e-(n-1)^e)); negative phase pairs occur on both sides. The complete-period count is an exact floor sum. Prime-power oscillators are additive characters of conductor p^e, and the marked cylinders give nonzero primitive-conductor Fourier coefficients and exact energy 2(p-1)/p^(e+1) for odd p,e>=2. This carries precise self-factor information but supplies no estimate after restriction to the integer observation window. The absolute geometric/arithmetic connection remains OPEN. A nonconstant sine-weighted cosine test with a positive reading isolates a forward opening when the focused arc has sufficient height and precision. Forcing the sign remains OPEN. On the two-row chart walk with faithful seed, the sum of raw valuation charges determines both capped depths in aggregate, with one extra binary digit. A single primitive frequency recovers the clock modulo its conductor above four. Order four is blind. One visit repeats at fixed width. Recurrence at growing completed heights remains OPEN. In the repeated-root ring a single high angular coefficient after a lag-two transfer detects at least one later exposure. Unbounded angular order on the completed signal is an exact characterization whose existence is OPEN. A quadratic-conductor harmonic from the two marked orders rotates on arbitrary polynomial inputs. A binary tangent and these phases give one detector whose angular output on a dyadic launch has order above one exactly for a completed in-window return. The level of a future nonzero response may depend on the cutoff. Forcing cofinal nonzero readings remains OPEN. A primitive reading past the degree identifies one isolated time. For one integral bit word this fixes the same time across all primes and depths. Extending old histories to a new clock without resolution fails even on monomials. Fresh visits remain OPEN. Hasse selection and a corrected lag recover one response from any nonempty packet. A single returning direction with late departures is equivalent to cofinal completed launches. The existence of this direction is OPEN. The angular receiver acts on a single translated packet at each launch. A pair of independent prime readings can match the entire finite angular request while the physical +2 successor fails. Joint future activity remains OPEN. A binary angular direction with departures after every requested order can be tested before coupling on one clock tape. The upper projection must turn by two. A finite launch bank is eventually silent at that port. Obtaining one such returning direction is OPEN. Angular sections transport the turn internally with a carry that eventually stabilizes on each ray. One positive residual forces a loss to every deeper section. Equality of two complete residual states is equivalent to silence from the earlier section onward. Excluding termination on one ray is OPEN. A completed matching-phase ring modulo finite replay isolates one joint +2 product. All three complementary Boolean controls survive in each permitted finite chart. Nonvanishing of the joint product is OPEN. At each admissible direction three binary ring characters agree at every phase. One normalized additive reading is live on each arm and silent on their product. A simultaneous 11 character is OPEN. A single integer rotor squared at each launch supplies both arms even at a chart boundary. All-clock linear calibration can report 1,1 on that input and 0 on its product. One successful mixed comparison remains OPEN. Each completed multiplicative observation splits into countably many distinct observations with disjoint supports above the same angle. Obtaining one simultaneous 11 observation is OPEN. One additive projection on every finite family of affine readings respects fixed clocks and rotations but loses joint products of distinct rays. A full turn on the even digit of one lifted sum yields zero modulo four. Modulo eight the high half records the mixed word with factor four. Escape in relative order is equivalent to joint survival and remains OPEN. A second-angle reading of the same rotated sum isolates its spare digit through a directional alias at half period. One further dyadic guard beyond twice the width suffices for widths at least four. The relative top equals the last active origin for every finite word. A forced departure remains OPEN. The projection also respects variable precision on every fixed finite base at locally stable rows. Losing late singleton replay requires every stabilizing conductor to include the active prime there. A marked dual sequence can do this beyond every depth with no simultaneous upper response. The actual joint input remains OPEN.
-->

**Reading the current dual test, 2026-12-26. Joint survival OPEN.**
Use [one combined launch](#430-the-carry-directly-at-two-angles-of-the-same-launch)
for the two angular substitutions and [the relative order](#429-the-digit-left-by-one-complete-turn)
to strip old replay. [Depth chosen per row](#431-a-new-depth-on-every-physical-row)
still allows an additive controller to miss the mixed value.
[One observer over the backward unit](#432-an-unbounded-marked-phase-with-a-silent-transported-arm)
keeps returning after every cutoff while its transported arm reads
zero, even though every fixed finite phase is admissible for both.
The common multiplicative reading 11 remains to be forced.

A small reproducibility check from the project root is
`node research/guarded-self-turn.js`. Its first counterexample is
a two-light input with no distance-two joint mark. The local Lean
entry point is `lake build Core` in `lean`. Inspect
`Core.ProtectedSum.rotor_future`, `Core.RowCylinder.exact_turn`
and `Core.MarkedWinding.one_shadow_observer` for the three tests.

**One turn, 2026-12-26.** [The control](#428-a-single-linear-reading-through-all-fixed-changes-of-phase)
commutes with +2 and every fixed affine section of the same source.
It loses the matching-phase product. [The full turn](#429-the-digit-left-by-one-complete-turn)
exposes that product at the next precision. The open step is one
response beyond each requested **relative** order, with silence allowed.

**Dual receiver, 2026-12-26.** [One rotor](#426-one-rotor-from-the-root-to-the-mixed-test)
feeds both probes at every depth. The open step is to force one future
joint response after an arbitrary request. Start with
[the internal carry](#419-carry-inside-the-angular-ring) for the
one-input wiring and [the residual test](#420-a-return-needs-a-new-section)
for the precise question about periodic interference. The
[comparison at a split](#418-one-more-digit-distinguishes-a-return-from-replay)
shows what a local successor must retain.
The [common ring value](#422-one-nonzero-value-after-removing-finite-replay)
makes precise when one observation suffices. The
[three control phases](#423-three-determined-coordinates-in-every-admissible-chart)
isolate the outstanding joint term.
The [single mixed test](#425-the-mixed-multiplication-test)
shows exactly which multiplication an additive reading can miss
even when every directional gate works on every input.
[One point gives infinitely many](#427-one-dual-point-gives-infinitely-many-at-that-angle)
proves the propagation claim for one multiplicative readout after
finite replay has been removed. Finding the first joint point remains OPEN.

**Status, 2026-12-23.** The chiral phase boundary has an exact local
interpretation, and the second subdivision index supplies new Fourier
resolution for the prime self-factor branches. No bound on unbounded
occupied observation windows follows from the phase boundary or the
complete-period spectrum.

The source for the boundary is the working view
[tools/decomp/euler-phase-2310.py](../tools/decomp/euler-phase-2310.py),
including its composite-n mask, separated from the
rendering/encoder procedure. The strict wheel has a Lean implementation
in [NaturalLine.lean](../lean/Core/NaturalLine.lean). The refinement and
its local and absolute Frobenius models are in
[prime-power-subdivision.md](prime-power-subdivision.md).

## 1. Reconstruct the chiral boundary

Use the view's harmonic

\[
h_1(t,r)=\tfrac12(1-\exp(2\pi it/r)),\qquad
u_1(t,r)=h_1(t,r)/|h_1(t,r)|
\]

when `r∤t`. If `a_r=t mod r` is nonzero, its angle is
`π a_r/r−π/2`, because `1−exp(2iθ)=−2i exp(iθ)sin θ` for
`0<θ<π`. For distinct positive moduli A>B≥2 with both harmonics
nonzero, the dot product of the two unit vectors is negative exactly
when

\[
2|(t\bmod A)B-(t\bmod B)A|>AB.
\tag{1}
\]

No angle tolerance or floating-point approximation is required.
The signed residue difference in (1), divided by AB, is

\[
\begin{aligned}
\Delta(t;A,B)&=\{t/A\}-\{t/B\}=K-\tau,\\
K&=\lfloor t/B\rfloor-\lfloor t/A\rfloor,\\
\tau&=t(A-B)/(AB).
\end{aligned}
\tag{2}
\]

Since Δ lies strictly between −1 and 1, write τ=j+α with
`j=⌊τ⌋`, `0≤α<1`. The integer K is j or j+1, and is j if α=0.
The two cases with strict negativity of the dot product are therefore

\[
K=j,\ \alpha>1/2\qquad\text{or}\qquad
K=j+1,\ \alpha<1/2.
\tag{3}
\]

The boundary in the view (`A=n`, `B=n−1`) is the first half-phase
threshold τ=1/2, giving `n(n−1)=2t`. The later thresholds are
`2t=(2j+1)n(n−1)`. The negative region depends on the integer carry K
as well as the continuous threshold. In particular negative pairs also
occur past the first curve. At t=11, n=6 the nonzero residues are 5
and 1, giving `Δ=5/6−1/5=19/30>1/2`, even though
`2t=22<30=n(n−1)`.

## 2. Prime-power depth and the shifted boundary

At depth e≥1 take `A=n^e`, `B=(n−1)^e`. These are coprime, and
their prime-power factor exponents are e times those of the original
moduli. Equations (1)–(3) still apply
exactly. The half-phase thresholds become

\[
2t\big(n^e-(n-1)^e\big)=(2j+1)(n(n-1))^e.
\tag{4}
\]

At fixed e and growing n, the first occurs at
`t~n^(e+1)/(2e)`, by expanding the numerator and denominator as
polynomials in n. While e=1 gives the square-root curve in the
view, e=2 gives an asymptotic cubic-root curve in n at a fixed t-scale.
All the carry cases and zero-harmonic exclusions still apply.

The extension changes an individual phase observation. For the same
t=11, n=6, at e=2 the two residues are both 11 and
`Δ=11/36−11/25=−121/900`, so the pair is no longer negative.
Conversely at t=26, n=6, e=2 the residues 26 and 1 give
`Δ=26/36−1/25=307/450>1/2` on the τ<1/2 side of the
depth-two threshold. These are direct integer tests on the original
view's composite-n kind of row.

### Exact complete-period control

For coprime powers A and B, CRT makes the pair of residues run once
through their Cartesian product in a complete period AB. Exactly one
of A, B is even. Denote the even one by M and the other by N.
Condition (1) and the nonzero mask have complete-period count

\[
C(A,B)=2\sum_{j=1}^{M/2-1}\left\lfloor\frac{Nj}{M}\right\rfloor.
\tag{5}
\]

Indeed, by reflection of both residues, the count where one fraction
exceeds the other by more than 1/2 equals the count for the reversed
difference. For the positive difference involving M, its residue is
`M/2+j`, `1≤j<M/2`; the other residue must be a positive integer
strictly less than `Nj/M`. That ratio cannot be integral by coprimality,
so its floor counts the possibilities. This proves (5). In particular

\[
C(A,B)=AB/4-N/2+O(M),
\quad C(A,B)/(AB)\longrightarrow1/4
\]

as both moduli grow. The complete-period statistic is controlled by
the geometry of the fractions. The composite restriction on n in the
view does not change (5) for any chosen n. Restricting t to the head,
and correlating it with two-flank survival, is an additional problem.

## 3. The harmonic interpretation of the p-adic depth axis

For the original harmonic at `r=p^e`, the exponential is exactly the
restriction to integers of a continuous additive character on Z_p:

\[
\chi_{p,e,k}(q)=\exp(2\pi i k(q\bmod p^e)/p^e).
\]

For p∤k it has conductor p^e, meaning p^e Z_p is its largest open
subgroup on which it is identically one. The finite Fourier basis at
depth e includes all lower conductors and the primitive ones. This is
ordinary local harmonic analysis, in the convention of additive
characters and conductors (see [Tao's exposition of Tate's Fourier calculation](https://terrytao.wordpress.com/2008/07/27/tates-proof-of-the-functional-equation/)).

The strict fold character depends on q modulo p. Its Fourier
coefficients at every primitive conductor p^e with e≥2 vanish by the
geometric sum over the children of each residue. The new marked
branches from the refinement in (1) of
[prime-power-subdivision.md](prime-power-subdivision.md) are the zeros
of two shifted harmonics at the deeper exponent. For odd p,

\[
H_{p,e}(q)=A_p(q)+
\mathbf1_{h_1(q-p,p^e)=0}+
\mathbf1_{h_1(q-p-2,p^e)=0},
\tag{6}
\]

where `A_p(q)=1` when both flanks are units and 0 otherwise.
The three parts are disjoint; at p=2 the coincident classes are treated
by the special count in the owning note. Thus the phase view's own
oscillators can implement the two-axis rectangle without changing the
single-period harmonic definition.

For odd p, e≥2 and p∤k, normalize the finite Fourier coefficients by
the period p^e. Only the two marked residues contribute, so

\[
\widehat H_{p,e}(k)=\frac{e^{-2\pi i kp/p^e}+e^{-2\pi i k(p+2)/p^e}}{p^e}
 =\frac{2e^{-2\pi i k(p+1)/p^e}}{p^e}\cos(2\pi k/p^e).
\tag{7}
\]

Each of these primitive coefficients is nonzero because p^e is odd.
The energy in the newly resolved conductor band is exact:

\[
\sum_{p\nmid k\bmod p^e}|\widehat H_{p,e}(k)|^2
 =\frac{2(p-1)}{p^{e+1}}.
\tag{8}
\]

To check it directly, the cross term in the squared modulus sums to
zero over units modulo p^e. The full geometric sum for frequency 2
vanishes, and so does its subset of multiples of p when e≥2, since
p is odd. The remaining diagonal contribution is
`2(p^e−p^(e−1))/p^(2e)`.

There is an independent real-space derivation. Conditional averaging
over the p children of each residue modulo p^(e−1) projects away all
primitive conductor p^e modes. If a parent has C children that are
allowed, its contribution to the mean squared residual is
`(p C−C²)/p^(e+1)`. All strict parents have C=p; rejected parents
have C=0; exactly two have C=1. Their sum is (8). For p=2, e≥2
there is no such band contribution, because the retained test is oddness
alone.

Equation (8) quantifies the depth information. Its magnitude is
summable as e increases at a fixed prime; its presence distinguishes
the marked singleton branches from simple replication of the old tile.
Neither a complete-period energy nor the count (5) estimates the
natural-line observation window. The required coupling is between
different prime-local evaluations at the same integer q, as in
equation (14) of the owning refinement note.

## 4. Vocabulary and the additional source route

These are the distinct interfaces that need to be matched when moving
from the visual phase view toward absolute arithmetic geometry.

| Local description | Owning mathematical object | Exact use here |
|---|---|---|
| Width / fold | Primorial wheel, CRT, reduced residues | One congruence factor per prime; strict scalar conservation |
| Depth / subdivision | Prime-power cylinders, inverse limits, conductor filtration of additive characters | Equations (4) and (6)–(8), the self-factor singleton branch |
| Chiral boundary | Relative phase of two sawtooth fractions, floor difference and carry | Equations (2)–(5); half-phase transition with carry-dependent sign |
| Local shtuka | Mixed-characteristic Frobenius-equivariant vector bundle with modification at an untilt | Witt-vector specialization in the owning note §5.1 |
| Absolute shtuka | Proposed mixed-prime geometric object with rescaling dynamics | The common Λ-ring supplies discrete Frobenius maps; absolute geometric descent remains open |
| Integer observation | Shared diagonal across local completions with a height window | The count to be estimated, not an ensemble statistic |

In addition to the shtuka and Λ-ring sources in the owning note,
[Deninger's Dynamical systems for arithmetic schemes](https://arxiv.org/abs/1807.06400)
constructs dynamics using rational Witt vector spaces and compares the
local fields with Fargues–Fontaine geometry. Its abstract states a
normal finite-type scheme hypothesis for the real dynamical system.
The numerical-polynomial ring used here is not a finite-type Z-algebra.
Any finite generating set would have rational polynomial denominators
supported on finitely many primes, whereas `binom(c,p)` has leading
coefficient `1/p!` for every p. Evaluation at z=0 gives the same obstruction
for the enlarged ring. The stated real dynamical-system result therefore
cannot be applied to (9) of the refinement note directly. The
[Connes–Consani arithmetic site](https://arxiv.org/abs/1405.4527)
and [scaling site](https://arxiv.org/abs/1507.05818) give a different
semiring/topos framework with positive-integer and real rescaling
actions. Their [Knots, Primes and the Adele Class Space](https://arxiv.org/abs/2401.08401)
abstract identifies prime-indexed periodic orbits and a Frobenius mapping
torus. These are relevant source matches for width, arithmetic dynamics
and Frobenius composition. Their use for the two-marked-point integer
count has not been established. The source comparison here is limited
to the stated constructions and hypotheses; no negative priority claim
or imported twin estimate follows.

The constraint for the next source comparison is to keep the original
integer evaluation and both shifted flanks. A theorem about the
distribution of independent local characters or complete periods would
need an additional bridge to the diagonal height window.

### 4.1. A direct prior-art match for the phase system

The abelian part of the Bost–Connes endomotive is the group ring
`Q[Q/Z]`. The [Connes–Consani–Marcolli treatment, (3.6)](https://pure.mpg.de/pubman/item/item_3123563_1/component/file_3123564/connes_weil_2009.pdf)
constructs it from the finite cyclic group rings and gives the transfer
endomorphisms

\[
\rho_m(e_r)=\tfrac1m\sum_{ms=r}e_s,\qquad r\in\mathbf Q/\mathbf Z.
\]

The multiplication action `σ_m(e_r)=e_{mr}` is also explicit in
[Marcolli–Ren, §1.2](https://www.its.caltech.edu/~matilde/qBostConnes.pdf).
In the complex phase realization, the basis element e_r evaluates
on a natural integer q as `exp(2πirq)`. The finite-level phase
algebra of the view is the corresponding cyclic character
algebra after complexification. Taking every rectangular period
recovers the full union `C[Q/Z]`, because the periods P_T^e are cofinal
in the divisibility ordering of positive moduli. Its continuous
function completion is on the same profinite integers `Zhat` that
carry the CRT inverse limit.

For such cylinder functions the transfer is

\[
(\rho_m f)(q)=\mathbf1_{m\widehat{\mathbf Z}}(q) f(q/m).
\]

To verify it on e_r, sum the m roots indexed by s with ms=r; the
geometric sum is zero unless m divides q, and in that case the sum
divided by m is `e_r(q/m)`. On residue functions this extends
linearly. For the translation `S_a f(q)=f(q-a)` and multiplication
pullback `σ_m f(q)=f(mq)`, direct substitution gives
`S_aσ_m=σ_m S_{ma}`. Thus multiplication pullback transports the
fixed displacement 2 to a displacement 2m in the corresponding
commutation identity.

The marked depth update has an exact interpretation in the p-local
part of this transfer algebra. Let `f_e` be the indicator of
`a+p^e Z_p`. Then

\[
f_{e+1}=S_{(1-p)a}\,\rho_p f_e,
\]

where the operators act on the single Z_p coordinate. Indeed ρ_p
puts its support on `pa+p^(e+1)Z_p`, and the displayed translation
returns its center to a. For the refined wheel the two centers are
p and p+2. This is exactly the exceptional one-child branch of its
subdivision. It gives a second prior-art vocabulary for the depth
operation, namely the Bost–Connes transfer (related to Verschiebung)
and affine translation of residue cylinders. The geometric absolute
shtuka problem and the diagonal integer count still require their
additional inputs.

### 4.2. Which direction does a compatible root take?

**Exact criterion, existence open.** Use the lower flank \(m\), so the
upper coordinate in the rectangle note is \(q=m+2\). Write \(r_M\) for
a representative in \([0,M)\), with \(r_N\bmod M=r_M\) whenever
\(M\mid N\). One branch is a point of the ring \(\widehat{\mathbf Z}\).
It acts on the root indexed by \(a/M\) by the phase
\(\exp(2\pi i a r_M/M)\). An ordinary forward step multiplies this
phase by \(\exp(2\pi i a/M)\). The same input with displacement two
uses its square as the multiplier. At a node \(r_M\) the possible
forward integers are \(r_M+M t\), with \(t\) a nonnegative integer.
Refining \(M\) to \(bM\) reads the next digit \(t\bmod b\) and passes
the quotient to the child. The residue alone forgets that quotient.

At a doubling the two possible roots are opposite. In exact arithmetic,

\[
r_{2M}=r_M+c_M M,\quad c_M\in\{0,1\},\qquad
2r_{2M}<2M\quad\Longleftrightarrow\quad c_M=0.
\]

The comparison keeps the orientation of the first harmonic. For a
fixed cutoff \(B\), the following are equivalent.

1. One integer \(m>B\) induces the entire branch.
2. For **each** \(d\ge1\), at all sufficiently deep levels of that
   ray, \(B<r_{d2^k}<d2^k/2\). The starting depth may depend on \(d\).

For (1) take \(d2^k>2m\). For (2) each ray eventually takes only
zero carries and hence freezes at an integer \(a_d>B\). At large k,
reduce \(a_d\) from \(d2^k\) to \(2^k\). It agrees with \(a_1\) modulo
\(2^k\). Choose k large enough that both fit. Then \(a_d=a_1\),
and reduction to d gives every coordinate of the same natural.
No convergence rate enters. The use of all d couples the odd components
to the common binary ray.

**The residual rotation.** Suppose the binary representative has
stabilized at \(m\). For odd d split the phase into two terms

\[
\frac{r_{d2^k}}{d2^k}=\frac{m}{d2^k}+\frac{c_{d,k}}d,\qquad
0\le c_{d,k}<d.
\]

The first term shrinks. For the second, reduction to d fixes
\(m+2^k c_{d,k}\equiv r_d\bmod d\). Consequently
\(2c_{d,k+1}\equiv c_{d,k}\bmod d\). Multiplication by the inverse
of two permutes the d labels, so every orbit is periodic. Zero is
a fixed point with no other predecessor. Once \(m+2<2^k\), replacing
the input by its translate by two leaves the label unchanged, since
\(m+2+2^k c_{d,k}<d2^k\). The two flanks share exactly the same
residual rotation. A zero label on every odd d then gives the ordinary
integer branch by reduction. A surviving nonzero cycle on even one
odd d prevents it.

**Control with a period of four.** Take the local input 11 at every
prime except 5, and take −1 at 5. These specify one compatible branch
by CRT. Its two local inputs at 5 are units and the other primes see
11 and 13, including their self-factor cases. The binary coordinate
is 11 from k=4 onward. At d=5 the equation is
\(2^k c_{5,k}\equiv-12\equiv3\bmod5\). From k=4 the labels repeat
3, 4, 2, 1. The numerators at moduli 80, 160, 320, 640 are
59, 139, 139, 139. The next numerator, at 1280, is 779.
Reduction to 5 always gives 4 where 11 gives 1. This branch agrees
with a genuine opening on the whole binary ray, yet the mixed ray
keeps rotating. The example follows by direct substitution.

**Direction control.** The branch \(r_M=M-1\) gives the pair \(-1,+1\)
in the inverse limit. Both are units at every prime. Its phase tends to
1 from the opposite side and every doubling takes the other child.
For example its numerators at 8, 16, 32 are 7, 15, 31. Those of the
actual opening 11,13 are 3, 11, 11 on the lower flank. A temporary
crossing is allowed. These examples test the interpretation of phase.

[ForwardPhase](../lean/Core/ForwardPhase.lean) checks the integer
criterion, the rotation congruence, preservation of zero versus nonzero
winding, translation with room, the shared pair test and the backward control.
The formal statement uses numerators, so it never rounds a phase.
It also checks that finding one such surviving forward branch beyond
each cutoff is equivalent to arbitrarily late twin visits. The remaining
input would have to force this branch from the interference law. Changing
the branch with the precision loses the implication.

### 4.3. Positive response on a forward arc

For \(N\ge1\) set \(\alpha=\pi/(N+1)\) and use only nonconstant modes
\[
 W_N(\theta)=\sum_{j=1}^N \sin(j\alpha)\cos(j\theta).
\]
The identity \(2(\cos\theta-\cos\alpha)W_N(\theta)=
\sin\alpha(1+\cos((N+1)\theta))\) follows by telescoping the
successive sine-cosine products. The right side is nonnegative.
At \(|\theta|=\alpha\) reflect the j-th term to \(N+1-j\).
This preserves its weight and reverses its cosine. Thus the window is
nonpositive for \(\alpha\le|\theta|\le\pi\), boundary included.
For example \(W_2=(\sqrt{3}/2)(\cos\theta+\cos2\theta)\) vanishes
at \(\pi/3\) and is negative at \(\pi/2\).

Apply this to one nonnegative signal f on the lower clock, sampled
also at its forward translate. In a finite set of sites S the test is
\[
 \sum_{j=1}^N \sin(j\alpha)
    \sum_{m\in S} f(m)f(m+2)\cos(j\theta_m)>0.
\]
Use wrapped angles. A positive reading requires at least one live
pair strictly inside the arc. The input can contain provisional
responses elsewhere. Require only that nonzero entries pass the local
tests through T at precision k and that sites inside the arc have
\(m>B,\ m\ge3,\ \lfloor\sqrt{m+2}\rfloor\le T,\ m+2<2^{k+1}\).
Then one visit is completed beyond B by the height theorem. For N=1
a single pair at angle zero with unit weight and two unfinished pairs
at angle \(\pi\) gives a negative reading despite that visit. Strict
positivity is sufficient. Its sign for some reading beyond each
cutoff remains open. The [native Lean derivation](../lean/Core/DualArc.lean)
includes the exact identity, boundary and conditional extraction.

The origin must be common to the different oscillators.
[The signed control](prime-power-subdivision.md#513-relative-phase-on-the-common-clock)
exhibits agreement of local magnitudes with opposite interference.


### 4.4. Reading one primitive frequency from a carried chart input

**The unresolved part is the growing family of clocks.** One fixed
family returns after any one opening. It reuses old phases beyond
the forward heights for which those clocks suffice.

Here is a recovery of the phases from [the two moving rows](prime-power-subdivision.md#512-two-rows-advancing-from-one-input).
Suppose a chart at p supplies the walk with a projection of infinite
additive order at the seed. Put \(s>p\). For each t the exponent \(e_t\)
in the projected jump after removing the two constant charges is unique.
The two degrees give
\[
 e_t=v_p(s+t-p)+v_p(s+t+2-p).
\]
This is one scalar even if the two operator rows are hidden. At positive
precision k truncate this scalar at k for odd p and at k+1 for 2.
This recovers the sum of the two individually truncated orders at k.
At odd p one order vanishes. At 2 the two offsets have the same parity,
and if they are even at least one has order exactly one. At k=1 the
offsets 2,4 have orders 1,2, so truncating their sum at one would fail.
The cap removes the upper height restriction from the observation.
The strict floor \(s>p\) excludes the zero-degree self-factor.

Set \(M=p^k\), take a primitive root z of order M in the complex numbers
and call the capped increments \(b_t\). With the convention
\(E(s)=\sum_{t=0}^{M-1} b_t z^t\), the exact identity is
\[
              z^{s-p+2} E(s)=1+z^2.
\]
Indeed the lower k−1 levels repeat after \(M/p\), so their sum against
a primitive character vanishes. At s=p the top marked digit in a
single row sits at zero. This reference uses the capped branch at its
mark, independent of the operator. Advancing the reference by one
multiplies its harmonic by \(z^{-1}\). Adding the translated row now
gives the formula. This uses the unnormalised transform in contrast
to (7), which describes one indicator at one depth.

At \(M=4\) the joint primitive coefficient vanishes identically. In
fact the two-row capped table at that level alternates 3 and 0 from
an even origin. At a primitive eighth root, \(1+z^2\ne0\).
For \(M>4\), vanishing would force \(z^4=1\), impossible. At 2 and 3
the factor is nonzero over the complex numbers by direct substitution.
Magnitude alone is independent of s at every depth.

**Shared time test.** At each visible level retain E, z and k and form
\[
 U_p(t)=\left(z^t(1+z^2)/E\right)^{p^{k-1}}
       =\left(z^{p^{k-1}}\right)^{s+t+2}.
\]
The two forbidden positions are 1 and \((z^{p^{k-1}})^2\).
The clock has order p. Thus one signed primitive frequency recovers
the origin modulo M and its restriction gives a test at every later
t. One may choose k separately at each p. For example at p=5, k=1,
s=173 one gets \(U_5(0)=1\). At s=257 one gets \(U_5(0)=z^4\).
Both have the same absolute size. This reproduces the phase change
of the two-site control without using any other frequency at 5.

For \(T<s,\ s\ge3\), one simultaneous opening through T at t yields
arbitrarily late repetitions through the same T, by stepping through
multiples of \(T!\). The observation at t is conclusive for the two
integers when \(\lfloor\sqrt{s+t+2}\rfloor\le T\). For example the
pair 11,13 is open through 3. Translating by 6 gives 17,19 and
translating again gives 23,25. All three are open through 3. The last
fails at 5. [WalkHarmonic](../lean/Core/WalkHarmonic.lean) checks
the cap, the spectral formula, including recovery from an abstract
chart frame, the blind conductor, phase extraction, fixed-clock
recurrence and the height test. The origin s and starting hypotheses
are supplied inputs. Existence of a simultaneous opening at a
completed future time beyond each cutoff remains OPEN.


### 4.5. Two vanishing directions at one root

**Open recurrence.** A signed complex tone in §4.4 can lose the lag.
There is a different representation in which the forward operator
acts nontrivially while all roots of unity of binary order have the
same scalar value. The information is in the successive coefficients
at that root. No theorem forces an arbitrarily high mixed coefficient
for the completed arithmetic input.

Fix \(N=2^k\), k positive. Use the ring
\[
  \mathbf F_2[t,Y]/(Y^N),\qquad U=1+Y,\qquad V=1+t .
\]
In the angular direction \(U^N=1\), \(U^{-1}=U^{N-1}\), and lag two
acts on a single value by multiplication by \(U^2=1+Y^2\).
In the other direction keep the full polynomial in t. No evaluation
at a list of distinct roots is required. One can truncate t at N as
well for this reading.

For **one** binary signal f take \(P(Z)=\sum_{0\le i<N} f(i)Z^i\),
with \(f(0)=f(1)=0\). The device is
\[
        D_k(t)=[Y^{N-1}]\, U^{-1} \left(U^2 P(VU)\right)P(U^{-1}).
\]
Only the forward copy receives the multiplier. The inverse before it
sets the origin of the coefficient functional. It is independent of
the lag. The second appearance of P is the reflection of the first.
The two vanishing initial values are needed at the seam.

**Derivation and controls.** For \(0\le a<N\), the coefficient of
\(Y^{N-1}\) in \(U^a\) is one only at a=N−1 by degree and monicity.
Adding N to a leaves it unchanged by the Frobenius identity. In a term
at i,j this gives the condition \(i+2\equiv j\bmod N\). The cyclic
aliases at j=0,1 both vanish. A signal with live sites 6 and 0 at N=8
makes a false forward reading from 6 to 0. Replacing the value at 0
by zero removes that term. Hence for every legal input
\[
  D_k(t)=\sum_{m+2<N} f(m)f(m+2)(1+t)^m.
\]
The [lag contraction](../lean/Core/OffsetJet.lean) is over any
commutative ring of characteristic two. Ordinary characters give
a singular transform at the repeated root. Here successive subdivisions
use all the Taylor coefficients there, also called Hasse derivatives.
For this representation see [Castagnoli et al., §II, repeated-factor
test](https://www.isiweb.ee.ethz.ch/papers/arch/gcasta-mass-inspec-1991-1.pdf#page=2).
The extraction above follows directly from the two identities just
given. No coding theorem is used for arithmetic nonvanishing.

**Why retain both directions?** At N=4 the ordinary input supported on
2 and 3 has zero response. At N=8 the ordinary single-prime input gives
\(V^3+V^5=t^2+t^3+t^4+t^5\). Both read zero under \(t=0\).
At N=16 the added response is \(V^{11}\). These claims can be checked
from the exponents 3,5,11 and the binomial formula. The initially
proposed parity cancellation between levels 8 and 16 fails because
only the last exponent is added. Keeping t distinguishes both cases.
The formal proof includes the two possible wrap positions. It allows
arbitrary cancellations in any fixed collection of lower coefficients.

**A one-tail criterion on the dual.** For the completed single-prime
input and any cutoff B,
\[
 \exists j>B:\ [t^j]D_k(t)\ne0
 \quad\Longleftrightarrow\quad
 \exists m>B:\ m+2<2^k,\quad m,\ m+2\ \text{prime}.
\]
The implication to the right only guarantees \(m\ge j\). A high-mode
test can detect a later response while its coordinate j is itself
silent. Conversely take the *last* live coordinate in the finite
packet. Its top coefficient cannot cancel since the other summands
have smaller degree. Translation \(V=1+t\) preserves polynomial degree.
[JetAngle](../lean/Core/JetAngle.lean) checks this dual condition and
the quantification \(\forall B\,\exists k,j\) with \(j>B\).
[OffsetJet](../lean/Core/OffsetJet.lean) also checks that arbitrarily
late visits are equivalent to failure of eventual stabilization of the
polynomials before translation. A fixed finite signal supported at
3 and 5 gives a response \(V^3\) at every depth from three onward.
A retained nonzero response can consist entirely of old information.

**Where the origin hides.** For the additive diagnostic
\(A(m)=U^m+U^{m+2}\) one has
\[
 A(m)=Y^2U^m,\qquad
 A(m+N)-A(m)=Y^{N+2}U^m .
\]
Thus two children are equal through order N+1 and first differ at
order N+2. At N=2 refinement to order four still hides the difference.
At N=4 the first difference is at order six, visible at precision
eight. This statement is about adding two ordered marks, distinct
from the time-labelled product. Both angular tests, plus the common
origin and the nilpotent motion, are recorded in
[§§5.14–5.16](prime-power-subdivision.md#514-the-ring-attached-to-one-input).


### 4.6. The packet driven by local harmonics

**Exact equivalence with one future site per tail.** We can supply the
input of §4.5 directly from one value v in the ring at the origin. No
list of prime exponents for the observation sites is given to the
instrument. Arithmetic interpretation is used in the verification.
The decisive nonzero coefficient in the completed packets is OPEN.

Use one integral value \(v \in \mathbb Z[Y]\) with \(U=1+Y\).
Advancing by d multiplies v by \(U^d\). At an odd clock p choose
\(z=\exp(2\pi i/p^2)\) and \(L=p^2\). The depth signal is
\[
 b_p(v,i)=h_p(vU^i)+h_p((vU^i)U^2),\qquad
 h_p(w)=\sum_{e=1}^2 [\,w=U^p\bmod (p,Y^{p^e})\,] .
\]
Keep the one complex harmonic \(E_p(v)=\sum_{i<L}b_p(v,i)z^i\).
The integral input supplies both readings, with the local probes in
\(U\) always conjugate to the same origin. This is a mathematical
composition of maps. The abstract operator of §4.4 is a possible
source for these charges when the chart and seed hypotheses hold.

The exact lag identity is
\[
 E_p(vU^d) z^d=E_p(v)
\]
**for every polynomial v**. Indeed \(U^L=1\bmod(p,Y^L)\), so cyclic
translation of the sample sum has identical boundary terms. For
\(v=U^s,\ s>p\), the marked-depth calculation in §4.4 yields
\(z^{s-p+2}E_p(v)=1+z^2\). This is visible even at 3 since \(L>4\).
Keep one directed reading
\[
 Q_p(v,t)=\left(z^t(1+z^2)/E_p(v)\right)^p .
\]
The lower-coordinate test is \(Q_p(v,t)\ne(z^p)^2\).
It is exactly the test on the phase of the lower input, since its
coordinate under the order-p character is \(s+t+2\). The comparison
removes the single common forward displacement.

For the binary reading, reduce \(vU^t\) to characteristic two and
read \([Y^0]U\partial_Y(vU^t)\). On the ordinary orbit from \(U^s\)
this equals \(s+t\bmod2\). It is unchanged by the forward offset.
The outgoing bit f(t) is one when the tangent is nonzero and every
odd reading through T passes. Silence the two seam slots 0 and 1.
Before this padding the whole readout obeys
\[
       \mathrm{entry}_T(vU^2,t)=\mathrm{entry}_T(v,t+2)
\]
even on a nonmonomial. The proof uses exact translation by two
of the complex amplitude and the binary commutator. The two seam
bits belong to the observation boundary. Their treatment is separate
from the operator identity.

**Launch and focus.** At binary depth d≥2 take
\[
 s=2^d,\qquad N=2s,\qquad T=\lfloor\sqrt{3s}\rfloor,\qquad
 \mathcal D_d=D_{d+1}\quad\text{on the signal just constructed.}
\]
Every clock is strictly below s as \(3s<s^2\). For m in the observation
region, both sites exceed every clock and are below \(3s\).
The primitive identity, the conductor-p restriction and the binary
tangent therefore give the completed response of §4.5 there. In
particular
\[
     \exists j>1:\ [t^j]\mathcal D_d\ne0
     \quad\Longleftrightarrow\quad
     \exists n\ge s+2:\quad n+2<3s,\quad n,n+2\ \text{prime}.
\]
At s=4 the lower coordinates 6 through 9 meet the size restrictions.
Of these 7 has upper coordinate 9 and all the others are composite.
The response is zero. The genuine lower site 5 is suppressed by the guard at index
one. At s=8 the lower visits 11 and 17 have coordinates 3 and 9.
The guarded packet has order nine. These are direct substitutions
including the seam and height conditions.

The intervals overlap, but no claim asks for a visit at each depth.
For a sufficiently late lower coordinate n choose s as the greatest
binary power at most n−2. Then \(s+2\le n\), and
\(n+2<2s+4\le3s\) for \(s\ge4\). Unbounded n gives unbounded d.
Conversely an active packet at arbitrarily late d gives the required
times because its origin itself tends forward. The
[clock to jet proof](../lean/Core/PhaseJet.lean) includes periodicity
on all ring inputs, +2 acting before observation, the one-site
interpretation and this tail equivalence. The angular hypothesis
uses the existence of one index above one at some later level.
It is still at the strength of the original conjecture.


### 4.7. What one live harmonic actually perpetuates

**Exact, local and Lean-checked.** Work in the polynomial ring over
the prime field, with \(U=1+Y,\ M=p^K,\ K>0\). On an arbitrary input w
run one marked row of §4.6 through its K orders over a whole turn.
Call the primitive coefficient at z of order M the first reading F.
All shorter orders disappear. Indeed the order \(p^e\) indicator is
periodic by \(U^{p^e}=1\bmod Y^{p^e}\). Its repetitions contribute
a geometric sum of ratio \(z^{p^e}\ne1\) when \(e<K\).
At the top order the mark can be met at most once per turn,
since U has exact order M there. It follows that
\[
 F\ne0\ \Longleftrightarrow\ \exists a<M:\quad
 w\equiv U^a\bmod Y^M,\qquad z^a F=z^p\quad\text{on that orbit}.
\]
The paired reading satisfies \(z^2 E=(1+z^2)F\) on the entire ring.
At an odd clock of §4.6 it is live exactly under the displayed
condition. At the binary conductor four every input gives zero.
The odd test explicitly requires a live reference before division.

If the ordinary degree of w is below M, all coefficients have been
seen. One live first reading then forces \(w=U^a\) exactly. This
gives the phase law at every future depth for that input. Even the
change of prime is possible under an integral hypothesis. Suppose
\(w=P(U)\bmod p\), with ordinary time polynomial \(P\in\mathbb Z[Z]\)
whose coefficients belong to {0,1} and degree below M. Substitute
\(U-1\) for Y. Equality to a single power modulo p fixes every bit
over the integers, so \(P=Z^a\). Re-evaluation at any new prime and
any depth has the same a. All these readings certify one time.

The response D of §4.5 can itself be fed to the marked row at 2.
It has degree below the observation width N. Since translation by
one is an involution in characteristic two, a live first reading at
M=N is equivalent to **exactly one** surviving lower site in the
whole guarded record. At width sixteen the signal of §4.5 gives
\(U^3+U^5+U^{11}\). Through order eight the terms at 3 and 11
cancel, leaving a visible 5. At sixteen the orbit test falls silent
while the angular degree is eleven. The one-row orbit test on
the entire output can discard a nonzero response.

Sources in this tree are [the orbit calculation](../lean/Core/OrbitTone.lean),
[the response test](../lean/Core/JetWitness.lean) and
[the integral lift](../lean/Core/OriginTransfer.lean).

### 4.8. What information reaches a new clock?

**Exact tests with distinct hypotheses.** For two genuine origins
a,b and a visible paired clock, equal signed readings are equivalent
to congruence modulo M by the phase law. If both are already known
to be in the same interval [0,M), this recovers their equality and
hence their entire common future. Two checks distinguish the
precision assumption from the monomial assumption.

* With unrestricted degree, add \(Y^M\) to \(U^s\), \(0<s<M\).
  Both inputs give identical values on both arms through M. The
  perturbation also fixes their linear terms for M>1. At the next
  conductor pM the modified polynomial has degree M. It cannot be
  \(U^M\) since its value at −1 is nonzero. Thus its primitive
  reading dies whereas the original persists wherever the paired
  factor is visible. The strict lower bound on s excludes
  \(1+Y^M=U^M\).
* With genuine monomials but no height promise, compare 9 and 1809.
  Their difference is \(1800=8\cdot9\cdot25\). All signed old
  histories through those conductors agree, including binary
  tangent, lag and the whole guarded width-eight packet at T=5.
  Add the order-seven restriction. At the first origin the offset
  two gives 11 and 13. At the second, among offsets 2 through 5,
  only 2 survives the tests at 2 and 3. Its companion is
  \(1813=7^2\cdot37\). The two packets at T=7 differ in whether
  they have any term above one. The absence at 1809 persists under
  further restrictions, though T=7 alone is below its completion
  height. Transfer from these old histories alone fails. The two
  full integral inputs and their angular heights differ.

The [formal tests](../lean/Core/OriginTransfer.lean) include the
primitive pairing, the input translation identity and both controls.
The question of an opening somewhere beyond each cutoff is OPEN.

### 4.9. One value, the second arm and a mixed response

**Exact, Lean-checked.** Let \(W\) be the output of the lag-two
contraction in §4.6, with \(U=1+Y\) now on its angular axis.
The time variable before rotation is Z. Use the operators
\[
       B_i W = U^i\partial_Y^{[i]}W,\qquad
       \partial_Y^{[i]}W=[h^i]W(Y+h).
\]
In the U basis these have multiplier \(\binom mi\bmod 2\) on \(U^m\).
For a nonzero polynomial over the binary field, the largest live
order j equals its ordinary degree. At that order \(B_j W=U^j\).
Translation \(Z=1+Y\) preserves the leading term. Thus the time
word has coefficient one at j and no higher term. This gives an
actual lower coordinate \(n=s+j\) under the launch hypotheses,
even when earlier coordinates were present. The packet may have
any number of terms before focusing. In particular the three terms
of §4.7 give a single \(U^{11}\) under the order-eleven operator.

One can fix a single primitive character of any binary conductor
\(2^r\) with \(r>0\). For every cutoff b,
\[
 \exists i>b:[Y^i]W\ne0\ \Longleftrightarrow\
 \exists j>b:F_{2,r}(B_j W)\ne0.
\]
The last live order proves the forward implication using §4.7.
Above the degree every focused polynomial is zero and its one-row
reading vanishes. The order j and the launch d can still vary.
This makes the angular resolution needed by the selector explicit.
One fixed harmonic on the *raw* mixed value can be silent.

**Transport.** Write \(Lw=U^2w\). At orders zero and one, \(B_i L=L B_i\).
At greater orders the exact term to route from the previous rows is
\[
 B_{i+2} L=L(B_{i+2}+B_i).
\]
Indeed \(L(Y+h)=U^2+h^2\) for its multiplier. On the upper input
alone use \(C_0=B_0,\ C_1=B_1,\ C_{i+2}=B_{i+2}+C_i\).
Then \(C_j(Lw)=L B_j(w)\) at every order since the two copies
from row j−2 cancel. This provides an exact two-way wiring rule.
Trying to commute all diagonal operators strictly at both ports
has a cost. If \(A(U^m)=a_m U^m\) and \(AL=LA\) on the whole ring,
cancellation gives \(a_{m+2}=a_m\). A naked diagonal observer of
this kind has only parity available. The compensated operator uses
a different chart on the lagged value.

At the last live order invert the translation at the common input.
The lower monomial is \(Z^j\) and the transported one is \(Z^{j+2}\).
Reattach \(Z^s\) over the integers before reducing at any p. The same
resolving decision then supplies the lower row \(U^{s+j}\) and its
upper row by one multiplication at every tower. For \(n=s+j\)
the reattached phases are
\[
     z^n F=z^p,\qquad z^{n+2} E=z^p(1+z^2).
\]
The upper correction can be placed before or after focus. The
signed readout at order four still requires the binary tangent.

Sources are [the angle operators](../lean/Core/AngularFocus.lean)
and [the compensated port](../lean/Core/LagPort.lean).
The polynomial Hasse derivatives and product rule are from
[Mathlib](https://github.com/leanprover-community/mathlib4/blob/master/Mathlib/Algebra/Polynomial/HasseDeriv.lean).
One active angular order perpetuates a certified label. Producing
new labels remains OPEN.

### 4.10. A single phase that would force new physical visits

**Exact equivalence, existence OPEN.** Use only packets from §4.6
launched at \(s=2^d,\ d\ge2\) with their specified completion heights.
Write A for the set of reattached labels from §4.9, one per nonempty
launch. The focus and height tests define this port without requiring
a site list. Each n in A has both lower and upper arithmetic
certificates. The set A is unbounded exactly when visits are
unbounded. Indeed one late exposure makes a late packet live.
Taking its highest order could pick a different exposure in that
packet, but its origin is already late.

For a compatible phase x write \(x_M\) for its representative at M.
Define contact by
\[
  x\in\overline A\quad\Longleftrightarrow\quad
  \forall M>0\quad \exists n\in A:\quad n\bmod M=x_M .
\]
One n must supply every coordinate of a finite request. There is no
bound on n in this definition. Any one of the following conditions
would suffice, and each is necessary.

* One contact has a nonzero lower coordinate at every prime.
* One contact is distinct from every ordinary nonnegative time.
* A single family of angular values \(v_{p,e}\) is approximated
  jointly through every finite set of clocks and all precisions
  up to a requested e by the integral output of the port, with
  \([Y]v_{p,1}\ne0\) in every prime field.

For the first assertion, request the conductor B! at any cutoff B.
An old label \(n\le B\) is itself a prime and divides that conductor.
Its lower coordinate at n is zero, contradicting the requested
angle. For the second, take the product of moduli distinguishing x
from times 0 through B. No time there can supply that request. For
the third, include the clocks through B at first precision together
with any other requested readings. The coefficient of Y at the
source's own prime is zero. This excludes all old sources in one
test. The lag is part of the completed instrument already, so only
the lower tangent is needed for this escape step.

Conversely take one output n above each cutoff, and take an
ultrafilter refining the tail filter on the cutoffs. In each finite
clock there is a unique preferred residue. The same filter makes
these residues compatible by reduction. Any finite set of readings
coincides at an actual source since the corresponding filter sets
have nonempty intersection. For fixed p both source labels eventually
exceed p, and neither has the mark of p. The limit is a unit on both
arms at every p. No ordinary m can give all those phases, since any
prime factor of m+2 would meet an upper mark. Feeding this contact
through §5.14 of the subdivision note gives the stated v. Conversely
the raw ring condition can be used directly to leave a finite segment.
The [contact proof](../lean/Core/PhaseContact.lean) and
[ring proof](../lean/Core/ContactRing.lean) include both directions.
The [port equivalence](../lean/Core/LagPort.lean) supplies one
packet for the queried precision **and** all lower orders together.
In particular every finite observation at a successful common value
admits a source past any requested cutoff. Its launch can depend
on the observation and cutoff.

**Control on the allowed source.** Keep one genuine seed 3 and allow
arbitrary repeated lag multiplication before checking completion.
For any finite diagram take a positive M divisible by all requested
conductors. Then
\[
       n=(4M-1)(4M+1)=3+2(8M^2-2).
\]
Its two labels coincide with −1 and +1 on that entire diagram.
Both limiting tangents are units at every prime. Yet n is composite
since \(1<4M-1<n\). Even the orbit consisting only of these composite
records meets the backward angle. Closing the algebra generated by
a known site and the lag can thus create the required local appearance
on the wrong source. The actual closure in the criterion is formed
after the height-completed operator. This distinction also explains
why a general local unit supplied by §4.2 gives no new time.

The outstanding step is to obtain one joint contact of the
**completed outputs** outside ordinary time. Neither a frequency
of visits nor an opening at each subdivision occurs in the criterion.

### 4.11. One returning angular direction

**Exact equivalence. The required angular direction is OPEN.** There
is a formulation involving only the paired angular tape and one
binary direction. The whole packet still has to be made jointly,
with the calibration in §4.6. The dyadic probe described below is
applied after focus.

From one completed output W take the last active order j in §4.9.
Read \(U^s(B_j W+C_j(U^2W))\) in characteristic two, \(U=1+Y\).
The absolute paired response for \(n=s+j\) is
\[
       W_n=U^n+U^{n+2}=Y^2 U^n.
\]
Use just the observations \(b_i(W_n)=[Y^{2^i+2}]W_n\) for \(i\ge0\).
The translation by two has a fixed effect on the read order.
Since the angular unit raised to \(2^i\) is \(1+Y^{2^i}\), the sampled
value is exactly digit i of n. One direct proof uses reduction modulo
\(Y^{2^{i+1}}\). Over a fixed prefix r below \(2^i\) the only two
lifts are r and \(r+2^i\). They have distinct readings at the
indicated order and equal readings below it. In particular
\[
   b_i(W_m)=b_i(W_n)\text{ for }i<k
   \quad\Longleftrightarrow\quad
   W_m=W_n\bmod Y^{2^k+2}.
\]
This accounts for every intervening angular order, including the
two initial silent coefficients.

**The one-direction condition.** There is one function x from
subdivision indices to the binary field such that for each cutoff B
some completed emission agrees with x before an index \(k>B\) and
disagrees with x at k. The same direction must work for every B.
The departing emission may change each time. No ordinary label
for x is assumed, and no particular k is prescribed.

Two such departures at successively deeper indices k and l agree
through the first k binary levels. Their paired readings differ at
the angular coefficient \(2^k+2\). Both cannot describe the same
time. If both times were at most B they would be distinguished
already at width \(2^k>B\). Thus at least one is later than B.

Conversely use the common phase x of §4.10 and record its binary
tower. Every specified prefix has completed physical representatives
arbitrarily far ahead. To check this, append the factorial conductor
to the prefix request and use one joint source. At most one ordinary
time has that exact infinite binary expansion. Take two different
completed representatives of the prefix. At least one has a first
different digit. Its departure occurs as late in the subdivision
as the requested precision permits. This works even if the binary
component alone has the expansion of an ordinary time.

The [binary direction proof](../lean/Core/AngularBranch.lean)
checks the whole coefficient statement and both implications. The
branch is allowed to have arbitrarily long inactive intervals. The
remaining question is whether the **completed** response has any
one such direction. An infinite chain of copies of one isolated
angular word fails the departure clause at all sufficiently high
orders.

Prior art on topology is the single-row prime closure result of
[Demangos and Longhi](https://arxiv.org/abs/2009.04229).
A compatible phase can arise from the two separate closures with
different input times. That does not certify the common emitted word.

### 4.12. An additive receiver on one angular value

**Exact interface. Existence of a returning input direction is OPEN.**
One can test the direction from §4.11 directly on a mixed packet.
The receiver needs neither the index of the highest atom nor an
arm-specific time. Keep the angular variable and multiplication by
the offset in the same ring. With s the launch origin, take
\(V_d=U^s W_d\) before reading. Use \(H_M\) from the
[one-order transfer](prime-power-subdivision.md#520-the-angular-operator-deciding-activity)
at the binary prime. Fix a single proposed direction x over the
binary field. At the input of any activation initialize \(F_0=V_d\)
and perform the rotation
\[
       G_i=(H_{2^i}-x_i I)F_i,\qquad F_{i+1}=F_i+G_i.
\]
This is the entire direction selector. The same G both gives the
test and corrects the value sent down the chosen direction.

In the U basis \(H_{2^i}\) multiplies a lower label n by digit i,
as verified in §4.11. Thus passing to G selects those labels with
digit different from the requested direction. Addition restores the
matching part for the next level. Induction gives the coefficient of
the departing arm at order k as the original label coefficient times
the indicator of matching x strictly before k and separating at k.
The translation is invertible and different retained U powers are
linearly independent. The test is nonvanishing as a polynomial.
Evaluation at the ordinary scalar root could give a false silence.

The full condition is
\[
   \exists x\in\mathbb F_2^{\mathbb N}\quad
   \forall B\quad \exists k>B,\ \exists d\ge2 :
       G_k(V_d)\ne0 .
\]
There is one x and a **single completed packet per witness**.
The test mentions no site index or timing cutoff. In the reverse
direction the impulses retained from §4.11 still occur among the
terms of the raw packet. The existence of two departing words past
a common request forces two different lower times whose angular
representations agree up to that request. The guarded lag accounting
then gives at least one physical response later than the requested
cutoff. This proof also permits varying silent lengths.

[The receiver and equivalence](../lean/Core/BranchReceiver.lean)
connect the unmodified two-armed instrument, calibration of all
angular orders on its monomials, and the binary limit condition.
If a packet is silent it contributes zero at every port. The selectors
cannot activate a time missing from the source. The mathematical
issue is forcing a departure at unbounded k in this physical family.
The compactness step in §4.10 supplies such a direction only given
cofinal completed emissions.

### 4.13. The common observation window fixes the rotation

**Exact phase calibration.** Write M for a visible marked conductor.
Compare the paired tone of an origin b with the paired tone of the
single input at a after multiplying by the squared rotor. With
signed orientation the comparison is precisely a residue equality
of b and a+2 at M by §4.8. When the lower label and the comparison
site are in the same guarded turn from s, namely
\[
        s\le a,\qquad s\le b,\qquad
        a+2<s+M,\qquad b<s+M ,
\]
this identifies b=a+2 on the natural axis. Subtract s from both
reduced arguments. Each is strictly below M and congruent, so they
are equal. The launch at \(s=2^d,\ d\ge2\) uses one available
conductor \(M=2^{d+1}\) of exactly the required width. Its paired
factor is visible. The paired binary word gives the same in-turn
decision by §4.11. One whole extra turn is invisible even to the
signed calibrated reading of the first character. See the
[formal turn control](../lean/Core/SharedPort.lean).
The shared input condition has to be carried across completion.
A forward-looking angle on each of two independent tapes does not
assert equality of their time origins.

### 4.14. A shared origin inside the observation

**Two controls.** In §4.13 the origin and height window must travel
with the reading. This follows from two independent calculations.

* In a single guarded launch at origin \(s=2^d\), use the binary
  conductor \(2^{d+1}\). For \(d\ge2\) this fixes an entire turn.
  A lower angle advanced by +2 equals the marked angle of an upper
  site in the same guarded turn if and only if that site really is
  its translate. See [shared port](../lean/Core/SharedPort.lean).
* For the opposite control, use **any** finite batch of prime towers,
  and any desired height B. Take a positive common conductor M and
  \(r=4M+1\). The residue \(4M-1\) is a unit modulo Mr, because its
  common divisor with M divides one and an odd common divisor with r
  divides two. Choose a prime \(a>B+4M+1\) in that class. Its physical
  upper input a+2 is a strict multiple of r. Choose independently a
  prime \(b>a+2\) equal to one modulo M. Then the entire lower field
  agrees with the backward unit −1, and the genuine upper marginal
  b occupies the +2 rotation of a on the requested finite diagram.
  The physical upper coordinate on a's launch fails. Both marginal
  controls use one actual prime each for the entire finite batch,
  including old precision and all requested intermediate rows.

The second construction uses the existing arithmetic progression
theorem only to supply independently active arms for a control.
It supplies no response on the common port. The local pulse can
complete at a single phase only when its evidence comes through one
and the same completed value before projection. See
[the elementary and Dirichlet controls](../lean/Core/SplitOrigin.lean).

The Lean input is [the primes in progressions theorem](https://leanprover-community.github.io/mathlib4_docs/Mathlib/NumberTheory/LSeries/PrimesInAP.html).
The scope of the control is loss of common launch information
under independent choice of the two angular arms.

### 4.15. A completed packet can cross silent subdivisions

**Formal finite control.** Use the exact common-origin receiver
from §4.12 on two launched values. For the binary direction whose
time digit word is that of 1, the launch at 8 has live departures
at subdivisions 1 and 4, and is silent at 2 and 3. The launch at
16 supplies departures at both skipped orders 2 and 3. The same
direction works for all four readings. There is no response at
ordinary lower time 1 itself.

Here is an exact label check of this test. After origin restoration
the launch at 8 has physical lower indices n satisfying \(10\le n\)
and \(n+2<24\). The two surviving labels are 11 and 17. The first
binary digit at which each differs from 1 is, respectively, 1 and 4.
At the later launch 29 and 41 both have their lagged companions
within the completed domain. They separate from the same reference
at orders 2 and 3 respectively. In particular 17 and 41 agree at
binary precision eight. Their paired angular polynomials agree at
all orders strictly below ten, then disagree at ten. This final
assertion includes the intervening coefficients as well as the
single sample order selected by the receiver.

[The calibration module](../lean/Core/AngularPilot.lean) proves
these results through the ordinary packet port. The two different
launches remove the ambiguity between observing the same atom more
closely and resolving two actual labels. This finite return test gives
no implication to a third launch. The direction proposed in §4.12
would have to exhibit arbitrarily deep departures.

### 4.16. The one-value receiver commutes with +2

**Exact transport at the receiver.** Let \(\alpha\) be a compatible
branch, \(x\) its binary reading, \(G_{\alpha,k}\) the departing child
in §4.12, \(L_d w=U^d w\). The corrected angular receiver obeys
\[
       G_{\alpha+d,k}(L_d w)=L_d G_{\alpha,k}(w).
\]
This identity includes all carries. Indeed a label m follows a given
direction through k if and only if the common time rotor through
order \(2^k\) reads the corresponding angular cell. Adding d to m
and to the rotor coordinate preserves this test. Passing through k
but departing on the next subdivision is the difference between
these two nested tests. In terms of the U basis the comparison
holds coefficient by coefficient. The exact polynomial identity
includes all finite mixtures.

Expose one method for an arbitrary completed angular value w,
\[
  \mathcal R_{\alpha,k}(w)=
   G_{\alpha,k}(w)+G_{\alpha+2,k}(U^2 w)=Y^2G_{\alpha,k}(w).
\]
Here the second read is the companion angular observation of the
already guarded response. The physical two-site contraction has
already been performed before the response reaches this interface.
This algebra introduces no second free arm. At the receiver one
multiplies by the squared rotor and carries the direction, or
applies the operator once and appends the same factor. Thus
\[
       \mathcal R_{\alpha+d,k}(L_d w)=L_d\mathcal R_{\alpha,k}(w).
\]
In particular the launch origin can be reapplied before or after
comparison. No rotation time is discarded on passage from one launch
to the next. With \(Y^2\) still available the output is nonzero if
and only if the departing component itself is live.

**Why this measures a new time.** Along one fixed branch any atom
can depart at most once. If it ever disagrees, its first mismatch
separates it forever. If it never disagrees it travels in the
continuing component and gives no departing response. Every fixed
polynomial therefore has a final permitted departure, since it has
finite support in the U basis. Any finite bank of old launches can
be excluded by taking the latest of its finite cutoffs. For this
very same branch a departure beyond every angular order forces a
source past each requested launch and angle together.

[The receiver](../lean/Core/TurningPort.lean) proves both orderings,
the calibrated pairing, the single-direction equivalence and the
finite-bank restriction. One coherent direction with a nonzero
paired reading at a future subdivision after every request is the
remaining condition. In particular the positive implication follows
at each request with arbitrarily many silent intervening subdivisions.
This is conditional. Existence of the recurring direction is OPEN.

### 4.17. Folding the departure detector into the initial port

**Lean-checked interface at the entrance.** The wire can be moved
inside the first coupling. For origin s let f be its **sole** clock
word. Use the first subdivision at which an angle leaves a fixed
direction x. For a clock index i, g(i) is f(i) restricted by that
test on the absolute phase \(s+i\). Derive h(i) from f(i) by the
same port using direction \(x+2\), including its binary carries.
There is one input tape and one direction. The chart definition gives
\[
    h(i+2)=f(i+2)D_x(s+i),\qquad
    g(i)=f(i)D_x(s+i),
\]
where D is the departure projection at the requested order.
The angular clock is \(V=1+H\), and \(U=1+Y\) carries the time arm.
Use the one-sensor interface
\[
   U^s[H^{N-1}]V^{N-1}
   \big(V^2 P_g(UV)\big)P_h(V^{N-1}),\qquad
   P_b(Z)=\sum_{i<N} b(i) Z^i.
\]
The square here is the physical lag. The launch exponent s is
reattached on the timing variable. It occurs once at the outer port.

For a guarded word the possibly wrapped readings at upper slots
0 and 1 are dark. The angular coefficient at local label i after
undoing translation is therefore \(g(i)h(i+2)\) when \(i+2<N\).
Both masks give the same idempotent at these labels. Applying either
one, using both, or applying the departure projector once to the
completed output thus gives **exactly the same polynomial**. One
can filter the lower record first and compute +2 against the original
word, keeping the physical lag in just one place. One can also
retain the upper view with its corrected orientation and leave the
lower input open. This is a ring commutation law at the actual
coupling with signed common origin. The ordinary lag pair has
already been taken here. The angular square in §4.16 accounts only
for the extra phase readout on a resolved output.

**Misalignment control.** Giving the identical lower direction to
both early projections extinguishes every departure of positive
order, on every guarded input. With k positive, two labels in the
same departing child at order k share at least their first two
binary angular readings. Their ordinary representatives would
agree through conductor four, which is impossible under the turn
by two. This control remains in force for any upper observation
height and at any refinement depth. It demonstrates how true
physical activity can be lost entirely by a mistake in arm
orientation.

The [single-value source](../lean/Core/OneOrigin.lean) verifies the
angle ports, the repeated-root contraction, guard conditions, the
two placements of the angular operator, each isolated placement,
the false negative control and the final arithmetic readout. On
the dyadic launches the exact existence target now uses only
\[
           \exists x\ \forall B\ \exists k>B,\ d\ge2:
              \quad\mathrm{direct}(x,k,d)\ne0.
\]
Every invocation takes the same angular direction and a completed
source, with the upper port derived internally. Showing existence
of x with those departures remains OPEN.

### 4.18. One more digit distinguishes a return from replay

**Lean-checked interface. Existence OPEN.** A reading carries just
its direction x, depth k, launch d at least two, and a nonzero
direct response as in §4.17. The reading does not specify which
summand was responsible. On a handoff to a later reading of depth
l > k, keep the direction through the **child** at depth k+1.
All deeper choices, the launch and the delay are free.

For any lower labels m and n contributing to the two readings,
the first follows x for k digits and leaves at k. The second follows
the retained direction for at least k+1 digits. Their two-mark
jets agree at all orders strictly below \(2^k+2\), and disagree at
exactly that row when first separated. Consequently at least one
label exceeds any B smaller than \(2^k\). Otherwise their common
old reading would force equality of both labels.

Two such local readings somewhere beyond each requested depth
suffice. Conversely the direction in §4.17 supplies these comparisons
by asking twice, first past the request, then past the response.
One seed in any class of active readings closed under finding a later
reading in the same class with the retained child would suffice too.
Induction gives arbitrarily late comparisons. A single permanent
choice of direction in advance is unnecessary in this formulation.

**Replay control.** At launch three the completed label 17 exists.
At each k choose the direction of \(17+2^k\). The same 17 now
departs at every k. Each later direction agrees with the earlier
through k digits and disagrees at the very next one. This replay
even converges to 17 and uses one genuine source throughout. On
any fixed direction that source eventually falls silent. Retaining
the extra digit is sharp for this prefix comparison.

The [local comparison proof](../lean/Core/ReturnCarry.lean) checks
separation, the conditional seed rule, the exact equivalence and
the replay. Revisit on finding a transfer on actual source words
that carries a nonempty class through the retained child. Establishing
that transfer is OPEN.


### 4.19. Carry inside the angular ring

**Lean-checked on arbitrary finite angular polynomials.** Put
\(U=1+Y\) over the binary field. The natural labels are exponents
of this one unit. Write \(V\odot W\) for multiplication of matching
coefficients in the U basis. There are two multiplications here.
Ordinary ring multiplication turns the phase. Matching phases performs
the contraction. The +2 output G of a single guarded source W obeys

\[
                 U^2 G = (U^2 W)\odot W .
\]

The left side divides exactly, including the low guard rows.
The input can be a complete angular response instrument supplied with
one word, with no upper seed. The equality with the original
repeated-root coefficient receiver uses its two dark wrap slots.

Let \(M=2^k\), r the retained angle, \(s=(r+2)\bmod M\),
\(c=\lfloor(r+2)/M\rfloor\). The section \(C_{k,r}\) takes
\(U^{r+Mj}\) to \(U^j\) and kills the other angular labels.
All operations return polynomials in the same ring. The old
directional projector is recovered by
\(U^r(C_{k,r}W)(Y^M)\). The equality uses \(U^M=1+Y^M\).
The nested sections compose, and the new wiring identity is

\[
 \begin{aligned}
 C_{k,s}(U^2 W) &= U^c C_{k,r}W,\\
 U^c C_{k,r}G &= (U^c C_{k,r}W)\odot C_{k,s}W .
 \end{aligned}
\]

Both occurrences on the right are sections of **the same W**.
At every positive depth c is zero or one. On refining, r lifts
to r or r+M. If \(r+2<M\), both lifts give zero carry. Along any
one direction, therefore, a single fixed multiplier, either 1 or U,
serves for the whole remaining tail after some finite start.
The charts can still change. For instance at r=7 modulo 8 the
upper chart is 1 and the second row advances once. At r=1 the
upper chart is 3 and the rows are aligned.

The [angular proof](../lean/Core/RotorSlice.lean) gives inflation,
turn, contraction and stabilization. The
[row proof](../lean/Core/PhaseSlice.lean) checks the same operation
on an unrestricted input and identifies its finite guarded reading.

### 4.20. A return needs a new section

**Lean-checked restriction on replay. Positive transfer OPEN.**
For the actual coupled response let \(S_k\) be the set of **positive**
residual indices of the section at depth k on one direction. Stripping
the constant is essential. A completed old label matching every
requested prefix of itself can otherwise remain a nonzero scalar.

One seed in \(S_k\) implies that for every h positive **some** row of
\(S_k\) is missing in \(S_{k+h}\). This prohibits even one-sided
copying that allows arbitrary extra child rows. To check the claim,
let a be the h new digits interpreted as an integer and \(b=2^h\).
The composition rule makes child row j equal to parent row a+bj.
If every positive old row survived, one positive j would give
successive live residual rows by repeating \(j\mapsto a+bj\).
Restoring the old phase gives ordinary labels with successive
increments \(D b^n\), D positive. The first label m is an odd prime,
since the lag-two lower label cannot be 2. A power of b returns
to 1 modulo m. Repeating a full such group m times therefore
forces a larger label divisible by m. This contradicts the lower
mark alone. The [block identity](../lean/Core/CommonClock.lean)
checks the periodic obstruction and the
[section proof](../lean/Core/PhaseSlice.lean) gives the one-sided
implication. Any difference is observable in one sufficiently
wide common jet.

A version read directly in the angular variable uses
\[
 R_{x,k}(d) = \operatorname{divY}\,
 C_{k,x_k}\bigl(G_{d+1}\bigr),\qquad
 \operatorname{divY}(P)=(P(Y)-P(0))/Y .
\]
Here G is the [single guarded response](../lean/Core/JetAngle.lean)
on the one-arm prime input, with the observation height indicated.
The residual state is the family in d. Removing the constant works
also after translating by 1 because substitution preserves constants
and is an involution. A single live positive row distinguishes
the parent from every deeper comparison by the preceding argument.
When no such row exists, every deeper positive section is empty.
The [angular state proof](../lean/Core/RotorSlice.lean) obtains

\[
 R_{x,k}=R_{x,k+h}\quad\Longleftrightarrow\quad R_{x,k}=0\qquad (h>0).
\]

Equality means agreement for **all** observation heights. Any one
fixed height d gives zero once k reaches d+1. A single unequal
finite reading certifies an actual difference. Thus one exact
dual target asks whether there is an x such that for every B
some k>B and d give
\(R_{x,k}(d)\ne R_{x,k+1}(d)\). The order k and precision d may
both be chosen after the request. This is equivalent to the
earlier existence goal, by the common contact argument and §4.19.

Loss alone can reflect the last surviving row. It supplies no new
one. A prospective transfer can keep the carry rule fixed while
changing the entire residual polynomial. The missing input is a
reason why a nonzero descendant survives somewhere past that loss
on one direction of the actual coupled source.


### 4.21. Finite feedback and a single seed

**Lean-checked restriction.** Suppose the completed chart has one
live residual label j>0. Read that label again after adjoining a
fixed block of h>0 digits with value a. This queries the parent at
\(t_0=j,\ t_{i+1}=a+2^h t_i\). Write the returned bits as f(i).
A given future word of any fixed length w can follow **two different
present bits** on this one trajectory. This comparison allows the
word consisting entirely of silence. It rules out reconstructing
the present by any fixed Boolean function of the next w readings
along this block, even if the function is chosen after the seed.

Indeed, let A(s) be the set of length-w future words at all positions
n+s for which \(f(n)=f(0)\). If each future word determined the
present, equality of two windows could be pulled back any number
of available steps. Two of the finitely many A(s) coincide at
s and s+L. For each n with the initial value, the window at n+s+L
equals one at m+s with the initial value at m. Pull back s steps.
This gives the initial value at n+L, hence at every multiple of L.
The increment between successive such labels has the form
\(D(2^{hL})^i\). The block obstruction in §4.20 forces one copy
to be silent. The same argument with a tail of the full one-arm
source rules out any eventual finite backward decoder for it.

The [feedback test](../lean/Core/BlockMemory.lean) fits both different
bits and both matching windows in **one common angular chart at one
finite precision**, stable on raising precision. On the actual input
the residual rows 1, 3, 7, 15, 31 at depth two in direction 1
give lower labels 5, 13, 29, 61, 125. The first and third fire,
the second and last two are silent. This is a finite control.
An isolated one followed forever by zeros passes the ambiguity
test at every width. It supplies no successor.

**Carry control.** In direction −1 at depth three the lower residue
is 7. The upper one is 1 with carry 1. Lower row 8 and upper row 9
read 71 and 73. Upper row 8 reads 65. The completed angular output
at that lower row is silent with guard 64 and live with guard 128.
The proof checks this on the receiver itself. The two width tests
also show why a failed low-precision comparison can be misleading.

### 4.22. One nonzero value after removing finite replay

**Lean-checked ring interface. Nonzero joint value OPEN.**
Complete the matching-phase algebra using the coefficient of each
\(U^n\) after its guard clears. Its rows lie in the binary field.
Addition and matching-phase multiplication are pointwise in this
basis. Quotient by the ideal of finite words. In the resulting
Boolean ring two words agree exactly when their tails agree. Every
finite angular polynomial maps to zero. Complete the response before
passing to this quotient. Taking the quotient separately at every
finite launch erases everything.

Let P be the class of the one input. Write T for the turn induced by
multiplication by U, an automorphism here because the initial slots
are discarded. The quotient product is matching-phase contraction,
whereas the action T shifts exponents. With the orientation pointing
to the upper mark the joint value is

\[
             J=(T^2 P)\odot P .
\]

The [one-source proof](../lean/Core/AngularGerm.lean) identifies J with
the two-step turn of the stabilized output of the guarded receiver.
For each row n, precision n+3 is already sufficient. In a Boolean ring
a single witness z satisfying

\[
 z\ne0,\qquad z\odot P=z,\qquad z\odot T^2P=z
\]

suffices. It is fixed by the product and forces \(J\ne0\).
Conversely J itself is such a witness whenever live. The same proof
identifies this interface exactly with the arbitrarily late angular
difference test of §4.20. A single ordinary firing has class zero.
Both P and its turn survive separately. The source supported at 5
and at all labels 3 modulo 4 starting at 3 gives one real firing
of its two probes, and both arms survive in the quotient. Their
joint value is zero since all labels from 8 on fail the simultaneous
test. This is an instrument control on another input.

On a stream supported at prime labels, predictability of the current
row by a fixed Boolean function of a finite window of strictly later
rows, outside finitely many exceptions, is equivalent to vanishing
in this quotient. A live row above the exceptions would repeat by
§4.21 on the ordinary unit clock. An integer multiple of its prime
label would then be live as well. The reverse direction uses the
zero rule. This applies to the coupled response too. Proving the
failure of all those decoders for that response is OPEN.

### 4.23. Three determined coordinates in every admissible chart

**Lean-checked classification. The fourth coordinate is OPEN.**
Retain one chart \(n=r+Mj\), M positive and both r and r+2 units
modulo M. Use the same source bit P and its turn, with the lower
phase as origin. For any binary truth function F of those two
readings, the [chart proof](../lean/Core/PhaseCorners.lean) shows
that its class vanishes exactly when

\[
 F(0,0)=F(1,0)=F(0,1)=0\quad\text{and}\quad
       \bigl(F(1,1)=0\ \lor\ J_{r,M}=0\bigr).
\]

Here \(J_{r,M}\) is the completed joint response in that chart.
Three coordinates are determined at every requested finite phase.
To check one-arm controls put \(Q=2M+1\). The lower-only reading
uses the original lower phase modulo M and phase −2 modulo Q.
The upper-only reading uses the transported upper phase modulo M
and phase 2 modulo Q. Each illuminated arm has a unit phase at
both clocks. The single-prime progression theorem supplies one
reading beyond any chosen launch, and the companion has a proper
Q factor. To obtain silence take \(t=r+M(B+2)\) and move by
\(Mt(t+2)\). The original two labels divide the resulting two
larger labels. These three controls use only the one input.

In particular an eventual reconstruction
\[
 G(n)=a(n\bmod M)+b(n\bmod M)P(n)+c(n\bmod M)P(n+2)
\]
is possible for **some** fixed positive M precisely when the whole
joint value is zero. A finite collection of periodic coefficients
has a common clock. On a later active chart the three controls force
a, b and c to vanish there. They cannot reproduce the joint reading
there. Conversely zero gives the zero controller. The proof covers
only affine reconstruction from these two arms. The full nonlinear
product is always available.

The ring equality is preserved in binary sections with the actual
carry. A nonzero J is equivalent to **one coherent angle** carrying
a nonzero joint class through all binary chart depths. The same row
may answer several different finite questions. No step above proves
that the fourth coordinate survives even in the root chart. The
next input would have to couple the two arms at one common value
beyond finite replay. Independent periodic arm activity is already
accounted for by the other three coordinates.


### 4.24. Three characters above the same phase

**Lean-checked. The joint character is OPEN.** Here a character
means a unital multiplicative map from the ring in §4.22 to the
binary field, preserving addition. It is a point of that Boolean
ring. The earlier local Fourier characters live on finite clocks.

With the origin on the lower arm, write \(P\) for the same input
and \(V=\sigma^2 P\) where \((\sigma^2 f)(n)=f(n+2)\).
The inverse shift \(\sigma^{-2}=T^2\) is the positive turn in §4.22.
The lower-origin product \(P\odot V\) is the inverse turn of J.
Let \(e_{x,M}\) be the projector onto the phase of x at M. A
character lies over x if it evaluates this projector to 1 for
every positive M. The identity on **arbitrary** auxiliary z is
\[
 \sigma^2(e_{x+2,M}\odot z)=e_{x,M}\odot\sigma^2z .
\]
At M>2 the untranslated upper gate instead gives identically zero
when contracted with the lower one. This includes every carry.

The [fibre proof](../lean/Core/PhaseFibre.lean) establishes `reads`
at x with prescribed bits a,b exactly when, through any requested
clock M after any cutoff, a common row in the selected phase
realizes a,b. In one direction multiply the three corresponding
indicators and evaluate. A character taking 1 on their product
forces a nonzero class there. In the other, request the factorial
clock at increasing cutoffs and take a common binary ultrafilter
value of every row function along those visits. All finite clocks
then agree simultaneously. Choose the rows **before** evaluating
any of the functions.

At every admissible x, §4.23 therefore gives three distinct ring
characters over precisely the same x,
\(\chi_{00},\chi_{10},\chi_{01}\), indexed by their values on P,V.
This holds also for the backward unit. Modulus refinement on
periodic observations alone cannot separate these three points.

### 4.25. The mixed multiplication test

For a fixed admissible x consider a normalized additive readout L
with the complete angular rule
\[
  L(1)=1,\qquad L(e_{x,M}\odot z)=L(z)
               \quad\text{for every positive M and every z}.
\]
The demand on z is unrestricted. In particular it can already
contain either arm or a completed observation. Set
\(L=\chi_{00}+\chi_{10}+\chi_{01}\) in the binary field. Then

\[
 L(P)=L(V)=1,\qquad L(P\odot V)=0 .
\]

This is a **single functional on the actual input**. Every clock
is correct on every tested multiplier. Even a calibrated +2 port,
phase alignment to all orders and two live one-arm readings at one
linear observer allow a false positive. The multiplication defect
is determined on the whole ring. Put
\(A=\chi_{10}-\chi_{00}\) and \(B=\chi_{01}-\chi_{00}\). Then
\[
 L(z\odot w)-L(z)L(w)=A(z)B(w)-B(z)A(w).
\]
Its rank is exactly two. The formula gives the upper bound and the
two arms map to the two coordinate vectors. This is a binary linear
control. The combination prescribes no positivity of real measures.

**Single mixed test, equivalence Lean-checked, existence OPEN.**
At the **same x**, if one normalized additive L with the full
angular rule takes both readings to one and respects just
\[
                 L(P\odot V)=L(P)L(V),
\]
then a completely multiplicative character over x taking both
arms to one exists. Indeed the localized product
\(e_{x,M}\odot P\odot V\) has reading one for every M. Each is
therefore nonzero after removing finite replay. The common
character construction in §4.24 now applies at that very x.
Conversely the multiplicative character is itself such an L.
This produces an exact one-value question. Constructing a successful
L in one direction would imply infinitely many actual returns.
The [checked tests](../lean/Core/PhaseFibre.lean) are theorems
`false_light`, `pull_gate`, `wrong_gate`, `local_lift` and `fourth`.
The fourth character and the mixed test remain equivalent to the
open question. Any transfer from linear harmonic data needs a
reason why it cannot realize the displayed alternating error.


### 4.26. One rotor from the root to the mixed test

**Lean-checked connection. Forced survival OPEN.** Initialize the
integer source at \(U=1+Y\). For launch d let \(s=2^d\).
The only new integer input at the next subdivision is obtained by
squaring
\[
    I_0=U,\qquad I_{d+1}=I_d^2,\qquad I_d=U^{2^d}.
\]
At each d feed this one value to the harmonic readout of §4.6
at height \(\lfloor\sqrt{3s}\rfloor\). The gate and the cutoff
are refreshed as d changes. Assemble the \(2s\) guarded rotor
labels of the resulting binary word into \(W_d\).
The word with matching-phase lag two is the very packet already
used by the departing angular receiver. Every carried chart in
§4.19 can take \(W_d\) as its sole data argument.

At label n choose the stage marked by \(d=\lfloor\log_2(n-2)\rfloor\).
The [source calibration](../lean/Core/RotorInput.lean) proves for
every n at least six that
\[
     s+2\le n,\qquad n+2<3s,\qquad
     G(n)=[U^{n-s}]W_d\ [U^{n-s+2}]W_d .
\]
Both reads are on one word. The upper bit equals the one from a
separate request for n+2, even when that request would change
the launch depth. The test at 17 and 19 spans just such a seam.
The lower reading is row 9 at depth three. Upper row 11 of that
same launch and row 3 of the next launch agree. The original
contraction reads one. This is a finite firing.

After removal of finite replay write p for the class of the first
reading and g for the class of G. Then \(g=p\odot\sigma^2p\)
and \(T^2g=(T^2p)\odot p\). Both individual entries are provably
nonzero. The source construction queries the local harmonic charts
on that single integer value. The reference prime word enters the
proof of calibration. The local rings and the completed dual
now share the same one-input receiver.

The precise positive requirement is one common nonzero z with
\(z\odot p=z\) and \(z\odot T^2p=z\). It would force a new completed
angular response above any request by §4.22. The same receiver can
be tested at the backward unit where the additive failure of §4.25
occurs on the actual words. With all the phase identities imposed,
the additive reading gives 1 on p and on its upper arm and 0 on g.
Theorems `common_input`, `same_receiver` and `arithmetic` prove the
equivalences, while `receiver_control` checks the failure.
Showing that g is nonzero remains OPEN.


### 4.27. One dual point gives infinitely many at that angle

**Lean-checked implication. The joint seed is OPEN.** Here is exactly
what a single illumination can propagate. Fix one coherent angular
direction x. Suppose one binary *multiplicative* character above x
in the ring after removal of finite replay sees the arm bits a,b.
Then there are countably many distinct characters above the **same**
x seeing those very bits on the original source. Each has its own
nonzero mask \(E_i\). Write \(p\) for the lower value supplied by the
rotor, \(V=\sigma^2p\) for its transported probe and \(g=p\odot V\).
The masks satisfy
\[
 \begin{aligned}
     E_i E_j&=0\quad (i\ne j), &
     \chi_i(E_i)&=1,\\
     E_i e_{x,M}&=E_i\quad(M>0), &
     E_i p&=a E_i,\quad E_i V=b E_i .
 \end{aligned}
\]

To prove this, use §4.24 to choose successive returns to the
requested bit pattern beyond the last chosen label, each time
respecting the corresponding factorial clock. Partition the
indices of this one sequence by the natural pairing bijection.
Each resulting subsequence is unbounded, the sets of labels are
disjoint, and for each positive M each subsequence eventually
respects the same M clock. Its indicator defines its mask. A
character obtained along that subsequence reads its mask as one.
Orthogonality forces it to read all the other masks as zero.
For each M the finitely many discrepancies vanish in the quotient.
The family can have silent intermediate launches of unrestricted
length. There is no imposed schedule for finding the next return.

**Unconditional checks.** Above every admissible direction the
three bit patterns 00, 10 and 01 each supply such a family. The
whole family in each case evaluates the actual coupled input to
zero. For the pattern 11, existence of just one qualifying character
is equivalent to the corresponding family with \(E_i g=E_i\) for
all i. The converse uses its first character.

The [dual multiplicity proof](../lean/Core/DualMultiplicity.lean)
formalizes the advancing visits, disjoint masks, the three control
families and the conditional positive family. A single ordinary
occurrence is killed by removing finite replay. The open problem
is existence of one completed positive character in the 11 case.
This is an exact reformulation. The implication starts only after
one has a point that can already answer arbitrarily late requests.

Theorem `one_later` applies this directly to the word. Given a
positive conductor M, a site cutoff B and a launch cutoff D, ask
past \(\max(B,2^{D+1}+6)\) in that one direction. A qualifying
answer necessarily launches beyond D by the word selection rule.
For the converse set D to zero and request a site past B+6 to
clear the two source guards. The equality at a launch boundary
comes from §4.26. This allows arbitrarily many intervening
subdivisions without an extra hypothesis.


### 4.28. A single linear reading through all fixed changes of phase

**Lean-checked operator. Joint survival OPEN.** In the binary ring
modulo finite replay, give label \(i=(r_i,m_i)\) the value
\(v_i(n)=P(r_i+m_i n)\), with \(r_i\ge0,\ m_i>0\). Use the same
source \(P\) of §4.26. A panel is an arbitrary binary function
\(F(n,v)\) of finitely many distinct labels S and the phase of n
modulo some positive M. There is no fixed bound on S or M across
panels. Repeated occurrences of the same label share one input.
Write \(e_i\) for the assignment with that label alone on.

There is one additive idempotent D on the panel values. It is given by

\[
  D F(n)=F(n,0)+\sum_{i\in S}v_i(n)\big(F(n,e_i)-F(n,0)\big).
\]

This formula descends to the **actual** responses, including every
eventual equality among them. To check this take the difference of
two descriptions on their union with a common multiple of the clocks.
Suppose the difference vanishes eventually on the source.

* At a large n, keep the phase and add a positive multiple of M times
  the product of all current labels. Each old label is now a proper
  factor of its successor. Silence can therefore be read arbitrarily
  late in the chosen phase.
* Suppose label i fires, with prime value p. For j with different
  rational root, p can divide its label only if it divides the fixed
  nonzero cross difference \(r_i m_j-r_j m_i\). Pick n beyond both
  cross products for all j, also beyond \(m_i M\). Form D' from M
  times all these other nonparallel labels at n. Now p is coprime to
  \(m_iD'\). Dirichlet on \(p+m_iD't\) keeps i on and makes all those
  other labels composite at \(n+D't\) for sufficiently large t.
* If a different j has the same rational root, at a sufficiently late
  firing of i the equality \(m_j p=m_i(r_j+m_j n)\) forces p to divide
  the other label. That label could be prime only by equality, which
  forces both slopes and both origins to coincide.

Thus the zero row and each needed singleton row give zero. There are
finitely many cutoffs to clear. This also handles labels that become
permanently inactive. The slope-one precedent is Salo's
[Proposition 6.24](https://villesalo.com/article/SwST.pdf#page=29)
on isolated symbols in the prime subshift. The finite affine family,
common phase, actual tail equality and the operator test are the
scope here. See [isolation](../lean/Core/RayIsolation.lean) and
[representation independence](../lean/Core/RayProjection.lean).

D fixes periodic gates and every individual ray. It commutes with
multiplication by periodic masks and with all sections
\(n\mapsto a+bn\), b positive, including every finite digit request.
Indeed the reindexing \((r,m)\mapsto(r+ma,mb)\) is injective, so a
singleton pulls back to the corresponding singleton. Applying D
twice keeps exactly the same constant and singleton rows. In
particular D commutes with +2 on the receiver and keeps both arms,
while \(D(P\,\sigma^2P)=0\). Thus exact linear transport can hold at
every fixed depth with this mixed test erased. Whether the actual
input to D there is nonzero is OPEN. The [transport proof](../lean/Core/RayTransport.lean)
includes the actual seam via §4.26. D is additive and need not
preserve a product. The result gives no rule for interchanging D
with an arbitrary depth that depends on n.

### 4.29. The digit left by one complete turn

**Lean-checked transfer and equivalence. Escape OPEN.** Write \(s=2^k\),
\(U=1+Y\). Read the calibrated input f of §4.26 with two guard rows.
Use the canonical integer bits in a polynomial over \(\mathbb Z/8\).
One common angular input and one rotation suffice:

\[
  A=(1+U^2)\sum_{i<s+2} f_i U^i,\qquad
  a_n=[X^{n+2}]A(X-1),\qquad
  E_s=\sum_{n<s}(a_n-a_n^4) U^n .
\]

The carry is selected in the label basis after reverting the angular
translation. The fourth power on residues 0,1,2 is the canonical lift
of the low bit. The residue 2 is the only one giving a nonzero spare
digit. By direct expansion \(a_n=f_{n+2}+f_n\) as ordinary integers
in this range. Hence \(E_s=2\sum_{n<s}J_n U^n\), with \(J_n=f_nf_{n+2}\).
The binary low bit of the sum is fixed by D. D sends the carry bit
to zero. [DigitPort](../lean/Core/DigitPort.lean) proves the identity
and the exact connection to the source with finite replay removed.
For the general addition law compare the ghost equations for the
[Witt polynomials](https://people.math.rochester.edu/faculty/doug/otherpapers/Hazewinkel-Witt.pdf#page=13).
Only the displayed finite calculation enters here.

Subtract the old packet after one complete turn of length \(2s\).
A direct induction by squaring gives
\[
 U^{2s}=1+Y^{2s}+2Y^s+4R_k(Y)
\]
for an integral remainder at this precision. In the current polynomial
ring the product of \(4R_k\) with the even packet is zero. Thus
\[
 (U^{2s}-1)E_s \equiv 4Y^s\sum_{n<s}J_n (1+Y)^n
                 \pmod{8,Y^{2s}} .
\]
This gives a precision test. At modulus four the entire retained
difference is zero for every input. At modulus eight the observation
at order \(s+j\), for \(j<s\), is
\[
       R_s(j)=4\sum_{i<s}\binom{i}{j}J_i \pmod8 .
\]
No wraparound of the two guard rows is allowed. Precision and angular
order play distinct roles. A query at one low order can miss two
firings by cancellation. A nonzero reading forces a physical firing at
some \(i\ge j\), and the last firing below s gives exactly 4 at its
own relative order because the Pascal matrix is triangular with
diagonal one. A word lit only at 3 and 5 always answers at **absolute**
order \(s+3\) for \(s>3\). Its **relative** top stays 3.

The [complete-turn test](../lean/Core/CarryTurn.lean) proves, with
no assumed stage frequency,
\[
   (\forall B,D\ \exists k>D,\ B<j<2^k,\ R_{2^k}(j)=4)
          \quad\Longleftrightarrow\quad [J]\ne0 .
\]
On the rotor this is equivalent to the original open infinitude
question. Allowing arbitrarily long silence is built into the left
quantifiers. The next obligation is an **independent** arithmetic
identity that forces a departure in relative order. More precision
alone only implements the receiver. The [finite control](complete-turn-check.js)
computes the response by polynomial substitution, digit extraction
and repeated turning. It compares every port with an independent
binary submask calculation on every word for \(s=1,2,4,8\), then
tests fixed replay, one arm, cancellation and a read across the guard.
Any high-half disagreement or growing relative order from the fixed
seed would falsify the claimed wiring.

### 4.30. The carry directly at two angles of the same launch

**Lean-checked transfer. Escape OPEN.** The previous port translates
back to the label basis before taking the spare digit. Here the
receiver takes **only A**, still at the angular origin. Use the
same guarded launch as in §4.29, including the last two source rows.
Let \(V=1+Z\). For dyadic L with \(\deg A<L\) form
\[
  A_+(Y,Z)=A(UV-1),\qquad
  A_-(Z)=\sum_{d<L} [Y^d]A(Y)\,(-Z)^d V^{L-1-d}.
\]
The second quantity is a polynomial. On one monomial \(U^j\) the
binomial theorem gives \(V^{L-1-j}(V-Z)^j=V^{L-1-j}\). The associated
test is entirely angular:
\[
 Q_L(A)=2\left(A-[Z^{L-1}]A_+ A_-\right)\pmod8.
\]
There is one internal turn by two in A. The self-comparison receives
the resulting word with one common phase. The second variable is a
phase used for the contraction. It supplies no additional launch.
All exponents here are ordinary nonnegative exponents. In particular
the recurrence for a full period in positive characteristic cannot
be used to identify \(V^{L-1}\) with the reciprocal of V at this lift.

**A directional precision error.** For analysis alone write
\(A=\sum_{i<L}a_iU^i\). For \(0\le i,j<L\) the top coefficient
multiplied by two is
\[
  2[Z^{L-1}]V^{i+L-1-j} =
    2[\,i=j\,]+4[\,i=j+L/2\,]\pmod8 .
\]
For \(i\le j\) the degree test suffices. Otherwise put \(h=i-j\) and
extract from \(V^L V^{h-1}\). The full turn formula of §4.29 leaves
only \(4[Z^{L/2-1}]V^{h-1}\). Since \(0\le h-1<L-1\),
the binary top port for the half period reads one exactly at
\(h=L/2\). This also follows by splitting at \(V^{L/2}=1+Z^{L/2}\)
in the binary ring. [The kernel proof](../lean/Core/GuardOrder.lean)
tracks the orientation. Changing the order of the two input labels
can turn a 4 into a 0.

For \(s=2^k\ge4\) the largest label of A is at most \(s+3<2s\).
At \(L=2s\) the polluting packet is precisely
\[
              4\sum_{d=0}^3 a_{s+d}a_d U^{s+d}.
\]
For the test word supported on 0 and s there is no joint firing.
Nevertheless the short receiver outputs
\(4U^s(1+U^2)\), already visible at angular order two. At width
four this is the control with labels 0 and 4. The control pertains
to binary inputs, with no primality assertion. With the first two
guard bits zero, the first two factors \(a_0,a_1\) vanish. Divide
the remaining error by \(U^2\) and keep only orders below s. Since
\(4 U^s=4(1+Y^s)\), its effect is confined to relative orders 0
and 1. This last localization uses the two dark bits. It is unsafe
on an arbitrary translated section. For exact reading use the guard.

**One extra precision digit.** At \(L=4s\) the contaminating displacement
\(2s\) lies past the last label. The matched coefficient is then
\(2(a_i-a_i^2)\), zero for 0 or 1 and four for 2. The two unmatched
initial slots and the final guard can contribute only 0 or 1 before
this operation. Thus as an exact polynomial,
\[
             Q_{4s}(A)=4U^2\sum_{n<s}J_n U^n .
\]
The scope includes any fixed sections because the proof holds for
every binary input. When transporting the two arms the internal
section turn is the quotient carry of §4.19. Taking the same numerical
lag in each shortened section would change the experiment.
[Angular substitution](../lean/Core/AngularSquare.lean) proves the
reversed monomial formula, full expansion and protected square.
[Single-input wiring](../lean/Core/ProtectedSum.lean) proves the
identity with both guard rows, including at subdivision boundaries.

At order \(j+2\) this reads \(4\sum_{n<s}\binom{n+2}{j+2}J_n\).
Thus at the last firing n below s both angular ports, this one at
\(n+2\) and the full turn at \(s+n\), give 4. Any angular reading
at \(j+2\) that survives requires a firing at or above j. Agreement
at that top label is an algebraic identity on any source. Both
tests may be silent above a fixed relative order on the calibrated
source. The theorem `rotor_future` keeps both requested cutoffs and the same
interior response at an existential later stage. The remaining
question is how to force that response from the arithmetic input.

**Measured checks.** [The control](guarded-self-turn.js) uses the
two angular substitutions and a coefficient contraction. Only its
external comparison reads the physical pair directly. All 1,112
guarded words at the four tested launch widths passed. At widths
4 and 8 the full error polynomial agreed with the four-term formula,
including 272 cases with both leading bits dark. The two short cases
need care. At width one a single added subdivision still leaves a
displacement of four at the seam. At width two a span of eight has
the same displacement. Use sixteen for both of these small controls.
The checker retains the counterexample and the rightmost read across
the guard at widths 4 through 64 by powers of two. A nonzero protected
output on the isolated control, a disagreement with the signed
weight law, or a missing last response would refute this receiver.


### 4.31. A new depth on every physical row

**Lean-checked obstruction on a specified observer class. Joint
survival OPEN.** Section 4.28 used a single periodic clock at a time.
Here the angular receiver may choose a completely different precision
on each physical row. It can use arbitrarily high powers of any fixed
positive base q. A physical row means an ordinary natural n, before
taking the quotient by replay.

Write \(p_i(n)=r_i+m_i n\) for the integral label. Fix a finite list of
labels for the panel, with arbitrary Boolean row rule \(F(n,v)\). A
positive conductor M stabilizes this rule at n if
\[
 u\ge n,\quad u\equiv n\pmod M\quad\Longrightarrow\quad
 F(u,v)=F(n,v)\quad\text{for every bit assignment }v.
\]
No uniform cutoff for the digit search is required. The stability
is for the truth table on all inputs. Agreement at a single firing
supplies too little information about that table.

**Exact conductor test.** For any fixed finite family and a requested
member i, choose the row cutoff before the conductor. After the cutoff,
at a firing of i with label p, one can realize i alone in that same
cylinder arbitrarily late exactly when \(p\nmid M\). For the forward
implication if \(p\mid M\) then every later label on i is a strictly
larger multiple of p. Conversely take a row above the slope and all
the cross products in §4.28. The selected p already exceeds them.
It avoids M by hypothesis, so it is coprime to the progression step
used to isolate i. Use the other labels only at this row to form that
step. Its numerical size is unrestricted. In particular it is an
error to impose the old sufficient restriction \(n>m_i M\) for a
clock chosen after seeing n.

Suppose that for each ray i, at every sufficiently late n there is
**some** stabilizing conductor that is prime to \(p_i(n)\) whenever i
lights. A dark reading does not ask for a coprimality condition.
Then the additive projection D of §4.28 is still well-defined.
To compare two descriptions, with a potentially different base in
each, subtract them using the union of the rays. For a fixed selected
ray and row, multiply the two stabilizers chosen **for that ray**.
The product is again allowed for the difference. The all-off and
requested singleton controls establish descent. For any finite sum
only finitely many cutoffs are taken. This argument needs no common
clock that simultaneously avoids all active labels on all rows.

In particular \(M=q^{e(n)}\) works for any fixed \(q>0\) if it actually
stabilizes the panel. At a firing above q the label is a larger prime.
The exponent can be unbounded with arbitrary pauses. This covers a
finite set of fixed prime towers via a product. It covers a variable
precision rule only when its phase cylinder stabilizes the whole
rule. It is not enough that the program consulted finitely many digits
when launched at n. The next input might choose its depth in an
incompatible way. See [the physical replay proof](../lean/Core/RowCylinder.lean).

**Sharp boundary of this test.** If an eventual identity on the source
fails its first-order test, and the rule has a stabilizer on every late
row, then some fixed ray has arbitrarily late active labels that divide
**every** stabilizer at that row. Merely advertising a multiple of that
prime does not give the obstruction. A different stabilizer could omit
it. Theorem `essential` is the exact local statement and
`own_prime_needed` is the cofinal one. For any two distinct rays
the mixed word is representable as a first-order response with arbitrary
precision on one fixed base if and only if that mixed word already
vanishes in the quotient. This holds even when the representing panel
may choose a different finite family. On the actual rotor
`angular_boundary` connects the failure of that representation to
the two future readings of §4.30. This equivalence supplies no
arithmetic proof that the failure occurs.

### 4.32. An unbounded marked phase with a silent transported arm

**Lean-checked negative control.** There is actual late motion in a
receiver depending on new primes at increasing depths. In isolation,
even the necessary conductor condition of §4.31 is insufficient.
The control below uses one observed source and the true +2 turn.
It changes the lower observation by a mask. No vanishing statement
about the unmasked product follows.

For depth d choose the dyadic shell
\[
  C_d=\{n:2^{d+1}\mid n+1,\quad 2^{d+2}\nmid n+1\}.
\]
These are disjoint. Every cylinder about the backward unit through a
given binary depth contains all sufficiently deep shells. The phase
\(2^{d+1}-1\) modulo \(2^{d+2}\) is valid on both arms since both
labels are odd. Section 4.23, with its lower-only control, therefore
gives a prime \(p_d>d+3\) in that shell with silent upper label.
Choose these primes so that **every** fixed finite clock eventually
sees the backward unit. Specifically, set
\[
 W_d=\prod_{j=0}^{d}(2j+1),\qquad A_d=2^{d+1}W_d.
\]
Use lower phase \(A_d-1\) modulo \(2A_d\). Both labels \(A_d\pm1\)
are odd and coprime to \(A_d\). The requested solitary control thus
applies. Also \(p_d+1=A_d(2u+1)\), so the binary shell is unchanged.
For a fixed clock \(M=2^k b\) with b odd, the odd part itself occurs
among the factors in the product once \(d\ge (b-1)/2\). At \(d\ge k\)
the binary part is also present, hence \(M\mid p_d+1\) eventually.
The two transported marks read −1 and +1 at all fixed conductors.
These are units in every finite chart. Silence of the upper bit in this
control cannot be diagnosed as a fixed incompatible angle.
Nothing here asks for two live arms
or assumes any distribution of the joint digit.

Let \(g(n)=1\) exactly when for some d both \(n\in C_d\) and
\(p_d\mid n\). For each n the finite modulus
\(2^{D+2}\prod_{d<D}p_d\), with \(D=n+2\), stabilizes this gate.
Indeed the first D shells and their marked factors are preserved
under that modulus. Reaching a later shell would force \(2^D\mid n+1\)
despite \(0<n+1<2^D\). Thus every physical n has a genuine phase
neighborhood. The rule need not extend continuously at the missing
backward unit.

At \(n=p_d\) **every** preserving modulus must contain \(p_d\).
Otherwise \(u=n+M2^{d+2}\) stays in the same shell at the same M
phase but drops the selected factor. The same shift value cannot
reacquire the lower firing while keeping the marked shell and gate.
On a prime row in \(C_d\), g is on exactly at \(p_d\). Put \(z=gP\).
The completed value of z is nonzero because the selected labellings
are cofinal in both depth and physical row. Every fixed finite bank
of shells sees only finite replay. Yet
\[
             [z]\,[P\,\sigma^2 P]=0 .
\]
The [moving control](../lean/Core/MarkedWinding.lean) proves this
on the calibrated input, including the existential late launches
and the universal silence of the masked joint receiver. This is one
returning direction with a phase rule that requires the label's
own prime, and an empty common response on its marked readings.
The conductor test by itself cannot serve as the missing joint law.
A positive input would need the two arms together in one physical
reading surviving finite replay. The controlled example would be
refuted by a late preserving conductor free of the named prime or a
single marked row where both arms fire. The formal proof excludes both.


The theorem `one_shadow_observer` locates the distinction on the dual
itself. Evaluate along the chosen sequence with §4.24's common character.
Every fixed conductor gate above the backward unit is eventually one,
including every binary aperture. Any fixed shell is eventually zero.
The same multiplicative observer
reads the marked word and the true lower rotor as one, the transported
upper label as zero and the true mixed receiver as zero. These assertions
use one observation throughout. Passing to a periodic phase quotient
before observing the moving gate would erase the difference between the
individual shells and their countable union.

## 5. Finite falsification and scope

[The refinement validator](prime-power-subdivision-validation.js) tests
the complete-depth child counts and primitive band energy using exact
integer counts, the phase carry formula against the original residue
test, the full-period formula against direct enumeration and the
boundary and precision controls. The bound OUTPUT records the finite
ranges. The derivations above supply the exact all-parameter claims.
Any disagreement between the residue and carry tests, or between the
child counts and (8), would falsify the corresponding formula.
