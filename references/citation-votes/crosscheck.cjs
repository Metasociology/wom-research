{
// Independent check using upper and lower costs at proposed breakpoints.
const A=require('node:assert/strict'),D=require('./results.json').loss;
const N=542081;
const rows=[[782,496,607,921],[820,562,667,932],[821,635,716,940],[816,643,719,940],[809,654,723,941],[813,662,730,942]];
const lo=[797,1706],hi=[896,1621],mid=[1,2];
const totals=[0,0,0,0,0,0];
let eq=[0,0];
function pass(m,t,a,[p,r,f,w]){
  const x=m+a, y=2*N-x;
  if (2*Math.abs(1000*t-p*a)>a || 2*Math.abs(1000*t-r*m)>m || 2*Math.abs(2000*t-f*x)>x)return false;
  const [M,T,X,Y,n]=[m,t,x,y,N].map(BigInt);
  const diff=2000n*(M*T*Y+(n-M)*(n-X+T)*X)-BigInt(w)*n*X*Y, den=n*X*Y;
  return -den<=2n*diff && 2n*diff<=den;
}
const cost=(m,t,a,[u,v])=>v*(a-t)+u*(m-t);
for(let m=60932;m<=61041;m++){
 const caps=rows.map((row,k)=>{
    const [p,r,f]=row;
    let low=Infinity,high=-Infinity,minT=Infinity,maxT=-Infinity;
    for(let t=Math.floor((r-.5)*m/1000);t<=Math.ceil((r+.5)*m/1000);t++){
      const start=Math.floor(Math.max(1000*t/(p+.5),2000*t/(f+.5)-m));
      const end=Math.ceil(Math.min(1000*t/(p-.5),2000*t/(f-.5)-m));
      for(let a=start;a<=end;a++){
        if(!pass(m,t,a,row))continue;
        totals[k]++;
        const L=cost(m,t,a,lo),U=cost(m,t,a,hi);
        if(k===5){low=Math.min(low,L);high=Math.max(high,U);}
        else {low=Math.max(low===Infinity?-Infinity:low,L);high=Math.min(high===-Infinity?Infinity:high,U);}
        minT=Math.min(minT,t);maxT=Math.max(maxT,t);
      }
    }
    A(Number.isFinite(low)&&Number.isFinite(high));return {low,high,minT,maxT};
 });
 const h=caps.pop();
 A(caps.every(c=>h.minT>c.maxT));
 const x=h.low-Math.min(...caps.map(c=>c.low)),y=h.high-Math.min(...caps.map(c=>c.high));
 A(x>=0 && y<=0);eq[0]+=Number(x===0);eq[1]+=Number(y===0);
}
A.deepEqual(totals,D.totals);A(eq.every(x=>x>0));
for (const [example,threshold,sign] of [[D.lower,lo,0],[D.upper,hi,0],[D.fixed_m.possible,mid,111],[D.fixed_m.fails,mid,-171]]){
 const gaps=example.tp_fp.map(([t,b],j)=>{
   A(pass(example.m,t,t+b,rows[j]));return cost(example.m,t,t+b,threshold);
 });
 const h=gaps.pop();
 A.equal(Math.min(...gaps)-h,sign);
}
console.log('CL01 110 common supports, exact breakpoints and both signs verified',eq);
}

