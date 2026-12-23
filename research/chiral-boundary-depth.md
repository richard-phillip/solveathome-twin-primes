# Chiral boundary, higher conductors and the depth of subdivision

<!-- ledger
id: Q-chiral-boundary-depth
status: PARTIAL
todo: SHT
parity: Exact fractional-part and finite Fourier algebra, with coprime CRT controls. No inequality for diagonal prime-pair occupancy is derived.
question: What does the phase view's chiral boundary actually delimit, and does refinement in the modulus exponent introduce information beyond the existing width-only fold?
verdict: The boundary is an exact half-phase threshold in a floor-difference/carry formula, with infinitely many repeated thresholds. At depth e on n^e and (n-1)^e the first threshold moves to t=(n(n-1))^e/(2(n^e-(n-1)^e)); negative phase pairs occur on both sides. The complete-period count is an exact floor sum. Prime-power oscillators are additive characters of conductor p^e, and the marked cylinders give nonzero primitive-conductor Fourier coefficients and exact energy 2(p-1)/p^(e+1) for odd p,e>=2. The prime-local depth embeddings assemble as commuting affine transfers on the profinite integers using multiplication, unit twist and translation, but their integer diagonal fixed-section condition is restrictive. No estimate after restriction to the integer observation window follows. The absolute geometric/arithmetic connection remains OPEN.
-->

**Status, 2026-12-23.** The chiral phase boundary has an exact local
interpretation, and the second subdivision index supplies new Fourier
resolution for the prime self-factor branches. No bound on unbounded
occupied observation windows follows from the phase boundary or the
complete-period spectrum.

The source for the boundary was the contributor's local working view
`tools/decomp/euler-phase-2310.py`, SHA-256
66397319268928c9352cb33f852cabee9fe526e093df047bbcec57a881952e10.
It is a local-only snapshot from the contributor checkout based on
12229c4. The original rendering/encoder file is outside this branch;
the exact phase predicate, composite-n mask and independent numerical
checks are reproduced completely below and in the validator. The
earlier strict wheel is in the contributor's
[NaturalLine.lean at 12229c4](https://github.com/richard-phillip/solveathome-twin-primes/blob/12229c4/lean/Core/NaturalLine.lean).
The refinement and its local and absolute Frobenius models are in
[prime-power-subdivision.md](prime-power-subdivision.md), whose contribution and source-custody record also covers this companion. Independent review is PENDING.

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

### 4.2. Assemble the local depth transfers on the profinite integers

The p-local transfer above has a concrete expression in the global
character algebra, using the Bost–Connes multiplication and transfer
and its profinite-unit action. Let b_p be the element of the product
ring Zhat with coordinate 1 at p and 0 at every other prime. Set

\[
\lambda_p=1+(p-1)b_p\in\widehat{\mathbf Z},\qquad
w_p=(1,p^{-1},p^{-1},\ldots)\in\widehat{\mathbf Z}^{\times},
\]

where the 1 in w_p is at p and the other inverses are taken in their
respective Z_ℓ. Then λ_p=p w_p. The product λ_p x scales the p
coordinate by p and leaves every other coordinate unchanged. Multiplication
by λ_p is injective, with image pZhat.

For a fixed integer center a define the affine embedding

\[
J_{p,a}(x)=\lambda_p x+(1-\lambda_p)a.
\tag{9}
\]

On the p coordinate this is x_p↦a+p(x_p−a); on all other prime
coordinates it is the identity. Hence its transfer on locally constant
functions is

\[
D_{p,a}f
=S_{(1-\lambda_p)a}\,\rho_p\,\sigma_{w_p^{-1}}f,
\qquad (\sigma_v f)(x)=f(vx).
\tag{10}
\]

To check the formula, put y=x−(1−λ_p)a. The right-hand side vanishes
unless y∈pZhat, which is precisely the image condition of J_{p,a}.
On that image it equals
\(f(w_p^{-1}y/p)=f(J_{p,a}^{-1}x)\).
In particular, for the cylinder C_{p,a,e}={x:x_p≡a mod p^e},

\[
D_{p,a}\mathbf1_{C_{p,a,e}}
=\mathbf1_{C_{p,a,e+1}}.
\tag{11}
\]

All other local coordinates are untouched, so the embeddings J_{p,a}
and J_{ℓ,b} commute for p≠ℓ, even when the centers differ. Their
transfers commute by the same image and inverse identities. This gives
a common exact realization of the prime/depth update as commuting
affine cylinder embeddings of Zhat. Formula (10) uses ordinary
multiplication transfer, profinite-unit pullback and translation; the
coefficient algebra is the complexification from §4.1; translation by any profinite integer acts on every finite quotient by its residue.

There is an exact fixed-section restriction. If x is the diagonal
embedding of an integer q and J_{p,a}(x) is the diagonal embedding of
an integer q', any unchanged coordinate ℓ≠p forces q'=q. The p
coordinate then gives (p−1)(q−a)=0, so q=a. Thus for the two
marked centers p and p+2, surviving diagonal fixed sections of these
affine maps are the marked integers themselves. A shared diagonal fixed
section of maps at two distinct odd primes occurs precisely when their
chosen marked integers agree, equivalently the primes differ by 2
and the center choices coincide. This is an incidence reformulation of
the prime-pair condition; the existence of unbounded such sections
requires an additional arithmetic theorem.

This gives the first bounded follow-up comparison on the research
branch. It matches the local conductor operation to a global profinite
transfer algebra while identifying exactly which integer sections it
retains. It is a discrete affine construction. The corresponding
absolute shtuka descent and an estimate for the actual integer sections
are still OPEN.

## 5. Finite falsification and scope

[The refinement validator](prime-power-subdivision-validation.js) tests
the complete-depth child counts and primitive band energy using exact
integer counts, the phase carry formula against the original residue
test, the full-period formula against direct enumeration, the affine transfer and commutation in §4.2, and the boundary and precision controls. The bound OUTPUT records the finite
ranges. The derivations above supply the exact all-parameter claims.
Any disagreement between the residue and carry tests, or between the
child counts and (8), would falsify the corresponding formula.
