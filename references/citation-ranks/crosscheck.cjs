// Compressed annual histories, no journal identifiers. Independent score calculation.
const assert = require('node:assert/strict')
const data = require('./inputs.json')
const histories = require('./histories.json')
const proofs = require('./pairs.json')
const sum = a => a.reduce((s, x) => s + x, 0n)
const rank = (sorted, rule) => {
  let j = 0, dense = 0
  const score = new Map()
  while (j < sorted.length) {
    let i = j
    while (j < sorted.length && sorted[i] === sorted[j]) ++j
    ++dense
    score.set(sorted[i], BigInt([i + 1 + j, i + 1, j, dense][rule]))
  }
  const total = sum(sorted.map(x => score.get(x)))
  return x => BigInt(sorted.length) * score.get(x) - total
}
function sign(dot, p, norm) {
  const a = BigInt(p) * 2n
  const q = (2000n * dot) ** 2n
  if (dot <= 0n || q < norm * (a-1n)**2n) return -1
  return Number(q >= norm * (a+1n)**2n)
}
function minimum(x, y, u, v) {
  // Largest past first, paired with the least eligible final value.
  const left = y.slice()
  let total = 0n
  for (let j = x.length - 1; j >= 0; --j) {
    let lo = 0, hi = left.length
    while (lo < hi) {
      const mid = (lo + hi) >> 1
      if (left[mid] < x[j]) lo = mid + 1
      else hi = mid
    }
    assert(lo < left.length)
    total += u(x[j]) * v(left.splice(lo, 1)[0])
  }
  return total
}
const tally = Array.from({length: 2}, () => Array.from({length: 4}, () => [0,0]))
const results = [0,0], seen = new Set()
const order = (a, b) => a-b
assert.equal(histories.length, 12)
for (const [i, h] of histories.entries()) {
  const g = Math.floor(i / 6)
  const year = t => h.flatMap(r => Array(r[7]).fill(r[t])).sort(order)
  const y = year(6)
  assert.equal(y.length, data.panels[g].n)
  for (let t = 0; t < 6; ++t) {
    const x = year(t)
    assert(h.every(r => r[t] <= r[t+1] && r[t] >= 0 && r.every(Number.isSafeInteger)))
    for (let rule = 0; rule < 4; ++rule) {
      const u = rank(x, rule), v = rank(y, rule)
      const norm = sum(x.map(z => u(z)**2n)) * sum(y.map(z => v(z)**2n))
      assert(norm > 0n)
      const lo = minimum(x,y,u,v), hi = sum(x.map((z,j) => u(z)*v(y[j])))
      const fixed = sum(h.map(r => BigInt(r[7])*u(r[t])*v(r[6])))
      for (const q of [0,1]) {
        const p = q && t === 1 ? data.prose2007[g] : data.table1[g][t]
        const below = sign(hi,p,norm) < 0, above = sign(lo,p,norm) > 0
        tally[q][rule][0] += Number(below)
        tally[q][rule][1] += Number(above)
        if (rule !== 0) continue
        assert.notEqual(sign(fixed,p,norm),0)
        if (below || above) continue
        const key = [i,2006+t,p].join('-')
        const cells = proofs[key]
        assert(cells.every(([a,b,n]) => a<=b && Number.isSafeInteger(n) && n>0))
        for (const [k, ref] of [x,y].entries()) {
          assert.deepEqual(cells.flatMap(r=>Array(r[2]).fill(r[k])).sort(order),ref)
        }
        const dot = sum(cells.map(([a,b,n]) => BigInt(n)*u(a)*v(b)))
        assert.equal(sign(dot,p,norm),0)
        seen.add(key)
        ++results[q]
      }
    }
  }
}
assert.deepEqual(seen, new Set(Object.keys(proofs)))
assert.deepEqual(results, [34,36])
for (const [q, scores] of tally.entries()) {
  assert.deepEqual(scores, [[36,2-2*q],[48,12],[12,0],[12,0]])
}
console.log('R-F 0/72 | R-P 34/72 36/72 | R-B exclusions by rank rule verified')