{
// Scan every candidate number of positive outputs. Recount compressed joint predictions.
const assert=require('node:assert/strict')
const s=require('./results.json').vote
const v=require('./results.json').loss.fixed_m.possible
assert.deepEqual(v.tp_fp,s.tp.map((a,i)=>[a,s.fp[i]]))
assert.equal(v.m,s.m)
const {m,N,tp,fp}=s
assert.equal(N,542081)
function range(n,counts,k) {
  let first=n+1, last=-1, count=0
  for(let y=0;y<=n;y++) {
    let yes=0, no=0
    for(const d of counts) {
      yes+=Math.min(y,d)
      no+=Math.max(d-y,0)
    }
    if(yes>=k*y&&no<=(n-y)*(k-1)) {
      first=Math.min(y,first)
      last=y
      count++
    }
  }
  assert.equal(count,last-first+1)
  return [first,last]
}
function expand(n,counts,ref) {
  let hist=new Array(7).fill(0)
  let sums=new Array(6).fill(0)
  let total=0
  for(const [mask,val] of Object.entries(ref)) {
    assert(/^[01]{6}$/.test(mask)&&Number.isSafeInteger(val)&&val>0)
    const bits=[...mask].map(Number)
    sums=sums.map((s,j)=>s+val*bits[j])
    hist[bits.reduce((a,b)=>a+b,0)]+=val
    total+=val
  }
  assert.equal(total,n)
  assert.deepEqual(sums,counts)
  return hist
}
const half=z=>z%2===0?String(z/2):String(z)+'/2'
const ge=(h,k)=>h.slice(k).reduce((a,b)=>a+b,0)
assert.equal(half(m-tp[5]+2*fp[5]),s.H_loss)
let signs=new Set()
for(const k of [3,4]) {
  const t=range(m,tp,k)
  const f=range(N-m,fp,k)
  for(const [i,w] of s.rules[k].entries()) {
    const p=expand(m,tp,w.positive), q=expand(N-m,fp,w.negative)
    assert.deepEqual([ge(p,k),ge(q,k)],[t[1-i],f[i]])
    assert.deepEqual([w.tp,w.fp,w.tie_positive,w.tie_negative],[ge(p,k),ge(q,k),p[3],q[3]])
    const cost=r=>m-ge(p,r)+2*ge(q,r)
    assert.equal(w.loss,half(cost(k)))
    assert.equal(w.loss3_minus_loss4,half(cost(3)-cost(4)))
    signs.add(Math.sign(cost(3)-cost(4)))
  }
  console.log('votes >=',k,'TP',...t,'FP',...f)
}
assert.equal(signs.size,3)
}

{
// Reconstruct the complete integer table for every possible six-way count.
const assert=require('node:assert/strict')
const s=require('./results.json').overlap
const prior=require('./results.json').vote
const masks=Array.from({length:64},(_,i)=>i)
const bit=i=>i.toString(2).padStart(6,'0')
const weight=i=>bit(i).split('1').length-1
const byDegree=[...masks].sort((a,b)=>weight(b)-weight(a))
function table(obj){
  const x=masks.map(i=>obj[bit(i)]??0)
  assert(x.every(v=>Number.isSafeInteger(v)&&v>=0))
  return x
}
function joint(x,subset){return masks.reduce((v,j)=>v+((j&subset)===subset?x[j]:0),0)}
const even=table(s.examples.even.positive), odd=table(s.examples.odd.positive), neg=table(s.negative)
for(let j=0;j<63;j++)assert.equal(joint(even,j),joint(odd,j))
assert.equal(joint(even,0),60945)
assert.equal(joint(neg,0),542081-60945)
for (let i=0;i<6;i++){
  assert.equal(joint(odd,1<<(5-i)),prior.tp[i])
  assert.equal(joint(neg,1<<(5-i)),prior.fp[i])
}
function solutions(x) {
  const incl=masks.map(k=>joint(x,k))
  const limit=Math.min(...masks.filter(k=>weight(k)===5).map(k=>incl[k]))
  const out=[]
  for(let u=0;u<=limit;u++) {
    const t=[]
    t[63]=u
    for(const i of byDegree.slice(1)) {
      let n=incl[i]
      for(let j=i+1;j<64;j++)if((i&j)===i)n-=t[j]
      if(n<0)break
      t[i]=n
    }
    if(t[0]!==undefined)out.push(t)
  }
  return out
}
assert.deepEqual(solutions(even),[odd,even])
assert.deepEqual(solutions(neg),[neg])
const vote=(z,k)=>masks.reduce((v,j)=>v+(weight(j)>=k?z[j]:0),0)
for(const [i,w] of [even,odd].entries()){
  const doubledLoss=60945-vote(w,4)+2*vote(neg,4)
  assert.equal(doubledLoss-39083,[-5,5][i])
  assert.equal(vote(w,4),[21867,21857][i])
}
assert.equal(vote(even,3)-vote(odd,3),-10)
console.log('six-way counts 21851 or 21852 and 0; four-vote loss minus H = -5/2 or +5/2')
}
