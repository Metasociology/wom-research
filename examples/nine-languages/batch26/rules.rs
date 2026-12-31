// Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
use std::collections::{BTreeMap,BTreeSet};
use std::cmp::Ordering;
const MILLION:i64=1000000;
fn int(v:&V,lo:i64,hi:i64)->Res<i64>{let d=range(v,lo as f64,hi as f64)?;need(d.fract()==0.)?;Ok(d as i64)}
fn sized(v:&V,a:usize,b:usize)->Res<&Vec<V>>{let l=v.list()?;need(l.len()>=a&&l.len()<=b)?;Ok(l)}
fn list(v:&V,a:usize,b:usize,lo:i64,hi:i64)->Res<Vec<i64>>{sized(v,a,b)?.iter().map(|x|int(x,lo,hi)).collect()}
fn table<const N:usize>(v:&V,a:usize,b:usize,lo:i64,hi:i64)->Res<Vec<[i64;N]>>{sized(v,a,b)?.iter().map(|r|{let x=list(r,N,N,lo,hi)?;Ok(std::array::from_fn(|i|x[i]))}).collect()}
fn gcd(a:i64,b:i64)->i64{if b==0{a.abs()}else{gcd(b,a%b)}}
fn frac(a:i64,b:i64)->String{let g=gcd(a,b);if g==b{format!("{}",a/g)}else{format!("{}/{}",a/g,b/g)}}
fn over(a:i64,b:i64)->String{format!("{a}/{b}")}
fn sum(v:&[i64])->i64{v.iter().sum()}
fn weighted(v:&[i64])->i64{v.iter().zip(1..).map(|(k,j)|k*j).sum()}
// a/b prints as p thousandths. Both half units are allowed.
fn rounded(a:i64,b:i64,p:i64)->bool{(2*p-1)*b<=2000*a&&2000*a<=(2*p+1)*b}
fn root(a:i64,b:i64,p:i64)->bool{let(v,b,lo,hi)=(4000000*a as i128,b as i128,(2*p-1).max(0)as i128,(2*p+1)as i128);lo*lo*b<=v&&v<=hi*hi*b}
fn reals(v:&[f64])->J{J::List(v.iter().map(|x|J::Real(*x)).collect())}

const SHARE:[i64;7]=[20160,6720,1680,336,56,8,1]; // 8!/(size+1)!
fn cells(n:i64,m:i64,s:i64,d:i64)->Vec<i64>{(0..=n).filter(|&i|rounded(i,n,m)&&root(i*(n-i),n*(n-d),s)).collect()}
struct Found{count:i64,low:i64,high:i64}
fn add(c:&[Vec<i64>],i:usize,[left,s,ss,q]:[i64;4],end:&dyn Fn(i64,i64)->bool,out:&mut Found){
 if i<c.len(){let w=i as i64+1;for k in &c[i]{add(c,i+1,[left-k,s+k*w,ss+k*w*w,q+k*SHARE[i]],end,out)}return}
 if c[0].binary_search(&left).is_ok()&&end(s+left,ss+left){let q=q+left*SHARE[0];out.count+=1;out.low=out.low.min(q);out.high=out.high.max(q)}
}
fn tables(p:&[V])->Res<J>{
 let n=int(&p[0],2,30000)?;let(m,s)=(list(&p[1],2,7,0,1000)?,list(&p[2],2,7,0,1000)?);need(m.len()==s.len())?;let(mean,sd)=(int(&p[3],0,7000)?,int(&p[4],0,3000)?);let mut counts=vec![];let mut f=Found{count:0,low:i64::MAX,high:-1};let mut all=vec![];
 for d in 0..2{let c:Vec<Vec<i64>>=m.iter().zip(&s).map(|(m,s)|cells(n,*m,*s,d)).collect();need(c[1..].iter().map(|x|x.len()as f64).product::<f64>()<=50000.)?;all.push(c)}
 for(d,c)in all.iter().enumerate(){f.count=0;add(c,1,[n,0,0,0],&|s,ss|rounded(s,n,mean)&&root(ss*n-s*s,n*(n-d as i64),sd),&mut f);counts.push(f.count)}
 let ends=if f.high<0{[None,None]}else{[Some(frac(f.low,40320*n)),Some(frac(f.high,40320*n))]};let[a,b]=ends;Ok(arr![counts,a,b])
}
fn sizes(op:&str,p:&[V])->Res<J>{match(op,p){
 ("cells",[n,m,s,d])=>{let(n,d)=(int(n,1,30000)?,d.bit()?);need(n>d)?;Ok(cells(n,int(m,0,1000)?,int(s,0,1000)?,d).into())}
 ("ordered",[x])=>{let x=list(x,1,7,0,MILLION)?;need(sum(&x)>0)?;Ok(frac(x.iter().zip(SHARE).map(|(k,s)|k*s).sum(),40320*sum(&x)).into())}
 ("tables",[_,_,_,_,_])=>tables(p),_=>Err(Reject)}}

