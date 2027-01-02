// The nineteen claims as rules for any table of whole numbers. The original checks fix their numbers inside the program. RangeError is a rejection.
function need(ok){if(!ok)throw new RangeError('invalid');}
const whole=(x,hi=1e6,lo=0)=>{need(Number.isInteger(x)&&x>=lo&&x<=hi);return x+0;};
const row=(v,n)=>{need(Array.isArray(v)&&v.length===n);return v;};
const many=(v,lo,hi,f=x=>whole(x))=>{need(Array.isArray(v)&&v.length>=lo&&v.length<=hi);return Array.from(v,x=>f(x));};
const limits=(hi,lo=0)=>x=>whole(x,hi,lo);
const sum=(v,f=x=>x)=>v.reduce((s,x,i)=>s+f(x,i),0);
const gcd=(a,b)=>{a=a<0?-a:a;while(b){[a,b]=[b,a%b];}return a;};
const frac=(a,b)=>{const g=gcd(a,b);return b/g==1?String(a/g):`${a/g}/${b/g}`;};
const seq=(a,b)=>Array.from({length:Math.max(0,b-a)},(_,i)=>a+i);
// top/bottom prints as so many thousandths. Both half units are allowed. All products stay below 2**53.
const rounded=(a,b,p)=>(2*p-1)*b<=2000*a&&2000*a<=(2*p+1)*b;
const square=(a,b,p)=>{const v=4000000n*BigInt(a),w=BigInt(b),lo=BigInt(Math.max(0,2*p-1)),hi=BigInt(2*p+1);return lo*lo*w<=v&&v<=hi*hi*w;};

