use std::collections::BTreeMap;
fn control(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],5)?.iter().map(|r|Ok((r[1].bit()?,r[2].bit()?*r[3].bit()?,range(&r[4],0.,1e9)?))).collect::<Res<Vec<_>>>()?;
 Ok(obj!{"efficacy":compare(r.iter().map(|v|(v.0,1-v.1,v.2)).collect()),"ties":compare(r.iter().map(|v|(v.1,1-v.0,v.2)).collect())})
}
fn tasks(x:&V)->Res<J>{
 let mut seen=vec![];let mut m:BTreeMap<&str,Vec<f64>>=BTreeMap::new();for r in rows(&x.arity(1)?[0],3)?{let t=r[1].str()?;seen.push((r[0].str()?,t));m.entry(t).or_default().extend(opt(&r[2],|v|v.bit())?.map(|b|b as f64))}
 distinct(&seen)?;Ok(J::List(m.iter().map(|(t,v)|arr![*t,mean(v),v.len()]).collect()))
}
fn places(x:&V)->Res<J>{
 let x=x.arity(2)?;let areas=keyed(&x[1],2)?;let names=heads(&areas)?;let size=areas.iter().map(|a|whole(&a[1])).collect::<Res<Vec<_>>>()?;need(size.iter().all(|s|*s>0))?;let mut n=vec![[0;2];names.len()];
 for e in rows(&x[0],2)?{n[at(&names,&e[1])?][0]+=1;n[at(&names,&e[0])?][1]+=1}
 Ok(J::List((0..names.len()).map(|i|arr![names[i],n[i][0]as f64/size[i]as f64,n[i][1]as f64/size[i]as f64]).collect()))
}
fn feedback(x:&V)->Res<J>{
 let x=x.arity(6)?;let v=x[..5].iter().map(|a|range(a,-10.,10.)).collect::<Res<Vec<_>>>()?;let n=x[5].upto(50)?;need(n>0)?;
 // Two paths that cancel must leave nothing, since later periods multiply what is left.
 let whole=exact(&[v[1],1.,v[2],v[3]]);let first=whole*v[0];let r=v[3]*v[4];let mut g=0.;let(mut e,mut y)=(vec![],vec![]);
 for _ in 0..n{e.push(J::from(v[2]*v[0]+v[4]*(first*g)));g=1.+r*g;y.push(J::from(first*g))}
 Ok(obj!{"efficacy":J::List(e),"violence":J::List(y),"mediated":if first==0.{None}else{Some(exact(&[v[2],v[3]])/whole)}})
}
fn main(){serve(|id,x|match &id[2..]{"C23.control"=>control(x),"C23.tasks"=>tasks(x),"C23.places"=>places(x),"C23.feedback"=>feedback(x),_=>panic!("no rule {id}")})}