struct Parts{p:Vec<i64>,a:Vec<i64>,c:Vec<i64>,r:i64}
impl Parts{
 fn read(v:&[V])->Res<Parts>{let z=Parts{p:list(&v[0],1,8,1,1000)?,a:list(&v[1],1,8,-1000,1000)?,c:list(&v[2],1,8,-1000,1000)?,r:int(&v[3],-1000,1000)?};need(z.p.len()==z.a.len()&&z.p.len()==z.c.len()&&2*(sum(&z.p)-1000).abs()<=z.p.len()as i64)?;Ok(z)}
 fn across(&self,x:&[i64],y:&[i64])->i64{(0..x.len()).map(|i|(1000-self.p[i])*x[i]*y[i]).sum()}
 // The least and the most when every printed number may be off by half a unit, in units of 1/8,000,000,000.
 fn band(&self,x:&[i64],y:&[i64])->[i64;2]{
  let s=[-1,1];let mut out=[0,0];
  for i in 0..x.len(){let mut z=vec![];for a in s{for b in s{for c in s{z.push((2000-2*self.p[i]+a)*(2*x[i]+b)*(2*y[i]+c))}}}out[0]+=z.iter().min().unwrap();out[1]+=z.iter().max().unwrap()}
  out
 }
}
fn pooled(op:&str,v:&[V])->Res<J>{
 need(v.len()==4)?;let z=Parts::read(v)?;
 match op{
  "residual"=>{let(a,c)=(1000000000-z.across(&z.a,&z.a),1000000000-z.across(&z.c,&z.c));need(a>0&&c>0)?;Ok(((z.r*MILLION-z.across(&z.a,&z.c))as f64/(a as f64*c as f64).sqrt()).into())}
  "interval"=>{
   let unit=8000000000;let(x,a,c)=(z.band(&z.a,&z.c),z.band(&z.a,&z.a),z.band(&z.c,&z.c));let(rest,va,vc)=([(2*z.r-1)*4000000-x[1],(2*z.r+1)*4000000-x[0]],[unit-a[1],unit-a[0]],[unit-c[1],unit-c[0]]);need(va[0]>0&&vc[0]>0)?;
   let size=|i:usize|(va[i]as f64*vc[i]as f64).sqrt();let ends=[rest[0]as f64/size(usize::from(rest[0]>=0)),rest[1]as f64/size(usize::from(rest[1]<=0))];
   Ok(obj!{"cross":x.to_vec(),"rest":rest.to_vec(),"va":va.to_vec(),"vc":vc.to_vec(),"ends":ends.to_vec(),"outward":vec![(ends[0]*1000.).floor()as i64,(ends[1]*1000.).ceil()as i64]})
  }
  _=>Err(Reject)
 }
}
fn fill(people:i64,more:i64,tail:&[i64])->Res<Vec<i64>>{let second=more-tail.iter().zip(2..).map(|(k,j)|k*j).sum::<i64>();let mut r=vec![people-second-sum(tail),second];r.extend(tail);need(r.iter().all(|x|*x>=0))?;Ok(r)}
struct Field{z:Vec<i64>,m:i64,u:i64,v:i64,ss:i64,sa:i64}
fn fields(v:&V)->Res<Vec<Field>>{
 let f=sized(v,1,8)?.iter().map(|f|{let f=f.arity(2)?;let(a,b)=(list(&f[0],1,7,0,MILLION)?,list(&f[1],1,7,0,MILLION)?);need(a.len()==b.len())?;let z:Vec<i64>=a.iter().zip(&b).map(|(x,y)|x+y).collect();need(sum(&z)>0)?;
  Ok(Field{m:sum(&z),u:sum(&a),v:weighted(&z),ss:z.iter().zip(1..).map(|(k,j)|k*j*j).sum(),sa:weighted(&a),z})}).collect::<Res<Vec<_>>>()?;
 need(f.iter().all(|x|x.z.len()==f[0].z.len())&&f.iter().map(|x|x.m).sum::<i64>()<=MILLION)?;Ok(f)
}
fn corr(top:f64,a:f64,b:f64)->Option<f64>{if a==0.||b==0.{None}else{Some(top/(a*b).sqrt())}}
fn corr_(top:i64,a:i64,b:i64)->Option<f64>{corr(top as f64,a as f64,b as f64)}
fn worlds(op:&str,p:&[V])->Res<J>{match(op,p){
 ("rows",[n,a,c,hi,lo,d])=>{let(n,a,c,d)=(whole(n)?,whole(a)?,whole(c)?,whole(d)?);let(hi,lo)=(list(hi,1,5,0,MILLION)?,list(lo,1,5,0,MILLION)?);need(hi.len()==lo.len())?;Ok(arr![fill(a,d,&hi)?,fill(n-a,c-n-d,&lo)?])}
 ("within",[t])=>{
  let q:Vec<[i64;4]>=fields(t)?.iter().map(|f|[f.u*(f.m-f.u),f.m*f.ss-f.v*f.v,f.m*f.sa-f.u*f.v,f.m]).collect();
  let s:Vec<f64>=(0..3).map(|i|q.iter().map(|x|x[i]/x[3]).sum::<i64>()as f64+total(&q.iter().map(|x|(x[i]%x[3])as f64/x[3]as f64).collect::<Vec<_>>())).collect();
  Ok(obj!{"within":q.iter().map(|x|corr_(x[2],x[0],x[1])).collect::<Vec<_>>(),"pooled":corr(s[2],s[0],s[1]),"scatter":reals(&s)})
 }
 ("margins",[t])=>{
  let f=fields(t)?;let all=|g:fn(&Field)->i64|f.iter().map(g).sum::<i64>();let(n,a,s)=(all(|x|x.m),all(|x|x.u),all(|x|x.v));let(va,vs)=(a*(n-a),n*all(|x|x.ss)-s*s);let own=|x:&Field|x.m*(n-x.m);
  Ok(obj!{"n":n,"sizes":(0..f[0].z.len()).map(|i|f.iter().map(|x|x.z[i]).sum()).collect::<Vec<i64>>(),"first":a,"total":s,"both":corr_(n*all(|x|x.sa)-a*s,va,vs),
   "fields":f.iter().map(|x|arr![x.m as f64/n as f64,corr_(n*x.u-a*x.m,va,own(x)),corr_(n*x.v-s*x.m,vs,own(x))]).collect::<Vec<_>>(),"pairs":f.iter().enumerate().flat_map(|(i,x)|f[..i].iter().map(move|y|corr_(-x.m*y.m,own(x),own(y)))).collect::<Vec<_>>()})
 }
 _=>Err(Reject)}}