// author order
export function cells(n,mean,sd,minus){
  whole(n,30000,1);whole(mean,1000);whole(sd,1000);whole(minus,1);need(n>minus);const out=[];
  for(let i=Math.max(0,Math.ceil((2*mean-1)*n/2000)-1);i<=n&&2000*i<=(2*mean+1)*n;i++)if(rounded(i,n,mean)&&square(i*(n-i),n*(n-minus),sd))out.push(i);
  return out;
}
const SHARE=[20160,6720,1680,336,56,8,1];                 // 8!/(size+1)!
export function ordered(v){const x=many(v,1,7),n=sum(x);need(n>0);return frac(sum(x,(k,i)=>k*SHARE[i]),40320*n);}
export function tables(n,means,sds,mean,sd){
  whole(n,30000,2);whole(mean,7000);whole(sd,3000);const m=many(means,2,7,limits(1000)),d=many(sds,2,7,limits(1000));need(m.length===d.length);
  const choices=[0,1].map(minus=>m.map((x,i)=>cells(n,x,d[i],minus)));for(const c of choices)need(c.slice(1).reduce((s,x)=>s*x.length,1)<=50000);
  const counts=[0,0];let low=Infinity,high=-Infinity;
  choices.forEach((c,minus)=>{
    const head=new Set(c[0]);
    (function add(i,left,s,squares,q){
      if(i<c.length){for(const k of c[i])add(i+1,left-k,s+k*(i+1),squares+k*(i+1)**2,q+k*SHARE[i]);return;}
      if(!head.has(left))return;s+=left;squares+=left;q+=left*SHARE[0];
      if(rounded(s,n,mean)&&square(squares*n-s*s,n*(n-minus),sd)){counts[minus]++;low=Math.min(low,q);high=Math.max(high,q);}
    })(1,n,0,0,0);
  });
  return [counts,...[low,high].map(q=>Number.isFinite(q)?frac(q,40320*n):null)];
}
function partition(p,a,c,r){
  p=many(p,1,8,limits(1000,1));a=many(a,1,8,limits(1000,-1000));c=many(c,1,8,limits(1000,-1000));whole(r,1000,-1000);need(p.length===a.length&&a.length===c.length&&2*Math.abs(sum(p)-1000)<=p.length);return [p,a,c];
}
export function residual(p,a,c,r){[p,a,c]=partition(p,a,c,r);const b=(x,y)=>sum(p,(k,i)=>(1000-k)*x[i]*y[i]),va=1e9-b(a,a),vc=1e9-b(c,c);need(va>0&&vc>0);return (r*1e6-b(a,c))/Math.sqrt(va*vc);}
// Every printed number may be off by half a unit. Bounds in units of 1/8,000,000,000.
export function interval(p,a,c,r){
  [p,a,c]=partition(p,a,c,r);const unit=8e9,s=[-1,1];
  const b=(x,y)=>{const z=p.map((k,i)=>s.flatMap(t=>s.flatMap(u=>s.map(v=>(2000-2*k-t)*(2*x[i]+u)*(2*y[i]+v)))));return [sum(z,x=>Math.min(...x)),sum(z,x=>Math.max(...x))];};
  const cross=b(a,c),aa=b(a,a),cc=b(c,c),rest=[(2*r-1)*4e6-cross[1],(2*r+1)*4e6-cross[0]],va=[unit-aa[1],unit-aa[0]],vc=[unit-cc[1],unit-cc[0]];need(va[0]>0&&vc[0]>0);
  const small=Math.sqrt(va[0]*vc[0]),large=Math.sqrt(va[1]*vc[1]),ends=[rest[0]/(rest[0]<0?small:large),rest[1]/(rest[1]>0?small:large)];
  return {cross,rest,va,vc,ends,outward:[Math.floor(ends[0]*1000),Math.ceil(ends[1]*1000)]};
}
export function rows(n,a,c,high,low,d){
  for(const x of [n,a,c,d])whole(x);high=many(high,1,5);low=many(low,1,5);need(high.length===low.length);
  const fill=(people,more,tail)=>{const second=more-sum(tail,(k,i)=>k*(i+2)),out=[people-second-sum(tail),second,...tail];need(out.every(x=>x>=0));return out;};
  return [fill(a,d,high),fill(n-a,c-n-d,low)];
}
function fields(t){
  t=many(t,1,8,f=>row(f,2).map(r=>many(r,1,7)));const k=t[0][0].length;need(t.flat().every(r=>r.length===k));
  const out=t.map(([a,b])=>{const z=a.map((x,i)=>x+b[i]);return {z,m:sum(z),u:sum(a),v:sum(z,(x,i)=>x*(i+1)),ss:sum(z,(x,i)=>x*(i+1)**2),sa:sum(a,(x,i)=>x*(i+1))};});
  need(out.every(x=>x.m>0)&&sum(out,x=>x.m)<=1e6);return out;
}
const corr=(top,a,b)=>a===0||b===0?null:top/Math.sqrt(a*b);
export function within(t){
  const per=fields(t).map(({m,u,v,ss,sa})=>[u*(m-u),m*ss-v*v,m*sa-u*v,m]);
  // Whole parts and remainders are added apart, so that opposite fields cancel.
  const scatter=[0,1,2].map(i=>sum(per,x=>Math.trunc(x[i]/x[3]))+sum(per,x=>x[i]%x[3]/x[3]));
  return {within:per.map(([a,c,z])=>corr(z,a,c)),pooled:corr(scatter[2],scatter[0],scatter[1]),scatter};
}
export function margins(t){
  const f=fields(t),[n,a,s,ss,sa]=['m','u','v','ss','sa'].map(k=>sum(f,x=>x[k])),va=a*(n-a),vs=n*ss-s*s,own=x=>x.m*(n-x.m);
  return {n,sizes:f[0].z.map((_,i)=>sum(f,x=>x.z[i])),first:a,total:s,both:corr(n*sa-a*s,va,vs),fields:f.map(x=>[x.m/n,corr(n*x.u-a*x.m,va,own(x)),corr(n*x.v-s*x.m,vs,own(x))]),
    pairs:f.flatMap((x,i)=>f.slice(0,i).map(y=>corr(-x.m*y.m,own(x),own(y))))};
}

