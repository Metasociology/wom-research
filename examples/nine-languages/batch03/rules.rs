use std::collections::{BTreeMap,BTreeSet};
// Fixed-point numbers with 16 digits groups after the point and 12 before it. Every group lies between -B/2 and B/2.
const B:i128=100000000;const F:usize=16;const T:usize=28;
type Fix=[i64;T];
fn settle(v:&[i128])->Fix{let mut o=[0;T];let mut c=0;for(l,x)in v.iter().enumerate(){let t=x+c;c=(t+B/2).div_euclid(B);let d=(t-c*B)as i64;if l<T{o[l]=d}else{assert!(d==0,"range")}}assert!(c==0,"range");o}
fn whole_(n:i64)->Fix{let mut v=[0i128;T];v[F]=n as i128;settle(&v)}
fn mix(a:&Fix,x:i64,b:&Fix,y:i64)->Fix{let v:Vec<i128>=(0..T).map(|l|a[l]as i128*x as i128+b[l]as i128*y as i128).collect();settle(&v)}
fn mul(a:&Fix,b:&Fix)->Fix{let mut v=[0i128;2*T-F];for i in 0..T{for j in 0..T{if i+j>=F{v[i+j-F]+=a[i]as i128*b[j]as i128}}}settle(&v)}
fn real(a:&Fix)->f64{(0..T).rev().map(|l|a[l]as f64*1e8f64.powi(l as i32-F as i32)).sum()}
fn fix(mut r:f64)->Fix{let mut o=[0;T];for l in(0..T).rev(){let u=1e8f64.powi(l as i32-F as i32);let d=(r/u).round();o[l]=d as i64;r-=d*u}o}
// The coefficients of det(tI-M) and of adj(tI-M)1, multiplied by factorials so that nothing has to be divided.
// Newton steps on t start above every root. The step itself needs only a few digits.
fn leading(w:&[Vec<i64>])->Vec<f64>{
 let n=w.len();if n==0{return vec![]}
 let zero=whole_(0);let mut b:Vec<Vec<Fix>>=(0..n).map(|i|(0..n).map(|j|whole_((i==j)as i64)).collect()).collect();
 let fact=|a:usize,b:usize|(b+1..=a).map(|x|x as i64).product::<i64>();
 let mut c=vec![zero;n+1];c[n]=whole_(fact(n,0));let mut v=vec![vec![zero;n];n];
 for k in 1..=n{
  let mut a=vec![vec![zero;n];n];let mut trace=zero;
  for i in 0..n{let mut s=zero;for j in 0..n{s=mix(&s,1,&b[i][j],1);for h in 0..n{if w[i][h]!=0{a[i][j]=mix(&a[i][j],1,&b[h][j],w[i][h])}}}v[n-k][i]=mix(&s,fact(n-1,k-1),&zero,0);trace=mix(&trace,1,&a[i][i],1)}
  c[n-k]=mix(&trace,-fact(n,k),&zero,0);
  for i in 0..n{for j in 0..n{a[i][j]=mix(&a[i][j],k as i64,&trace,-((i==j)as i64))}}
  b=a;
 }
 let mut t=whole_(w.iter().map(|r|r.iter().sum()).max().unwrap());let mut stride=2.;
 for _ in 0..2000{
  let(mut p,mut q)=(c[n],zero);for e in(0..n).rev(){q=mix(&mul(&q,&t),1,&p,1);p=mix(&mul(&p,&t),1,&c[e],1)}
  let r=real(&p);if r<0.{stride=1.} // a double step went past the leading root
  let d=stride*r/real(&q);t=mix(&t,1,&fix(d),-1);
  if d.abs()<=1e-70{
   let y:Vec<f64>=(0..n).map(|i|real(&(0..n).rev().fold(zero,|s,e|mix(&mul(&s,&t),1,&v[e][i],1)))).collect();
   let top=y.iter().copied().fold(0.,f64::max);return y.iter().map(|s|s/top).collect()}
 }
 panic!("no end of the steps")
}
fn project(x:&V)->Res<J>{
 let x=x.arity(2)?;let year=whole(&x[1])?;let all_=rows(&x[0],3)?.iter().map(|r|Ok((r[0].str()?,r[1].str()?,whole(&r[2])?))).collect::<Res<Vec<_>>>()?;distinct(&all_)?;
 let mut crew:BTreeMap<&str,BTreeSet<&str>>=BTreeMap::new();for(c,p,y)in all_{if y<=year&&y>=year-2{crew.entry(c).or_default().insert(p);}}
 let n=crew.len();need((1..=12).contains(&n))?;let k:Vec<_>=crew.keys().copied().collect();let s:Vec<_>=crew.values().collect();
 let w:Vec<Vec<i64>>=(0..n).map(|i|(0..n).map(|j|if i==j{0}else{s[i].intersection(s[j]).count()as i64}).collect()).collect();
 let g:Net=w.iter().map(|r|r.iter().map(|v|*v>0).collect()).collect();let on:Vec<usize>=(0..n).filter(|i|g[*i].contains(&true)).collect();
 let mut shared=vec![];for i in 0..n{for j in i+1..n{if g[i][j]{shared.push(arr![k[i],k[j],w[i][j]])}}}
 if components(&g,&|i|on.contains(&i)).len()>1{return Ok(obj!{"shared":shared,"centrality":J::Null})}
 let v=leading(&on.iter().map(|i|on.iter().map(|j|w[*i][*j]).collect()).collect::<Vec<_>>());
 Ok(obj!{"shared":shared,"centrality":(0..n).map(|i|arr![k[i],on.iter().position(|j|*j==i).map_or(0.,|p|v[p])]).collect::<Vec<J>>()})
}
fn status(x:&V)->Res<J>{
 let x=x.arity(2)?;let w=range(&x[1],0.,1e9)?;let mut below:BTreeMap<&str,BTreeSet<&str>>=BTreeMap::new();
 for c in x[0].list()?{let s=names(c)?;for i in 0..s.len(){below.entry(s[i]).or_default().extend(&s[i+1..])}}
 let n=below.len();need((1..=12).contains(&n))?;let k:Vec<_>=below.keys().copied().collect();
 let mut m:Vec<Vec<f64>>=(0..n).map(|i|(0..n).map(|j|(i==j)as i32 as f64-if below[k[i]].contains(k[j]){w}else{0.}).chain([1.]).collect()).collect();
 for p in 0..n{need(m[p][p]>1e-12)?;let r=m[p].clone();for i in 0..n{let f=m[i][p]/r[p];if i!=p&&f!=0.{for j in 0..=n{m[i][j]-=f*r[j]}}}}
 Ok(J::List((0..n).map(|i|arr![k[i],m[i][n]/m[i][i],below[k[i]].len()]).collect()))
}
fn main(){serve(|id,x|match &id[2..]{"C01.project"=>project(x),"C02.status"=>status(x),_=>panic!("no rule {id}")})}
