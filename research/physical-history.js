'use strict'

// Native angle and retained seam. Run with node research/physical-history.js.
// Companion to chiral-boundary-depth.md §4.50 and PhysicalHistory.lean.
// One finite binary word. No sampling of the turned arm in the calibration
// of that word. The last two cells of the polynomial are carried as guards.
const assert = require('node:assert/strict')
const size = 1 << 14
const F = () => new Uint8Array(size)

// Independent one-bit calibration at the native physical address.
function lower(n) {
  if (n < 2) return 0
  for (let d = 2; d*d <= n; ++d) if (n % d === 0) return 0
  return 1
}

// Translation U = 1+Y over the two-element field. Every place in the
// compressed jet that is allowed by the binary coefficient is toggled.
// In characteristic two this substitution is its own inverse.
function change(input) {
  const out = input.slice()
  for (let d = 1; d < size; d *= 2)
    for (let j = 0; j < size; ++j)
      if (!(j & d)) out[j] ^= out[j + d]
  return out
}

function product(word) {
  const P = change(word)
  const upper = P.slice()
  for (let j = 2; j < size; ++j) upper[j] ^= P[j-2]
  const transported = change(upper)
  const row = F()
  for (let q = 2; q < size; ++q) row[q-2] = transported[q] * word[q]
  return row
}
const source = F()
for (let i = 0; i < size-2; ++i) source[i] = lower(i)
assert.deepEqual(change(change(source)), source)
const live = product(source)
assert.equal(live[2111], 1)
const seen = []
for (const h of [2048,2080,2110,2111,2112,2113,4095,8193]) {
  const history = source.slice()
  for (let i = h+1; i < size-2; ++i) history[i] ^= live[i]
  const next = product(history)
  for (let n = 0; n < size-2; ++n)
    assert.equal(next[n], n<=h ? live[n] : 0)
  seen.push([h,next[2111],next[2591]])
}
function dual(n,depth) {
  const m = 2**depth, r=n%m, j=Math.floor(n/m)
  const high=(r+2)%m, carry=Math.floor((r+2)/m)
  const right=high+m*(j+carry)
  assert.equal(right,n+2)
  return [n,r,j,carry,high,j+carry,right,live[n],source[n]*source[high+m*j]]
}
assert.equal(dual(2111,5).at(-1),1)
assert.equal(dual(2591,5).at(-1),0)
assert.equal(dual(2111,6).at(-1),0)
assert.equal(dual(2591,5).at(-2),1)
console.log('cut and two old rows',JSON.stringify(seen))
console.log('origin low j carry high new_j physical response omitted_carry')
for (const row of [[2111,5],[2111,6],[2111,11],[2591,5]]) console.log(...dual(...row))