// A first group with s yes among ns and a second one with i yes among ni.
#[derive(Clone,Copy)] struct Two{s:i64,ns:i64,i:i64,ni:i64}
impl Two{
 fn read(s:&V,ns:&V,i:&V,ni:&V)->Res<Two>{let t=Two{s:whole(s)?,ns:int(ns,1,MILLION)?,i:whole(i)?,ni:int(ni,1,MILLION)?};need(t.s<=t.ns&&t.i<=t.ni)?;Ok(t)}
 fn gap(self)->i64{self.s*self.ni-self.i*self.ns}
 // The smallest contrast after exactly k changes of records of the second group, or none.
 fn worst(self,k:i64,rule:&str)->Option<i64>{
  let Two{s,ns,i,ni}=self;let from=k-(ni-i);let least=from.max(if rule=="any"{0}else{1});if least>k||least>i{return None}
  if rule=="kept"{return if k>=ni{None}else{Some(Two{s:s+least,ns:ns+k,i:i-least,ni:ni-k}.gap())}}
  // x of the q records that move and z of the others are a yes before the change.
  (0..=k.min(ni-1)).map(|q|{let x=q.min(least);let z=least-x;Two{s,ns:ns+q,i:i-x-z+(k-q-z),ni:ni-q}.gap()}).min()
 }
}
fn rule(v:&V)->Res<&str>{let s=v.text()?;need(["any","one","kept"].contains(&s))?;Ok(s)}
fn requests(op:&str,p:&[V])->Res<J>{
 need(p.len()>=4)?;let t=Two::read(&p[0],&p[1],&p[2],&p[3])?;let Two{s,ns,i,ni}=t;
 match(op,&p[4..]){
  ("contrast",[])=>Ok(t.gap().into()),
  ("shares",[n])=>{let n=int(n,1,2*MILLION)?;need(n>=ns&&n>=ni)?;Ok(arr![t.gap(),over(s,ns),over(i,ni),over(s-i,n),100.*t.gap()as f64/(ns*ni)as f64])}
  ("floor",[k,r])=>Ok(t.worst(int(k,0,30)?,rule(r)?).into()),
  ("turning",[r])=>{let r=rule(r)?;Ok((0i64..=30).find(|k|t.worst(*k,r).is_some_and(|w|w<0)).into())}
  ("move",[m])=>{let m=whole(m)?;need(m<=ni-i&&m<ni)?;Ok(arr![over(s,ns+m),over(i,ni-m),Two{s,ns:ns+m,i,ni:ni-m}.gap()])}
  ("least",[])=>{if s+i==0{return Ok(J::Null)}let m=(t.gap().div_euclid(s+i)+1).max(0);Ok((if m<=ni-i&&m<ni{Some(m)}else{None}).into())}
  _=>Err(Reject)
 }
}

