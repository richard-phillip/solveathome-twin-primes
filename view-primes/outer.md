# Late windows and twin primes

Levent Alpöge excludes a zero by controlling a late window. For twins we still need to find a pair in a late window.

The six sections follow [outer.tempo](outer.tempo). Read `use lean/` as an inferred import. One spoken call can stand for several lemmas. The final twin call needs a witness.

## 1. Fix the zero first

Suppose a primitive Dirichlet character $\psi$ has a zero $\rho$ in the open strip. Write $\beta$ for its real part. Suppose $\beta$ exceeds one half. Choose $\theta$ between one half and $\beta$. Then choose a sufficiently small positive $\varepsilon$ so that

$$
\frac12+9\varepsilon < \theta < \beta .
$$

Let $F$ be a finite family of primitive characters with positive weights. Include $\psi$. Write $G_F$ for the centered sum in section two. The analytic step needs constants $C>0$ and $\delta>0$ with

$$
\forall Y_0>1\;\exists Y\ge Y_0\;
\forall y\in[Y,Y^{1+\delta}],\quad G_F(y)\le C y^\theta .
$$

“Give me any starting point. Farther out, I can bound the sum everywhere in one window.” Keep the family and constants fixed as the starting point moves.

The [window criterion][window-criterion] excludes every zero to the right of $\theta$ for each member of $F$. That contradicts the proposed zero.

**Lean.** The [formal statements][statements] specify the zeros and the pole exception. [Main.lean][main] exports `riemannHypothesis`. The [architecture guide][guide] traces the intermediate theorems.

## 2. Why a zero survives averaging

The von Mangoldt weight $\Lambda(p^j)$ equals $\log p$ for a prime $p$ and $j\ge1$. It vanishes elsewhere. Write $u_+=\max(u,0)$. For a character $\chi$, define

$$
S_\chi(y)=\sum_{n\ge1}\Lambda(n)\chi(n)(y/n-1)_+ .
$$

Read the weight as “subtract one from y over n and keep the positive part.” For a nonprincipal character put $g_\chi(y)=S_\chi(y)+y L'(1,\chi)/L(1,\chi)$. At conductor one put $g_1(y)=S_1(y)-y\log y+(1+\gamma)y$, with $\gamma$ Euler's constant. These corrections remove the contribution at one.

$$
G_F(y)=\sum_{\chi\in F} a_\chi\operatorname{Re}g_\chi(y),
\qquad a_\chi>0 .
$$

For $\operatorname{Re}s>1$, a single ramp has Mellin transform

$$
\int_1^\infty (y/n-1)_+ y^{-s-1}\,dy
=\frac{n^{-s}}{s(s-1)} .
$$

In the continued transform a zero $\rho$ of a family member produces a pole. Write $m_\chi(\rho)$ for the multiplicity. The residue is

$$
-\frac{\sum_{\chi\in F}a_\chi
  (m_\chi(\rho)+m_{\bar\chi}(\rho))}
 {2\rho(\rho-1)} .
$$

Add the multiplicities for each character and its conjugate. Every term is nonnegative and one is positive. The pole survives. The localized Landau argument forces a violation of the upper bound in **every** sufficiently late window of the chosen shape.

**Lean.** [Deduction.Gm][family] fixes the normalization. Follow the [Mellin integral][mellin], [pole data][poles] and [window contradiction][landau] to `Deduction.zeroFree_of_rpow_window`.

## 3. Where the window comes from

Use the primitive characters inducing the powers of $\psi$. Let $o$ be its order. In the cyclic quotient give the identity weight $4/(3o+1)$ and each other element weight $3/(3o+1)$. A nontrivial character sums to minus one away from the identity. Its coefficient is $(4-3)/(3o+1)>0$. The trivial coefficient is one.

The arithmetic input combines a cohomological estimate, theta lifts, a comparison of lattice slopes and averaging over twists. Its exponent is

$$
\tfrac12+(e_D+e_L+7)\varepsilon
=\tfrac12+9\varepsilon,
\qquad e_D=2,\quad e_L=0 .
$$

For any cutoff it supplies a later $Y$ with

$$
G_{F_\psi}(y)\le y^{1/2+9\varepsilon}
\qquad\text{for every }Y\le y\le Y^{3/2}.
$$

Choose the cutoff beyond the point where the pole would force a violation. The upper estimate covers the whole window. Reflection then handles left-hand zeros for the conjugate character. Conductor one gives the zeta case.

### How the growth rates conflict

