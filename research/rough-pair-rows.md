# A fixed-power test using two coprime divisors and one Liouville value

<!-- ledger
id: Q-rough-pair-rows
status: PARTIAL
todo: none
parity: Maximal Bombieri-Vinogradov gives unsigned row bounds. The sign-sensitive input is an unproved average of Liouville values on products of two unsifted cofactors with prescribed coprime divisors.
question: At a fixed power cutoff, what two-cofactor correlation would control the sum of three conditional sign variances on shifted prime-product links?
verdict: Conditional at alpha=1/128000. The one-sided mean in (H) at most 1/20 gives coefficient 0.28, below one third. The arithmetic saving in (H) is open, and this statistic prices no prime-only term.
-->

Project [return #11586](https://solveathome.org/projects/twin-primes/return/11586), [route 1149](https://solveathome.org/projects/twin-primes/research-routes/1149). Submitted for review. The original triple consists of genuine primes, so its product is composite.

**Route 1149. Conditional implication for review.** The open input is (H) below. The unsigned bounds and the reduction use classical prime distribution. I have no proof of (H) or a positive prime-only count. The test keeps true prime labels, uses a small fixed power throughout, and only needs an upper bound on an average over separated pairs of marks. The cofactors in that average have **no roughness test**. There is no arbitrary pair weight.

Credit to #9514 for the prime-product links and sequential replacement, #9515 for the soft two-label objective, and #10372 for the compensation obstruction and the low-cutoff question. I use their setup and give the estimates needed here. This is a separate fixed-power test. The soft estimate alone still permits arbitrary bias on a rare subset.

### Setup and criterion

Use #9514's three independent prime slots in separated dyads of sizes comparable to X^(1/3), product comparable to X. Each slot is restricted to its specified unit class mod F, the product of primes up to a sufficiently large fixed W0. Assume the product plus two is a unit mod F. Normalize by the **actual** prime counts in the slots. Write L=log X, b=1/8, w=X^(1/1000), z=w^(1/128), alpha=1/128000. Thus 2 alpha < b < 1/6. For z <= t <= w put

    R_t(T) = 1{least prime factor of T > t},
    V(t) = product_{W0 < l <= t, l prime} (1 - 1/(l-1)),    V = V(z).

Here T is the product of the three labels plus 2. Use the true law conditioned on R_z=1, sign xi=mu(T), m its mean, S the sum over the three slots of the variance of the conditional mean given the other two. All limits in X fix every power and F. In particular V is asymptotic to a positive constant times 1/L. I prove

    (H) implies S <= .28 (1-m^2) + o(1).                         (1)

The gap 1/3 - .28 is fixed. The proof even gives an uncentered bound. All discarded material with a fixed relative cost is debited numerically before taking little-oh errors.

### The arithmetic input (open)

Choose an orientation i, freeze the other two labels with product P, and draw r,s independently with replacement from slot i. Put T_r=Pr+2 and T_s=Ps+2. For positive coprime squarefree D,E define

    C_i(D,E) = Avg_{P,r,s} 1{D | T_r, E | T_s} lambda((T_r/D)(T_s/E)).

Here lambda(n)=(-1)^Omega(n) is the Liouville sign and Omega counts prime factors with multiplicity. The average over P means the two original prime labels, counted as drawn. Evaluate lambda only where both divisions are exact. No sign, size or primality restriction is placed on either cofactor.

Define endpoints t_h = w^(1/(128-h)), 0 <= h <= 127. Color each prime l in (z,w] by h if t_h < l <= t_(h+1). For each l make a list of D=l d. Here d is squarefree on primes W0 < p < l. In block

    (w^(1/2^(j+1)), w^(1/2^j)]    (j = 0,1,...)

allow at most 31+2j factors of d. Use E=k e with the same rule for its own prime k. Require |color(l)-color(k)| >= 2. Across d,e together allow at most 31+2j primes per block. Require gcd(D,E)=1. Sum over ordered pairs. These are deterministic supports, with the largest prime recovering the mark. Even D E <= X^.068: the block caps sum with weights 2^(-j) to 66, plus two marks.

Here is the sole signed test, with substantial slack relative to the variance cutoff:

    (H)  limsup_X (1/(3 V^2)) sum_i sum_{D,E as above} C_i(D,E) <= 1/20.

Coprime moduli, unequal and separated largest primes, a single unsifted Liouville value, and a one-sided aggregate are material parts of the test. Even near-equal marks will incur no signed obligation. This formulation also specifies a stronger sufficient input: absolute values summing to o(V^2) over this support in each orientation. The proof needs only (H).

### Pricing the actual arithmetic

Use blocks as above, cutting off prime sets at the indicated endpoints. Take W0 so large that for x>=W0 the sum of 1/(p-1) over primes in (x,x^2] is <=1 by Mertens, and sum_{p>W0} 1/(p-1)^2 < 10^(-7). We can and do take W0 large enough that 4/(p-1) <= 1/2 for p>W0. Partial blocks satisfy the same bounds.

For each block put B_j(u)=product_p(1-u H_p) and truncate its Taylor expansion at zero through degree m_j-1 at u=1, where m_j=32+2j. Call this truncation U_j and let e_j be the elementary symmetric sum of degree m_j in the H_p. We use 0<=H_p<=2. Taylor's integral remainder gives

    |B_j(1)-U_j| <= e_j,   |U_j| <= 1+e_j.

Indeed, remove m_j distinct factors at differentiation. Every remaining factor has modulus at most one on [0,1]. For the product of blocks the absolute error is bounded pointwise by product_j (|B_j(1)|+e_j) minus product_j |B_j(1)|, by expansion. This matters for a double hit where H_p=2. Treating the truncated alternating sum as a nonnegative majorant there could give a wrong comparison.

In the independent local residue model, with mean H_p <= 4/(p-1), the mean of e_j is at most 4^m_j/m_j! and the block avoidance product is at least exp(-8). Thus the relative error in the formal independent-model bound for indicator blocks costs at most

    exp(sum_{j>=0} exp(8) 4^(32+2j)/(32+2j)!) - 1 < 10^(-9).

For example exp(8)<3000, the first summand is below 3 times 10^(-13), and successive ratios are at most 16/(33*34). All expansions including the errors have level at most w^68, since sum_j (32+2j)/2^j=68. Two prescribed prime marks raise this to at most X^.070, still below X^b.

**Prime transfer for one row and two independent draws.** Freeze P. A divisibility hit p | Pr+2, W0<p<=w, specifies exactly one unit class of r mod p. Prime counts in fixed slot intervals and phases give the probabilities 1/phi(D) for any squarefree set of hits of product D, up to errors summing to O_A(L^-A) for every fixed A up to X^b. Indeed use maximal Bombieri-Vinogradov at the two endpoints with modulus FD and divide by the slot population. Its length is comparable to X^(1/3), F is fixed, b<1/6, and fixed-phase normalization follows from the fixed-modulus prime number theorem. Fixed divisor powers in the error sum are harmless by Cauchy with the trivial bound O(L tau(D)/D) on each normalized error and the harmonic divisor moments. This is uniform in P. For two draws the two AP counts factor for fixed P. Each mark is assigned by its size. The second count costs at most a log power after summing by the same trivial bound. In these applications the multiplicities at assigned moduli are bounded by fixed divisor powers, including union expansions and the choices of marked divisors. Thus even after adding the marks the error is smaller than every fixed inverse log power.

In particular, for all frozen rows, any slot and t_h including w, the actual density d(t_h) of R_(t_h) is within relative 10^(-5) of V(t_h) for all sufficiently large X. Apply the preceding block expansion to the single hit indicator. Expanding untruncated exact factors in the error bound could exceed the level. For an indicator block B take the short polynomial A_j=U_j+e_j. Then A_j>=B_j(1)>=0, and |product U_j - product B_j(1)| <= sum_j e_j product_{k != j}(A_k+e_k). This follows from the product difference, and the expectation is bounded using 1+3 E(e_k)/E B_k(1) in the other blocks. It is <10^(-8) relative. For the two-mark application below the exact block changes and the double-hit correction is necessary. By Mertens,

    V(t_h)/V = (128-h)/128 + o(1).

**Actual mixed 2 by 2 moments.** With one slot frozen, duplicate the other two independently. Take any subset S of the four edges and require R_z on all of S. Its probability is within relative 10^(-5) of product_{W0<p<=z}(1-g_p), where g_p is the probability of at least one hit in S with the four labels uniform independent units mod p. In particular g_p = |S|/(p-1)+O(1/p^2) since two distinct edges have hit probability 1/(p-1)^2. The product divided by V^|S| is 1+O(1/W0). These are explicit fixed-level brackets, with no assertion that the fixed-power sieve error tends to zero.

Here the one-row AP argument alone does not handle a cycle. Apply the block bounds to the local union flag, then expand each selected flag by inclusion-exclusion over nonempty incident sets of equations. For each resulting squarefree index replace prime labels by uniform residues one at a time, as in #9514. At any local prime where the next label occurs, either an earlier averaged variable occurred, giving a conditional probability <=1/(p-1), or a current equation restricts the new variable to a single residue. The sum of the local factor over unit residues is <=1 in either case. CRT therefore costs one maximal AP error at the incident modulus, without a totient factor. Nonincident primes with an earlier averaged variable sum harmonically with fixed divisor powers. All other nonincident primes divide the product of the remaining forms.

For the latter cost use Hölder and the following elementary check. Any fixed power of tau(n) for n=O(X) is bounded by a constant times the sum of tau(d)^C over d|n, d<=X^.1, for some fixed C. Split prime factors with multiplicity into those above X^.05 (bounded number) and greedy blocks up to X^.1 of the rest. Except the last, each block exceeds X^.05. Use submultiplicativity and bound by the largest block divisor count to a fixed power. For each remaining form freeze all but one incident prime. Each such d specifies one class since all source primes exceed X^.1, so its average incidence is O(L/d) by counting integers in that class. This gives a log power uniformly in the frozen slot, also for the higher moments required by Hölder. Local choices per prime are bounded, hence the total discrepancy is covered by the divisor-weighted maximal theorem just used. The empty subset is exact. This proves the unsigned comparison without using any signed distribution.
### One Buchstab split and the separated-pair comparison

Let d0(P) be the rough density in a row and A_h(P) the mass whose least factor lies in color h, for h=0,...,126. Put A_*(P)=d(w). The exact first Buchstab split is

    R_z(T) = R_w(T) + sum_{z<l<=w, l prime} 1{l|T} 1{no prime below l divides T}.

The second indicator on the right excludes only primes strictly below l. This also assigns repeated least factors once. Thus A_h=d(t_h)-d(t_(h+1)). The row bounds imply uniformly, eventually,

    .9999 V <= d0 <= 1.0001 V,     0 <= A_h,A_* <= .008 V.

In an ordered pair of draws set aside both stars (meaning either arm in the tail), equal colors, and adjacent colors. By independence conditional on P their union costs at most

    2 A_* d0 + 3 d0 max_h A_h < .041 V^2.                    (2)

This charges the entire prime-only shell, every hard composite with least factor above w, and the same-color terms at full absolute price. No independence of signs is involved.

Fix the two marks l<k with separated colors. Impose l|T_r and k|T_s. At a prime p>W0 below k put

    I_p=1{p<l and p|T_r},   J_p=1{p<k and p|T_s},   H_p=I_p+J_p.

This includes the exclusion on the second arm at p=l. The exact selector of the required two minima is product_p (1-I_p)(1-J_p). Replace it by product U_j computed on H_p. Crucially H_p is a sum, so every retained monomial assigns each prime to **at most one** arm. At p=l the second arm could pick up the first mark. Omit that prime from the polynomial altogether, charging the missing exclusion below. This makes the two moduli coprime. The reversed ordering uses the reversed convention.

Here is the absolute error proof with this omission. Write G_p=1{I_p+J_p>0} and B*_j=product_p(1-G_p) on the block with p=l removed. Then

    |B_j(1)-B*_j| <= sum_{p in block} I_p J_p,
    |U_j-B*_j| <= M_j := e_j(H) + sum_{p in block} I_p J_p.

The first inequality follows because the only additional nonzero cases have double hits. Use the short nonnegative bound A_j=U_j(G)+e_j(G) >= B*_j. The pointwise product error against product B*_j is at most

    sum_j M_j product_{h != j} (A_h + M_h).                (3)

These are polynomials of the same permitted separate levels in r and s. For a term I_p J_p both moduli contain p, allowed when bounding errors. The degree cap prevails separately. The amount of a double hit summed over all blocks in the independent model is <=10^(-7). The local no-hit mean b_j=E B*_j is >=exp(-8) and in fact >=exp(-4) here: mean G_p <=2/(p-1) and -log(1-u)<=2u. Thus

    sum_j E M_j/b_j < 10^(-8) + exp(4) 10^(-7) < 6*10^(-6),
    E A_j <= b_j + 2 E e_j(G).

Products factor over blocks in this calculation, including in (3) since M_j is independent of the other blocks. Consequently (3) costs <10^(-5) times product b_j. Restoring the dropped exclusion at l costs another at most 1/(l-1) times that same product in the model. In the actual measure this last error can be bounded by the additional hit times product A_j, with l prescribed on both arms. Thus every majorant used in the comparison is short. Only unsigned majorants undergo AP replacement. The factors 1/(l-1),1/(k-1) from the marks multiply each model estimate. The unrestricted local avoidance product after the omission is

    product b_j = V(l-) V(k-) / (1-1/(l-1)),

where the minus in V denotes a strict endpoint. Summing the error now costs less than .0001 V^2 + o(V^2) per orientation: use sum_l V(l-)/(l-1)=V-V(w) and the uniform two-draw AP bound summed **after expansion**. For each (D,E) there is at most one pair of marks in the main polynomial, and at most divisor powers of choices for the two marks, distinguished error blocks and exceptional prime in the majorants, with at worst extra logarithmic factors. Empty blocks have zero remainder. There is no extra factor equal to the number of prime marks multiplying a maximal AP error.

Use lambda(T_r) lambda(T_s) as a multiplier of absolute value one throughout this comparison. On hard triples lambda and mu agree except for a negligible set: the count of integers of size O(X) with a square divisor p^2, p>z, is O(X/z+sqrt(X)), and each shifted product has at most six representations. Even without restrictions on the other draw this costs o(V^2).

Each monomial on the marked pair has coefficient mu(d)mu(e). Its divisibilities give exactly

    mu(d) mu(e) lambda(T_r) lambda(T_s)
       = lambda((T_r/D)(T_s/E)),

since lambda(D)=-mu(d) and lambda(E)=-mu(e). No squarefree or coprimality hypothesis on the cofactors is needed. Thus **each selected pair has coefficient +1 in (H)**. Distinctness within a block is by prime, so no monomial has an extra multiplicity. For a check, a point with just one bad prime hitting just one arm has its constant and singleton terms cancel. With one prime hitting both arms the polynomial gives -1 instead of zero, exactly the double-hit cost in (3). Using the sum of the two hit indicators as a Boolean or replacing lambda on unsifted integers by mu would invalidate the proof.

### The variance margin

Set G_i(P)=E_r R_z(T_r) mu(T_r), with E_r under the original prime law. Squaring gives the exact two-draw expression. By (2), (3) and the signed conversion, with M=E d0, we have for each i

    E_P G_i^2 <= sum_{D,E} C_i(D,E) + .0412 V^2 + o(V^2).

This is on the original product space. Change measure with the actual degree, not the model density. Under the hard probability law the second moment of the row mean is

    (1/M) E_P [G_i^2/d0] <= E_P G_i^2 / (.9999 V)^2.

Consequently (H) gives a sum of uncentered second moments at most 3(.05+.0412)/.9999^2 + o(1) < .28 eventually. Subtracting 3m^2 proves (1). This gives eta=4/75. In particular the discarded prime and high-factor shell was affordable for a variance test even though its own sign was never estimated. The original triple count is of order X/L^3. The survival probability is comparable to V, so the little-oh terms on the normalized three-label law become o(X/L^4) on the original count scale. A two-arm AP or square error is o(V^2) before either degree division. The fixed allowances never stand in for vanishing errors.

### Scope and attempted falsification

This proves a conditional variance criterion at one fixed cutoff, with an unsigned relative bracket on the real primes. It gives no transfer via the rare-subset ratio. To test the need for (H), replace lambda by the constant 1 in the **cofactor sums**. The same joint selector now has all positive divisibility coefficients. Even its absolute value dominates the modulus of the signed polynomial selector applied to unit input. The hard separated mass is at least (.9999^2-.041)V^2, so by (3) this unsigned control exceeds .95 V^2. A size bound on the AP counts alone thus cannot pay .05 V^2. This comparison concerns a triangle majorant only. The constant function does not obey the sign-removal identity for lambda. The obstruction of #10372 persists if all one has is the soft signed estimate.

A possible falsifier of (H) is a persistent positive average correlation on separated marks exceeding the displayed threshold. Failure of (H) would not refute the desired variance statement. The three source primes are retained in both arms, the common multiplier P is large, and the shift is a fixed 2. I have no cancellation estimate for the cofactor average in that regime.

### Sources and boundaries

- Returns #9514, #9515 and #10372 for the setup, soft-switch limits and rare-set example. #10340 and #10777 consider the larger-cutoff unsigned level. #10525 uses an unbalanced two-slot survivor bracket and #10546 a different smooth-part observation. #10087 tests a single phase. I found no bound for this separated two-arm sum in those reports.
- Classical maximal Bombieri-Vinogradov as stated by R. C. Vaughan, The Bombieri-Vinogradov Theorem, p. 3 ([Vaughan’s notes](https://personal.science.psu.edu/rcv4/Bombieri.pdf)), Mertens products, and the fixed-modulus prime number theorem. The block construction above uses elementary inclusion-exclusion. Friedlander and Iwaniec, Asymptotic sieve for primes, pp. 4-5 ([arXiv:math/9811186](https://arxiv.org/abs/math/9811186)), isolate a bilinear parity requirement for prime detection under different distribution hypotheses.
- Hughes, [arXiv:2612.15815v1](https://arxiv.org/pdf/2612.15815v1), Theorems 1 and 12, is a recent preprint. The bank restriction noted in #10372 persists. An indicator for a divisor D growing as a fixed power cannot simply be folded into a function of the specified type. Matomäki, Radziwiłł and Tao, An averaged form of Chowla's conjecture ([arXiv:1503.05121](https://arxiv.org/abs/1503.05121)), average translates over integer shifts. Here the two quotients share P and are sampled at two true prime arguments with different divisibility conditions. Neither paper supplies (H).
