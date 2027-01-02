fn said(x:&V)->Res<Option<bool>>{opt(x,|v|Ok(v.bit()?==1))}
fn answer(b:Option<bool>)->J{b.map_or(J::Null,J::from)}
fn claim(x:&V)->Res<J>{
 let x=x.arity(5)?;let d=all(&x[0],V::str)?;let o=all(&x[1],V::str)?;need(!d.is_empty()&&!o.is_empty())?;let ordered=opt(&x[2],|t|{let t=t.arity(2)?;Ok(number(&t[0])?<number(&t[1])?)})?;
 let c=[Some(!d.iter().any(|v|o.contains(v))),ordered,said(&x[3])?,said(&x[4])?];let ready=if c.contains(&Some(false)){Some(false)}else if c.contains(&None){None}else{Some(true)};
 Ok(obj!{"separate":answer(c[0]),"ordered":answer(c[1]),"rivals":answer(c[2]),"origin":answer(c[3]),"ready":answer(ready)})
}
fn hiring(x:&V)->Res<J>{
 let x=x.arity(4)?;let(m,o,j)=(whole(&x[0])?,whole(&x[1])?,whole(&x[2])?);let closed=x[3].bit()?==1;let n=if closed{m}else{m+o};let chance=if n==0{0.}else{j.min(n)as f64/n as f64};
 Ok(obj!{"members":if m==0{J::Null}else{J::from(chance)},"outsiders":if o==0{J::Null}else if closed{J::from(0f64)}else{J::from(chance)}})
}
fn loan(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],3)?.iter().map(|r|Ok((r[1].bit()?,r[2].bit()?))).collect::<Res<Vec<_>>>()?;let(complete,received)=(x[1].bit()?==1,x[2].bit()?==1);let able=r.contains(&(1,1));need(able||!received||!complete)?;
 Ok(obj!{"willing":r.iter().filter(|v|v.0==1).count(),"feasible":answer(if able||received{Some(true)}else if complete{Some(false)}else{None}),"received":received})
}
fn motives(x:&V)->Res<J>{
 let x=x.arity(4)?;let who=opt(&x[0],V::str)?;need(who.map_or(true,|w|["nobody","recipient","community"].contains(&w)))?;let(g,b,s)=(said(&x[1])?,said(&x[2])?,said(&x[3])?);let is=|w:&str|who.map_or(true,|v|v==w);let plain=is("recipient")&&g!=Some(true);
 let z=[("bounded solidarity",is("nobody")&&b!=Some(false)),("enforceable trust",is("community")||is("recipient")&&g!=Some(false)),("market exchange",plain&&s!=Some(false)),("reciprocity",plain&&s!=Some(true)),("value introjection",is("nobody")&&b!=Some(true))];
 Ok(J::List(z.iter().filter(|v|v.1).map(|v|J::from(v.0)).collect()))
}
fn main(){serve(|id,x|match &id[2..]{"F10.claim"=>claim(x),"F10.hiring"=>hiring(x),"F10.loan"=>loan(x),"F10.motives"=>motives(x),_=>panic!("no rule {id}")})}