// requests to cite
const four=(s,ns,i,ni)=>{whole(s);whole(ns,1e6,1);whole(i);whole(ni,1e6,1);need(s<=ns&&i<=ni);};
const difference=(s,ns,i,ni)=>s*ni-i*ns;
export function contrast(s,ns,i,ni){four(s,ns,i,ni);return difference(s,ns,i,ni);}
export function shares(s,ns,i,ni,n){four(s,ns,i,ni);whole(n,2e6,1);need(n>=ns&&n>=ni);const d=difference(s,ns,i,ni);return [d,`${s}/${ns}`,`${i}/${ni}`,`${s-i}/${n}`,100*d/(ns*ni)];}
// The smallest contrast after exactly k changes of records of the second group. q records move and must include x of the i, z turn from yes to no, the others from no to yes.
function worst(s,ns,i,ni,k,rule){
  const from=k-ni+i;
  if(rule==='kept'){const x=Math.max(1,from);return x>Math.min(k,i)||k>=ni?null:difference(s+x,ns+k,i-x,ni-k);}
  const least=Math.max(rule==='one'?1:0,from);let best=null;if(least>Math.min(k,i))return best;
  for(let q=0;q<=k&&q<ni;q++){const x=Math.min(q,least),z=least-x,d=difference(s,ns+q,i-x-z+k-q-z,ni-q);if(best===null||d<best)best=d;}
  return best;
}
const known=r=>need(['any','one','kept'].includes(r));
export function floor(s,ns,i,ni,k,rule){four(s,ns,i,ni);whole(k,30);known(rule);return worst(s,ns,i,ni,k,rule);}
export function turning(s,ns,i,ni,rule){four(s,ns,i,ni);known(rule);for(let k=0;k<=30;k++){const w=worst(s,ns,i,ni,k,rule);if(w!==null&&w<0)return k;}return null;}
export function move(s,ns,i,ni,m){four(s,ns,i,ni);whole(m);need(m<=ni-i&&m<ni);return [`${s}/${ns+m}`,`${i}/${ni-m}`,difference(s,ns+m,i,ni-m)];}
export function least(s,ns,i,ni){four(s,ns,i,ni);if(s+i===0)return null;const m=Math.max(0,Math.floor(difference(s,ns,i,ni)/(s+i))+1);return m<=ni-i&&m<ni?m:null;}

// prestige
const gap=x=>whole(x,4,-4);
export function without(g){g=many(g,2,100,gap);const s=sum(g),rest=g.map(x=>s-x);return {mean:frac(s,g.length),without:rest.map(x=>frac(x,g.length-1)),signs:[rest.filter(x=>x<0).length,rest.filter(x=>x===0).length,rest.filter(x=>x>0).length]};}
export function compare(pairs,flags){
  const g=many(pairs,2,50,p=>{const [a,b]=row(p,2).map(x=>whole(x,5,1));return a-b;});row(flags,g.length);need(flags.every(f=>typeof f==='boolean')&&2*flags.filter(Boolean).length===g.length);
  return frac(sum(g,(x,i)=>flags[i]?x:-x),g.length/2);
}
export function splits(g){
  g=many(g,2,50,gap);need(g.length%2===0);const n=g.length/2,ways=Array.from({length:n+1},()=>new Map());ways[0].set(0,1);
  for(const v of g)for(let k=n;k>0;k--)for(const [s,c] of ways[k-1])ways[k].set(s+v,(ways[k].get(s+v)??0)+c);
  const last=[...ways[n]].sort((a,b)=>a[0]-b[0]),all=sum(g);return {values:last.map(([s,c])=>[frac(2*s-all,n),c]),all:sum(last,x=>x[1])};
}

