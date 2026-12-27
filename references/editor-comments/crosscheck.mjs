// Secondary verification. Expand manuscript bins into report slots and rotate two reviewer rosters.
import A from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read=f=>JSON.parse(readFileSync(new URL(f,import.meta.url),'utf8'));
const input={arrangements:read('examples.json')};
const range=(i,n)=>Array.from({length:n-i},(_,k)=>k+i);
function roster(y){
 const people=range(0,29).concat(y?range(29,136):range(136,233));
 const extra=y?[8,...Array(13).fill(2),...Array(6).fill(1)]:[...Array(4).fill(3),...Array(22).fill(2)];
 const repeated=range(0,8).flatMap(k=>extra.flatMap((n,j)=>n>k?[people[j+29]]:[]));
 return people.flatMap((v,j)=>j<repeated.length?[v,repeated[j]]:[v]);
}
const tally=(a,n)=>range(0,n).map(i=>a.filter(z=>z===i).length);
for (const variant of input.arrangements){
 let t=[],d=[],m=[],ty=[[],[]],dy=[[],[]],ids=[[],[]],papers=0;
 for(const [type,final,n,k,h] of variant.groups) for(let j=0;j<h;++j){
    A(n>=1 && k>=0 && k<=n);
    if(k>0) ++papers;
    for(let q=0;q<n;++q){
       let col=+(q>=k);ty[col].push(type);dy[col].push(final);ids[col].push(t.length);
    }
    t.push(type);d.push(final);m.push(n);
 }
 A.deepEqual(tally(t,3),[109,50,9]); A.deepEqual(tally(d,4),[56,88,23,1]); A.deepEqual(tally(m,6),[0,25,106,28,8,1]);
 A.deepEqual(ty.map(z=>tally(z,3)),[[106,64,6],[120,50,12]]);
 A.deepEqual(dy.map(z=>tally(z,4)),[[57,99,18,2],[64,94,24,0]]);
 A.equal(papers,variant.n_with);
 const assigned=Array.from({length:233},()=>new Set());
 for(let i=0;i<2;++i){
   let r=roster(!i); A.equal(r.length,ids[i].length);
   ids[i].forEach((paper,j)=>assigned[r[(j+variant.roster_shifts[i])%r.length]].add(paper));
 }
 const totals=assigned.map(set=>set.size);
 A.equal(totals.reduce((a,b)=>a+b,0),358);A.equal(Math.min(...totals),1);A.equal(Math.max(...totals),9);
 A.equal(totals.filter(z=>z>=2).length,75);
}
A.deepEqual(input.arrangements.map(u=>u.n_with),[65,162]);

const out=Object.fromEntries(read('claims.json').claims.map(r=>[r.id,r.expected]));
const caps=[1,2,3,4,5].flatMap((s,i)=>Array([25,106,28,8,1][i]).fill(s)).reverse();
const reports=caps.reduce((a,b)=>a+b,0);
const need=caps.findIndex((_,i)=>caps.slice(0,i+1).reduce((a,b)=>a+b,0)>=176)+1;
A.deepEqual(out['EC-U'],['176/'+reports,(107+29)+'/233',(2500/caps.length).toFixed(1)]);
A.deepEqual(out['EC-C'],[(31+38)+'/'+(48+38),'31/48']);
A.deepEqual(out['EC-M'],[String(need),String(Math.min(109,106)+Math.min(50,64)+Math.min(9,6))]);
console.log('EC-U EC-C EC-M OK');
