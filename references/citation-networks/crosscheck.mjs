// Independent integer check of N4-D and direct path enumeration for N4-B.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const data = JSON.parse(readFileSync(new URL('claims.json', import.meta.url), 'utf8'));
const expected = id => data.claims.find(v => v.id === id).expected;
const n = 3343n;
let possible = [];
for (let d=1164; d<=3343; d++) if (Math.round(11640000/d)===7248) possible.push(d);
assert.deepEqual(possible,[1606]);
let sums = 0;
for(let s=0n; s<=6n*n; s++){
  if(s*200n<989n*n || s*200n>991n*n) continue;
  sums++;
  let rest=s-15620n, max=0n;
  for(let j=0; j<1562; j++){
    const extra=rest<263n?rest:263n;
    max+=(10n+extra)**2n;
    rest-=extra;
  }
  assert.equal(rest,0n);
  assert((n*max-s*s)*100000000n < n*(n-1n)*98895n**2n);
}
assert.equal(sums,33);
const buckets=[[0,1782],[10,1556],[13,1],[172,1],[273,3]];
const sum = fn => buckets.reduce((a,[x,m])=>a+fn(x)*m,0);
assert.equal(sum(()=>1),3343);
assert.equal(sum(x=>x),16564);
assert.equal(sum(x=>x*x),408940);
const sd=Math.sqrt((408940-16564**2/3343)/3342);
assert.equal(sd.toFixed(3),'9.890');
assert.deepEqual([possible[0],sum(x=>Number(x>=10))],expected('N4-D'));
const hist=[0,0,0,0];
for(let bits=0;bits<8;bits++){
  const refs=['uv','ux',...['y','z','w'].map((u,i)=>'v'+((bits>>i)&1?'x':u))];
  const linked=(i,j)=>i!==j && [...refs[i]].some(r=>refs[j].includes(r));
  let covered=0, through=0;
  for(let i=1;i<5;i++)for(let j=i+1;j<5;j++){
    if(linked(i,j)){ covered++; continue; }
    const via=[0,1,2,3,4].filter(v=>linked(i,v)&&linked(v,j));
    assert(via.includes(0));
    through+=1/via.length;
  }
  assert(Math.abs(through/6-[1/2,1/6,1/18,0][covered-3])<1e-12);
  hist[covered-3]++;
}
assert.deepEqual(hist,expected('N4-B'));
console.log('N4-B N4-D OK');
