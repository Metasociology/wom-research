// Enumerate changes without using the analytic lower bound.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const {claims} = JSON.parse(readFileSync(new URL('claims.json',import.meta.url),'utf8'));
const output = id => claims.find(c=>c.id===id).expected;
function difference(s,ns,i,ni){
  assert([s,ns,i,ni].every(Number.isSafeInteger));
  assert(ns>0 && ni>0 && s>=0 && i>=0 && ns>=s && ni>=i);
  return s*ni-i*ns;
}
const mins = Array(31).fill(Infinity);
let one=Infinity, fixed=Infinity;
for (let k=0;k<=30;k++){
  // x and y are transfers from incorporated and unincorporated I, respectively.
  for(let x=0;x<=k;x++)for(let y=0;y<=k-x;y++){
    const q=x+y;
    // z initially incorporated I flip to unincorporated. Remaining flips go the other way.
    for(let z=0;z<=k-q;z++){
      const incorporatedI=201-x-z+(k-q-z);
      for(let keep=0;keep<=q;keep++){
        const gap=difference(127+keep,195+q,incorporatedI,386-q);
        mins[k]=Math.min(mins[k],gap);
        if(k===30 && x+z>=1){
          one=Math.min(one,gap);
          if(q===k && keep===x)fixed=Math.min(fixed,gap);
        }
      }
    }
  }
}
assert.deepEqual([Math.min(...mins.slice(0,30)),mins[30],one,fixed].map(String),output('CR-S'));
assert.deepEqual([String(difference(127,195,201,386)),'72/94','102/149',(72-102)+'/373'],output('CR-U'));
assert(difference(72,94,102,149)>0);
const s=94+7, i=149-7;
assert.deepEqual(['72/'+s,'102/'+i,String(difference(72,s,102,i))],output('CR-M'));
assert.throws(()=>difference(1,0,0,1));
console.log('CR-U CR-S CR-M OK');
