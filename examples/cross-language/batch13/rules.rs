fn amount(v:&V)->Res<f64>{range(v,0.,1e9)}
// Amounts are compared as written, so .1 and .7 together reach .8.
fn over(limit:f64,xs:&[f64])->f64{let mut v=vec![limit,-1.];for x in xs{v.extend([*x,1.])}exact(&v)}
fn sanction(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],3)?;let who=heads(&r)?;let n=r.len();let hurt=r.iter().map(|v|Ok(v[1].bit()?==1)).collect::<Res<Vec<_>>>()?;
 let enough:Box<dyn Fn(&[usize])->bool+'_>=if x[1].list().is_ok(){let need_=names(&x[1])?;need(!need_.is_empty())?;let held=r.iter().map(|v|all(&v[2],|t|Ok(t.str()?.to_string()))).collect::<Res<Vec<_>>>()?;
  Box::new(move|g|need_.iter().all(|t|g.iter().any(|i|held[*i].iter().any(|h|h==t))))}
 else{let limit=amount(&x[1])?;need(limit>0.)?;let held=r.iter().map(|v|amount(&v[2])).collect::<Res<Vec<_>>>()?;Box::new(move|g|over(limit,&g.iter().map(|i|held[*i]).collect::<Vec<_>>())>=0.)};
 let harmed:Vec<usize>=(0..n).filter(|i|hurt[*i]).collect();let mut alone:Vec<&str>=harmed.iter().filter(|i|enough(&[**i])).map(|i|who[*i]).collect();alone.sort();
 let joint=if x[2].is_null(){if harmed.len()>1&&enough(&harmed){None}else{Some(false)}}else{Some(components(&graph(&who,&rows(&x[2],2)?,false)?,&|i|hurt[i]).iter().any(|g|g.len()>1&&enough(g)))};
 let possible=if alone.is_empty(){joint}else{Some(true)};let flag=|b:Option<bool>|b.map_or(J::Null,J::from);
 Ok(obj!{"externality":!harmed.is_empty(),"alone":J::List(alone.into_iter().map(J::from).collect()),"joint":flag(joint),"possible":flag(possible)})
}
fn credit(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],3)?.iter().map(|v|Ok((amount(&v[1])?,opt(&v[2],share)?))).collect::<Res<Vec<_>>>()?;let at=|u:f64|total(&r.iter().map(|v|v.0*v.1.unwrap_or(u)).collect::<Vec<_>>());
 Ok(obj!{"outstanding":total(&r.iter().map(|v|v.0).collect::<Vec<_>>()),"callable":arr![at(0.),at(1.)]})
}
fn family(x:&V)->Res<J>{let x=x.arity(3)?;let(a,b,r)=(amount(&x[0])?,amount(&x[1])?,share(&x[2])?);need(a<=b)?;Ok(obj!{"product":(b-a)*r,"minimum":b.min(r)-a.min(r),"additive":b-a})}
fn invest(x:&V)->Res<J>{
 let x=x.arity(3)?;let(cost,own)=(amount(&x[0])?,amount(&x[1])?);let mut v=all(&x[2],amount)?;v.push(own);let alone=own>cost;let together=over(cost,&v)>0.;
 Ok(obj!{"alone":alone,"together":together,"underinvestment":together&&!alone})
}
fn main(){serve(|id,x|match &id[2..]{"F06.sanction"=>sanction(x),"F06.credit"=>credit(x),"F06.family"=>family(x),"F06.invest"=>invest(x),_=>panic!("no rule {id}")})}
