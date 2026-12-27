// Check field comparisons and enumerate assignments of both missing grades.
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
const {inputs,claims}=JSON.parse(readFileSync(new URL("claims.json",import.meta.url)))
let sample=0, missing=0
for(const [s,m] of inputs.sample_missing) {
  assert(Number.isSafeInteger(s)&&Number.isSafeInteger(m)&&s>=m&&m>=0)
  sample+=s
  missing+=m
}
assert.deepEqual(claims[0].expected,[sample,inputs.printed,inputs.printed-sample,missing].map(String))
const selected=[]
for(const exp of ["EXP1","EXP2"]) {
  const fields=Object.keys(inputs[exp])
  assert(!fields.includes("13"))
  for(const col of [0,1]) {
    const higher=fields.filter(f=>inputs[exp][f][col]>0)
    selected.push(higher.length+"/"+fields.length)
  }
}
assert.deepEqual(claims[1].expected,selected)
function kappa(rows) {
  if(!rows.length)return null
  const n=rows.length
  let matches=0, independent=0
  for(const [a,b] of rows) {
    if(a===b)matches++
    for(const [,other] of rows)if(a===other)independent++
  }
  if(independent===n*n)return null
  return (n*matches-independent)/(n*n-independent)
}
const both=[[1,1],[1,1],[1,1],[1,2],[2,1],[2,2],[2,2],[2,2]]
assert.equal(kappa([[1,1]]),null)
assert.equal(kappa(both),1/2)
const ratios=claims[2].expected.map(x=>x.split("/").map(Number)).map(([a,b])=>a/b)
assert.equal(kappa(both),ratios[0])
for(const a of [1,2])for(const b of [1,2]) {
  const count=Number(a===1)+Number(b===1)
  assert.equal(kappa([...both,[2,a],[2,b]]),ratios[1+count])
}
console.log("AM-N AM-R AM-K OK")
