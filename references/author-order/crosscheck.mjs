// Separate checks by enumerating rounded margins and weighting pairs of cells.
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
const index = JSON.parse(readFileSync(new URL("claims.json",import.meta.url)))
const n=21362, sum=x=>x.reduce((a,b)=>a+b,0)
const means=[480,378,108,25,7,2,1], sd=[500,485,310,155,85,46,24]
const close=(x,m)=>Math.abs(x*1000-m)<=0.5
const fac=x=>x>1 ? x*fac(x-1) : 1
let low=1, high=0
for(const d of [0,1]) {
  const opt=means.map((m,i)=>Array.from({length:n+1},(_,j)=>j).filter(j=>
      close(j/n,m)&&close(Math.sqrt(j*(n-j)/(n*(n-d))),sd[i])))
  let ok=0
  function visit(t) {
    if(t.length<6) {
      for(const k of opt[6-t.length])visit([k,...t])
      return
    }
    const y=n-sum(t)
    if(!opt[0].includes(y))return
    const x=[y,...t], avg=sum(x.map((k,i)=>k*(i+1)))/n
    const dev=Math.sqrt(sum(x.map((k,i)=>k*(i+1-avg)**2))/(n-d))
    if(!close(avg,1711)||!close(dev,847))return
    ok++
    const q=sum(x.map((k,i)=>k/fac(i+2)))/n
    low=Math.min(q,low)
    high=Math.max(q,high)
  }
  visit([])
  assert.equal(ok,d?1068:1094)
}
const first=[
 [[2224,3235,75,25,6,2,1],[287,170,30,10,2,0,0]],
 [[1235,396,55,20,6,2,0],[528,1116,500,110,36,10,2]],
 [[1839,530,90,30,10,2,0],[1158,1091,760,152,45,14,4]],
 [[1550,514,80,25,8,2,1],[1427,1017,714,155,43,14,4]]
]
function scatter(rows) {
  let a=0,b=0,c=0
  const m=sum(rows.flat())
  for(const [u,x] of rows.entries())for(const [v,y] of rows.entries())
    for(const [i,f] of x.entries())for(const [j,g] of y.entries()) {
      const w=f*g
      a+=w*(v-u)**2
      b+=w*(i-j)**2
      c+=w*(v-u)*(i-j)
    }
  return [a,b,c].map(t=>t/(2*m))
}
function corr([a,b,c]) {
  if(!(a>0&&b>0))throw Error("Undefined residual correlation")
  return c/Math.sqrt(a*b)
}
const add=(a,b)=>a.map((x,i)=>x+b[i])
function model(k) {
  const table=structuredClone(first)
  for(const g of [0,1])for(const i of [0,1])for(const j of [0,1])
    table[g][i][j]+=(-1)**(g+i+j)*k
  const cells=table.flat(2)
  assert(cells.every(t=>Number.isInteger(t)&&t>=0))
  assert.equal(sum(cells),n)
  const s=table.map(scatter)
  return [corr(s[0]), corr(s.reduce(add))]
}
assert.throws(()=>model(400))
assert.throws(()=>corr([0,1,0]))
const [r1,t1]=model(0), [r2,t2]=model(200)
assert(Math.abs(t1-t2)<1e-12)
const p=[.284,.188,.268,.260], a=[.454,-.129,-.15,-.2], c=[-.067,.056,.015,.003]
const center=(x,y)=>sum(p.map((v,i)=>(1-v)*x[i]*y[i]))
const pooled=corr([1-center(a,a),1-center(c,c),-.307-center(a,c)])
assert(-.314<pooled&&pooled<-.311)
assert.deepEqual(index.claims.map(v=>v.expected),[
  [low,high].map(v=>(v*100).toFixed(4)),
  [pooled.toFixed(6),"-0.314","-0.311"],
  ["+"+r1.toFixed(5),r2.toFixed(5),t1.toFixed(8)]
])
console.log("FC-Q FC-P FC-W OK")