fn prestige(op:&str,p:&[V])->Res<J>{match(op,p){
 ("without",[g])=>{let g=list(g,2,100,-4,4)?;let s=sum(&g);let n=g.len()as i64;let mut signs=vec![0i64;3];for x in &g{signs[((s-x).signum()+1)as usize]+=1}Ok(obj!{"mean":frac(s,n),"without":g.iter().map(|x|frac(s-x,n-1)).collect::<Vec<_>>(),"signs":signs})}
 ("compare",[g,f])=>{let g=table::<2>(g,2,50,1,5)?;let f=f.arity(g.len())?.iter().map(|x|x.flag()).collect::<Res<Vec<_>>>()?;let yes=f.iter().filter(|x|**x).count();need(2*yes==g.len())?;Ok(frac(g.iter().zip(f).map(|([a,b],y)|if y{a-b}else{b-a}).sum(),yes as i64).into())}
 ("splits",[g])=>{
  let g=list(g,2,50,-4,4)?;need(g.len()%2==0)?;let n=g.len()/2;let mut ways=vec![BTreeMap::<i64,i64>::new();n+1];ways[0].insert(0,1);
  for v in &g{for k in(1..=n).rev(){let before=ways[k-1].clone();for(s,c)in before{*ways[k].entry(s+v).or_default()+=c}}}
  Ok(obj!{"values":ways[n].iter().map(|(s,c)|arr![frac(2*s-sum(&g),n as i64),*c]).collect::<Vec<_>>(),"all":ways[n].values().sum::<i64>()})
 }
 _=>Err(Reject)}}

fn half_up(a:i64,b:i64)->i64{(2*a+b).div_euclid(2*b)}
fn groups(v:&V)->Res<Vec<[i64;5]>>{let g=table::<5>(v,1,60,0,1000)?;need(g.iter().all(|&[t,d,n,r,m]|t<=2&&d<=3&&n>=1&&n<=5&&r<=n&&m>=1&&(d<3||n==2&&r==2)))?;distinct(&g.iter().map(|x|x[..4].to_vec()).collect::<Vec<_>>())?;Ok(g)}
fn seats(both:i64,start:i64,count:i64,extras:&[i64])->Res<Vec<i64>>{
 let more:Vec<i64>=(0..20).flat_map(|k|extras.iter().zip(start..).filter(move|(z,_)|**z>k).map(|(_,x)|x)).collect();let first:Vec<i64>=(0..both).chain(start..start+count).collect();need(more.len()<=first.len())?;
 Ok(first.iter().enumerate().flat_map(|(i,x)|std::iter::once(*x).chain(more.get(i).copied())).collect())
}
// The least turn of the seats that gives nobody the same paper twice and no pair in use.
fn turn(who:&[i64],what:&[i64],used:&BTreeSet<(i64,i64)>)->Option<usize>{let n=who.len();(0..n).find(|s|{let mut z=BTreeSet::new();(0..n).all(|i|{let pair=(who[(i+s)%n],what[i]);!used.contains(&pair)&&z.insert(pair)})})}
fn some(g:&[[i64;5]])->i64{g.iter().filter(|x|x[3]>0).map(|x|x[4]).sum()}
fn editors(op:&str,p:&[V])->Res<J>{match(op,p){
 ("units",[a,b,c,x])=>{let(a,b,c)=(whole(a)?,whole(b)?,whole(c)?);let x=list(x,1,9,0,MILLION)?;let r=weighted(&x);need(sum(&x)>0&&a<=r&&b<=c&&c>0)?;Ok(arr![over(a,r),over(b,c),half_up(1000*x[0],sum(&x))as f64/10.])}
 ("kept",[a,b,c])=>{let(a,b,c)=(int(a,1,MILLION)?,whole(b)?,whole(c)?);need(c<=a)?;let pct=|x,y|half_up(10000*x,y)as f64/100.;Ok(arr![over(a+b-c,a+b),over(a-c,a),pct(a+b-c,a+b),pct(a-c,a)])}
 ("fewest",[x,left])=>{let x=list(x,1,9,0,100000)?;let mut left=whole(left)?;need(left<=weighted(&x))?;let mut papers=0;for(i,k)in x.iter().enumerate().rev(){let size=i as i64+1;let take=(*k).min((left+size-1)/size);papers+=take;left=(left-take*size).max(0)}Ok(papers.into())}
 ("most",[r])=>Ok(table::<2>(r,1,20,0,MILLION)?.iter().map(|[a,b]|a.min(b)).sum::<i64>().into()),
 ("features",[g])=>{let g=groups(g)?;let mut v=vec![0i64;26];for[t,d,n,r,m]in &g{v[*n as usize-1]+=m;for at in[5+3*t,14+3*d]{for(i,x)in[1,*n,*r].into_iter().enumerate(){v[at as usize+i]+=m*x}}}Ok(obj!{"with":some(&g),"vector":v})}
 ("roster",[both,start,count,extras])=>{let both=int(both,0,1000)?;let(start,count)=(int(start,both,1000)?,int(count,0,1000)?);let e=list(extras,0,200,0,20)?;need(e.len()as i64<=count)?;Ok(seats(both,start,count,&e)?.into())}
 ("rotate",[a,b,used])=>{let(a,b)=(list(a,1,400,0,1000)?,list(b,1,400,0,1000)?);need(a.len()==b.len())?;Ok(turn(&a,&b,&table::<2>(used,0,1000,0,1000)?.iter().map(|x|(x[0],x[1])).collect()).into())}
 ("arrange",[g])=>{
  let g=groups(g)?;let(mut have,mut lack)=(vec![],vec![]);let mut paper=0;for[_,_,n,r,m]in &g{for _ in 0..*m{have.extend((0..*r).map(|_|paper));lack.extend((*r..*n).map(|_|paper));paper+=1}}need(have.len()==176&&lack.len()==182)?;
  let a=seats(29,29,107,&[vec![8],vec![2;13],vec![1;6]].concat())?;let b=seats(29,136,97,&[vec![3;4],vec![2;22]].concat())?;let Some(s)=turn(&a,&have,&BTreeSet::new())else{return Ok(J::Null)};
  let used=have.iter().enumerate().map(|(i,x)|(a[(i+s)%176],*x)).collect();Ok(match turn(&b,&lack,&used){None=>J::Null,Some(t)=>obj!{"with":some(&g),"shifts":vec![s,t]}})
 }
 _=>Err(Reject)}}