// editors and reviewers
const halfUp=(a,b)=>Math.floor((2*a+b)/(2*b));
export function units(have,writers,total,sizes){
  for(const x of [have,writers,total])whole(x);sizes=many(sizes,1,9);const papers=sum(sizes),reports=sum(sizes,(k,i)=>k*(i+1));need(papers>0&&total>0&&have<=reports&&writers<=total);
  return [`${have}/${reports}`,`${writers}/${total}`,halfUp(1000*sizes[0],papers)/10];
}
export function kept(a,b,c){whole(a,1e6,1);whole(b);whole(c);need(c<=a);return [`${a+b-c}/${a+b}`,`${a-c}/${a}`,halfUp(1e4*(a+b-c),a+b)/100,halfUp(1e4*(a-c),a)/100];}
export function fewest(sizes,left){
  sizes=many(sizes,1,9,limits(1e5));whole(left);need(left<=sum(sizes,(k,i)=>k*(i+1)));let papers=0;
  for(let i=sizes.length;i>0&&left>0;i--){const take=Math.min(sizes[i-1],Math.ceil(left/i));papers+=take;left-=take*i;}
  return papers;
}
export function most(r){return sum(many(r,1,20,x=>Math.min(...row(x,2).map(y=>whole(y)))));}
// Rows of article type, last decision, reports, reports with comments and the number of such papers.
function groups(g){
  g=many(g,1,60,x=>{const [t,d,n,r,m]=row(x,5);whole(t,2);whole(d,3);whole(n,5,1);whole(r,n);whole(m,1000,1);need(d<3||n===2&&r===2);return x;});need(new Set(g.map(x=>x.slice(0,4).join())).size===g.length);return g;
}
export function features(g){
  const v=Array(26).fill(0);let some=0;
  for(const [t,d,n,r,m] of groups(g)){if(r>0)some+=m;v[n-1]+=m;for(const at of [5+3*t,14+3*d])[1,n,r].forEach((x,i)=>{v[at+i]+=m*x;});}
  return {with:some,vector:v};
}
function seats(both,start,count,extras){
  const first=[...seq(0,both),...seq(start,start+count)],more=seq(0,20).flatMap(k=>extras.flatMap((z,i)=>z>k?[start+i]:[]));need(more.length<=first.length);return first.flatMap((x,i)=>i<more.length?[x,more[i]]:[x]);
}
export function roster(both,start,count,extras){for(const x of [both,start,count])whole(x,1000);extras=many(extras,0,200,limits(20));need(start>=both&&extras.length<=count);return seats(both,start,count,extras);}
const code=(a,b)=>a*2000+b;
function turn(who,what,used){
  const n=who.length;
  for(let s=0;s<n;s++){const z=new Set();let i=0;for(;i<n;i++){const k=code(who[(i+s)%n],what[i]);if(z.has(k)||used.has(k))break;z.add(k);}if(i===n)return s;}
  return null;
}
export function rotate(who,what,used){const f=limits(1000);who=many(who,1,400,f);what=many(what,1,400,f);used=many(used,0,1000,x=>code(...row(x,2).map(f)));need(who.length===what.length);return turn(who,what,new Set(used));}
export function arrange(g){
  g=groups(g);const lists=[[],[]];let paper=0;for(const [,,n,r,m] of g)for(let i=0;i<m;i++,paper++)for(let q=0;q<n;q++)lists[q<r?0:1].push(paper);
  need(lists[0].length===176&&lists[1].length===182);const many_=(n,x)=>Array(n).fill(x),a=seats(29,29,107,[8,...many_(13,2),...many_(6,1)]),b=seats(29,136,97,[...many_(4,3),...many_(22,2)]);
  // Up to 358 papers. The pair code leaves room for them.
  const s=turn(a,lists[0],new Set());if(s===null)return null;const t=turn(b,lists[1],new Set(lists[0].map((x,i)=>code(a[(i+s)%176],x))));return t===null?null:{with:sum(g,x=>x[3]>0?x[4]:0),shifts:[s,t]};
}

