# Prime-power subdivision and an absolute Frobenius model

<!-- ledger
id: Q-prime-power-subdivision
status: PARTIAL
todo: SHT
parity: Exact divisibility, CRT, prime-power congruences, integer-valued polynomials and commuting Frobenius lifts. The rank-one rational cocycle is a coboundary. No estimate on the distribution of diagonal integer sections is asserted.
question: Can the natural-line fold be extended in a second, p-adic precision direction, and can its local marked points be realized in a common all-prime Frobenius model related to shtukas?
verdict: The second subdivision index retains a prime's self-factor as a singleton branch. Exact local counts and CRT rectangular counts are derived, and Lean certifies monotonicity, the bounded-height diagonal and survival at all prime-power rectangles iff both flanks are prime. A common Lambda-ring Int(Z)[z] with variable center and a rank-one meromorphic cocycle realizes the local centered Frobenius lifts. Witt-vector specialization produces genuine one-leg or no-leg local shtukas, with ordinary marked valuations recovered through the untilt evaluation. Own-prime lifts preserve the local cylinders and increase marked valuations by one; cross-prime preservation fails at an explicit twin pair. Inverse-limit compatibility and the rationally trivial cocycle yield no unbounded diagonal witness. Absolute geometric descent and twin-prime infinitude remain OPEN.
-->

**Status, 2026-12-23.** Twin-prime infinitude and the existence of a
sufficient global arithmetic estimate remain OPEN. This note constructs and
checks a two-index refinement of the existing natural-line sieve, then gives
it a common algebraic Frobenius model. Its relation to shtukas over
`Spec Z` is a proposed interface. The construction of that geometric
object and its arithmetic payoff remain open.

## Contribution and return record

- Lane SHT; questions Q-prime-power-subdivision and Q-chiral-boundary-depth.
- Starting upstream commit `c8fced6`, the public snapshot of solveathome/twin-primes.
  Report path is this note, the chiral companion, the validator and the standalone
  Lean module. The research branch is based on that upstream commit.
- Disposition PARTIAL. The prime-power rectangles, strict-character comparison,
  local Frobenius identities and local shtuka construction are specified below.
  Global descent, the diagonal lower bound and twin-prime infinitude are open.
- Changed input is the marked precision branch at each prime, with the
  variable-center Frobenius model and exact phase/conductor comparisons.
- Source matches and their first open global comparison are in §§1, 4–6.
- Finite falsifiers and retained output are in §7 and the validator.
- Independent review PENDING. Formal kernel checks cover the named arithmetic
  theorems, while the local shtuka result uses separately cited geometric inputs.
- The exact full consumer is (14). The outcome and forward TODO entries are
  indexed under both question ids.

