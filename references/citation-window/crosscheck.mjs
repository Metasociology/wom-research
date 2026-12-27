import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

const {forecast}=JSON.parse(readFileSync(new URL('claims.json',import.meta.url)));
const out=[];
function count(y,p){
  const ones=y.filter(Boolean).length;
  return [y.filter((v,i)=>v===p[i]).length,ones,y.length-ones];
}
for(const [,m,t] of forecast){
  for(const cited of [2*m,200-2*m]){
    const y=Array.from({length:200},(_,i)=>i<cited);
    const p=y.map((v,i)=>v || i>=2*t);
    const first=y.findIndex((v,i)=>!v && !p[i]);
    const scores=[];
    for(let j=0;j<=2*t-cited;j++){
      const revised=y.map((v,i)=>v || (i>=first && i<first+j));
      const [right,pos,neg]=count(revised,p);
      scores.push(right-Math.max(pos,neg));
    }
    const j=scores.findIndex(margin=>margin<=0);
    assert.equal(scores[j],0);
    const other=y.map((v,i)=>v || (i>=2*t && i<2*t+j));
    assert.equal(other.filter(Boolean).length,cited+j);
    const [right,pos,neg]=count(other,p);
    assert(right>Math.max(pos,neg));
    out.push(j);
  }
}
assert.deepEqual(out,[13,25,10,30,22,22]);
console.log('CT-J',...out,'OK');
