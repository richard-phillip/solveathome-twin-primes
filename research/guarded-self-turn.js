'use strict'

// Run with node research/guarded-self-turn.js. Every angular substitution
// in the receiver uses ordinary polynomials. Only the last residue is read.
const assert = require('node:assert/strict')
const mod = x => x & 7
const zero = n => Array(n).fill(0)

function pascal(n) {
  const p = [[1]]
  for (let i = 1; i <= n; ++i) {
    const row = p[i-1].map((x, j) => mod(x + (p[i-1][j-1] || 0)))
    p.push([...row, 1])
  }
  return p
}

function packet(bits, bin) {
  // One source, one input shifted in the angular ring by (1+Y)^2.
  const f = zero(bits.length)
  for (let i = 0; i < bits.length; ++i) {
    for (let j = 0; j <= i; ++j) f[j] += bits[i] * bin[i][j]
  }
  const a = zero(f.length + 2)
  f.forEach((x, i) => {
    a[i] += 2*x
    a[i+1] += 2*x
    a[i+2] += x
  })
  return a.map(mod)
}

function contraction(A, L, bin) {
  // A is the combined angular input, with no separate arm and no labels.
  // Evaluate A(VU-1) where V=1+Z, U=1+Y. Invert the phase of that same
  // angular input by a homogeneous reversal. Keep only the coefficient
  // of Z^(L-1) of their product. Work over Z/8 and ignore all high Z.
  assert(A.length <= L)
  const d = A.length
  const rev = zero(L)
  const view = Array.from({length:d}, () => zero(d))
  for (let k = d - 1; k >= 0; --k) {
    for (let j = L - 1; j >= k; --j) {
      rev[j] += (k % 2 ? -1 : 1) * A[k] * bin[L-1-k][j-k]
    }
    // Horner multiply by Y+Z+YZ, one predecessor per term.
    for (let r = d - 1; r >= 0; --r) {
      for (let j = d - 1; j >= 0; --j) {
        view[r][j] = mod((j ? view[r][j-1] : 0) +
          (r ? view[r-1][j] : 0) + (r && j ? view[r-1][j-1] : 0))
      }
    }
    view[0][0] = mod(view[0][0] + A[k])
  }
  const carry = A.map((z, j) => mod(2 * (z - view.reduce(
    (sum, row, h) => sum + row[j] * rev[L-1-h], 0))))
  return carry
}

function oracle(bits, bin) {
  const s = bits.length - 2
  const b = zero(bits.length + 2)
  for (let i=0; i<s; ++i) {
    if (!bits[i] || !bits[i+2]) continue
    for (let j=0; j<=i+2; ++j) b[j] = mod(b[j] + 4 * bin[i+2][j])
  }
  return b
}

function proofControls() {
  let checked = 0
  let upper = 0
  let closest = null
  for (const s of [1,2,4,8]) {
    const bin = pascal(8*s + 12)
    const L = 4*s
    // At s=1 the seam occupies order 4. Length 8 still aliases that displacement.
    for (let word=0; word < 2 ** (s+2); ++word) {
      const bits = Array.from({length:s+2}, (_, i) => (word >> i) & 1)
      const combined = packet(bits, bin)
      const expected = oracle(bits, bin)
      const protectedSpan = Math.max(L,16)
      const observed = contraction(combined, protectedSpan, bin)
      assert.deepEqual(observed, expected)
      checked++
      if (s < 4) continue
      const short = contraction(combined, 2*s, bin)
      const error = short.map((x,j) => mod(x - expected[j]))
      const alias = zero(s+4)
      for (let j=0; j<4; ++j) {
        const a = (bits[j] || 0) + (bits[j-2] || 0)
        const b = (bits[s+j] || 0) + (bits[s+j-2] || 0)
        for (let k=0; k<=s+j; ++k) alias[k] = mod(alias[k] + 4*a*b*bin[s+j][k])
      }
      assert.deepEqual(error,alias)
      // At ordinary precision, the two initial guard bits are zero.
      // The surviving alias lives on U^(s+2), U^(s+3). Low in Y only
      // after removal of the two-unit origin and truncation below s.
      if (bits[0] === 0 && bits[1] === 0) {
        const down = zero(s)
        for (let k=0; k<s; ++k) {
          down[k] = mod(error[k] - (k >= 2 ? down[k-2] : 0))
          if (k>=2) assert.equal(down[k],0)
        }
        upper++
      }
      if (error.some(Boolean) && !expected.some(Boolean)) {
        const support = bits.flatMap((b,i) => b ? [i] : [])
        if (!closest || support.length < closest.length) closest = support
      }
    }
    const bad = []
    for (let h=1; h<s+4; ++h) {
      if (bin[2*s-1+h][2*s-1] % 4) bad.push(h)
    }
    console.log('s',s,'unprotected positive aliases',bad.join(','))
  }
  assert.equal(checked,1112)
  assert.equal(upper,272)
  console.log({checked,upper,closest})
  for (const s of [4,8,16,32,64]) {
    const bin = pascal(8*s+12)
    const seed = zero(s+2)
    seed[0] = seed[s] = 1
    assert(oracle(seed,bin).every(x => x===0))
    assert(contraction(packet(seed,bin),2*s,bin).some(Boolean))
    assert(contraction(packet(seed,bin),4*s,bin).every(x => x===0))
    const guard = zero(s+2)
    guard[s-1] = guard[s+1] = 1
    assert.equal(contraction(packet(guard,bin),4*s,bin)[s+1],4)
  }
  console.log('affine guards on complete words passed')
}

proofControls()
