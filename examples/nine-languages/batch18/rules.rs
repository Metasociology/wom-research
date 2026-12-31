fn amount(v:&V)->Res<f64>{range(v,0.,1e9)}
fn list<T>(v:Vec<T>)->J where J:From<T>{J::List(v.into_iter().map(J::from).collect())}
fn membership(x:&V)->Res<J>{
 let x=x.arity(3)?;let mut path=vec![amount(&x[0])?];let stay=1.-share(&x[1])?;for n in all(&x[2],amount)?{path.push(path[path.len()-1]*stay+n)}
 let top=path.iter().copied().fold(0.,f64::max);let peak=path.iter().position(|y|*y>=top-1e-9).unwrap();Ok(obj!{"path":list(path),"peak":peak})
}
fn reciprocity(x:&V)->Res<J>{
 let x=x.arity(2)?;let me=x[1].str()?;let e=rows(&x[0],3)?.iter().map(|r|Ok((r[0].str()?,r[1].str()?,match opt(&r[2],V::str)?{None=>2,Some("anyone")=>1,Some("receiver")=>0,_=>return Err(Reject)}))).collect::<Res<Vec<(&str,&str,usize)>>>()?;need(e.iter().all(|v|v.0!=v.1))?;
 let mut n=[[0i64;3];3];for(i,v)in e.iter().enumerate(){if v.0==me{let later:Vec<&str>=e[i+1..].iter().filter(|w|w.1==me).map(|w|w.0).collect();n[v.2][if later.is_empty(){2}else if later.contains(&v.1){0}else{1}]+=1}}
 Ok(obj!{"specific":list(n[0].to_vec()),"generalized":list(n[1].to_vec()),"unknown":list(n[2].to_vec())})
}
fn spillover(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],3)?.iter().map(|v|Ok((v[0].str()?,opt(&v[1],V::str)?,whole(&v[2])?))).collect::<Res<Vec<_>>>()?;let(own,shared)=(amount(&x[1])?,number(&x[2])?);let lost=shared!=0.&&r.iter().any(|v|v.1.is_none()&&v.2>0);
 Ok(J::List(r.iter().map(|v|arr![v.0,if lost||shared!=0.&&v.1.is_none(){None}else{let others:i64=r.iter().filter(|w|w.1==v.1&&w.0!=v.0).map(|w|w.2).sum();Some(exact(&[own,v.2 as f64,shared,others as f64]))}]).collect()))
}
fn accumulate(x:&V)->Res<J>{
 let x=x.arity(5)?;let r=keyed(&x[0],3)?;need(r.len()==2)?;let(keep,rate)=(share(&x[1])?,range(&x[2],0.,10.)?);let equal=match x[3].str()?{"equal"=>true,"proportional"=>false,_=>return Err(Reject)};let periods=x[4].upto(50)?as usize;
 let paths=r.iter().map(|v|{let k=amount(&v[1])?;let n=range(&v[2],0.,10.)?;need(k>0.)?;let mut p=vec![k];for t in 0..periods{p.push(keep*p[t]+rate*n*if equal{1.}else{p[t]})}Ok(p)}).collect::<Res<Vec<_>>>()?;
 let ends=[0,periods].map(|t|(paths[0][t],paths[1][t]));Ok(obj!{"gap":list(ends.iter().map(|e|e.0-e.1).collect()),"ratio":list(ends.iter().map(|e|ratio(e.0,e.1)).collect()),"paths":J::List(paths.into_iter().map(list).collect())})
}
fn network(x:&V)->Res<J>{
 let x=x.arity(3)?;let(now,lasts)=(number(&x[1])?,amount(&x[2])?);let(mut ready,mut unknown)=(vec![],vec![]);
 for r in keyed(&x[0],5)?{let last=opt(&r[3],number)?;need(last.map_or(true,|t|t<=now))?;let m=amount(&r[4])?;
  // As written, 10.3 less 10 is .3. In floats it is a little more.
  let c=[opt(&r[1],V::bit)?.map(|b|b==1),opt(&r[2],V::bit)?.map(|b|b==1),last.map(|t|exact(&[now,1.,t,-1.,lasts,-1.])<=0.)];
  if c.contains(&Some(false)){continue}if c.contains(&None){unknown.push(r[0].str()?)}else{ready.push((r[0].str()?,m))}}
 ready.sort_by(|a,b|a.0.cmp(b.0));unknown.sort();let names:Vec<&str>=ready.iter().map(|r|r.0).collect();let mut amounts:Vec<f64>=ready.iter().map(|r|r.1).collect();amounts.sort_by(f64::total_cmp);Ok(obj!{"ready":list(names),"unknown":list(unknown),"amounts":list(amounts)})
}
fn main(){serve(|id,x|match &id[2..]{"F17.membership"=>membership(x),"F17.reciprocity"=>reciprocity(x),"F17.spillover"=>spillover(x),"F20.accumulate"=>accumulate(x),"F20.network"=>network(x),_=>panic!("no rule {id}")})}
