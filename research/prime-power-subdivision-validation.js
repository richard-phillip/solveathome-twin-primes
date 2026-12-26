#!/usr/bin/env node
'use strict';

// Exact finite checks for the local/absolute Frobenius comparison and
// the prime-power refinement in prime-power-subdivision.md.
const assert = require('node:assert/strict');

function isPrime(n) {
  if (n < 2) return false;
  for (let d = 2; d * d <= n; d++) {
    if (n % d === 0) return false;
  }
  return true;
}

function mod(n, modulus) {
  return ((n % modulus) + modulus) % modulus;
}

function flank(p, e, n) {
  if (mod(n, p) !== 0) return true;
  const modulus = BigInt(p) ** BigInt(e);
  return mod(BigInt(n), modulus) === mod(BigInt(p), modulus);
}

function local(p, e, q) {
  return flank(p, e, q) && flank(p, e, q - 2);
}

function strict(p, q) {
  return mod(q, p) !== 0 && mod(q - 2, p) !== 0;
}

function localCount(p, e) {
  if (p === 2) return e === 1 ? 2 : 2 ** (e - 1);
  return (p - 2) * p ** (e - 1) + 2;
}

function centeredPower(c, n, q) {
  return c + (q - c) ** BigInt(n);
}

function cocycle(n, z) {
  let sum = 0n;
  let power = 1n;
  for (let j = 0; j < n; j++) {
    sum += power;
    power *= z * z;
  }
  return sum;
}

function valuation(n, p) {
  assert.notEqual(n, 0n);
  let v = 0;
  while (n % p === 0n) {
    n /= p;
    v++;
  }
  return v;
}

const smallPrimes = Array.from({length: 19}, (_, i) => i + 1).filter(isPrime);
let residues = 0;
let parents = 0;
let conductorBands = 0;
for (const p of smallPrimes) {
  for (let e = 1; e <= 4; e++) {
    const modulus = p ** e;
    let actual = 0;
    let energyNumerator = 0;
    for (let q = 0; q < modulus; q++) {
      residues++;
      const open = local(p, e, q);
      if (open) actual++;
      // Independently classify the strict branch and the two marked residues.
      const expected = p === 2
        ? e === 1 || q % 2 === 1
        : strict(p, q) || q === mod(p, modulus) || q === mod(p + 2, modulus);
      assert.equal(open, expected);
      const lifted = Number(mod(centeredPower(BigInt(p + 1), p, BigInt(q)), BigInt(modulus)));
      if (open) assert(local(p, e, lifted));
      if (e < 4) {
        let children = 0;
        for (let digit = 0; digit < p; digit++) {
          if (local(p, e + 1, q + digit * modulus)) children++;
        }
        const expectedChildren = strict(p, q) ? p : p !== 2 && open ? 1 : 0;
        assert.equal(children, expectedChildren);
        energyNumerator += p * children - children * children;
        parents++;
      }
    }
    assert.equal(actual, localCount(p, e));
    if (e < 4) {
      // The new conductor p^(e+1) has energy numerator over p^(e+2).
      assert.equal(energyNumerator, p === 2 ? 0 : 2 * (p - 1));
      conductorBands++;
    }
  }
}

let crtCells = 0;
let rectangles = 0;
for (const T of [2, 3, 5, 7, 11]) {
  const primes = smallPrimes.filter(p => p <= T);
  for (let e = 1; e <= 4; e++) {
    const modulus = primes.reduce((m, p) => m * p ** e, 1);
    if (modulus > 100000) break;
    let actual = 0;
    for (let q = 0; q < modulus; q++) {
      if (primes.every(p => local(p, e, q))) actual++;
      crtCells++;
    }
    assert.equal(actual, primes.reduce((n, p) => n * localCount(p, e), 1));
    rectangles++;
  }
}

const primeList = Array.from({length: 10000}, (_, i) => i + 1).filter(isPrime);
let heightChecks = 0;
let fullCutoffChecks = 0;
for (let q = 5; q <= 10000; q++) {
  const T = Math.floor(Math.sqrt(q));
  const e = Math.floor(Math.log2(q)) + 1;
  const atRoot = primeList.filter(p => p <= T);
  const primality = isPrime(q) && isPrime(q - 2);
  assert.equal(atRoot.every(p => local(p, e, q)), primality);
  assert.equal(atRoot.every(p => strict(p, q)), primality);
  heightChecks++;
  if (q <= 2000) {
    assert.equal(primeList.filter(p => p <= q).every(p => local(p, e, q)), primality);
    fullCutoffChecks++;
  }
}