fn agree(a:i64,b:i64,c:i64,d:i64)->Option<String>{let n=a+b+c+d;let by=(a+b)*(a+c)+(c+d)*(b+d);if by==n*n{None}else{Some(frac(n*(a+d)-by,n*n-by))}}
fn reviews(op:&str,p:&[V])->Res<J>{match(op,p){
 ("sample",[r,all])=>{let(r,all)=(table::<2>(r,1,50,0,MILLION)?,int(all,0,100*MILLION)?);need(r.iter().all(|x|x[1]<=x[0]))?;let n=r.iter().map(|x|x[0]).sum::<i64>();Ok(vec![n,all,all-n,r.iter().map(|x|x[1]).sum()].into())}
 ("higher",[r])=>{let r=table::<2>(r,1,50,-MILLION,MILLION)?;Ok((0..2).map(|i|over(r.iter().filter(|x|x[i]>0).count()as i64,r.len()as i64)).collect::<Vec<_>>().into())}
 ("kappa",[t])=>{let t=table::<2>(t,2,2,0,MILLION)?;Ok(agree(t[0][0],t[0][1],t[1][0],t[1][1]).into())}
 ("filled",[t,m])=>{let(t,m)=(table::<2>(t,2,2,0,MILLION)?,int(m,0,20)?);let[[a,b],[c,d]]=[t[0],t[1]];let mut out=vec![agree(a,b,c,d)];out.extend((0..=m).map(|j|agree(a,b,c+j,d+m-j)));Ok(out.into())}
 ("grades",[r])=>{let r=table::<2>(r,0,100,1,9)?;let n=r.len()as i64;let same=r.iter().filter(|x|x[0]==x[1]).count()as i64;let by=r.iter().map(|x|r.iter().filter(|y|y[1]==x[0]).count()as i64).sum::<i64>();Ok(ratio((n*same-by)as f64,(n*n-by)as f64).into())}
 _=>Err(Reject)}}