// agreement of reviews
export function sample(r,printed){r=many(r,1,50,x=>{const [n,m]=row(x,2);whole(n);whole(m,n);return x;});whole(printed,1e8);const n=sum(r,x=>x[0]);return [n,printed,printed-n,sum(r,x=>x[1])];}
export function higher(r){r=many(r,1,50,x=>row(x,2).map(limits(1e6,-1e6)));return [0,1].map(i=>`${r.filter(x=>x[i]>0).length}/${r.length}`);}
const agree=(a,b,c,d)=>{const n=a+b+c+d,by=(a+b)*(a+c)+(c+d)*(b+d);return by===n*n?null:frac(n*(a+d)-by,n*n-by);};
const two=t=>row(t,2).flatMap(r=>row(r,2).map(x=>whole(x)));
export function kappa(t){return agree(...two(t));}
export function filled(t,m){const [a,b,c,d]=two(t);whole(m,20);return [agree(a,b,c,d),...seq(0,m+1).map(j=>agree(a,b,c+j,d+m-j))];}
export function grades(p){
  p=many(p,0,100,x=>row(x,2).map(limits(9,1)));const n=p.length,x=Array(10).fill(0),y=Array(10).fill(0);for(const [a,b] of p){x[a]++;y[b]++;}
  const by=sum(x,(k,i)=>k*y[i]);return by===n*n?null:(n*p.filter(([a,b])=>a===b).length-by)/(n*n-by);
}

// ranks of citations
function tally(c){c=many(c,1,2000,x=>{const [v,k]=row(x,2);whole(v,1e9);whole(k,1e4,1);return [v+0,k];});need(new Set(c.map(x=>x[0])).size===c.length&&sum(c,x=>x[1])<=1e4);return c.sort((a,b)=>a[0]-b[0]);}
export function scores(c,mode){
  c=tally(c);need(['mid','min','max','dense'].includes(mode));const n=sum(c,x=>x[1]);let at=0;const v=c.map(([,k],i)=>{const s={mid:2*at+k+1,min:at+1,max:at+k,dense:i+1}[mode];at+=k;return s;}),total=sum(c,([,k],i)=>k*v[i]);return c.map(([x],i)=>[x,n*v[i]-total]);
}
// Twice the distance of each average rank from the middle rank, and the sum of squares.
function middle(c){const n=sum(c,x=>x[1]),u=new Map();let at=0,a=0;for(const [x,k] of c){const z=2*at+k-n;u.set(x,z);a+=k*z*z;at+=k;}return [u,a];}
// -1 below, 0 inside and 1 above the numbers that print as p thousandths.
function status(d,a,b,p){const [D,A,B,P]=[d,a,b,p].map(BigInt),z=4000000n*D*D,v=A*B;return d<=0||z<(2n*P-1n)**2n*v?-1:Number(z>=(2n*P+1n)**2n*v);}
function linked(pairs,x,y,p){const [u,a]=middle(x),[v,b]=middle(y);if(a===0||b===0)return null;const d=sum(pairs,([i,j,m])=>m*u.get(i)*v.get(j));return [d,status(d,a,b,p),d/Math.sqrt(a*b)];}
const counted=v=>{const m=new Map();for(const [x,k] of v)m.set(x,(m.get(x)??0)+k);return [...m].sort((a,b)=>a[0]-b[0]);};
function joined(c){c=many(c,1,2000,x=>{const [i,j,m]=row(x,3);whole(j,1e9);whole(i,j);whole(m,1e4,1);return [i+0,j+0,m];});need(sum(c,x=>x[2])<=1e4);return [c,counted(c.map(x=>[x[0],x[2]])),counted(c.map(x=>[x[1],x[2]]))];}
const part=p=>whole(p,1000,1);
export function fixed(c,p){part(p);return linked(...joined(c),p);}
export function extremes(x,y,p){
  x=tally(x);y=tally(y);part(p);need(sum(x,z=>z[1])===sum(y,z=>z[1]));
  // Final counts from low to high take the smallest past counts, or the largest that are not above them. The second way is a stack.
  const pairs=high=>{const out=[],pile=[];let at=0;for(let [j,n] of y){while(at<x.length&&x[at][0]<=j)pile.push([...x[at++]]);while(n){need(pile.length);const top=high?pile[0]:pile.at(-1),m=Math.min(n,top[1]);out.push([top[0],j,m]);n-=m;top[1]-=m;if(!top[1])high?pile.shift():pile.pop();}}return out;};
  const low=linked(pairs(false),x,y,p),high=linked(pairs(true),x,y,p);return low===null?null:{low,high,open:low[1]<=0&&high[1]>=0};
}
export function witness(c,x,y,p){const [z,a,b]=joined(c);x=tally(x);y=tally(y);part(p);const same=(s,t)=>s.length===t.length&&s.every((v,i)=>v[0]===t[i][0]&&v[1]===t[i][1]);need(same(a,x)&&same(b,y));return linked(z,x,y,p);}