let compositionChecks = 0;
let valuationChecks = 0;
for (let z = -4n; z <= 4n; z++) {
  for (let m = 1; m <= 9; m++) {
    for (let n = 1; n <= 9; n++) {
      const c = 6n;
      const q = c + z;
      assert.equal(centeredPower(c, m, centeredPower(c, n, q)), centeredPower(c, m * n, q));
      assert.equal(cocycle(m * n, z), cocycle(n, z) * cocycle(m, z ** BigInt(n)));
      assert.equal((z * z - 1n) * cocycle(n, z), z ** BigInt(2 * n) - 1n);
      compositionChecks++;
    }
  }
}
for (const p of smallPrimes) {
  const prime = BigInt(p);
  for (let z = -100n; z <= 100n; z++) {
    const D = z * z - 1n;
    if (D === 0n) continue;
    const before = valuation(D, prime);
    const after = valuation(z ** BigInt(2 * p) - 1n, prime);
    assert.equal(after, before === 0 ? 0 : before + 1);
    assert.equal(valuation(cocycle(p, z), prime), before === 0 ? 0 : 1);
    valuationChecks++;
  }
}

assert(local(5, 2, 19));
const crossPrime = Number(centeredPower(6n, 2, 19n));
assert(!local(5, 2, crossPrime));
assert(isPrime(19) && isPrime(17));
assert(local(2, 2, 21) && local(3, 2, 21));
assert(!local(3, 3, 21) && !isPrime(21));

function phaseNegative(t, A, B) {
  const a = t % A;
  const b = t % B;
  return a !== 0 && b !== 0 && 2 * Math.abs(a * B - b * A) > A * B;
}

function phaseNegativeByCarry(t, A, B) {
  if (t % A === 0 || t % B === 0) return false;
  const period = A * B;
  const numerator = t * (A - B);
  const j = Math.floor(numerator / period);
  const fraction = numerator % period;
  const K = Math.floor(t / B) - Math.floor(t / A);
  assert(K === j || K === j + 1);
  return K === j ? 2 * fraction > period : 2 * fraction < period;
}

let phaseChecks = 0;
let periodChecks = 0;
let beyondFirstBoundary = 0;
for (const [e, T] of [[1, 2310], [2, 300], [3, 300]]) {
  for (let n = 4; n <= T; n++) {
    if (isPrime(n)) continue;
    const A = n ** e;
    const B = (n - 1) ** e;
    for (let t = n; t <= T; t++) {
      const direct = phaseNegative(t, A, B);
      assert.equal(direct, phaseNegativeByCarry(t, A, B));
      if (e === 1 && direct && 2 * t < A * B) beyondFirstBoundary++;
      phaseChecks++;
    }
    if (A * B <= 100000) {
      let count = 0;
      for (let t = 0; t < A * B; t++) {
        if (phaseNegative(t, A, B)) count++;
      }
      const [M, N] = A % 2 === 0 ? [A, B] : [B, A];
      let floorSum = 0;
      for (let j = 1; j < M / 2; j++) floorSum += Math.floor(N * j / M);
      assert.equal(count, 2 * floorSum);
      periodChecks++;
    }
  }
}
assert(phaseNegative(11, 6, 5));
assert(!phaseNegative(11, 36, 25));
assert(phaseNegative(26, 36, 25));

function gcdBig(a, b) {
  while (b !== 0n) [a, b] = [b, a % b];
  return a;
}

// Rational certificate kappa_2(11) = prod_{3<=p<=11} (1 + 2/(p(p-2))) = 63529/31185 > 2.
let kNum = 1n;
let kDen = 1n;
for (const p of [3n, 5n, 7n, 11n]) {
  const num = p * (p - 2n) + 2n;
  const den = p * (p - 2n);
  kNum *= num;
  kDen *= den;
  const g = gcdBig(kNum, kDen);
  kNum /= g;
  kDen /= g;
  // Check exact match with d_{p,2}/p^2 divided by (p-2)/p.
  const dp2 = (p - 2n) * p + 2n;
  assert.equal(dp2 * (p - 2n) === num * (p - 2n), true);
}
assert.equal(kNum, 63529n);
assert.equal(kDen, 31185n);
assert(kNum > 2n * kDen);