type Tally=BTreeMap<i64,i64>;
fn count(rows:impl Iterator<Item=(i64,i64)>)->Res<Tally>{let mut m=Tally::new();for(x,k)in rows{*m.entry(x).or_default()+=k}need(m.values().sum::<i64>()<=10000)?;Ok(m)}
fn tally(v:&V)->Res<Tally>{let r=sized(v,1,2000)?.iter().map(|x|{let x=x.arity(2)?;Ok((int(&x[0],0,1000*MILLION)?,int(&x[1],1,10000)?))}).collect::<Res<Vec<_>>>()?;let n=r.len();let m=count(r.into_iter())?;need(m.len()==n)?;Ok(m)}
type Cells=Vec<[i64;3]>;
fn joined(v:&V)->Res<(Cells,Tally,Tally)>{
 let c=sized(v,1,2000)?.iter().map(|x|{let x=x.arity(3)?;let j=int(&x[1],0,1000*MILLION)?;Ok([int(&x[0],0,j)?,j,int(&x[2],1,10000)?])}).collect::<Res<Cells>>()?;let(x,y)=(count(c.iter().map(|r|(r[0],r[2])))?,count(c.iter().map(|r|(r[1],r[2])))?);Ok((c,x,y))
}
// Twice the distance of each average rank from the middle rank, and the sum of squares.
fn middle(m:&Tally)->(Tally,i64){let n:i64=m.values().sum();let(mut at,mut a)=(0,0);let u=m.iter().map(|(x,k)|{let z=2*at+k-n;at+=k;a+=k*z*z;(*x,z)}).collect();(u,a)}
struct Link{d:i64,status:i64,r:f64}
impl From<Link> for J{fn from(l:Link)->J{arr![l.d,l.status,l.r]}}
// The status is -1 below, 0 inside and 1 above the numbers that print as p thousandths. The squares stay below 2e30.
fn linked(c:&Cells,x:&Tally,y:&Tally,p:i64)->Option<Link>{
 let((u,a),(v,b))=(middle(x),middle(y));if a==0||b==0{return None}let d:i64=c.iter().map(|[i,j,m]|m*u[i]*v[j]).sum();let(z,w,p)=(4000000*(d as i128).pow(2),a as i128*b as i128,p as i128);
 Some(Link{d,status:if d<=0||z<(2*p-1).pow(2)*w{-1}else{i64::from(z>=(2*p+1).pow(2)*w)},r:d as f64/(a as f64*b as f64).sqrt()})
}
fn extreme(x:&Tally,y:&Tally,high:bool)->Res<Cells>{
 let mut left=x.clone();let mut out=vec![];
 for(j,n)in y{let mut n=*n;while n>0{let(i,k)=left.range(..=*j).map(|(i,k)|(*i,*k)).by(high).ok_or(Reject)?;let m=n.min(k);out.push([i,*j,m]);n-=m;if m==k{left.remove(&i);}else{left.insert(i,k-m);}}}
 Ok(out)
}
trait End:Iterator+DoubleEndedIterator+Sized{fn by(mut self,first:bool)->Option<Self::Item>{if first{self.next()}else{self.next_back()}}}
impl<I:DoubleEndedIterator> End for I{}
fn part(v:&V)->Res<i64>{int(v,1,1000)}
fn ranks(op:&str,p:&[V])->Res<J>{match(op,p){
 ("scores",[c,way])=>{
  let m=tally(c)?;let way=way.text()?;need(["mid","min","max","dense"].contains(&way))?;let n:i64=m.values().sum();let mut at=0;let v:Vec<i64>=m.values().zip(1..).map(|(k,i)|{let s=match way{"mid"=>2*at+k+1,"min"=>at+1,"max"=>at+k,_=>i};at+=k;s}).collect();
  let all:i64=m.values().zip(&v).map(|(k,s)|k*s).sum();Ok(m.keys().zip(&v).map(|(x,s)|vec![*x,n*s-all]).collect::<Vec<_>>().into())
 }
 ("fixed",[c,p])=>{let(c,x,y)=joined(c)?;Ok(linked(&c,&x,&y,part(p)?).into())}
 ("extremes",[x,y,p])=>{let(x,y,p)=(tally(x)?,tally(y)?,part(p)?);need(x.values().sum::<i64>()==y.values().sum())?;let(l,h)=(extreme(&x,&y,false)?,extreme(&x,&y,true)?);Ok(match(linked(&l,&x,&y,p),linked(&h,&x,&y,p)){(Some(l),Some(h))=>{let open=l.status<=0&&h.status>=0;obj!{"low":l,"high":h,"open":open}}_=>J::Null})}
 ("witness",[c,x,y,p])=>{let(c,a,b)=joined(c)?;let(x,y,p)=(tally(x)?,tally(y)?,part(p)?);need(a==x&&b==y)?;Ok(linked(&c,&x,&y,p).into())}
 _=>Err(Reject)}}

