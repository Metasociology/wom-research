fn access(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=keyed(&x[0],2)?;let v=r.iter().map(|c|range(&c[1],0.,1e9)).collect::<Res<Vec<_>>>()?;let used=if x[1].is_null(){J::Null}else{J::from(v[at(&heads(&r)?,&x[1])?])};
 let hi=v.iter().copied().reduce(f64::max);let lo=v.iter().copied().reduce(f64::min);Ok(obj!{"highest":hi.map_or(J::Null,J::from),"count":v.len(),"range":hi.zip(lo).map_or(J::Null,|p|J::from(p.0-p.1)),"used":used})
}
// Figure 1, printed page 473: from, to, sign.
const ARROWS:[(&str,&str,i64);10]=[("origin","network",1),("education","network",1),("extensity","network",1),("network","tie",-1),("network","contact",1),("education","contact",1),("tie","contact",-1),("education","attained",1),("network","attained",1),("contact","attained",1)];
fn follow(path:String,here:&str,end:&str,sign:i64,out:&mut Vec<(String,i64)>){if here==end{out.push((path,sign));return}for(a,b,s)in ARROWS{if a==here{follow(format!("{path}>{b}"),b,end,sign*s,out)}}}
fn routes(x:&V)->Res<J>{
 let x=x.arity(2)?;let(a,b)=(x[0].str()?,x[1].str()?);let known=|n:&str|ARROWS.iter().any(|t|t.0==n||t.1==n);need(known(a)&&known(b)&&a!=b)?;let mut out=vec![];follow(a.to_string(),a,b,1,&mut out);out.sort();
 Ok(J::List(out.iter().map(|(p,s)|arr![p.as_str(),*s]).collect()))
}
// Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
fn propositions(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],5)?.iter().map(|r|Ok((r[1].bit()?,opt(&r[2],V::bit)?,opt(&r[3],V::bit)?,range(&r[4],0.,1e9)?))).collect::<Res<Vec<_>>>()?;need(r.iter().all(|v|v.1.is_some()==v.2.is_some()))?;let from=r.first().map_or(0.,|v|v.3);
 let users:Vec<(i64,i64,i64,f64)>=r.iter().filter_map(|v|Some((v.0,v.1?,v.2?,v.3-from))).collect();let rest:Vec<f64>=r.iter().filter(|v|v.2.is_none()).map(|v|v.3-from).collect();let of=|o:i64|mean(&users.iter().filter(|v|v.0==o).map(|v|v.2 as f64).collect::<Vec<_>>());
 Ok(obj!{"resources":compare(users.iter().map(|v|(v.0,1-v.2,v.3)).collect()),"tie":compare(users.iter().map(|v|(v.0,1-v.1,v.2 as f64)).collect()),"position":of(1).zip(of(0)).map(|p|p.0-p.1),"informal":mean(&users.iter().map(|v|v.3).collect::<Vec<_>>()).zip(mean(&rest)).map(|p|p.0-p.1)})
}
fn process(x:&V)->Res<J>{
 let x=x.arity(4)?;let(r,i,m)=(x[0].bit()?,x[1].bit()?,x[2].bit()?);let g=opt(&x[3],V::bit)?;need(i<=r&&m<=i&&g.unwrap_or(0)<=m)?;Ok(obj!{"capital":m==1,"processed":i+m,"returned":g.map_or(J::Null,|g|J::from(g==1))})
}
fn main(){serve(|id,x|match &id[2..]{"F11.access"=>access(x),"F11.routes"=>routes(x),"F11.propositions"=>propositions(x),"F12.process"=>process(x),_=>panic!("no rule {id}")})}
