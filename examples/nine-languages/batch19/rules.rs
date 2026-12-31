fn text(mut v:Vec<&str>)->J{v.sort();J::List(v.into_iter().map(J::from).collect())}
fn available(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],2)?;let who=heads(&r)?;let size=r.iter().map(|v|whole(&v[1])).collect::<Res<Vec<_>>>()?;let own=at(&who,&x[1])?;let total:i64=size.iter().sum();need(size[own]>=1&&total>1)?;
 let met=all(&x[2],|c|at(&who,c))?;let mut left=size.clone();left[own]-=1;for c in &met{left[*c]-=1;need(left[*c]>=0)?}
 let seen=mean(&met.iter().map(|c|if *c==own{0.}else{1.}).collect::<Vec<_>>());let expected=(total-size[own])as f64/(total-1)as f64;Ok(obj!{"observed":seen,"expected":expected,"excess":seen.map(|s|s-expected)})
}
fn density(x:&V)->Res<J>{
 let p=all(&x.arity(1)?[0],|v|opt(v,|w|match w.str()?{"friends"=>Ok(1.),"family"=>Ok(0.75),"acquaintances"=>Ok(0.5),"strangers"|"dislike"=>Ok(0.),_=>Err(Reject)}))?;let known:Vec<f64>=p.iter().flatten().copied().collect();
 Ok(obj!{"density":mean(&known),"missing":p.len()-known.len(),"ifZero":ratio(total(&known),p.len()as f64)})
}
// Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
fn order(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],4)?.iter().map(|v|Ok((v[1].bit()?,v[2].bit()?,number(&v[3])?))).collect::<Res<Vec<_>>>()?;let cell=|t:i64,f:i64|mean(&r.iter().filter(|v|v.0==t&&v.1==f).map(|v|v.2-r[0].2).collect::<Vec<_>>());
 let gap=|f:i64|cell(1,f).zip(cell(0,f)).map(|p|p.0-p.1);Ok(obj!{"before":gap(1),"after":gap(0),"interaction":gap(0).zip(gap(1)).map(|p|p.0-p.1)})
}
// Table 2, printed page 370.
fn related(x:&V)->Res<J>{
 type G=&'static[(&'static str,i64)];const NONE:G=&[];
 let(o,p,a,u):(G,G,G,G)=match x.arity(1)?[0].str()?{
  "known"=>(&[("black",-1),("hispanic",-1)],&[("extroversion",1)],NONE,NONE),"discuss"=>(&[("black",-1),("female",-1),("hispanic",-1)],&[("extroversion",1)],NONE,NONE),
  "density"=>(&[("asian",-1)],&[("extroversion",1)],&[("quality",1)],&[("openness",-1)]),"sex"=>(&[("age squared",1),("female",-1)],NONE,NONE,NONE),
  "race"=>(&[("asian",1),("black",1),("hispanic",1),("native",-1),("other",1)],&[("openness",1)],&[("accuracy",1)],NONE),"age"=>(&[("asian",-1)],&[("extroversion",-1)],NONE,NONE),_=>return Err(Reject)};
 let l=|g:G|J::List(g.iter().map(|(n,s)|arr![*n,*s]).collect());Ok(obj!{"opportunity":l(o),"preference":l(p),"ability":l(a),"unmarked":l(u)})
}
fn joint(x:&V,names:&[&str],value:fn(&V)->Res<f64>)->Res<J>{
 let r=keyed(&x.arity(1)?[0],5)?;let f=r.iter().map(|v|v[1..4].iter().map(V::bit).collect()).collect::<Res<Vec<Vec<i64>>>>()?;let y=r.iter().map(|v|value(&v[4])).collect::<Res<Vec<_>>>()?;Ok(jointly(&f,&y.iter().map(|v|v-y[0]).collect::<Vec<_>>(),names))
}
fn supply(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],3)?.iter().map(|v|Ok((v[0].str()?,whole(&v[1])?as f64,share(&v[2])?))).collect::<Res<Vec<_>>>()?;need(!r.is_empty())?;let s:Vec<f64>=r.iter().map(|v|v.1*v.2).collect();
 Ok(obj!{"supply":J::List(r.iter().zip(&s).map(|(v,s)|arr![v.0,*s]).collect()),"total":total(&s),"likeliest":text(r.iter().filter(|v|r.iter().all(|w|v.2>=w.2)).map(|v|v.0).collect()),"largest":text(r.iter().filter(|v|r.iter().all(|w|exact(&[v.1,v.2,-w.1,w.2])>=0.)).map(|v|v.0).collect())})
}
fn main(){serve(|id,x|match &id[2..]{"R03.available"=>available(x),"R03.density"=>density(x),"R03.order"=>order(x),"R03.related"=>related(x),"R03.together"=>joint(x,&["opportunity","preference","ability"],number),"R05.explain"=>joint(x,&["strength","parentChild","woman"],|v|Ok(v.bit()?as f64)),"R05.supply"=>supply(x),_=>panic!("no rule {id}")})}