type Score=[i64;4];
fn score(v:&V)->Res<Score>{let r=list(v,4,4,1,1000)?;Ok([r[0],r[1],r[2],r[3]])}
fn fits(n:i64,m:i64,t:i64,b:i64,[p,r,f,w]:Score)->bool{
 if!(t>0&&t<=m&&m<n&&b>=0&&b<=n-m){return false}let x=m+t+b;let(y,v)=(2*n-x,n-m-b);if!(rounded(t,t+b,p)&&rounded(t,m,r)&&rounded(2*t,x,f)){return false}
 let[n,m,t,v,x,y,w]=[n,m,t,v,x,y,w].map(|z|z as i128);let(top,all)=(4000*(m*t*y+(n-m)*v*x),n*x*y);(2*w-1)*all<=top&&top<=(2*w+1)*all
}
// Rows of t, the first b, the last b and their number.
fn found(n:i64,m:i64,r:Score)->Vec<[i64;4]>{
 let[p,q,..]=r;let mut out=vec![];
 for t in 1.max((2*q-1)*m/2000)..=m.min((2*q+1)*m/2000){let b:Vec<i64>=((2000*t/(2*p+1)-t).max(0)..=(n-m).min(2000*t/(2*p-1)-t)).filter(|b|fits(n,m,t,*b,r)).collect();if let(Some(lo),Some(hi))=(b.first(),b.last()){out.push([t,*lo,*hi,b.len()as i64])}}
 out
}
type Quotient=(i64,i64);
fn quotient(a:&Quotient,b:&Quotient)->Ordering{(a.0*b.1).cmp(&(b.0*a.1))}
fn sentences(op:&str,p:&[V])->Res<J>{match(op,p){
 ("matches",[n,m,t,b,r])=>{let f=|v|int(v,-MILLION,MILLION);Ok(fits(int(n,2,600000)?,f(m)?,f(t)?,f(b)?,score(r)?).into())}
 ("band",[n,m,r])=>{let n=int(n,2,600000)?;Ok(found(n,int(m,1,n-1)?,score(r)?).into_iter().map(|x|x.to_vec()).collect::<Vec<_>>().into())}
 ("points",[n,m,r])=>{
  let n=int(n,2,600000)?;let m=int(m,1,n-1)?;let z:Vec<_>=sized(r,2,6)?.iter().map(score).collect::<Res<Vec<_>>>()?.into_iter().map(|r|found(n,m,r)).collect();if z.iter().any(|g|g.is_empty()){return Ok(J::Null)}
  let(last,others)=z.split_last().unwrap();need(others.iter().all(|g|last[0][0]>g[g.len()-1][0]))?;
  let low=last.iter().map(|h|others.iter().map(|g|g.iter().map(|o|(h[1]-o[2],h[0]-o[0])).min_by(quotient).unwrap()).max_by(quotient).unwrap()).min_by(quotient).unwrap();
  let high=last.iter().map(|h|others.iter().map(|g|g.iter().map(|o|(h[2]-o[1],h[0]-o[0])).max_by(quotient).unwrap()).max_by(quotient).unwrap()).max_by(quotient).unwrap();
  Ok(arr![frac(low.0,low.1),frac(high.0,high.1),z.iter().map(|g|g.iter().map(|x|x[3]).sum()).collect::<Vec<i64>>()])
 }
 ("gaps",[c,x])=>{let c=table::<2>(c,2,10,0,MILLION)?;let x=x.arity(2)?;let(u,v)=(int(&x[0],0,10000)?,int(&x[1],1,10000)?);let mut cost:Vec<i64>=c.iter().map(|[t,b]|v*b-u*t).collect();let last=cost.pop().unwrap();Ok(cost.iter().map(|z|frac(z-last,v)).collect::<Vec<_>>().into())}
 _=>Err(Reject)}}

// n voters for each of the models with c yes each, of which k are needed.
fn ballot(n:i64,c:&V,k:&V)->Res<(Vec<i64>,i64,[i64;2])>{
 need(n>=1&&n<=MILLION)?;let c=list(c,1,8,0,n)?;let k=int(k,1,c.len()as i64)?;let mut d=c.clone();d.sort_by_key(|x|-x);let q=d.len();
 let low=(k as usize..=q).map(|s|-((k-1)*n-sum(&d[..s])).div_euclid(s as i64-k+1)).fold(0,i64::max);let high=(0..k as usize).map(|j|sum(&d[j..])/(k-j as i64)).fold(n,i64::min);Ok((c,k,[low,high]))
}
// Every model takes the seats after those of the model before it, in a circle.
fn around(size:i64,votes:&[i64],out:&mut BTreeMap<String,i64>){
 if size==0{return}let mut at=0;let mut cuts=BTreeSet::from([0,size]);let mut arcs=vec![];for v in votes{arcs.push((at,*v));at=(at+v)%size;cuts.insert(at);}
 for(a,b)in cuts.iter().zip(cuts.iter().skip(1)){let word=arcs.iter().map(|(s,v)|if(a-s).rem_euclid(size)<*v{'1'}else{'0'}).collect();*out.entry(word).or_default()+=b-a}
}
fn named(m:impl Iterator<Item=(String,i64)>)->J{J::Obj(m.map(|(k,v)|(k,v.into())).collect())}
fn models(v:&V)->Res<usize>{Ok(int(v,1,6)?as usize)}
// Counts by the number that a word of j digits stands for.
fn votes(j:usize,t:&V)->Res<Vec<i64>>{let mut v=vec![0;1<<j];for(k,x)in t.pairs()?{need(k.len()==j&&k.bytes().all(|c|c==b'0'||c==b'1'))?;v[usize::from_str_radix(k,2).unwrap()]=whole(x)?}Ok(v)}
fn by_votes(j:usize,v:&[i64])->Vec<i64>{let mut h=vec![0;j+1];for(i,x)in v.iter().enumerate(){h[i.count_ones()as usize]+=x}h}
fn odd(j:usize,i:usize)->bool{(j-i.count_ones()as usize)%2==1}
fn ballots(op:&str,p:&[V])->Res<J>{match(op,p){
 ("bounds",[n,c,k])=>Ok(ballot(int(n,1,MILLION)?,c,k)?.2.to_vec().into()),
 ("realize",[n,c,k,y])=>{let n=int(n,1,MILLION)?;let(c,_,[lo,hi])=ballot(n,c,k)?;let y=whole(y)?;need(lo<=y&&y<=hi)?;let mut out=BTreeMap::new();around(y,&c.iter().map(|x|*x.min(&y)).collect::<Vec<_>>(),&mut out);around(n-y,&c.iter().map(|x|(x-y).max(0)).collect::<Vec<_>>(),&mut out);Ok(named(out.into_iter()))}
 ("losses",[n,m,t,f,k])=>{let(n,m)=(int(n,1,MILLION)?,int(m,1,MILLION)?);let((a,_,t),(b,_,f))=(ballot(m,t,k)?,ballot(n-m,f,k)?);need(a.len()==b.len())?;let loss=|t:i64,f:i64|arr![t,f,frac(m-t+2*f,2)];Ok(arr![loss(t[1],f[0]),loss(t[0],f[1])])}
 ("switch",[j,a,b,k])=>{let j=models(j)?;let k=int(k,1,j as i64)?as usize;Ok(frac(2*by_votes(j,&votes(j,b)?)[k-1]-by_votes(j,&votes(j,a)?)[k-1],2).into())}
 _=>Err(Reject)}}
