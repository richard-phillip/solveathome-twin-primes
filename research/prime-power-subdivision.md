# Prime-power subdivision and an absolute Frobenius model

<!-- ledger
id: Q-prime-power-subdivision
status: PARTIAL
todo: SHT
parity: Exact divisibility, CRT, prime-power congruences, integer-valued polynomials and commuting Frobenius lifts. The rank-one rational cocycle is a coboundary. No estimate on the distribution of diagonal integer sections is asserted.
question: Can the natural-line fold be extended in a second, p-adic precision direction, and can its local marked points be realized in a common all-prime Frobenius model related to shtukas?
verdict: The second subdivision index retains a prime's self-factor as a singleton branch. Exact local counts and CRT rectangular counts are derived, and Lean certifies monotonicity, the bounded-height diagonal and survival at all prime-power rectangles iff both flanks are prime. A common Lambda-ring Int(Z)[z] with variable center and a rank-one meromorphic cocycle realizes the local centered Frobenius lifts. Witt-vector specialization produces genuine one-leg or no-leg local shtukas, with ordinary marked valuations recovered through the untilt evaluation. Own-prime lifts preserve the local cylinders and increase marked valuations by one; cross-prime preservation fails at an explicit twin pair. Unweighted depth-loss telescoping on (X/2,X] from e=1 or fixed e_0>=2 does not bypass the u=2 sieve barrier: step e=1->2 already carries the (log X)^(-2) collapse with complete-period ratio kappa_2(11)=63529/31185>2 (>50% composite impostors at e=2), and primes with p+p^e>X are already strict on (X/2,X]. Inverse-limit compatibility and the rationally trivial cocycle yield no unbounded diagonal witness. Absolute geometric descent and twin-prime infinitude remain OPEN. On the marked branch away from the self-factor, Lean identifies finite depth with a capped valuation and sums positive offsets below the first omitted power to the factorial valuation. The odd-prime centered orbit gains one valuation digit per power step under the hypotheses of §5.2. Lean also realizes two exact charges at a common positive degree across a finite set of odd primes, with one extra digit per prime. The old digits agree as the prime cutoff and cap both grow. For m congruent to 5 mod 15 the degree must grow with the cutoff. The starting chart inputs and the signed transfer are open.
-->