// sentences and votes
const score=r=>row(r,4).map(limits(1000,1));
function fits(n,m,t,b,[p,r,f,w]){
  if(!(t>0&&t<=m&&m<n&&b>=0&&b<=n-m))return false;const x=m+t+b,y=2*n-x;if(!(rounded(t,t+b,p)&&rounded(t,m,r)&&rounded(2*t,x,f)))return false;
  const [N,M,T,V,X,Y,W]=[n,m,t,n-m-b,x,y,w].map(BigInt),top=4000n*(M*T*Y+(N-M)*V*X),all=N*X*Y;return (2n*W-1n)*all<=top&&top<=(2n*W+1n)*all;
}
export function matches(n,m,t,b,r){whole(n,6e5,2);for(const x of [m,t,b])whole(x,1e6,-1e6);return fits(n,m,t,b,score(r));}
function found(n,m,r){
  const out=[],[p,q]=r;
  for(let t=Math.max(1,Math.floor((2*q-1)*m/2000));t<=m&&2000*t<=(2*q+1)*m;t++){
    let lo=-1,hi=0,k=0;for(let b=Math.max(0,Math.floor(2000*t/(2*p+1))-t);b<=n-m&&(2*p-1)*(t+b)<=2000*t;b++)if(fits(n,m,t,b,r)){if(lo<0)lo=b;hi=b;k++;}
    if(k)out.push([t,lo,hi,k]);
  }
  return out;
}
const people=(n,m)=>{whole(n,6e5,2);whole(m,6e5,1);need(m<n);};
export function band(n,m,r){people(n,m);return found(n,m,score(r));}
export function points(n,m,r){
  people(n,m);const z=many(r,2,6,score).map(x=>found(n,m,x));if(!z.every(x=>x.length))return null;const last=z.at(-1),others=z.slice(0,-1);need(others.every(g=>last[0][0]>g.at(-1)[0]));
  // Quotients of whole numbers below 600,000. Different ones differ as doubles.
  const pick=(v,s)=>v.reduce((a,b)=>s*(b[0]/b[1]-a[0]/a[1])>0?b:a);
  const low=pick(last.map(([t,b])=>pick(others.map(g=>pick(g.map(([u,,r])=>[b-r,t-u]),-1)),1)),-1),high=pick(last.map(([t,,b])=>pick(others.map(g=>pick(g.map(([u,l])=>[b-l,t-u]),1)),1)),1);
  return [frac(...low),frac(...high),z.map(g=>sum(g,x=>x[3]))];
}
export function gaps(c,x){c=many(c,2,10,z=>row(z,2).map(y=>whole(y)));const [u,v]=row(x,2);whole(u,1e4);whole(v,1e4,1);const cost=c.map(([t,b])=>v*b-u*t);return cost.slice(0,-1).map(z=>frac(z-cost.at(-1),v));}
function ballot(n,c,k){whole(n,1e6,1);c=many(c,1,8);whole(k,c.length,1);need(c.every(x=>x<=n));return c;}
function reach(n,c,k){
  c=[...c].sort((a,b)=>b-a);const low=[0],high=[n];for(let s=k;s<=c.length;s++)low.push(Math.ceil((sum(c.slice(0,s))-(k-1)*n)/(s-k+1)));for(let j=0;j<k;j++)high.push(Math.floor(sum(c.slice(j))/(k-j)));return [Math.max(...low)+0,Math.min(...high)];
}
export function bounds(n,c,k){return reach(n,ballot(n,c,k),k);}
export function realize(n,c,k,y){
  c=ballot(n,c,k);whole(y);const [low,high]=reach(n,c,k);need(low<=y&&y<=high);const out={};
  // Every model takes the seats after those of the model before it, in a circle.
  for(const [size,votes] of [[y,c.map(x=>Math.min(x,y))],[n-y,c.map(x=>Math.max(x-y,0))]]){
    if(!size)continue;let at=0;const cuts=new Set([0,size]),arcs=votes.map(v=>{const s=at;at=(at+v)%size;cuts.add(at);return [s,v];}),z=[...cuts].sort((a,b)=>a-b);
    for(let i=1;i<z.length;i++){const w=arcs.map(([s,v])=>(z[i-1]-s+size)%size<v?'1':'0').join('');out[w]=(out[w]??0)+z[i]-z[i-1];}
  }
  return out;
}
const halves=x=>frac(x,2);
export function losses(n,m,tp,fp,k){whole(n,1e6,1);whole(m,1e6,1);need(m<n);tp=ballot(m,tp,k);fp=ballot(n-m,fp,k);need(tp.length===fp.length);const [a,b]=reach(m,tp,k),[c,d]=reach(n-m,fp,k);return [[b,c,halves(m-b+2*c)],[a,d,halves(m-a+2*d)]];}
// Counts by the number that the word stands for.
function votes(j,t){
  whole(j,6,1);need(t!==null&&typeof t==='object'&&!Array.isArray(t));const v=Array(2**j).fill(0);for(const [k,x] of Object.entries(t)){need(k.length===j&&/^[01]+$/.test(k)&&!k.endsWith('\n'));v[parseInt(k,2)]=whole(x);}return v;
}
const ones=i=>{let n=0;for(;i;i>>=1)n+=i&1;return n;};
const byVotes=(j,v)=>seq(0,j+1).map(r=>sum(v,(x,i)=>ones(i)===r?x:0));
const words=j=>seq(0,2**j).map(i=>j?i.toString(2).padStart(j,'0'):'');
function switch_(j,pos,neg,k){pos=votes(j,pos);neg=votes(j,neg);whole(k,j,1);return halves(2*byVotes(j,neg)[k-1]-byVotes(j,pos)[k-1]);}
export {switch_ as switch};
export function project(j,t,at){
  const v=votes(j,t);at=many(at,0,6,limits(j-1));need(new Set(at).size===at.length);const out=Array(2**at.length).fill(0);v.forEach((x,i)=>{out[at.reduce((s,a)=>2*s+(i>>(j-1-a)&1),0)]+=x;});return Object.fromEntries(words(at.length).map((w,i)=>[w,out[i]]));
}
const choose=(n,k)=>k===0?1:n<k?0:choose(n-1,k-1)*n/k;
export function inspect(j,t){
  const v=votes(j,t),hist=byVotes(j,v),S=seq(0,j+1).map(i=>sum(hist,(x,r)=>x*choose(r,i))),low=[0,1].map(odd=>Math.min(...v.filter((_,i)=>(j-ones(i))%2===odd)));return {hist,S,u_range:[S[j]-low[0],S[j]+low[1]]};
}
// Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
export function proper(j,a,b){a=votes(j,a);b=votes(j,b);const u=b.at(-1)-a.at(-1);return [a.every((x,i)=>b[i]-x===((j-ones(i))%2?-u:u)),u];}
export function decision(j,pos,neg,k,t,f){pos=votes(j,pos);neg=votes(j,neg);whole(k,j,1);whole(t);whole(f);need(t<=sum(pos)&&f<=sum(neg));const won=v=>sum(byVotes(j,v).slice(k));return halves(t-won(pos)+2*(won(neg)-f));}