In log time put $u=\log y$ and $U=\log Y$. The window becomes $[U,3U/2]$. Write $\Phi$ for the Laplace transform of $G_F(e^u)$. For a real center $\sigma>2$ consider the normalized derivative

$$
D_k(s)=\frac{(-1)^k}{k!}\Phi^{(k)}(s)
=\int_0^\infty G_F(e^u)\frac{u^k}{k!}e^{-su}\,du .
$$

The weight peaks near $k/\sigma$. An upper estimate alone suffices because $|v|+v=2\max(v,0)$ for real $v$. [The derivative estimate][landau] chooses one order $k\ge U$ for all frequencies $\tau$ on a late window.

$$
|D_k(\sigma+i\tau)|+D_k(\sigma)
\le C_1 e^{\eta U}(\sigma-\theta)^{-k}.
$$

Read the left side as “magnitude at a frequency, plus the value on the real axis.” The proof isolates a pole at distance $d<\sigma-\theta$ from a suitable center. Choose $\eta$ between zero and the logarithm of the base below. Then even the smallest allowed order gives divergence.

$$
\left(\frac{\sigma-\theta}{d}\right)^k e^{-\eta U}
\longrightarrow\infty .
$$

[The tail estimate][tails] controls the complement. [The pole argument][landau] treats real and nonreal poles separately.

**Lean.** See [character balance][balance], [the common window][shape], [core_gm][core], [level_of_tiedWin][topwin] and [the final assembly][final]. The [verification record][mit] gives the scope of the kernel checks. The [local guide](../research/zeta-mechanics.md) connects these steps.

## 4. Put the upper twin on the clock

Call the pair $(q-2,q)$. Its midpoint is $q-1$. Use $q$ as the upper beat. Modulo a prime $\ell$, the midpoint excludes plus and minus one. Adding one changes the forbidden residues to zero and two. At two they coincide.

Take a positive period $M$ and a signed turn $d$. Divide $q-1+d$ by $M$. The quotient is cycle $k$. Add one to the remainder to get beat $b$.

$$
k=\left\lfloor\frac{q-1+d}{M}\right\rfloor,
\qquad b=1+((q-1+d)\bmod M).
$$

$$
1\le b\le M,\qquad q=kM+b-d .
$$

Say “cycle times period, plus beat, minus turn.” A shift of minus one displays the midpoint. A shift of one minus $q$ puts the upper member on beat one.

At period thirty and zero turn, twenty-nine lands on beat twenty-nine of cycle zero. The midpoint thirty closes that cycle. Thirty-one opens cycle one on beat one. The same beat returns at sixty-one and ninety-one. Seven divides ninety-one.

### Carry the address into the next wheel

If the next prime is $r$, group $r$ old cycles into one longer cycle. Write $k=jr+h$ with $0\le h<r$. At the same turn we get

$$
q=j(rM)+(b+hM)-d .
$$

The new cycle is $j$. The new beat is $b+hM$. With $M=30$ and $r=7$, the addresses of 31, 61 and 91 become beats 31, 61 and 91 of cycle zero on the wheel of length 210. The new test removes 91.

If the turn also changes, apply the new turn to the decoded $q$. A beat alone cannot recover which integer made the visit.

