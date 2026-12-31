use std::collections::{BTreeMap,BTreeSet};
fn network(x:&V)->Res<J>{
 let mut seen=vec![];let(mut sure,mut maybe)=(vec![],vec![]);
 for r in rows(&x.arity(1)?[0],4)?{let role=r[0].str()?;let k=at(&["tie","club"],&r[1])?;seen.push((role,r[2].str()?));let n=opt(&r[3],|v|range(v,0.,366.))?;let often=n.map(|n|n>=[24.,12.][k]);if often==Some(true){sure.push(role)}if often!=Some(false){maybe.push(role)}}
 distinct(&seen)?;let kinds=|v:&Vec<&str>|v.iter().collect::<BTreeSet<_>>().len();Ok(obj!{"size":arr![sure.len(),maybe.len()],"diversity":arr![kinds(&sure),kinds(&maybe)]})
}
fn change(p:&[(f64,f64)])->Option<f64>{ratio(total(&p.iter().flat_map(|v|[v.1,-v.0]).collect::<Vec<_>>()),p.len()as f64)}
fn less(a:Option<f64>,b:Option<f64>)->Option<f64>{Some(a?-b?)}
fn added(x:&V)->Res<J>{
 let mut g:[Vec<(f64,f64)>;4]=Default::default();
 for r in keyed(&x.arity(1)?[0],7)?{let w=r[1..5].iter().map(whole).collect::<Res<Vec<_>>>()?;need(w[0]<=w[2]&&w[1]<=w[3])?;g[if w[1]>w[0]{0}else if w[1]<w[0]||w[3]<w[2]{3}else if w[3]>w[2]{1}else{2}].push((number(&r[5])?,number(&r[6])?))}
 let b=change(&g[2]);Ok(obj!{"newRole":less(change(&g[0]),b),"sameRoles":less(change(&g[1]),b),"other":g[3].len()})
}
fn trajectory(x:&V)->Res<J>{let x=x.arity(2)?;let d=range(&x[0],0.,8.)?;let b=509.+61.*range(&x[1],0.,6.)?;Ok(obj!{"turn":b/152.,"againstNone":d*(b-76.*d)/1000.,"yearly":(61.*d-491.)/1000.})}
// Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
fn about(d:&[f64],unit:f64)->Vec<f64>{let u:Vec<f64>=d.iter().map(|v|v/unit).collect();let m=mean(&u).unwrap_or(0.);u.iter().map(|v|v-m).collect()}
fn most(d:&[f64])->f64{d.iter().fold(0.,|t,v|v.abs().max(t))}
fn dot(a:&[f64],b:&[f64])->f64{total(&a.iter().zip(b).map(|(p,q)|p*q).collect::<Vec<_>>())}
fn correlation(x:&[f64],y:&[f64])->Option<f64>{let(p,q)=(most(x),most(y));if p==0.||q==0.{return None}let(u,v)=(about(x,p),about(y,q));Some(dot(&u,&v)/(dot(&u,&u).sqrt()*dot(&v,&v).sqrt()))}
fn items(x:&V)->Res<J>{
 let r=rows(&x.arity(1)?[0],2)?.iter().map(|p|Ok((number(&p[0])?,number(&p[1])?))).collect::<Res<Vec<_>>>()?;let a:Vec<f64>=r.iter().map(|p|p.0-r[0].0).collect();let b:Vec<f64>=r.iter().map(|p|p.1-r[0].1).collect();
 let t:Vec<f64>=a.iter().zip(&b).map(|(p,q)|p+q).collect();Ok(obj!{"included":if r.iter().all(|p|exact(&[p.0,1.,p.1,1.,r[0].0,-1.,r[0].1,-1.])==0.){None}else{correlation(&a,&t)},"excluded":correlation(&a,&b)})
}
fn apart(x:&V)->Res<J>{
 let mut m:BTreeMap<&str,Vec<Vec<f64>>>=BTreeMap::new();for r in keyed(&x.arity(1)?[0],8)?{m.entry(r[1].str()?).or_default().push(r[2..].iter().map(number).collect::<Res<_>>()?)}
 Ok(J::List(m.iter().map(|(g,v)|{let c=|k:usize|change(&v.iter().map(|r|(r[k],r[k+1])).collect::<Vec<_>>());arr![*g,c(0),c(2),c(4),v.iter().filter(|r|r[1]<r[0]&&r[3]<r[2]).count()as f64/v.len()as f64]}).collect()))
}
fn slope(groups:&[Vec<(f64,f64)>])->Option<f64>{
 let d:Vec<(Vec<f64>,Vec<f64>)>=groups.iter().map(|g|g.iter().map(|v|(v.0-g[0].0,v.1-g[0].1)).unzip()).collect();let p=d.iter().map(|g|most(&g.0)).fold(0.,f64::max);let q=d.iter().map(|g|most(&g.1)).fold(0.,f64::max);
 if p==0.{return None}if q==0.{return Some(0.)}let(mut xy,mut xx)=(vec![],vec![]);for(a,b)in &d{let u=about(a,p);xy.push(dot(&u,&b.iter().map(|v|v/q).collect::<Vec<_>>()));xx.push(dot(&u,&u))}Some(total(&xy)/total(&xx)*(q/p))
}
fn fixed(x:&V)->Res<J>{
 let mut by:BTreeMap<&str,Vec<(f64,f64)>>=BTreeMap::new();let mut all=vec![];for r in rows(&x.arity(1)?[0],3)?{let v=(number(&r[1])?,number(&r[2])?);by.entry(r[0].str()?).or_default().push(v);all.push(v)}
 let g:Vec<_>=by.into_values().collect();Ok(obj!{"within":slope(&g),"pooled":slope(&[all]),"repeated":g.iter().filter(|g|g.len()>1).count()})
}
fn periods(x:&V)->Res<J>{
 let v=[[42,46,-88,68,4092,396,7054,1000],[107,60,-37,61,6332,503,6074,882],[37,70,-2,67,8651,480,7774,692]][at(&["45-64","65-74","75+"],&x.arity(1)?[0])?];let p=|i:usize|arr![v[i]as f64/1e4,v[i+1]as f64/1e4];
 Ok(obj!{"socializing":arr![p(0),p(2)],"loneliness":arr![p(4),p(6)],"change":(v[6]-v[4])as f64/1e4})
}
fn main(){serve(|id,x|match &id[2..]{"C15.network"=>network(x),"C15.added"=>added(x),"C15.trajectory"=>trajectory(x),"C16.items"=>items(x),"C16.apart"=>apart(x),"C16.fixed"=>fixed(x),"C16.periods"=>periods(x),_=>panic!("no rule {id}")})}