Research direction and the width/depth question were supplied by contributor
[richard-phillip](https://github.com/richard-phillip), including the request
to connect the prior phase view to local and absolute shtukas. Codex, working
with that direction, performed the literature comparison, derived the marked
refinement and its Frobenius model, wrote the proof/validation code and
prepared these notes. The original moiré programme is credited to Chris
Benjaminsen and [solveathome.org](https://solveathome.org/), with earlier
results retaining their named sources. The exact model variant is not
recorded here. No independent-review credit or novelty priority is claimed.

The earlier working Lean snapshot was in the contributor's checkout based
on commit [12229c4](https://github.com/richard-phillip/solveathome-twin-primes/commit/12229c4).
Its updated NaturalLine module (local-only working snapshot, SHA-256
a48ddefbb66dd9ddd366381d73beff811cacaf46b3370ca93440b6f759ab6817)
was used to identify the strict observation rule. This branch re-derives
that rule as a standalone predicate so the contribution can be checked
without access to that working snapshot or unrelated fork files.

## 1. The source interface and the existing first step

The relevant term in arithmetic geometry is *shtuka* (plural *shtukas* or
*shtuki*). Scholze's [p-adic geometry survey, §7, Definitions 7.2 and 7.4](https://people.mpim-bonn.mpg.de/scholze/Rio.pdf)
defines local shtukas using bundles on a product space and a Frobenius
pullback isomorphism away from specified legs. In mixed characteristic, the
construction uses Witt-vector geometry, and the legs at a geometric point
are described by untilts. The product in that definition is an adic
construction associated to a perfectoid base.

The [Gestalten lectures, Lecture IX, pp. 85–86](https://people.mpim-bonn.mpg.de/scholze/Gestalten.pdf)
describe a proposed all-prime geometric space over `Spec Z`, with a
multiplicative real rescaling action and a suitably equivariant vector
bundle allowing zeros or poles. The [MPIM lecture series](https://www.mpim-bonn.mpg.de/node/23472/index.html)
is developing this programme. Scholze's [10 December 2026 answer](https://mathoverflow.net/questions/518553/would-a-shtuka-over-operatornamespec-bbb-z-prove-effective-results-in-numbe/519575)
identifies the proposed absolute shtuka with this goal and discusses
arithmetic differentials as a desired ingredient. His 14 December edit
reports that Alpöge's released Lean statements omit the shtuka definition.
No theorem from that proposed theory is used here.

The existing strict natural-line operation in the contributor's
[earlier Lean implementation](https://github.com/richard-phillip/solveathome-twin-primes/blob/12229c4/lean/Core/NaturalLine.lean)
folds the two shifted residue tests. Its subsequent local working sweep
is identified in the contribution record above. For this independent
submission, define the strict character directly. For higher flank
`q ≥ 5`, process primes `p ≤ T` and retain q when both q and q−2 are
nonzero modulo p. Write

\[
P_T=\prod_{p\le T}p,\qquad
A_p=\mathbf F_p\setminus\{0,2\},\qquad
s_T=\prod_{p\le T}(1-\nu_p/p),\quad \nu_2=1,\quad\nu_p=2\ (p>2).
\]

The CRT copying and scalar laws follow because each added prime p is
coprime to the earlier primorial and the p lifts of an existing residue
visit every class modulo p exactly once. Thus the one forbidden class at
p=2 or two at odd p are removed, and the rest survive. Testing every
natural factor through T is equivalent to testing only the primes,
because each factor at least 2 has a prime divisor. This equivalence and
the exact square-root observation rule are re-derived in the standalone
Lean module as `strictOpen_iff_prime_tests` and
`strictOpen_sqrt_iff_twin`. An ordinary prime-power subdivision of that
strict test merely takes the preimage of
`A_p` in `Z/p^e Z`; it has `(p−ν_p)p^(e−1)` residues. Every child of an
open parent stays open. This follows directly because the condition
depends only on the first digit. The scalar is therefore independent of e.

The weakness of fixed finite positivity can be checked without the
earlier implementation. At cutoff 9 the observation band `[81,100)`
is entirely hit. The factors 2 and 3 restrict its survivors to 85, 91,
97 (upper flank congruent to 1 modulo 6). Factor 5 divides 85,
factor 7 divides 91 and factor 5 divides 97−2. Moreover, every fixed
`q ≥ 3` is eventually hit by some prime divisor of q in the ordinary
sweep. A second precision direction that only repeats the ordinary
character cannot distinguish the prime self-factor from its other multiples.

## 2. Refine the self-factor branch

Use exponent `e ≥ 1` and allow a divisible flank m provisionally when its
p-adic digits still agree with the prime p itself. Define

\[
L_{p,e}(m)=\mathbf 1\{p\nmid m\ \text{or}\ m\equiv p\pmod{p^e}\},\qquad
H_{p,e}(q)=L_{p,e}(q)L_{p,e}(q-2).
\tag{1}
\]

For q a residue class, the subtraction is cyclic. For a natural candidate
q≥5 both flanks are positive. The new rectangle and its modulus are

\[
I_{T,e}(q)=\prod_{p\le T} H_{p,e}(q),\qquad M_{T,e}=P_T^e.
\tag{2}
\]

Thus there are two independently increasing indices, the fold cutoff T
and the p-adic precision e. Increasing either index can only remove
positions; the reductions commute because the restrictions are
conjunctions and congruence at a higher precision implies congruence at a
lower precision. The original strict tile is contained in every rectangle.

For each odd prime p, the local allowed residues are the strict unit
branches together with two single exceptional cylinders

\[
q\equiv p\pmod{p^e},\qquad q\equiv p+2\pmod{p^e}.
\]

Indeed when q≡0 modulo p, only the first flank requires its self-factor
exception; when q≡2 modulo p only the lower flank requires it. These
branches are disjoint from each other and from the strict branches. At
p=2 the two forbidden classes coincide. At e=1 the exceptional congruences
allow every residue. At e≥2 an even q would require q≡2 and q≡4 modulo
2^e simultaneously, which is impossible. Thus the complete local counts are

\[
d_{p,e}=\begin{cases}
2,&p=2, e=1,\\
2^{e-1},&p=2, e\ge2,\\
(p-2)p^{e-1}+2,&p>2.
\end{cases}
\tag{3}
\]

The prime-power cylinder tree has the following exact transitions.

- Every strict parent has p children.
- At an odd p, each exceptional parent has one child, with the same
  marked integer as its representative modulo the next power.
- At p=2 the even parent at e=1 has zero children. The odd parent has two,
  and this ordinary branching law persists at subsequent depths.
- A rejected parent has zero children at every prime.

CRT now gives, for the complete rectangular period,

\[
N_{T,e}=\prod_{p\le T}d_{p,e},\qquad
\frac{N_{T,e}}{M_{T,e}}=\prod_{p\le T}\frac{d_{p,e}}{p^e}.
\tag{4}
\]

For each fixed cutoff, its limiting fraction as e tends to infinity is
s_T. Its exceptional branches contain information about the exact integer
over every depth, while their contribution to the complete-period
density tends to zero.

The depth iteration itself admits an exact two-index state on each fixed
candidate. Put `d_p(m)=∞` when `p∤m`, and otherwise
`d_p(m)=v_p(m−p)`, with `v_p(0)=∞`. Then

\[
d_T(q)=\min_{p\le T}\min(d_p(q),d_p(q-2)),\qquad
I_{T,e}(q)=\mathbf1\{d_T(q)\ge e\},
\]

with the empty minimum infinite. Width adds one more entry to the
minimum, while depth increases the comparison threshold. This retains
the first rejected depth and its prime witness, rather than requiring a
recomputed primality test at every cell. At any finite integer window,
counting `d_T(q)=e` gives the difference of the counts at adjacent
depths. Summing these finite differences telescopes from the full
exponent-one rectangle to the desired depth. A bound on those losses at
the specified integer origin would give an alternative consumer for
the new geometry.

The depth change has a concrete arithmetic effect. At cutoff 4, q=21
survives e=2 because q≡3 modulo 9 and the lower flank 19 is a unit at 3.
At e=3 the q≡3 modulo 27 condition fails and the composite is removed.

## 3. Exact diagonal theorem and its quantitative interface

**Derived; the principal claims below are Lean-checked.** Define the local
limit by taking every precision. For every prime p and positive integer m,

\[
\forall e\ge1\ L_{p,e}(m)=1\quad\Longleftrightarrow\quad
p\nmid m\ \text{or}\ m=p.
\tag{5}
\]

For the forward direction, if p divides m the difference m−p is divisible
by all p powers, so it is zero. The reverse direction is immediate.
Consequently for a natural q≥5,

\[
\boxed{\forall T,e\ I_{T,e}(q)=1\quad\Longleftrightarrow\quad
q-2\text{ and }q\text{ are prime}.}
\tag{6}
\]

If a flank is composite, some prime divisor is strictly smaller than the
flank and (5) removes it. If the flank is prime, its own factor is permitted
and every other prime is a unit. In particular, an actual twin pair
survives even after its two primes become processed factors.

There is a finite, height-sensitive version. For `q ≥ 5`,

\[
T\ge\lfloor\sqrt q\rfloor,\qquad 2^e>q
\quad\Longrightarrow\quad
I_{T,e}(q)=1\iff(q-2,q)\text{ is a prime pair}.
\tag{7}
\]

To see this, for a composite flank m choose a prime divisor
`p≤√m≤√q`. Both p and m are below p^e since `p≥2` and `q<2^e`.
Congruence to p would imply m=p, which contradicts compositeness.
The positive direction holds by (5) at every stage. At `T=⌊√q⌋` the
result agrees with the ordinary strict square-root character exactly.

For a window `5≤q≤X`, choosing `T≥⌊√X⌋` and `2^e>X` gives a common
finite rectangle that classifies each point correctly. It does not give a
positive lower bound on the number of its open positions inside the window.

The module [PrimePowerSubdivision.lean](../lean/Core/PrimePowerSubdivision.lean)
implements equations (1)–(2) without expanding any huge period. Lean uses
depth k starting at zero, so the exponent in this note is `e=k+1`.
The theorems `rectangleOpen_mono`, `localFlank_all_depths_iff`,
`rectangleOpen_iff_twin_of_height`, `rectangleOpen_sqrt_iff_strictOpen`
and `all_rectangles_iff_twin` verify the order, local limit and both versions
of the diagonal theorem.

### Inverse limits and the natural line

For every odd p the local inverse limit is

\[
H_p=(\mathbf Z_p\setminus( p\mathbf Z_p\cup(2+p\mathbf Z_p)))
       \cup\{p,p+2\}.
\]

At p=2 it is the odd p-adic integers. These are closed, nonempty sets.
The product `∏_p H_p` is the inverse limit of (2), using the ordinary
CRT identifications and, if desired, the cofinal exponents e≥2 so the
bonding maps are surjective. It is uncountable because infinitely many
independent coordinates admit at least two different strict values.
Its product Haar measure is zero by (4), (5), the zero measure of
singletons and the divergence of `∑_p 1/p`.

The diagonal embedding sends a natural q to the same q in each Z_p.
By (6), the intersection with that embedded line above 4 is exactly the
twin-prime set. The strict inverse limit alone has no such natural q:
q itself has a prime factor. The exceptional cylinders repair that
specific self-factor problem. The missing theorem is unboundedness of
the intersection of the refined inverse limit with the embedded line.

For any finite rectangle, choose a prime ℓ>T. CRT provides
`q≡1 (mod M_{T,e})` and `q≡0 (mod ℓ)`. Arbitrarily large representatives
in this progression survive (2) but are composite above ℓ. Therefore
every finite rectangle is positive even when restricted to composite
higher flanks. Compactness and the complete-period products cannot by
themselves bound the required integer witnesses. This is an exact
quantifier check, consistent with the existing finite-stage counterexample.

## 4. A common algebraic Frobenius model with two coordinates

A direct p-th power map on the coordinate q fixes every residue modulo
p but sends the exceptional point q=p to p^p. For an odd prime this leaves
its distinguished depth-two cylinder. Instead put a variable center c
between the two marked points. With integer exponent n≥1 use

\[
F_{c,n}(x)=c+(x-c)^n,
\qquad F_{c,m}\circ F_{c,n}=F_{c,mn}.
\tag{8}
\]

At the p-local specialization choose `c=p+1`; the marked points
`c−1,c+1` then equal `p,p+2`. For odd p, the map `F_{p+1,p}` fixes
both points, preserves every congruence to them at any exponent because
it is a polynomial over Z_p, and is the identity on integer residues
modulo p by Fermat. Thus it preserves every local set H_{p,e}. At p=2,
the strict odd branch is preserved and the exponent-one set is all of
Z/2Z, so the same conclusion holds. Lean checks composition,
commutativity, both marked-point identities, the prime reduction and the
exceptional congruences in `centeredPower_*`.

The choice of center depends on p. If separate centered polynomial maps
with centers p+1 are composed on one coordinate x, they need not commute.
For monic centered powers with distinct exponents m,n the coefficient of
`x^(mn−1)` in `F_{c,m}∘F_{d,n}` is −mn d, and in the reverse composition
it is −mn c. The centers p+1 are distinct for distinct primes.

Here there is a common two-coordinate algebraic repair. Let

\[
B=\operatorname{Int}(\mathbf Z)=
\{g(c)\in\mathbf Q[c]:g(\mathbf Z)\subseteq\mathbf Z\},
\qquad R=B[z],\qquad x=c+z.
\tag{9}
\]

The coordinate c is held fixed and the other coordinate z is raised to
successive powers. On R define `ψ_n|B=id`, `ψ_n(z)=z^n`.
Then `ψ_mψ_n=ψ_mn` and `ψ_1=id`. For any `b∈B`, the polynomial
`(b^p−b)/p` takes integer values on integers by Fermat, hence belongs to B.
It follows that the identity of B reduces to Frobenius modulo p. The
polynomial variable z has the usual power Frobenius reduction. Thus

\[
\psi_p(r)\equiv r^p\pmod {pR}\qquad(r\in R)
\tag{10}
\]

for every prime p. The ring is torsion-free over Z, and (10) together
with commutativity supplies a Λ-ring structure in Borger's flat-ring
convention. The generic fiber is `Spec Q[c,z]`, a two-dimensional
affine space. Its integral coordinate ring in (9) uses numerical
polynomials in c.

This is an actual discrete all-prime Frobenius family on a common ring.
Evaluation `c↦p+1` on B followed by p-adic completion of the specialization
recovers the local centered map (8) on x at every p. In the retained
common ring, the two maps commute because c is a fixed coordinate.
The numerical-polynomial ring and its trivial Adams operations are
classical (Elliott, [2006](https://doi.org/10.1016/j.jpaa.2005.09.003)
and [2010, Proposition 1](https://www.numdam.org/item/10.5802/acirm.34.pdf));
the commuting Frobenius-lift criterion is in Borger's
[Λ-rings and the field with one element, opening section](https://arxiv.org/abs/0906.3146).
The application to the two marked prime self-factor cylinders is the
local contribution of this note. Priority has not been established.

### Infinite subdivision of the center coordinate

The ring B has a direct p-adic interpretation. For every p,

\[
\widehat B_p=\varprojlim_e B/p^e B\ \simeq\ C(\mathbf Z_p,\mathbf Z_p).
\tag{11}
\]

Each integer-valued polynomial extends continuously to the p-adic
integers by density and has integral values there. Such a polynomial
reduces to zero modulo p^e at all arguments exactly when it is in p^e B.
By Mahler's expansion, every continuous Z_p-valued function is the uniform
limit of sums of binomial polynomials with Z_p coefficients tending to
zero. Truncate and choose integer representatives of the coefficients
modulo p^e. This gives surjectivity onto every ring of locally constant
Z/p^e Z-valued functions; any such function has a continuous integral lift
by choosing finitely many representatives. Taking compatible reductions
proves (11). This is a classical completion, using the theorem of
[Mahler (1958)](https://ems.press/books/dms/252/4989) in the form stated
by [de Shalit, §1](https://math.huji.ac.il/~deshalit/new_site/files/Mahler.pdf).

In particular the center coordinate has all finite clopen cylinder
partitions and their inverse-limit completion; the z coordinate carries
the power operations. Equations (9)–(11) supply a common ring with
both structures. The construction has only a discrete positive-integer
monoid action. Section 5.1 gives a genuine local shtuka specialization.
A realization in Scholze's proposed absolute geometric category, with
the real rescaling action and global descent, is OPEN.

## 5. A rank-one meromorphic Frobenius cocycle

The divisor polynomial for the two marked points is

\[
D(z)=z^2-1=(x-c+1)(x-c-1).
\]

Use the polynomial quotient

\[
u_n(z)=\sum_{j=0}^{n-1}z^{2j}=\frac{\psi_n(D)}D,\qquad
u_{mn}=u_n\,\psi_n(u_m),\qquad u_1=1.
\tag{12}
\]

The quotient notation means the displayed polynomial even at z=±1.
The first equality is the geometric sum identity, and the cocycle law
comes either by multiplying the sums or by telescoping D. On the free
rank-one R-module with basis b, the maps `ψ_n^*M → M` given by
`b↦u_n b` satisfy exactly the composition compatibility. They become
isomorphisms after passing to the fraction field and define meromorphic
modifications. The gauge `D^(-1)b` trivializes every map there, so this
rank-one cocycle is a rational coboundary.

At `c=p+1`, D specializes to `(x-p)(x-p-2)` and reduces modulo p to
`x(x-2)`. Also `u_p(z)≡(z²−1)^(p−1) (mod p)`. The original strict
open test is precisely the condition that D, or equivalently u_p, is a
p-adic unit. The additional branches in (1) are the congruence cylinders
about its two marked zeros, treated individually at each precision.

There is a precise local contraction calculation. For an integer z
with z²≠1, write `v=v_p(D(z))`. Then

\[
v_p(D(z^p))=\begin{cases}0&v=0,\\v+1&v>0,\end{cases}
\qquad v_p(u_p(z))=\begin{cases}0&v=0,\\1&v>0.\end{cases}
\tag{13}
\]

For v=0, reduction modulo p makes the first equality immediate. For
v>0 write `z²=1+p^v a` with p∤a and expand the p-th power. The linear
term has valuation v+1 and every higher term has valuation at least
v+2 for odd p. At p=2, odd z gives `v_2(z²−1)≥3`, so the same comparison
holds. Equation (12) gives the second equality. For z=±1, D stays zero
and u_p(z)=p. Thus repeated own-prime Frobenius makes the marked
divisibility grow by exactly one digit per step in a nonzero marked
branch. The same holds in Z_p by the binomial argument. In particular,
following a changing point can approach a marked zero even when the
original point was a composite candidate. The test (5) applies to one
fixed point through all precisions.

### 5.1. A genuine local shtuka from the same multiplier

The rank-one multiplier has an exact mixed-characteristic realization
after Witt-vector specialization. This is a classical geometric
construction applied to (12), with the following choices and hypotheses.

Fix p, let C be a complete algebraically closed extension of Q_p, and
write F=C^♭ and `A_inf=W(O_F)`. Let `θ:A_inf→O_C` be Fontaine's untilt
map and φ its Witt Frobenius. For an integer q≥5 put
`r=q-p-1 ∈ Z_p`. Choose `a∈O_F` with `a^♯=r`, using a compatible
sequence of p-power roots in C. If `r=±1`, choose the roots so that
`a²≠1`; a nontrivial compatible system of p-power roots of unity supplies
such a choice. For `r²≠1`, the condition is automatic by multiplicativity
of the sharp map. The ring homomorphism

\[
R\longrightarrow A_{\inf},\qquad
b(c)\longmapsto b(p+1),\qquad z\longmapsto[a]
\tag{13a}
\]

intertwines ψ_p with φ, since φ fixes the integral scalars and
`φ([a])=[a^p]`. Under it the polynomial u_p becomes

\[
\xi_a=1+[a^2]+\cdots+[a^2]^{p-1}.
\tag{13b}
\]

If p∤r²−1, then `a²−1` is a unit in O_F. Reduction of ξ_a modulo p
is `(a²−1)^(p−1)`, a unit; hence ξ_a is invertible in A_inf. If
p divides r²−1, the tilting residue identification gives `a²∈1+m_F`.
By choice a²≠1. The reduction of ξ_a modulo p is nonzero and in m_F;
under `W(O_F)→W(O_F/m_F)` the element ξ_a maps to p, showing its
zeroth Teichmüller coefficient is a nonunit and its next coefficient
is a unit. This is the degree-one primitive condition (Anschütz,
[Lectures on the Fargues–Fontaine curve, §5 and Exercise 7.6](https://janschuetz.perso.math.cnrs.fr/skripte/vorlesung_the_curve.pdf)).
In fact (13b) is exactly the exercise's cyclotomic primitive element
with `epsilon=(a²)^p`. Thus it generates the Cartier divisor of an
untilt of F, using the primitive-ideal correspondence of Scholze–Weinstein
[Theorem 6.2.11 and Definition 11.4.1](https://www.math.uni-bonn.de/people/scholze/Berkeley.pdf).

Take `S=Spa(F,O_F)` and its mixed-characteristic adic product
`Y=S ×̇ Spa Z_p`. The trivial line bundle on Y with
`φ^*O_Y→O_Y` acting by ξ_a is a local shtuka of rank one. It has no
leg in the unit case and one leg along the primitive divisor in the
marked case, by the preceding criterion. Its multiplication map is
regular and invertible off precisely that divisor. This realizes the
strict local unit test on the original candidate as the absence of a
leg, since `r²−1=(q-p)(q-p-2)≡q(q-2) (mod p)`.

The original untilt C, used to represent the integer q, still gives
the exact arithmetic quantities

\[
\theta([a]+p+1)=q,\quad
\theta([a]-1)=q-p-2,\quad
\theta([a]+1)=q-p,\quad
\theta(D([a]))=(q-p)(q-p-2).
\tag{13c}
\]

At an odd p a marked residue has exactly one of the last two linear
factors divisible by p. Its valuation at the chosen integer evaluation
specifies each exceptional precision cylinder in (1). At p=2 the separate
linear factors retain the distinction in the exceptional tests. In the
marked case `θ(ξ_a)=u_p(r)` is nonzero of valuation one by (13) and its
value p at r=±1. The shtuka's leg is therefore at a different untilt
from C. Its primitive divisor can depend on the chosen compatible roots.
Its presence by itself detects divisibility, including composite hits
and the prime self-factor; (13c) retains the additional precision.

Two scope checks are important. First, a purely integral specialization
`z↦r` into the Witt ring, without the Teichmüller lift, is compatible
with ψ_p only if `r^p=r`; Witt Frobenius fixes Z_p. At p=2 and q≥5,
`r=q-3≥2`, so even actual twin integer points fail this specialization
condition. Second, the original θ is not a Frobenius-invariant map. For
the moving evaluations `θ_i=θ∘φ^{-i}` one does have
`θ_i(φ^i([a]))=r` for all i≥0. This gives an exact local moving-leg
interpretation of the Frobenius orbit. The untilts and choices at
different primes still require a global comparison before that orbit
can control the same natural-line count.

There is a direct local comparison with the real rescaling picture in
Scholze's Gestalten lecture, p.85. At the level of the mapping-torus
construction with relation `(y,s)∼(φy,s/p)` on `Y×R_{>0}`, the identity
`[y,ps]=[φy,s]` explains how multiplication by p on the positive real
coordinate recovers the local Frobenius action. The rank-one map above
is meromorphic along its leg, so descending it as a modification needs
that leg data as well. This describes the local relation between the
discrete depth orbit and rescaling; constructing the common global
geometric object and its comparison maps remains open.

## 6. Two checked limitations of the algebraic gluing

**Local versus global open schemes.** Even without the marked exceptions,
the naive strict open scheme `U=Spec Z[x,1/(x(x−2))]` has no algebraic
Frobenius lift at any prime p. The p-adic completion of U does admit a
local lift. Here is the scoped obstruction.

Suppose a Z-endomorphism of its coordinate ring induces p-th power
Frobenius modulo p. Its generic fiber is a morphism of the thrice-punctured
projective line (punctures 0, 2, infinity) over Q. If the morphism is
nonconstant, it extends to a map of P¹ of degree d. Over an algebraic
closure, every preimage of the three removed points is one of those
three points. Each fiber has total multiplicity d, so their contribution
to ramification is at least 3d−3. The characteristic-zero Hurwitz formula
gives total ramification 2d−2, hence d≤1. In the constant case the
rational map has degree zero.

Write the image of x as `a(x)/b(x)` with integral coprime rational
numerator and denominator polynomials of degrees at most one, jointly
primitive over Z. Because it belongs to the localization, for some
`h∈Z[x]` and k≥0 we have `a(x)(x(x−2))^k=b(x)h(x)`. If b became zero
modulo p, joint primitivity would make a nonzero modulo p, contradicting
this equality in F_p[x]. Thus the reduced rational expression has degree
at most one, while the p-th power Frobenius on the special fiber has
degree p. This contradiction applies also to p=2, where the punctures
0 and 2 merge in the special fiber but the map on its function field
still has degree two. The characteristic-zero Hurwitz input is standard
([Poonen, Theorem 2.5.7](https://www-math.mit.edu/~poonen/papers/curves.pdf)).

For comparison, on the p-adic completion of the same coordinate ring,
substitution `x↦F_{p+1,p}(x)` is defined because the image of x(x−2)
is a unit modulo p. An inverse lifts at each finite p-power by a finite
geometric series and these inverses are compatible. This is a ring-level
local Frobenius lift on the completed open scheme. The marked exceptional
branches require the ambient coordinate and its divisors. The obstruction
above refers to algebraic self-maps of U; meromorphic modifications,
completion, a larger ambient space and other notions of absolute geometry
are outside that argument.

**Cross-prime transport.** In the common two-coordinate ring the entire
monoid does not preserve each p-local allowed set. The actual twin pair
`(17,19)` lies in the local set at p=5 and e=2. Keeping c=6 and applying
the exponent 2 map sends x=19 to `6+13²=175`. This is divisible by 5
but fails `175≡5 (mod 25)`, so it leaves H_{5,2}. Thus (8) at a fixed
center commutes exactly as maps, yet the admissible locus has only the
own-prime invariance established above.

One may assemble the own-prime operations by applying each to only its
own factor of a product of p-adic completions. Such maps commute and give
the local Frobenius at the corresponding residue fiber. This construction
does not preserve the natural diagonal either. For example at p=5
the map `F_{6,5}` changes x=19 on that factor, while all other prime
coordinates remain 19. If the result were an integer diagonal, injection
of Z into any one of the untouched Z_ℓ would force its integer to be 19,
inconsistent with the changed factor. A genuine global comparison must
retain the shared integer section and relate the distinct local centers.

## 7. Validation, attribution and the next obligation

[Validation script](prime-power-subdivision-validation.js) computes the
local sets by both flankwise congruences and disjoint unit/marked residue
classes, counts every child in the selected finite lifts, checks the CRT
product on complete rectangles, compares (7) with direct trial division
at every tested integer height, tests the common-center composition and
cocycle, checks the valuation identities including p=2, and exercises
the two controls in §§2 and 6. Its bound OUTPUT records all ranges and
counts. Exact powers and modular residues use BigInt where needed. The
first validation run exposed an unsafe floating-point modular calculation
at high precision; the arithmetic was corrected before the recorded run.
The later re-embeds add the precision counterexample, the chiral phase
checks and the affine-transfer/commutation controls, with every prior
reported count reproduced. These are
finite consistency checks; the
claims are supported by the displayed arguments and the named Lean
theorems, at their respective scopes.

`lake build Core` completed successfully, and `#print axioms` for the
all-rectangle equivalence, the bounded-height theorem, its natural-line
comparison and the exceptional-cylinder theorem lists only Lean's
standard `propext`, `Classical.choice` and `Quot.sound`. The local
shtuka specialization in §5.1 is a mathematical derivation from the
cited geometric theorems; those inputs have not been formalized in this
module.

Fresh-clone validation was completed against the pinned upstream baseline
and the local research commit. The new validator's embedded output
reproduced, the Lean package built, and `git diff --check` passed.
`node research/qc/selftest.js` passed all 58 positive fixtures and 47
controls. The full `node research/audit-numbers.js` audit passed 251 of
251 checks in 626.6 seconds of reported wall time. These are routine
repository validations in addition to the 0.7-second bounded research
validator; they do not establish an arithmetic lower bound. The
`node research/qc.js --index --strict` gate returned 202 whole-corpus
findings in the public mirror. Its five selected baseline checks returned
identical totals (157) before and after, and the follow-up filtered check
found zero findings naming the new research notes or validator. The
generated indexes are current. Independent mathematical review remains
PENDING.

Sources were searched in the conventions of local shtukas, shtukas over
Spec Z, Λ-ring Frobenius lifts, binomial rings and Mahler expansions.
The constructions of Borger, Elliott and Mahler supply the known
algebraic ingredients. There is no priority claim for (1), (9) or (12).
The public absolute-shtuka definition and any theorem producing an
arithmetic lower margin from it remain unestablished in this comparison.

The remaining concrete arithmetic target can be written in the refined
coordinates. Let e(X) be any integer exponent with `2^e(X)>X` and take
`T(X)=⌊√X⌋`. It would suffice to establish for unbounded integer X

\[
\sum_{X/2<q\le X} I_{T(X),e(X)}(q)>0.
\tag{14}
\]

For X≥10 this is an exact twin-prime count by (7). It is the same
arithmetic obligation at a different interface. On this particular
window, every flank exceeds T(X). Since p^e(X)>X for each p≤T(X),
the exceptional congruences would require equality of a flank with p,
which is impossible there. Thus the final-depth rectangle agrees
pointwise on the window with the strict natural-line tile. The deeper
primitive Fourier modes from the marked branches cancel there when
reassembled as the full exception indicators. An arithmetic use of
depth would need a comparison across the intermediate losses, a global
geometric descent, or some other estimate on the same window.
To advance it through
the shtuka direction, the next research step must identify a global
comparison or arithmetic height/trace input which acts on the shared
integer section in (14), and prove a lower bound for that count.
Complete-period counts, independent p-adic limits and a rational
coboundary do not supply it. The bounded-height consumer uses the actual
anchored integer line. The next comparison must retain that origin and
height restriction, consistent with the corpus's existing distinction
between complete-period density and anchored occupancy.


### Next bounded research checkpoint

Use the new affine transfer realization in the chiral companion §4.2
as the starting object and compare the diagonal fixed-section count
with an arithmetic correspondence or trace theorem in the owning
conventions of the Bost–Connes endomotive, adelic scaling site and
shtukas over Spec Z. The required test is whether the theorem retains
the common integer evaluation, the fixed displacement two, and the
height window in (14). A statement for product Haar measure, a moving
local point or an unconstrained rescaling orbit fails that interface
unless an additional transfer is proved.

Proposed owner is the SHT research branch; independent reader remains
PENDING. The next pass is a source-and-proof checkpoint at most two
hours of active work, with only bounded validators for a named
candidate. It allocates no new large enumeration and must return a
checked new input or the precise first unmatched hypothesis.
