use std::collections::BTreeSet;
fn curve(x:&V)->Res<J>{
 let x=x.arity(3)?;let(b,c)=(number(&x[0])?,number(&x[1])?);let r=rows(&x[2],3)?;need(!r.is_empty())?;
 let k=r.iter().map(|t|Ok((t[0].str()?,whole(&t[1])?))).collect::<Res<Vec<_>>>()?;distinct(&k)?;let v=r.iter().map(|t|share(&t[2])).collect::<Res<Vec<_>>>()?;
 let(lo,hi)=(v.iter().copied().fold(1.,f64::min),v.iter().copied().fold(0.,f64::max));let turn=if c==0.{None}else{Some(-b/(2.*c))};
 let past:Vec<_>=(0..v.len()).filter(|i|turn.map_or(false,|t|v[*i]>t)).map(|i|k[i].0).collect();
 Ok(obj!{"turn":turn,"inside":turn.map_or(false,|t|lo<t&&t<hi),"beyond":arr![past.iter().collect::<BTreeSet<_>>().len(),past.len()],"slopes":arr![b+2.*c*lo,b+2.*c*hi]})
}
fn stages(x:&V)->Res<J>{
 let k=match x.arity(1)?[0].text()?{"2007-2011"=>[2.58,1.96,-1.64,1.11],"2012-2017"=>[2.15,1.22,-2.54,1.38],_=>return Err(Reject)};
 Ok(obj!{"linear":arr![k[0],k[1]],"squared":arr![k[2],k[3]],"turn":-k[0]/(2.*k[2])})
}
fn job(r:&[V])->Res<(&str,&str)>{let c=r[1].str()?;need(["actor","writer","director"].contains(&c))?;Ok((r[0].str()?,c))}
fn record(x:&V)->Res<J>{
 let x=x.arity(4)?;let ego=x[0].str()?;let year=number(&x[3])?;let team=rows(&x[1],2)?.iter().map(|r|job(r)).collect::<Res<Vec<_>>>()?;distinct(&team)?;need(team.contains(&(ego,"actor")))?;
 let mut early=vec![];for r in rows(&x[2],3)?{let k=job(r)?;if number(&r[2])?<year{early.push(k)}}
 let n=|c|team.iter().filter(|k|k.0!=ego&&k.1==c&&early.contains(k)).count();
 Ok(obj!{"actors":n("actor"),"writers":n("writer"),"director":n("director")>0})
}
fn mediated(x:&V)->Res<J>{Ok(compare(keyed(&x.arity(1)?[0],4)?.iter().map(|r|Ok((r[2].bit()?,1-r[1].bit()?,r[3].bit()? as f64))).collect::<Res<_>>()?))}
fn within(x:&V)->Res<J>{Ok(compare(rows(&x.arity(1)?[0],3)?.iter().map(|r|Ok((r[0].str()?,1-r[1].bit()?,r[2].bit()? as f64))).collect::<Res<_>>()?))}
fn chances(x:&V)->Res<J>{
 let x=x.arity(3)?;let(p,a,b)=(range(&x[0],1e-9,1.-1e-9)?,range(&x[1],-20.,20.)?,range(&x[2],-20.,20.)?);
 let f=|t:f64|1./(1.+(1.-p)/p*(-t).exp());let(u,v,w)=(f(a),f(b),f(a+b));Ok(obj!{"own":u,"team":v,"both":w,"excess":w-u-v+p})
}
fn main(){serve(|id,x|match &id[2..]{"C01.curve"=>curve(x),"C01.stages"=>stages(x),"C02.record"=>record(x),"C02.mediated"=>mediated(x),"C02.within"=>within(x),"C02.chances"=>chances(x),_=>panic!("no rule {id}")})}
