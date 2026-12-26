# Periodic variance of the natural-line dual

<!-- ledger
id: Q-natural-line-periodic-variance
status: PARTIAL
todo: none
parity: Exact finite CRT phase means, covariances and variances. The moving-head count is averaged over one shared translated origin; an estimate for the actual origin remains open.
question: What periodic variance does the dual carry at each scalar reduction, and what variance identity does this give for the advancing exposure head?
verdict: Derived exact per-fold conditional mean, variance, and lag covariance. Distinct centered prime components are orthogonal at every lag over a complete common period. Their kernels give the variance of the moving-head trace over shared translated origins. A periodic partial-sum bound also shows that factors p at most one quarter log base 4 of X contribute o(S(X)) to the actual head discrepancy. The remaining growing factor range and twin-prime infinitude remain OPEN.
-->

## 1. Phase signal and scalar differential

Work with the same dual character as in
[NaturalLine.lean](../lean/Core/NaturalLine.lean).
For a prime p let A_p = {0,2} modulo p, let nu_p = |A_p|,
and put a_p = nu_p/p and b_p = 1−a_p. Thus nu_2=1 and
nu_p=2 for odd primes.

Let B_p(q) be the indicator of membership in A_p, and I_T(q)
the open character after processing the factors through T.
Write p− for the prefix just before p. The exact fold law gives

    I_p = I_(p−) (1−B_p)
    H_p = I_(p−) B_p = I_(p−) − I_p
    s_p = b_p s_(p−)

where H_p records the newly shaded positions and s is the tracked
scalar. Over a complete common period, the CRT phase permutation
proved in the earlier `lifted_bijective_mod_prime` and rechecked
for the current next-prime transition gives

    mean(I_T) = s_T
    mean(H_p) = delta_p = a_p s_(p−).

The two characters are 0/1, so their periodic variances are

    Var(I_T) = s_T(1−s_T)
    Var(H_p) = delta_p(1−delta_p).

The scalar differential delta_p is the mean of the newly shaded
phase signal. The distribution within each prior open phase can
also be retained.

Define the centered shade differential

    D_p(q) = H_p(q) − a_p I_(p−)(q)
           = I_(p−)(q) (B_p(q) − a_p).

It is zero on previously closed phases. Each prior open phase
has p lifts, of which nu_p have value 1−a_p and the others have
value −a_p. Consequently

    mean(D_p | prior phase) = 0
    Var(D_p) = s_(p−) a_p(1−a_p).

In particular,

    Var(H_p) = s_(p−) a_p(1−a_p)
             + a_p² s_(p−)(1−s_(p−)).

At p=3, the centered differential on the six one-based beats is

    [−2/3, 0, 1/3, 0, 1/3, 0].

This is a periodic sequence of exact deviations around the
scalar reduction.

## 2. Exact lag covariance and cross-factor cancellation

Define rho_p(h) = |A_p intersect (A_p−h)| in Z/p. For odd p this
is 2 when h≡0, 1 when h≡2 or −2, and 0 otherwise. At p=2 it is
1 for even h and 0 for odd h.

The two-position survival correlation before a fold factors
exactly over the earlier primes:

    R_(p−)(h) = mean(I_(p−)(q) I_(p−)(q+h))
              = product_{r<p prime}
                  (1 − |A_r union (A_r−h)|/r).

All pair averages here are uniform over a full common period.
The lag covariance of the centered shade differential is

    K_p(h) = mean(D_p(q) D_p(q+h))
           = R_(p−)(h) (rho_p(h)/p − a_p²).

Indeed, the joint survival of the two positions before p depends
only on the previous prime phases. Their two p-shade tests
depend only on the new p phase, independent under the complete
CRT average. Expanding the centered product gives the second
factor. In particular K_p(0) is the variance above.

For distinct primes p<r, at every integer lag h,

    mean(D_p(q) D_r(q+h)) = 0.

Condition on the residues at all primes below r. Both D_p(q)
and I_(r−)(q+h) are then fixed. The remaining factor
B_r(q+h)−a_r averages to zero on the r lifts. This proves
orthogonality for different prime components at all lags, with
the averaging taken over a common period of both.

The survival character satisfies the exact recurrence

    I_p − s_p = b_p (I_(p−) − s_(p−)) − D_p.

Iterating from the open input gives

    I_T(q) − s_T = − sum_{p<=T} (s_T/s_p) D_p(q).

The resulting phase-variance identity is

    s_T(1−s_T) =
      sum_{p<=T} (s_T/s_p)² s_(p−) a_p(1−a_p).

After dividing by s_T², the term for p equals
1/s_p − 1/s_(p−), so this also telescopes directly.
The component variance addition is exact over a full period.

## 3. Variance of the moving exposure trace

