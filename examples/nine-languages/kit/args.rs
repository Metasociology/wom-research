// Domain checks, graphs and comparisons that the argument rules share.
pub mod args{
use super::*;use std::collections::{BTreeMap,BTreeSet,VecDeque};
pub type Rows<'a>=Vec<&'a Vec<V>>;
pub fn range(v:&V,lo:f64,hi:f64)->Res<f64>{let d=v.real()?;need(d>=lo&&d<=hi)?;Ok(d)}
pub fn number(v:&V)->Res<f64>{range(v,-1e9,1e9)}
pub fn share(v:&V)->Res<f64>{range(v,0.,1.)}
pub fn whole(v:&V)->Res<i64>{v.upto(1000000)}
pub fn opt<'a,T>(v:&'a V,f:impl Fn(&'a V)->Res<T>)->Res<Option<T>>{if v.is_null(){Ok(None)}else{f(v).map(Some)}}
pub fn all<'a,T>(v:&'a V,f:impl Fn(&'a V)->Res<T>)->Res<Vec<T>>{v.list()?.iter().map(f).collect()}
pub fn rows(x:&V,n:usize)->Res<Rows>{x.list()?.iter().map(|r|r.arity(n)).collect()}
pub fn distinct<T:Ord>(v:&[T])->Res<()>{need(v.iter().collect::<BTreeSet<_>>().len()==v.len())}
pub fn names(x:&V)->Res<Vec<&str>>{let v=x.list()?.iter().map(|s|s.str()).collect::<Res<Vec<_>>>()?;distinct(&v)?;Ok(v)}
pub fn heads<'a>(r:&Rows<'a>)->Res<Vec<&'a str>>{r.iter().map(|r|r[0].str()).collect()}
pub fn keyed(x:&V,n:usize)->Res<Rows>{let r=rows(x,n)?;distinct(&heads(&r)?)?;Ok(r)}
pub fn at(names:&[&str],v:&V)->Res<usize>{let s=v.str()?;names.iter().position(|n|*n==s).ok_or(Reject)}
pub type Net=Vec<Vec<bool>>;
pub fn graph(names:&[&str],ties:&Rows,directed:bool)->Res<Net>{
 let n=names.len();let mut g=vec![vec![false;n];n];
 for t in ties{let(i,j)=(at(names,&t[0])?,at(names,&t[1])?);need(i!=j&&!g[i][j])?;g[i][j]=true;if !directed{g[j][i]=true}}
 Ok(g)
}
pub fn steps_in(g:&Net,s:usize,inside:&dyn Fn(usize)->bool)->Vec<Option<usize>>{
 let mut d=vec![None;g.len()];d[s]=Some(0);let mut q=VecDeque::from([s]);
 while let Some(i)=q.pop_front(){for j in 0..g.len(){if g[i][j]&&d[j].is_none()&&inside(j){d[j]=d[i].map(|k|k+1);q.push_back(j)}}}
 d
}
pub fn steps(g:&Net,s:usize)->Vec<Option<usize>>{steps_in(g,s,&|_|true)}
pub fn components(g:&Net,inside:&dyn Fn(usize)->bool)->Vec<Vec<usize>>{
 let mut out:Vec<Vec<usize>>=vec![];
 for i in 0..g.len(){if inside(i)&&!out.iter().any(|c|c.contains(&i)){let d=steps_in(g,i,inside);out.push((0..g.len()).filter(|j|d[*j].is_some()).collect())}}
 out
}
// Neumaier's sum. It keeps the digits that a small number loses beside a large one.
pub fn total(v:&[f64])->f64{let(mut s,mut c)=(0f64,0f64);for x in v{let t=s+x;c+=if s.abs()>=x.abs(){s-t+x}else{x-t+s};s=t}s+c}
// The digits of the shortest decimal that stands for a number, and the power of ten of its last digit.
pub fn written(x:f64)->(Vec<i64>,i32){let s=format!("{:e}",x.abs());let(m,e)=s.split_once('e').unwrap();let d:Vec<i64>=m.bytes().filter(|c|*c!=b'.').map(|c|(c-b'0')as i64).collect();let p=e.parse::<i32>().unwrap()-d.len()as i32+1;(d,p)}
// Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
pub fn exact(v:&[f64])->f64{
 let mut z=vec![0i64;800];
 for t in v.chunks(2){let((a,p),(b,q))=(written(t[0]),written(t[1]));let last=(760+p+q)as usize;let sign=if(t[0]<0.)!=(t[1]<0.){-1}else{1};for(i,x)in a.iter().rev().enumerate(){for(j,y)in b.iter().rev().enumerate(){z[last+i+j]+=sign*x*y}}}
 let carry=|z:&mut Vec<i64>|{for k in 0..799{z[k+1]+=z[k].div_euclid(10);z[k]=z[k].rem_euclid(10)}};carry(&mut z);
 let sign=if z[799]<0{for d in z.iter_mut(){*d=-*d}carry(&mut z);"-"}else{""};
 let digits:String=z.iter().rev().map(|d|(b'0'+*d as u8)as char).collect();format!("{sign}{digits}e-760").parse().unwrap()
}
pub fn mean(v:&[f64])->Option<f64>{ratio(total(v),v.len()as f64)}
pub fn gap(a:&[f64],b:&[f64])->Option<f64>{Some(mean(a)?-mean(b)?)}
// Rows of (stratum, first or second group, outcome). The gap within strata is weighted by their size.
pub fn compare<K:Ord>(r:Vec<(K,i64,f64)>)->J{
 let mut m:BTreeMap<K,[Vec<f64>;2]>=BTreeMap::new();let mut a:[Vec<f64>;2]=Default::default();
 for(k,g,y)in r{m.entry(k).or_default()[g as usize].push(y);a[g as usize].push(y)}
 let(mut s,mut n,mut k)=(vec![],0,0);
 for c in m.values(){if let Some(d)=gap(&c[0],&c[1]){let w=c[0].len()+c[1].len();s.push(d*w as f64);n+=w;k+=1}}
 obj!{"raw":gap(&a[0],&a[1]),"adjusted":ratio(total(&s),n as f64),"strata":k}
}
pub fn jointly(f:&[Vec<i64>],y:&[f64],names:&[&str])->J{
 J::Obj(names.iter().enumerate().map(|(k,name)|(name.to_string(),compare(f.iter().zip(y).map(|(r,y)|{let mut c=r.clone();let v=c.remove(k);(c,1-v,*y)}).collect()))).collect())
}
}
use args::*;
