'use strict'

// Independent coefficient test for the full turn. The detector receives a
// single lifted source. Direct pairs enter only the comparison oracle below.
const assert = require('node:assert/strict')

function translate(coeffs, origin, mod) {
  // Horner evaluation at X+origin, using ordinary (unwrapped) powers.
  const row = Array(coeffs.length).fill(0)
  for (let i = coeffs.length - 1; i >= 0; --i) {
    for (let j = coeffs.length - 1; j > 0; --j) {
      row[j] = (origin * row[j] + row[j - 1] + mod) % mod
    }
    row[0] = (origin * row[0] + coeffs[i] + mod) % mod
  }
  return row
}

function read(source, mod) {
  const s = source.length - 2
  assert(s > 0 && (s & (s - 1)) === 0)
  const N = 2 * s
  const angular = translate(source, 1, mod)
  const sum = Array(source.length + 2).fill(0)
  for (let i = 0; i < angular.length; ++i) {
    const a = angular[i]
    sum[i] += 2 * a
    sum[i + 1] += 2 * a
    sum[i + 2] += a
  }
  const labels = translate(sum, -1, mod).slice(2, s + 2)
  const spare = labels.map(z => (z - z ** 4 + mod ** 4) % mod)
  const packet = translate(spare, 1, mod)
  // Discard orders >= N only after the full launch. Multiply by U^N
  // one factor at a time and subtract the original packet.
  const turned = packet.concat(Array(s).fill(0))
  for (let d = 0; d < N; ++d) {
    for (let j = N - 1; j > 0; --j) {
      turned[j] = (turned[j] + turned[j - 1]) % mod
    }
  }
  assert.deepEqual(turned.slice(0, s), packet)
  return turned.slice(s)
}

function controls() {
  let words = 0
  let ports = 0
  for (const s of [1, 2, 4, 8]) {
    for (let w = 0; w < 2 ** (s + 2); ++w) {
      const input = Array.from({length: s + 2}, (_, i) => (w >> i) & 1)
      assert.deepEqual(read(input, 4), Array(s).fill(0))
      const observed = read(input, 8)
      const pair = input.slice(0, s).map((v, i) => v * input[i + 2])
      for (let j = 0; j < s; ++j) {
        // Lucas in base two, independent of polynomial substitution.
        const parity = pair.reduce((a, x, i) => a ^ (x & Number((i & j) === j)), 0)
        assert.equal(observed[j], 4 * parity)
      }
      assert.equal(observed.lastIndexOf(4), pair.lastIndexOf(1))
      words += 1
      ports += s
    }
  }
  console.log({words, ports})
  for (const s of [8, 16, 32, 64]) {
    const seed = Array.from({length: s + 2}, (_, n) => Number(n === 3 || n === 5))
    assert.equal(read(seed, 8).lastIndexOf(4), 3)
    const single = seed.map((x, n) => n === 5 ? 0 : x)
    assert.equal(read(single, 8).lastIndexOf(4), -1)
  }
  // Two labelled hits at 3 and 5 cancel at order 0. The top still reads 5.
  const turn = read([0,0,0,1,0,1,0,1,0,0], 8)
  assert.equal(turn[0], 0)
  assert.equal(turn.lastIndexOf(4), 5)
  // The second arm lies outside the visible packet, inside the guard.
  const seam = Array(18).fill(0)
  seam[15] = seam[17] = 1
  assert.equal(read(seam, 8)[15], 4)
  console.log('fixed replay, single input, cancellation and guard passed')
}

controls()