**Status, 2026-12-26.** Twin-prime infinitude and the existence of a
sufficient global arithmetic estimate remain OPEN. This note constructs and
checks a two-index refinement of the existing natural-line sieve, then gives
it a common algebraic Frobenius model. Its relation to shtukas over
`Spec Z` is a proposed interface. The construction of that geometric
object and its arithmetic payoff remain open.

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
reports that Alpöge's released Lean statements omit an explicit `Shtuka`
type. The Lean comparison here uses only the
[compact proof](https://github.com/lsernau/grh-lean/tree/main/grh-compact).
Its Kummer chart supplies local period-ring data and a Galois depth step.
The independent local count has a small Mathlib target. Section 5.2 describes
the compact import. Section 5.3 compares the same local step with its community counterpart.

The closest completed repository object is
[Core/NaturalLine.lean](../lean/Core/NaturalLine.lean), reviewed in
[Q-natural-line-sweep](natural-line-sweep-review.md). For higher flank
`q ≥ 5`, process primes `p ≤ T` and retain q when both q and q−2 are
nonzero modulo p. Write

\[
P_T=\prod_{p\le T}p,\qquad
A_p=\mathbf F_p\setminus\{0,2\},\qquad
s_T=\prod_{p\le T}(1-\nu_p/p),\quad \nu_2=1,\quad\nu_p=2\ (p>2).
\]

The current theorems `prime_step_lift_counts`,
`naturalState_conservation` and `naturalState_sqrt_rest_iff_twin_prime`
establish the exact CRT copying, scalar and observation rule. An ordinary
prime-power subdivision of that strict test merely takes the preimage of
`A_p` in `Z/p^e Z`; it has `(p−ν_p)p^(e−1)` residues. Every child of an
open parent stays open. This follows directly because the condition
depends only on the first digit. The scalar is therefore independent of e.

The prior review exhibits the precise weakness of fixed finite positivity.
At cutoff 9 the observation band `[81,100)` is entirely hit. Moreover,
every fixed `q ≥ 3` is eventually hit by its own factor q in the ordinary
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
depths, telescoping from `e=1` to the final depth.

Pricing that unweighted depth-loss telescope on `J_X=(X/2,X]` (`X≥12`,
`T=⌊√X⌋`, `N_e(X)=∑_{q∈J_X} I_{T,e}(q)`, `Δ_e(X)=N_e(X)−N_{e+1}(X)`)
exposes three exact obstructions to closing it without an external
dimension-two lower-bound input:

1. **Collapse at `e=1→2`.** Since `m≡p (mod p)` whenever `p∣m`,
   `I_{T,1}(q)=1` for every `q`, giving `N_1(X)=|J_X|`. At `e=2`, (3)
   and (4) give complete-period density
   `N_{T,2}/M_{T,2}=κ_2(T) s_T` with
   `κ_2(T)=∏_{3≤p≤T}(1+2/(p(p−2)))`, which converges to
   `κ_2≈2.1407`. Thus the single step `Δ_1(X)=N_1(X)−N_2(X)` already
   carries the entire `(log X)^(−2)` dimension-two drop rather than
   distributing it across `⌈log_2 X⌉` mild steps.
2. **Depth-two impostor majority.** Already over `p∈{3,5,7,11}`,
   `κ_2(11)=(5/3)(17/15)(37/35)(101/99)=63529/31185>2`. For every
   `T≥11` over a complete period (and measured on `J_X` at
   `X=10^2,10^3,10^4,10^5,4·10^5`, where `N_2/N_{e(X)}=2.500,2.818,2.481,2.295,2.371`),
   more than half of `N_2` consists of composites rejected at `e≥3`
   (`∑_{e≥2} Δ_e > N_{e(X)}`).
3. **Finite-depth strictness threshold.** For `q∈J_X` (`X≥12`) and
   `p≤T`, both flanks exceed `p`; hence whenever `p+p^e>X` (in
   particular `p>X^(1/e)`), neither `q≡p` nor `q−2≡p (mod p^e)` can
   hold, and `H_{p,e}(q)` equals the strict test `q≢0,2 (mod p)`. At
   any fixed starting depth `e_0≥4`, every prime in `(X^(1/4),√X]` is
   already strict on `J_X`, excluding all `X^(1/4)`-rough `(1,3)` and
   `(3,1)` factor pairs (`λ=(−1,−1)`) and retaining the dimension-two
   `u=2` lower-bound barrier on `N_{e_0}(X)`.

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
result agrees with `naturalState_sqrt_rest_iff_twin_prime` exactly.

For a window `5≤q≤X`, choosing `T≥⌊√X⌋` and `2^e>X` gives a common
finite rectangle that classifies each point correctly. It does not give a
positive lower bound on the number of its open positions inside the window.

The module [PrimePowerSubdivision.lean](../lean/Core/PrimePowerSubdivision.lean)
implements equations (1)–(2) without expanding any huge period. Lean uses
depth k starting at zero, so the exponent in this note is `e=k+1`.
The theorems `rectangleOpen_mono`, `localFlank_all_depths_iff`,
`rectangleOpen_iff_twin_of_height`, `rectangleOpen_sqrt_iff_naturalState`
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

### 5.2. Marked precision and the compact local depth step

The local comparison leaves the count in (14) open. Its primary source is
`grh-compact`. The [build script](../lean/compact/check.sh) pins the compact checkout to
`72fead102f663d5c7a407964a13dc0cf9d977207`. The valuation formula and local Galois step are in
[ExponentLattices.lean](https://github.com/lsernau/grh-lean/blob/72fead102f663d5c7a407964a13dc0cf9d977207/grh-compact/src/New/Lift/ExponentLattices.lean).
The factorial calculation is inside
[FewLowJumps.lean](https://github.com/lsernau/grh-lean/blob/72fead102f663d5c7a407964a13dc0cf9d977207/grh-compact/src/New/Lift/FewLowJumps.lean).
The interval valuation is already used there. We compare it with the
marked congruence test from §2 and with the orbit in §5.

**Lean-checked arithmetic.** For prime p and a natural flank m, let
`H_K(m)` count exponents e from 1 through K for which p divides m and
the flank survives its local test. The divisibility filter removes the
unit branch. In [MarkedDepth.lean](../lean/Core/MarkedDepth.lean),
`marked_iff` and `depth_eq` give

\[
H_K(m)=
\begin{cases}
K & m=p,\\
\min(K,v_p(m-p)) & m\ne p.
\end{cases}
\]

The subtraction takes place in the integers. For example at p=5, m=30
the offset 25 survives the first two tests and fails the third. At m=5
every precision survives. For a positive offset n below the first omitted
power, `depth_offset` gives the full valuation. Summing over 1 through N
with `N < p^(K+1)`, `depth_factorial` gives

\[
\sum_{n=1}^N H_K(p+n)=v_p(N!).
\]

This follows by adding the last offset and expanding the factorial.
The strict inequality matters. At N equal to the first omitted power,
the last term loses one digit. For p=5 and K=1 this gives 5 rather
than 6 at N=25. The interval is one prime's translated positive offsets.
A twin count requires both flanks at the same integer across all primes.

**Compact chart.** Put `C_a(n) = cost a n`. The compact definition is
`v_p(n) + d + 3a`, with d the chart's different exponent and
`padicValInt p 0 = 0`. For m distinct from p, subtracting the baseline
`C_a(0)` and capping at K recovers `H_K(m)`. At precision covering the
valuation, the exponent of p in `exists_depth_step` is exactly
`H_K(m) + C_a(0)` for the chosen exponent n = m−p. The zero exponent has
a separate statement in the compact proof. Using the nonzero step at
the self-factor would erase a branch surviving at every precision.

For offsets 1 through N the cost sums to `v_p(N!) + N C_a(0)`.
In an unramified chart at index zero the constant vanishes. The estimate
on the colength of a lattice of deep constants uses additional jump,
window and chart hypotheses. This comparison supplies the scalar cost
input and retains the hypotheses on the local step.

**Two indices.** For odd p, z > 1 and p dividing `D(z)=z²−1`,
`orbit_depth` applies the lifting-the-exponent identity to z² and 1.
Write `z_t = z^(p^t)`. Then

\[
 v_p(D(z_t))=v_p(D(z))+t,\qquad
 C_{a+b}(D(z_t))-C_a(D(z))=t+3b.
\]

Here t counts iterations of our centered power and b changes the chart
index. Setting b=t charges four units per step. Holding the chart fixed
charges one. A chart step takes an integer exponent as input. Identifying
the marked divisor with a modification of that chart would require
compatibility of the untilt evaluation, Frobenius and the chosen
lattice. The global problem also requires the same integer q at every
prime and the fixed shift two. The depth-loss obstruction in §2 still
applies to the unweighted count.

**Reproduction.** From `lean/`, run `lake build +Core.MarkedDepth` and
`lake env lean compact/CoreAudit.lean` for the small, native project.
Run `./compact/check.sh arithmetic` for the same source on the pinned
compact Mathlib and the source-level check of the scalar formula.
Run `./compact/check.sh chart` to build the upstream local dependency,
typecheck the direct application and print its axioms. The chart build
uses its own cache. The local import chain stops before the final RH statements. The literal Euclid
IX.20 stays available through `lake build Euclid` outside these imports.

**Verification scope.** Both `Core` and the separate `Euclid` target built.
Both versions of Lean checked the nine arithmetic theorems and the three
regression examples. The axiom audits reported only `propext`,
`Classical.choice` and `Quot.sound`. The examples cover a self-factor, a
proper multiple and a nontrivial orbit. The theorem `transport_depth_step`
takes the realization of the nonzero step as a hypothesis and preserves its
conclusions at sufficient precision. The direct
[chart specialization](../lean/compact/ChartDepth.lean) imports the compact
local theorem. After replacing its cost by a parameter, the upstream
conclusion and the adapter predicate matched on all four clauses in a
source comparison. The local compute cutoff stopped the compact chart build
with 77 of its 115 local modules cached. Lean checked the arithmetic
under the compact pin. The direct compact chart applications, including
the common-degree jump in §5.8, remain unverified. The chart command
resumes from the existing cache.
The earlier factorial calculation and the unweighted loss telescope are
prior inputs. Independent mathematical review is pending.

### 5.3. One pair at the same integer

**Open transfer.** We can choose a filtration degree from a pair and price
the step there. To apply it to the prime count, we still need a chart, a
lattice, and a map from admissible integer inputs to elements and forms
satisfying the filtration premise. Such a map must respect the same integer
across primes and the estimates in §3. The signed estimate remains open.

**Exact arithmetic.** Write \(D_p(m)=(m-p)(m+2-p)\) in the integers and
\(T_K(m)=H_K(m)+H_K(m+2)\) using §5.2. For an odd prime p, excluding
\(m=p\) and \(m+2=p\),

\[
T_K(m)=\min(K,v_p(D_p(m))).
\]

Indeed a prime dividing both offsets divides their difference 2. At most
one flank consumes the cap. If \(p<m\) and \(m+2<p^{K+1}\), each offset is
positive and below the first omitted power. This suffices even when the
product is larger. At \(p=2,m=4,K=1\) the two counts sum to 2 while the
capped product gives 1. At a self-factor the exponent is zero, so the
nonzero chart step is unavailable.

For \(m=p+i+1\) and \(0\le i<N\), the offsets are \(i+1,i+3\). The second sum
runs from 3 through \(N+2\). Its missing factors 1 and 2 are p-units.
Thus for \(N+2<p^{K+1}\) the sum of the paired counts is
\(v_p(N!)+v_p((N+2)!)\). Under the sufficient common height condition
\(p+N+2<p^{K+1}\),

\[
\sum_{i=0}^{N-1} C_a(D_p(p+i+1))
  =v_p(N!)+v_p((N+2)!)+N C_a(0).
\]

This counts ordered inputs with multiplicity. Each summand refers to the same two flanks at every precision.

**Which depth advances?** Set \(m=p+z-1\) with \(z>1\), \(p\) odd and
\(p\mid z^2-1\). Write \(v=v_p(z^2-1)\) and \(m_t=p+z^{p^t}-1\).
The observed increment is \(\min(t, K-v)\) using truncated subtraction.
For \(K\ge v\) the chart cost is exactly

\[
C_{a+b}(D_p(m_t))=T_K(m)+C_a(0)+t+3b.
\]

The input filtration degree is \(n=D_p(m_t)\). The depth lemma advances
\(n\) to \(n+1\). The next centered power already lies strictly beyond that
degree. For example, with \(p=5,z=4\), the initial degree is 15, its
successor is 16, and the next orbit degree is 1048575. Applying the
chart lemma at successive orbit endpoints leaves a gap. The exact price
of all consecutive degrees \(M+1,\ldots,M+r\) below \(p^{K+1}\) satisfies

\[
\sum_{i=1}^r C_a(M+i)+v_p(M!)=v_p((M+r)!)+rC_a(0).
\]

This follows by subtracting two factorial prefixes. A proof using that
whole interval would also need the hypotheses for composing its operators.
The telescope tracks one input at a time. The local shtuka of §5.1 supplies
no such composition argument.

**Checks.** From `lean/`, run `lake build +Core.TwinDepth` then
`lake env lean compact/TwinAudit.lean`. The native audit of
[TwinDepth](../lean/Core/TwinDepth.lean) passed for the 15 theorems,
with only `propext`, `Classical.choice` and `Quot.sound`.
[TwinAudit](../lean/compact/TwinAudit.lean) also tests 2, a self-factor
and a saturated orbit.

The [compact application](../lean/compact/TwinLift.lean) targets
`exists_reaches_depth_succ`. The [community edition](https://github.com/leanprover-community/riemann-hypothesis)
uses the readable version of the shortened argument. Its
[application](../lean/compact/CommunityLift.lean) specializes the
nonzero depth operator and retains the scaling of the constant.
The [pinned source check](../lean/compact/official.sh) runs with
`./compact/official.sh source`. The local chart checks run with
`./compact/check.sh chart` and `./compact/official.sh chart`, respectively.
The latter uses the published dependency cache described in the upstream
[CACHE.md](https://github.com/leanprover-community/riemann-hypothesis/blob/main/CACHE.md).
The standalone audit in §5.5 checks the community specialization.
The compact build reached the cutoff recorded in §5.2.

### 5.4. Which filtration intervals do the paired degrees cover?

**Exact local limit.** Consider the most direct test of the two inputs at
a fixed odd prime and fixed chart index \(a\). Use the set of steps

\[
 I=\{(a,(i+1)(i+3)):0\le i<N\}.
\]

The product is the signed exponent in §5.3 at the pair starting at
\(m=p+i+1\). Its increment from \(i\) to \(i+1\) is \(2i+5\).
Consequently the map is injective. The ordered sum in §5.3 computes
the charge for this set of distinct steps exactly. For any \(b\), if
every \((b,n)\) for \(l\le n<h\) belongs to \(I\), then \(h\le l+1\).
Otherwise both \((b,l)\) and \((b,l+1)\) would occur.

[The finite schedule](../lean/Core/TwinSchedule.lean) formalizes the image
sum and this obstruction in `pairSteps_cover_bound`. The
[community specialization](../lean/compact/CommunityWindow.lean)
uses the finite-step composition lemma in the module imported on its second
line. That lemma constructs an additive operator at the summed cost.
Its conclusion about moving between two depth profiles needs each
intermediate integer degree at every allowed jump in each row. Applying
our successor bound to this premise gives at most one degree of increase
per jump, with no increase at an unused row. This conclusion concerns
the stated coverage test alone. Other index choices, ambient operators,
and direct stronger estimates remain open.

A change of coordinates or a larger set of indices would have to fill
the gaps and price the added degrees. The factorial difference for a
consecutive strip in §5.3 is the baseline for that comparison.

### 5.5. Completing two consecutive degrees

**Lean-checked local operator.** At each degree \(n_i=(i+1)(i+3)\)
in §5.4, insert the next integer in the same chart row. This adds the
square \((i+2)^2\). Strict increase rules out repetitions among the
squares. The successor obstruction proves that the two rows of degrees
are disjoint. The [completed schedule](../lean/Core/PairCover.lean)
proves the coverage lemma `pairCover_two` and computes the extra charge in
`pairCover_cost`. For the same odd prime and height bound the total cost is

\[
v_p(N!)+v_p((N+2)!)+2v_p((N+1)!)+2N C_a(0).
\]

The new offsets run from 2 through N+1. Squaring doubles their
valuations and the missing 1 has valuation zero.

The [community specialization](../lean/compact/CommunityWindow.lean)
applies [the finite operator lemma](https://github.com/leanprover-community/riemann-hypothesis/blob/cd181234705059a5719c24808d66945e79a23cab/src/New/Congruences/Lifting/SidePoints.lean) `exists_isOperatorOfCost_and_mem_deepElements`.
Suppose that at each allowed jump every strict increase is in row a,
starts at a selected degree and has length at most two. The theorem
`exists_two_step_operator` discharges the interval premise for every jump
and supplies an additive operator at the price above. Its filtration
conclusion applies to every element satisfying the original initial
depth hypothesis.

**Verification.** The standalone file imports the local chart modules
of the community checkout. Its 49 axiom queries reported only
`propext`, `Classical.choice` and `Quot.sound`. The arithmetic entry point
passed separately with 36 queries. The sources, commands and scope are
on [return 9726](https://solveathome.org/projects/twin-primes/return/9726)
and [route 1270](https://solveathome.org/projects/twin-primes/research-routes/1270).
The project recorded the proposal without independent review. The checks
used cached upstream dependencies. The missing step is a map from the
shared integer window into the initial filtration, with a signed
estimate across charts strong enough for §3.

### 5.6. A single integer at different primes

Fix m. For every odd prime p below m with \(p\mid m\) or \(p\mid m+2\),
choose a height satisfying \(m+2 < p^{K+1}\). Set
\(D=(m-p)(m+2-p)\). The [single-pair lemma](../lean/Core/LocalPair.lean)
shows that p divides D and that \(D+1\) is a p-unit. Since the degree set
contains exactly D and D+1, its price is
\[
C_a(D)+C_a(D+1)=T_K(m)+2C_a(0).
\]
In particular there is exactly one valuation surcharge for the two jumps.

The [explicit-profile lemma](../lean/compact/CommunityLocalPair.lean)
`exists_local_pair_raise` uses `markedRow`. On the selected row each allowed
jump starts at D and ends at D+2, with degree zero on all other rows
at both ends. Every required integer belongs to the two-element set.
The upstream finite operator therefore exists at the stated price and
acts on every vector in the corresponding input submodule. Lean checked
the arithmetic and this application against the pinned community edition.
The five axiom queries use only the three standard axioms in §5.5.

For example the same m=13 with K=2 gives D=120 at p=3 and D=80 at p=5.
Both initial surcharges are one and the two successors 121 and 81 are
units at the respective primes. The [Lean example](../lean/compact/LocalPairAudit.lean) checks both prices
and that m+2=15 is composite. This checks
the input scope and isolates the missing arithmetic interpretation.
The local bound prices precisely the factors of the offsets.

### 5.7. The fixed-vector test

**Local obstruction, conditional scope.** Fix an odd prime p, one
letter i, one depth profile o, one chart vector x and one additive
operator A. Let U denote the actual submodule `S.deepElements` at i and o.
Then for every natural number m,

\[
  A(mx)\in U\quad\text{and}\quad A((m+2)x)\in U
  \quad\Longleftrightarrow\quad A(x)\in U.
\]

For the forward implication, subtract the two vectors to obtain
\(2A(x)\in U\). Multiplication by the inverse of 2 in the p-adic
integers preserves U. The reverse implication uses closure under natural
multiples. This works for every additive map, including the maps in
§§5.5–5.6 when their parameters are held fixed. An intersection of
such fixed tests at several odd primes still gives the same answer
for every m.

The [local submodule calculation](../lean/compact/CommunityScalar.lean)
specializes the unit argument in `fixed_profile_iff` to the upstream
submodule. Changing the degree with m as in §5.6 changes the profile
itself. That dependence escapes the fixed-vector calculation. The
next question is how to obtain the initial profile from a shared input
without assuming the desired arithmetic distinction.

### 5.8. One degree across width and depth

**Finite arithmetic.** Fix a finite set P of primes, a single lower
flank m and precision K. Write \(T_p(K)=H_{p,K}(m)+H_{p,K}(m+2)\)
for the number of marked digits, keeping the self-factor convention of
§5.2. Define

\[
  D(P,K)=\prod_{p\in P}p^{T_p(K)} .
\]

This degree is positive even at a self-factor. For every p in P its
valuation is exactly the local count by unique factorization. The empty
product is 1. For disjoint prime sets P and Q, monotonicity of the
capped depth gives the [rectangular refinement](../lean/Core/SharedDegree.lean)

\[
 D(P\cup Q,K+t)=D(P,K)
 \left(\prod_{p\in P}p^{T_p(K+t)-T_p(K)}\right)D(Q,K+t).
\]

At a prime p in P the price change from row a to row a+b is
\(T_p(K+t)-T_p(K)+3b\). New primes contribute zero to that valuation.
This refines a fixed m. The centered power orbit in §5.3 moves m. Both
constructions price filtration steps at their endpoints. A product
identity for degrees gives no consecutive interval between the endpoints.

**Pricing two jumps.** If the local depth is positive, p divides D and
the successor is a unit. A zero entry can spoil the second price. For
example let m=23, K=2 and P={3,5}. The depths are 0 and 1. The product
degree 5 has successor 6, which charges one extra unit at 3.

The [one-digit refinement](../lean/Core/SharedSuccessor.lean) handles
every finite set of odd primes. For a prescribed profile of nonnegative
integers f, impose

\[
 r\equiv p^{f(p)}\pmod{p^{f(p)+1}}\qquad(p\in P).
\]

The moduli are pairwise coprime. The Chinese remainder theorem supplies
a common positive r, taking 1 for the empty set. The representative
in Lean has the explicit bound

\[
  1\le r\le \prod_{p\in P}p^{f(p)+1}.
\]

For a nonempty set the CRT representative lies strictly below this
product. The congruences give
\(v_p(r)=f(p)\). The successor is 2 mod p at depth zero and 1 mod p at
positive depth. In the example, r=55 satisfies both congruences and 56
is a unit at both primes. At p=2 and depth zero the two unit conditions
would force two consecutive odd numbers. This explains the restriction.

**Lean-checked local action.** For the same pair m,m+2 at every prime,
[the common degree theorem](../lean/compact/CommunityShared.lean)
`exists_degree_for_all_charts` chooses r before the prime, chart, coefficient
system, pairing side and index a. Given those data at a tested prime,
the community composition lemma supplies an additive operator of cost
\(T_p(K)+2C_a(0)\). It acts from the constant profile r on row a
to r+2 on that row, holding all other rows at zero, for every input
member. The witnesses live in their respective local modules. The proof
uses the actual finite interval of two jumps. The [compact single-jump
adapter](../lean/compact/SharedChart.lean) uses the positive product
degree and has a separate build status.

**Both refinement directions.** With m fixed, take precision K and
the same arithmetic counts as above. With J extra digits, the Lean
construction uses the moduli \(p^{T_p(K)+1+J}\), keeping the residue
\(p^{T_p(K)}\). The displayed upper bound uses J=0. At general J
multiply that bound by \(\prod_{p\in P}p^J\).

For the refinement test take J=K at the old rectangle and J=L at
the new rectangle, with \(P\subseteq Q\) and \(K\le L\). For any two
resulting representatives r and s, the
[old digits agree](../lean/Core/SharedEscape.lean) at every old prime:

\[
                 r\equiv s\pmod{p^K}\qquad(p\in P).
\]

Indeed at an odd prime at most one flank can have positive depth.
Truncating the new tally at K therefore recovers the old tally,
including at a self-factor. If the tally is below K the selected
power stays fixed. Otherwise both selected powers vanish modulo
\(p^K\). The last digit used for the exact charge at a saturated
branch can change. The proof of `shared_digits_agree` retains the
original m and covers simultaneous enlargement in both directions.

**Local replay for §§5.2–5.9.** The expanded arithmetic file passed with
57 axiom queries in both the repository and compact toolchains. A single
Lean file importing the pinned community depth and pairing modules passed
77 axiom queries. The audits reported only the standard axioms of §5.5.
The composite example in §5.6 was also checked. The two upstream
toolchains issue deprecation or style warnings. The [degree theorem
audit](../lean/compact/CommunitySharedAudit.lean) and
[width audit](../lean/compact/EscapeAudit.lean) name the new queries.
The two scripts in §5.3 give the modular commands. The public files
linked in §5.5 contain the original 36 and 49 queries. The [standalone replay files and checked versions](../lean/replay/README.md)
include the later extensions.

**Transfer boundary.** Taking \(f(p)=T_p(K)\) fixes a common degree
before choosing a local chart. The two-step charge at p is then
\(T_p(K)+2C_a(0)\). The construction works for *every* finite profile,
including arbitrary data unrelated to an integer pair. Agreement of
degrees and charges thus supplies no test of arithmetic origin. The
operator still requires an input element in its starting submodule.
A transfer must give those inputs for the actual integer window and
control their signed contributions in §3.

### 5.9. Why the common degree moves with the prime bound

**Refuted for a fixed positive integer degree.** Keep any fixed
\(m\equiv5\pmod{15}\) and any positive depth cap K. The lowest
marked bit is present exactly at a multiple of p, including p itself.
At 5 the first depth is positive since 5 divides m. At 3 both flanks
are units. Matching these first prices at a positive r forces
\(5\mid r\) and \(3\nmid r\).

Suppose the second charge at r+1 stays at baseline for every odd prime.
Unique factorization then gives \(r+1=2^e\). The residues of powers of
two modulo 15 cycle through 1, 2, 4 and 8. Of these only 1 is 1 modulo
5. Hence r is divisible by 3, a contradiction.

More precisely, when the second charge is at baseline only through B,
there exists an odd prime q with \(B<q\le r+1\) dividing r+1. In particular
\(r\ge B\). Lean verified the [escape and fixed-degree contradiction](../lean/Core/SharedEscape.lean)
in all three toolchains. The all-odd-prime corollary specializes the
argument to the genuine pair 5,7. The finite version includes m=35.
Here 3 and 5 both occur within the square-root cutoff and both are
strictly less than m. At K=1 and B=6, r=10 matches the profile and
its successor is the new prime 11. This restriction concerns the
specified first charge and the baseline second charge. The cost of
using growing degrees in the global filtration range remains open.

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
The later re-embeds add the precision counterexample and the chiral
phase checks, with every prior reported count reproduced. These are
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
reassembled as the full exception indicators. As priced in §2,
telescoping unweighted depth losses `Δ_e(X)` from `e=1` or a fixed
`e_0≥2` on `J_X` does not avoid the `u=2` sieve barrier.
To advance it through
the shtuka direction, the next research step must identify a global
comparison or arithmetic height/trace input which acts on the shared
integer section in (14), and prove a lower bound for that count.
Complete-period counts, independent p-adic limits and a rational
coboundary do not supply it. The existing moving-head discrepancy in
[natural-line-periodic-variance.md](natural-line-periodic-variance.md)
is one established consumer for a bound on the actual anchored line.