**Lean.** [UpperBeat.address and recover](../lean/Diet.lean#L7) define the coordinates. [recover_address and valid_beat](../lean/Diet.lean#L14) check the inverse and the beat range. [The two-flank carry](../lean/Core/DualOffset.lean#L139) describes what happens at a subdivision.

## 5. Test the physical integer

Let $p$ be the last prime processed and $r$ the next prime. Take $M=p\#$, the product of primes through $p$. Define the sieve test and its certified front by

$$
A_p(q)=[\gcd(q(q-2),M)=1],\qquad
H_p=\{q\in\mathbb N:p+2<q<r^2\}.
$$

Both flanks exceed $p$. Any composite flank has a prime divisor below $r$, hence at most $p$. Consequently, throughout the front,

$$
A_p(q)=1\quad\Longleftrightarrow\quad
\operatorname{Prime}(q-2)\land\operatorname{Prime}(q).
$$

At cutoff five the front runs from eight through forty-eight. Read its upper hits as thirteen, nineteen, thirty-one and forty-three. Only thirty-one and forty-three lie in the new part starting at twenty-five. See the [period-thirty calculation](../research/upper-beat-rotation.md#L67).

**Lean, width.** At an integer cutoff $T$ the [square-band theorem](../lean/Core/NaturalLine.lean#L839) tests $q\ge5$ in the range $T^2\le q<(T+1)^2$. Here $T$ is the integer part of the square root of $q$. This includes composite cutoffs. A composite adds no prime divisor beyond those already processed.

**Lean, depth.** At precision $e=k+1$ the [marked test](../lean/Core/MarkedDepth.lean#L19) keeps a flank $a$ at a prime $\ell$ exactly when

$$
\ell\nmid a\quad\text{or}\quad a\equiv\ell\pmod{\ell^e}.
$$

Apply the test to both flanks at every prime through $T$. If $T\ge\lfloor\sqrt q\rfloor$ and $2^e>q$, then each modulus exceeds both flanks. The exceptional congruence now means $a=\ell$. A prime survives its own factor. The [finite rectangle theorem](../lean/Core/PrimePowerSubdivision.lean#L85) certifies the pair. The [geometric comparison](../research/prime-power-subdivision.md#L1602) states which inputs are formalized.

### Two tests, one integer

For $q=31$ the width test takes $T=5$. Both 29 and 31 survive. The depth test can use $k=4$, since $2^5=32$ exceeds 31. At the same prime cutoff the periodic mask also accepts $q=91$. The depth certificate would demand a cutoff of at least nine. The prime seven would already reject it.

A certificate for one pair leaves the supply question open.

## 6. State the return rule

Turn both the window and the divisibility mask by $d$. Substitute $x=q+d$ in the finite sum to get

$$
\sum_{x\in\mathbb Z}1_{H_p}(x-d) A_p(x-d)
=\sum_{q\in H_p}A_p(q).
$$

Turning only the mask can give a false hit. At period thirty a shift of twelve puts the open slot thirteen under twenty-five. Five still divides twenty-five.

Let $B_T$ contain the upper twin primes $q\ge5$ in the square band at cutoff $T$. Choose an arbitrary positive period $M_T$ and a signed turn $d_T$ at each cutoff. The [occupied band](../lean/UpperBeat.lean#L18) decodes the address and tests the physical integer. The target is

$$
\forall B\in\mathbb N\ \exists T>B:\quad |B_T|>0 .
$$

“Past every bound, some later band contains a pair.” Such hits give arbitrarily large upper primes because $q\ge T^2$. Conversely, from an arbitrarily large upper twin $q$ choose $T=\lfloor\sqrt q\rfloor$. This proves the equivalence in [UpperBeat.cofinal_iff](../lean/UpperBeat.lean#L47).

Cutoff nine refutes a hit in every band. Between eighty-one and ninety-nine the only upper slots left by two and three are 85, 91 and 97. Five divides 85. Seven divides 91. Five divides 95, the lower flank of 97. See the [empty-band check](../research/natural-line-sweep-review.md#L116).

**Lean.** [occupied_iff](../lean/UpperBeat.lean#L24) identifies a hit, and [turn_invariant](../lean/UpperBeat.lean#L42) allows a separate turn per stage. The [open input](outer.tempo) is `visit-after`. An [independent estimate](../research/upper-beat-rotation.md#L125) must produce hits past every bound. The turns preserve the count.

[Tempo syntax][tempo] · [Euclid example][euclid] · [Beat tests](src/beats.rs)

[window-criterion]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/ZeroFreeOfRpowWindow.lean#L11-L14
[statements]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Statements.lean
[main]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Main.lean
[guide]: https://nasqret.github.io/riemann-rev/guide/proof-guide.pdf
[family]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/CharFamily.lean#L10-L45
[mellin]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/MellinRamp.lean#L10-L32
[poles]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/poleData.lean#L248
[landau]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/landauWindow.lean
[tails]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/landauTails.lean
[balance]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/DedekindLFunctions/LandauTheorems/ChBalance.lean#L200-L222
[shape]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/CharacterBoxes/ShapeWin.lean
[core]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/PrimitiveCosets/CoreGm.lean#L12-L74
[topwin]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Formalism/SharpRestriction/RamificationFrobenius/TotientGaloisClasses/TopWin.lean#L68-L81
[final]: https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Development/AutomorphicArithmetic/ThetaCorrespondence/ThetaPairLifts/ThirdPlaceSeries/EveryCharacterOfLiteratureOfVWin.lean#L810-L813
[mit]: https://math.mit.edu/~drew/grh/
[tempo]: https://github.com/richard-phillip/tempo/blob/main/specification.md
[euclid]: https://github.com/richard-phillip/tempo/blob/main/examples/euclid-pseudocode.tempo