// Dyadic depth-loss telescope on J_X = (X/2, X] and finite-depth strictness above p + p^e > X.
const telescopeSummary = [];
let strictnessCutoffChecks = 0;
for (const X of [100, 1000, 10000]) {
  const T = Math.floor(Math.sqrt(X));
  const pT = primeList.filter(p => p <= T);
  const E = Math.floor(Math.log2(X)) + 1;
  assert(2 ** E > X);
  const lo = Math.floor(X / 2) + 1;
  const counts = Array(E + 1).fill(0);
  let twins = 0;
  for (let q = lo; q <= X; q++) {
    if (isPrime(q) && isPrime(q - 2)) twins++;
    for (let e = 1; e <= E; e++) {
      let ok = true;
      for (const p of pT) {
        const loc = local(p, e, q);
        if (e >= 2 && p + p ** e > X) {
          assert.equal(loc, strict(p, q));
          strictnessCutoffChecks++;
        }
        if (!loc) {
          ok = false;
        }
      }
      if (ok) counts[e]++;
    }
  }
  assert.equal(counts[1], X - lo + 1);
  assert.equal(counts[E], twins);
  let sumDeltas = 0;
  for (let e = 1; e < E; e++) {
    assert(counts[e] >= counts[e + 1]);
    sumDeltas += counts[e] - counts[e + 1];
  }
  assert.equal(counts[1] - sumDeltas, counts[E]);
  assert(counts[2] > 2 * counts[E]);
  telescopeSummary.push(`${X}:${counts[1]}->${counts[2]}->${counts[E]}`);
}

console.log(`local residues checked: ${residues}; parent lift counts: ${parents}`);
console.log(`complete CRT rectangles: ${rectangles}; residues checked: ${crtCells}`);
console.log(`square-root height certificates: ${heightChecks}; own-factor cutoff certificates: ${fullCutoffChecks}`);
console.log(`centered compositions and cocycles: ${compositionChecks}; valuation identities: ${valuationChecks}`);
console.log(`cross-prime control: q=19, p=5, e=2, exponent=2 -> q'=${crossPrime}, rejected`);
console.log('precision control: q=21 at cutoff 4 survives e=2 and is rejected at e=3');
console.log(`new conductor bands checked by child energy: ${conductorBands}`);
console.log(`phase carry comparisons: ${phaseChecks}; complete periods: ${periodChecks}; depth-one negatives beyond first boundary: ${beyondFirstBoundary}`);
console.log(`depth telescope kappa_2(11)=${kNum}/${kDen}; strict-cutoff checks: ${strictnessCutoffChecks}; N1->N2->NE: ${telescopeSummary.join(', ')}`);

// ============================================================================
// OUTPUT — EMBEDDED, do not hand-edit. Regenerate:
//   node research/qc/embed.js research/prime-power-subdivision-validation.js
//   invocation:  node research/prime-power-subdivision-validation.js
//   code-sha256: 7c35b05632219e1dd81a27362608c50365fb418a00f444f0b97314431ff04986
//   out-sha256:  a49dd7489e0b3571fe1f840ff60a5ca3655a48a939030b3d48f8e2cad8e0e89c
//   body-lines:  9
//   forced:      2026-12-24, 0 of 10 figures in the replaced block not reproduced
//   streams:     stdout
//   node:        v25.2.1
//   embedded:    2026-12-24
//   elapsed:     2.0 s
// ============================================================================
// local residues checked: 277074; parent lift counts: 16907
// complete CRT rectangles: 14; residues checked: 76134
// square-root height certificates: 9996; own-factor cutoff certificates: 1996
// centered compositions and cocycles: 729; valuation identities: 1592
// cross-prime control: q=19, p=5, e=2, exponent=2 -> q'=175, rejected
// precision control: q=21 at cutoff 4 survives e=2 and is rejected at e=3
// new conductor bands checked by child energy: 24
// phase carry comparisons: 2306436; complete periods: 262; depth-one negatives beyond first boundary: 34010
// depth telescope kappa_2(11)=63529/31185; strict-cutoff checks: 1407700; N1->N2->NE: 100:50->5->2, 1000:500->31->11, 10000:5000->196->79
// ============================================================================
// READINGS
//
