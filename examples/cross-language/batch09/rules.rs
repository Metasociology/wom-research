fn marks(r:&Rows,k:usize)->Res<Vec<Vec<usize>>>{r.iter().map(|p|p[1..=k].iter().map(|v|Ok(v.bit()? as usize)).collect()).collect()}
fn clustering(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],2)?;let n=r.len();need((1..=12).contains(&n))?;let s=marks(&r,1)?;let d=whole(&x[2])? as usize;need(d>=1)?;let g=graph(&heads(&r)?,&rows(&x[1],2)?,false)?;
 let near:Vec<u32>=(0..n).map(|i|steps(&g,i).iter().enumerate().map(|(j,f)|((*f==Some(d))as u32)<<j).sum()).collect();let now:u32=(0..n).map(|i|(s[i][0]as u32)<<i).sum();
 // Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
 let count=|set:u32|(0..n).filter(|i|set>>i&1==1).fold((0i64,0i64),|c,i|(c.0+(near[i]&set).count_ones()as i64,c.1+near[i].count_ones()as i64));
 let(h,a)=count(now);if a==0{return Ok(obj!{"observed":J::Null,"expected":J::Null,"excess":J::Null,"asClustered":J::Null})}
 let all:Vec<_>=(0..1u32<<n).filter(|set|set.count_ones()==now.count_ones()).map(count).filter(|c|c.1>0).collect();
 let o=h as f64/a as f64;let e=mean(&all.iter().map(|c|c.0 as f64/c.1 as f64).collect::<Vec<_>>()).unwrap();let same=all.iter().filter(|c|c.0*a>=h*c.1).count();
 Ok(obj!{"observed":o,"expected":e,"excess":if e==0.{None}else{Some(o/e-1.)},"asClustered":same as f64/all.len()as f64})
}
fn part(a:usize,b:usize)->Option<f64>{ratio(a as f64,(a+b)as f64)}
// Cells are both quit, ego only, alter only, neither.
fn lag(pairs:&[(&Vec<usize>,&Vec<usize>)],k:usize)->J{
 let mut t=[0usize;4];for(e,a)in pairs{if e[1]==1&&a[k]==1{t[2*e[2]+a[k+1]]+=1}}
 let d=part(t[0],t[2]).zip(part(t[1],t[3])).map(|(p,q)|p-q);obj!{"table":arr![t[0],t[1],t[2],t[3]],"difference":d}
}
fn direction(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=keyed(&x[0],4)?;let s=marks(&r,3)?;let g=graph(&heads(&r)?,&rows(&x[1],2)?,true)?;let n=s.len();let(mut a,mut b,mut m)=(vec![],vec![],vec![]);
 for i in 0..n{for j in 0..n{if g[i][j]{if g[j][i]{m.push((&s[i],&s[j]))}else{a.push((&s[i],&s[j]));b.push((&s[j],&s[i]))}}}}
 let f=|p:&[(&Vec<usize>,&Vec<usize>)]|obj!{"same":lag(p,1),"prior":lag(p,0)};Ok(obj!{"named":f(&a),"namedBy":f(&b),"mutual":f(&m)})
}
fn collective(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],3)?;let n=r.len();need(n>0)?;let s=marks(&r,2)?;let h=heads(&r)?;
 let w=(0..2).map(|k|Ok(components(&graph(&h,&rows(&x[k+1],2)?,false)?,&|i|s[i][k]==1))).collect::<Res<Vec<_>>>()?;
 let sizes:Vec<Vec<usize>>=w.iter().map(|c|{let mut z:Vec<usize>=c.iter().map(Vec::len).collect();z.sort();z}).collect();
 let kept:Vec<(usize,usize)>=w[0].iter().map(|c|(c.iter().filter(|i|s[**i][1]==1).count(),c.len())).collect();
 let list=|v:Vec<J>|J::List(v);
 Ok(obj!{"prevalence":list(sizes.iter().map(|z|J::from(z.iter().sum::<usize>()as f64/n as f64)).collect()),"sizes":list(sizes.iter().map(|z|list(z.iter().map(|v|J::from(*v)).collect())).collect()),
  "meanSize":list(sizes.iter().map(|z|J::from(mean(&z.iter().map(|v|*v as f64).collect::<Vec<_>>()))).collect()),"whole":kept.iter().filter(|k|k.0==0).count(),"partial":kept.iter().filter(|k|k.0>0&&k.0<k.1).count()})
}
fn position(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=keyed(&x[0],2)?;let n=r.len();need((2..=12).contains(&n))?;let s=marks(&r,1)?;let g=graph(&heads(&r)?,&rows(&x[1],2)?,false)?;need(steps(&g,0).iter().all(|d|d.is_some()))?;
 // Square A+I again and again. A power of a million separates nearly equal roots.
 let mut m:Vec<Vec<f64>>=(0..n).map(|i|(0..n).map(|j|(g[i][j]||i==j)as i32 as f64).collect()).collect();
 for _ in 0..20{let q:Vec<Vec<f64>>=(0..n).map(|i|(0..n).map(|j|(0..n).map(|k|m[i][k]*m[k][j]).sum()).collect()).collect();let top=q.iter().flatten().copied().fold(0.,f64::max);m=q.iter().map(|r|r.iter().map(|v|v/top).collect()).collect()}
 let top=m.iter().map(|r|r[0]).fold(0.,f64::max);let of=|k:usize|mean(&(0..n).filter(|i|s[*i][0]==k).map(|i|m[i][0]/top).collect::<Vec<_>>());
 Ok(obj!{"smokers":of(1),"others":of(0),"difference":of(1).zip(of(0)).map(|(a,b)|a-b)})
}
fn explanations(x:&V)->Res<J>{
 let x=x.arity(2)?;let k=at(&["selection","shared","influence"],&x[0])?;let e=range(&x[1],0.,0.5)?;
 Ok(obj!{"observed":1.-e,"assignedTies":if k==0{0.5}else{1.-e},"separateSettings":if k==1{0.5}else{1.-e},"contactEffect":if k==2{1.-2.*e}else{0.}})
}
fn main(){serve(|id,x|match &id[2..]{"C12.clustering"=>clustering(x),"C12.direction"=>direction(x),"C12.collective"=>collective(x),"C12.position"=>position(x),"C12.explanations"=>explanations(x),_=>panic!("no rule {id}")})}
