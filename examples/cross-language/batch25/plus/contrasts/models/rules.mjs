// SPDX-License-Identifier: Apache-2.0
import {readFileSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
const cuts=[1.959963984540054,2.5758293035489004,3.2905267314919255];
const rank=(x,c=cuts)=>c.filter(k=>x>k).length;
export function markers(z,lo,hi,n) {
  if (![z,lo,hi].every(Number.isFinite)||lo<0||z<lo||hi<z||![0,1,2,3].includes(n))return null;
  return [rank(z),rank(z,[1.6448536269514722,...cuts.slice(0,2)]),n>=rank(lo)&&n<=rank(hi)];
}
const STARS=['','*','**','***'];
function need(ok){if(!ok)throw new RangeError('invalid');}
const row=(v,n)=>{need(Array.isArray(v)&&v.length===n);return v;};
const number=(x,lo=-1e300,hi=1e300)=>{need(typeof x==='number'&&x>=lo&&x<=hi);return x;};
const whole=(x,hi=1e6,lo=0)=>{need(Number.isInteger(number(x,lo,hi)));return x;};
const flag=x=>{need(typeof x==='boolean');return x;};
const word=(x,words)=>{need(typeof x==='string'&&words.includes(x));return x;};
const marked=(v,marks=STARS)=>{const [x,m]=row(v,2);return [number(x),word(m,marks)];};
// Object.fromEntries keeps a name such as __proto__, which an assignment would lose.
const named=(d,f)=>{need(d!==null&&typeof d==='object'&&!Array.isArray(d)&&!Object.hasOwn(d,''));return Object.fromEntries(Object.entries(d).map(([k,v])=>[k,f(v)]));};
// Whole number of units of 10**-places. A number with more decimals is outside the domain.
const units=(x,places)=>{const t=10**places,n=Math.round(number(x,-1e6,1e6)*t);need(n/t===x);return n;};
// A value outside the domain has no answer, so the result is null.
const quiet=f=>(...a)=>{try{return f(...a);}catch(e){if(e instanceof RangeError)return null;throw e;}};
const unit=k=>k.split('/').at(-1);
export const h13=quiet((v,unit)=>{
  const [x,s]=marked(v);
  word(unit,['B','IRR']);need(unit==='B'||x>0);
  const d=x-(unit==='IRR'?1:0);
  return [unit,x,s,d===0?'equal':d>0?'above':'below',null];
});
const five=v=>row(v,5).map(r=>marked(r,['+',...STARS]));
const direction=(rows,plus)=>{const used=rows.filter(([,m])=>m!==''&&(plus||m!=='+'));return [used.some(([v])=>v<0),used.some(([v])=>v>0)];};
export const h22=quiet((data,plus)=>direction(five(data),flag(plus)));
const effect=quiet(v=>{
  const [r,x,m,ref,model,N]=row(v,6);
  number(r,1,5);marked([x,m]);need([ref,model].every(s=>typeof s==='string'&&s!==''));whole(N,Number.MAX_SAFE_INTEGER,1);
  return v;
});
export function h30(a,b){
  if(!effect(a)||!effect(b)||[3,4,5].some(i=>a[i]!==b[i]))return null;
  return [b[0]>a[0]&&b[1]>a[1],a[2]!=='',b[2]!=='',(units(a[1],8)-units(b[1],8))/1e8,null];
}
export function h01(rows){
  const [size,...rest]=row(rows,4).map(v=>marked(v)),up=rest.map(([x,m])=>m!==''&&x>0),positive=up[0]&&up[1];
  return [size[1]!=='',...up,null,{'1a':positive||null,'1b':positive?false:null}];
}
export function h03(v){const [a,b,c,d,e,f]=row(v,6).map(x=>units(x,5));return [a<0&&b<0&&c>0,(c+d)/1e5,e<0,f>0];}
export function h03_family(v){const [men,women]=row(v,2).map(x=>whole(x));return women-men;}
export function h07(v){const [a,b,c,d]=row(v,4).map(x=>units(x,6)),s=b-a,t=d-c;return [s/1e6,t/1e6,Math.abs(t)>Math.abs(s)];}
export function h07_lost(v){const [n,a,b]=row(v,3);return [whole(n,1e7),number(a,0,100),number(b,0,100),null];}
export function h10(v){
  const [a,b,c,p,q]=row(v,5);[a,b,c].forEach(x=>whole(x));[p,q].forEach(x=>number(x,-1e9,1e9));
  return [a+b+c,p>0&&q<0,Math.max(Math.abs(p),Math.abs(q))<1,null,a===5&&b===3&&c===5?['PRQ','NRQ','shared_activities']:null];
}
export function h13_pairs(t){
  const rows=named(t,v=>marked(v));
  for(const [k,[x]] of Object.entries(rows)){word(unit(k),['B','IRR']);need(/^[MF][/]/.test(k)&&(unit(k)==='B'||x>0));}
  const men=Object.keys(rows).filter(k=>k[0]==='M').map(k=>k.slice(2));need(men.every(k=>Object.hasOwn(rows,'F/'+k)));
  return Object.fromEntries(men.map(k=>[k,[rows['M/'+k][1],rows['F/'+k][1],null]]));
}
export function h16(v){const [x,m,span]=row(v,3);marked([x,m]);return [x<0,m!=='',word(span,['2weeks','12months'])];}
export function h22_printed(t){const all=Object.values(named(t,flag)),yes=all.filter(Boolean).length;return [yes,all.length-yes];}
export function h22_groups(data,printed){
  printed=named(printed,flag);
  return Object.fromEntries(Object.entries(named(data,five)).map(([k,v])=>[k,[direction(v,false),direction(v,true),Object.hasOwn(printed,k)?printed[k]:null]]));
}
export function h24(predicted,observed){for(const x of [predicted,observed])word(x,['lower','higher']);return [observed!==predicted,null];}
export function h24_facets(t){
  return named(t,v=>{need(Array.isArray(v));for(const r of v){const [name,x,m]=row(r,3);marked([x,m]);need(typeof name==='string'&&name!=='');}
    need(new Set(v.map(r=>r[0])).size===v.length);return v.filter(r=>r[2]!=='').map(r=>r[0]);});
}
export function contrasts(t){
  return {H01:h01(t.H01),H03:[...t.H03.groups.map(h03),h03_family(t.H03.family)],H07:[...t.H07.means.map(h07),h07_lost(t.H07.lost)],H10:h10(t.H10),
    H13:Object.fromEntries(Object.entries(t.H13).map(([k,v])=>[k,h13(v,unit(k))])),H13_pairs:h13_pairs(t.H13),H16:Object.fromEntries(Object.entries(t.H16).map(([k,v])=>[k,h16(v)])),
    H22:[...h22_printed(t.H22.printed),h22_groups(t.H22.data,t.H22.printed)],H24:[...h24(t.H24.predicted,t.H24.observed),h24_facets(t.H24.facets)],H30:t.H30.map(([p,q])=>h30(p,q))};
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
 const methods={markers,h13,h22,h30,contrasts};
 console.log(JSON.stringify(JSON.parse(readFileSync(0,'utf8')).map(([op,params])=>methods[op](...params))));
}
