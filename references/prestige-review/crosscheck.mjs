// Independent check by enumerating cells and counting subsets by size and score.
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const {claims} = JSON.parse(readFileSync(new URL('claims.json', import.meta.url),'utf8'));
const result = id => claims.find(c=>c.id===id).expected;
const gcd = (a,b) => b ? gcd(b,a%b) : Math.abs(a);
function show(n,d) {
  const g = gcd(n,d);
  return d===g ? String(n/g) : (n/g)+'/'+(d/g);
}
const sums = [];
for(let x=0; x<=20; x++) {
  const counts = [x,20-x,20-x,x];
  if (counts.some((n,i)=>n<[6,4,4,6][i])) continue;
  sums.push(show(6*(20-x)-4*x,x*(20-x)));
}
assert.equal(sums.length,11);
assert.deepEqual([4,6,8].map(i=>sums[i]),result('PV-A'));
const gaps = [4,-2,...Array(48).fill(0)];
const leave = [-1,0,1,2].map(i=>{
  const kept = gaps.filter((_,j)=>j!==i);
  return show(kept.reduce((a,b)=>a+b,0), kept.length);
});
assert.deepEqual(leave,result('PV-B'));
const groups=Array.from({length:26},()=>new Map());
groups[0].set(0,1n);
for (const value of gaps) {
  for(let m=25;m>=1;m--) for(const [s,n] of groups[m-1])
    groups[m].set(s+value, (groups[m].get(s+value)??0n)+n);
}
const values = [...groups[25].keys()].map(s=>show(2*s-2,25));
assert.deepEqual(values.sort(),result('PV-C').slice(0,4).sort());
assert.equal([...groups[25].values()].reduce((a,b)=>a+b,0n).toString(),result('PV-C')[4]);
console.log('PV-A PV-B PV-C OK');