For a fixed head bound X, let T(q)=floor(sqrt(q)) and
P be the product of the primes through floor(sqrt(X)).
Translate the common origin by u modulo P while retaining the
actual sequence of exposure depths. Define

    Y_X(u) = sum_{q=5..X} I_T(q)(q+u)
    S(X) = sum_{q=5..X} s_T(q).

Here Y_X(0) is the actual twin-prime observation count. For other
origins Y_X is a phase diagnostic at the same exposure schedule.
Its complete-period mean is exactly S(X).

With w_p(q)=s_T(q)/s_p, the centered trace is

    Y_X(u) − S(X) =
      − sum_{p<=sqrt(X)}
          sum_{q=max(5,p*p)..X} w_p(q) D_p(q+u).

Orthogonality at all lags removes every mixed-prime term
from the translated-head variance. Thus

    Var_u(Y_X) =
      sum_{prime p<=sqrt(X)}
        sum_{q,r=max(5,p*p)..X}
          w_p(q) w_p(r) K_p(r−q).

This is the exact periodic variance of the advancing exposure
trace in terms of its prime components. It retains the varying
exposure depth at each position.

## 4. Deterministic use of the periodic variance at the actual head

Let P_p be the product of primes through p, a period of D_p.
The positive mass of D_p over that period is exactly

    P_p s_(p−) a_p(1−a_p) = P_p K_p(0).

Indeed, the fraction s_(p−)a_p of newly hit positions has
value 1−a_p. The negative mass has the same absolute value
since the mean is zero. After removing complete periods, any
consecutive interval is represented by fewer than P_p distinct
phases. Hence for arbitrary endpoints A≤B,

    |sum_{q=A..B} D_p(q)| <= P_p K_p(0).

This is a deterministic bound.

The corresponding contribution of p to the actual anchored head
discrepancy is

    Z_p(X) = sum_{q=max(5,p*p)..X} w_p(q) D_p(q).

On this interval the weight w_p(q)=s_T(q)/s_p is nonnegative,
nonincreasing and at most 1. Let F_p(b) denote the unweighted
partial sum from A=max(5,p*p) to b. Summation by parts gives

    Z_p(X) = w_p(X) F_p(X)
             + sum_{b=A..X-1} (w_p(b)−w_p(b+1)) F_p(b).

The coefficients are nonnegative and sum to w_p(A)≤1. Thus

    |Z_p(X)| <= P_p K_p(0)

for every X, for the actual origin 0. Each individual prime's
centered contribution remains bounded as the head advances.

There is also a growing-prefix consequence. The factor 2 has
multiplier 1/2. Every even t≥4 is composite and an odd t≥3
has multiplier at least (t−2)/t. Multiplying the lower bound
over all odd integers telescopes, giving

    s_T >= 1/(2T),   T>=2.

It follows that S(X)≥(X−4)/(2 sqrt(X)). This strengthens the
earlier all-integer multiplier lower bound.

The elementary primorial bound P_p≤4^p is available in Mathlib
as `primorial_le_four_pow` (NumberTheory/Primorial.lean).
Since K_p(0)≤1, put z(X)=floor(log base 4 of X / 4). Summing the
individual deterministic bounds gives

    sum_{prime p <= z(X)} |Z_p(X)|
      <= sum_{k<=z(X)} 4^k
      <= (4/3) X^(1/4)
      = o(S(X)).

Thus a growing collection of the early periodic components is
paid in the actual moving-head discrepancy using periodicity
and variance. The large-prime components above z(X), with
periods large relative to the actual head trace, retain the
unpaid signed sum.

## 5. Validation and scope

An independent exact rational computation constructed the full
character cycles for X=9, 25, 49, 121 (common periods 6, 30, 210,
2310). It verified the means, differential variances, lag
covariance factorization, mixed-prime cancellation and the moving
head variance by direct translation against the kernel expression.
All lags were checked through period 210 and ten specified lags
were also checked at period 2310, including 0, 1, 2, P/2, P−2,
P−1. The derivations above are for arbitrary finite prime prefixes.
An independent exact rational prefix check also verified the
deterministic weighted bound on Z_p at every head position
through X=10,000 for p=2,3,5,7,11,13, and the strengthened
scalar lower bound at every cutoff through 100.

The conditional mean and variance approach has prior repository
development in [the discrepancy lemma](natal-cap-14-discrepancy-lemma.md),
which studies a rotation ensemble of a fixed live set and gives
an exact noise-budget telescope. The identity here specializes
the CRT structure to individual dual phase characters and the
varying square-root exposure schedule. It is an exact finite
identity with no claim of new literature priority.

The variance calculation is over translations of the common
origin; the actual observation head has origin 0. Bounding its
one-sided discrepancy by a strict fraction of S(X) remains the
arithmetic objective. The variance identity removes mixed-prime
contributions after full-period averaging. It does not supply
an estimate for that individual deterministic origin.