fn joint(op:&str,p:&[V])->Res<J>{
 let j=models(p.first().ok_or(Reject)?)?;
 match(op,&p[1..]){
  ("project",[t,at])=>{let(v,at)=(votes(j,t)?,list(at,0,6,0,j as i64-1)?);distinct(&at)?;let mut out=vec![0;1<<at.len()];for(i,x)in v.iter().enumerate(){out[at.iter().fold(0,|w,a|2*w+(i>>(j-1-*a as usize)&1))]+=x}Ok(named(out.into_iter().enumerate().map(|(w,x)|(format!("{:b}",w|1<<at.len())[1..].to_string(),x))))}
  ("inspect",[t])=>{
   let v=votes(j,t)?;let h=by_votes(j,&v);let mut s=vec![0;j+1];for(r,x)in h.iter().enumerate(){let mut c=1;for i in 0..=r{s[i]+=c*x;c=c*(r-i)as i64/(i as i64+1)}}
   let low=|o|v.iter().enumerate().filter(|(i,_)|odd(j,*i)==o).map(|(_,x)|*x).min().unwrap();Ok(obj!{"u_range":vec![s[j]-low(false),s[j]+low(true)],"hist":h,"S":s})
  }
  // Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
  ("proper",[a,b])=>{let(a,b)=(votes(j,a)?,votes(j,b)?);let u=b[b.len()-1]-a[a.len()-1];Ok(arr![(0..a.len()).all(|i|b[i]-a[i]==if odd(j,i){-u}else{u}),u])}
  ("decision",[a,b,k,t,f])=>{let(a,b,k)=(votes(j,a)?,votes(j,b)?,int(k,1,j as i64)?as usize);let(t,f)=(whole(t)?,whole(f)?);need(t<=sum(&a)&&f<=sum(&b))?;let won=|v:&[i64]|sum(&by_votes(j,v)[k..]);Ok(frac(t-won(&a)+2*(won(&b)-f),2).into())}
  _=>Err(Reject)
 }
}

fn main(){serve(|id,x|{
 let x=x.arity(2)?;let(op,p)=(x[0].str()?,&x[1].list()?[..]);let(names,f):(&str,fn(&str,&[V])->Res<J>)=match &id[2..]{
  "FC-Q"=>("cells ordered tables",sizes),"FC-P"=>("residual interval",pooled),"FC-W"=>("rows within margins",worlds),"CR-U"=>("contrast shares",requests),"CR-S"=>("floor turning",requests),"CR-M"=>("move least",requests),"PV-B"=>("without",prestige),"PV-C"=>("compare splits",prestige),
  "EC-U"=>("units",editors),"EC-C"=>("kept",editors),"EC-M"=>("fewest most features roster rotate arrange",editors),"AM-N"=>("sample",reviews),"AM-R"=>("higher",reviews),"AM-K"=>("kappa filled grades",reviews),"R-F"=>("scores fixed",ranks),"R-P"=>("extremes witness",ranks),
  "V-L"=>("matches band points gaps",sentences),"V-K"=>("bounds realize losses switch",ballots),"V-J"=>("project inspect proper decision",joint),_=>panic!("no rule {id}")};
 need(names.split(' ').any(|n|n==op))?;f(op,p)
})}
