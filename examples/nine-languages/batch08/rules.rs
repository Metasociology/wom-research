fn chance(z:f64)->f64{1./(1.+(-z).exp())}
fn gap_(x:&V)->Res<J>{
 let v=x.arity(6)?.iter().map(|a|range(a,-50.,50.)).collect::<Res<Vec<_>>>()?;need(v[4]<v[5])?;let g=|t:f64|v[2]+v[3]*t;let p=|t:f64|{let z=v[0]+v[1]*t;chance(z+g(t))-chance(z)};
 Ok(obj!{"logOdds":arr![g(v[4]),g(v[5])],"probability":arr![p(v[4]),p(v[5])]})
}
fn pooled(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],3)?.iter().map(|a|Ok((a[0].str()?,a[1].str()?,opt(&a[2],number)?))).collect::<Res<Vec<_>>>()?;
 let of=|place:&str,but:&str|mean(&r.iter().filter(|b|b.1==place&&b.0!=but).filter_map(|b|b.2).collect::<Vec<_>>());
 Ok(J::List(r.iter().map(|a|arr![a.0,of(a.1,""),of(a.1,a.0)]).collect()))
}
fn main(){serve(|id,x|match &id[2..]{"C11.gap"=>gap_(x),"C11.pooled"=>pooled(x),_=>panic!("no rule {id}")})}
