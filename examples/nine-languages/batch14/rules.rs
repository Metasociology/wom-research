fn brokerage(x:&V)->Res<J>{
 let x=x.arity(4)?;let who=names(&x[0])?;let ego=at(&who,&x[2])?;let g=graph(&who,&rows(&x[1],2)?,false)?;let n=who.len();
 let mut open:std::collections::BTreeSet<(usize,usize)>=(0..n).flat_map(|a|(a+1..n).map(move|b|(a,b))).filter(|(a,b)|g[ego][*a]&&g[ego][*b]&&!g[*a][*b]).collect();let holes=open.len();
 let used=rows(&x[3],2)?;for p in &used{let(a,b)=(at(&who,&p[0])?,at(&who,&p[1])?);need(open.remove(&(a.min(b),a.max(b))))?}Ok(obj!{"opportunities":holes,"used":used.len()})
}
// Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
fn unit(x:f64)->f64{2f64.powf(x.log2().floor())}
fn category(x:&V)->Res<J>{
 let mut by:std::collections::BTreeMap<&str,Vec<(f64,f64)>>=Default::default();for r in keyed(&x.arity(1)?[0],4)?{let v=(number(&r[2])?,number(&r[3])?);by.entry(r[1].str()?).or_default().push(v)}
 let(mut p,mut q)=(0f64,0f64);for g in by.values(){for v in g{p=p.max((v.0-g[0].0).abs());q=q.max((v.1-g[0].1).abs())}}
 if p==0.||q==0.{return Ok(obj!{"correlation":J::Null,"value":J::Null,"slope":if p==0.{J::Null}else{J::from(0f64)}})}let(p,q)=(unit(p),unit(q));
 let sum=|f:fn(f64,f64)->f64|total(&by.values().map(|g|total(&(0..g.len()).flat_map(|i|(0..i).map(move|j|f((g[i].0-g[j].0)/p,(g[i].1-g[j].1)/q))).collect::<Vec<_>>())/g.len()as f64).collect::<Vec<_>>());
 let(xx,yy,xy)=(sum(|s,_|s*s),sum(|_,t|t*t),sum(|s,t|s*t));let r=xy/(xx*yy).sqrt();Ok(obj!{"correlation":r,"value":r.abs(),"slope":xy/xx*(q/p)})
}
fn contingency(x:&V)->Res<J>{let x=x.arity(2)?;let few=whole(&x[1])?;Ok(compare(keyed(&x[0],5)?.iter().map(|r|Ok(((r[2].bit()?,r[3].bit()?),(whole(&r[1])?>few)as i64,share(&r[4])?))).collect::<Res<Vec<_>>>()?))}
fn main(){serve(|id,x|match &id[2..]{"F08.brokerage"=>brokerage(x),"F08.category"=>category(x),"F08.contingency"=>contingency(x),_=>panic!("no rule {id}")})}
