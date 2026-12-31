use std::collections::BTreeMap;
fn moves(x:&V)->Res<J>{
 let x=x.arity(2)?;let age=if x[1].is_null(){None}else{Some(x[1].str()?)};let mut seen=age.is_none();let mut total:BTreeMap<&str,(i64,i64)>=BTreeMap::new();
 for r in rows(&x[0],4)?{let(a,b,g,n)=(r[0].str()?,r[1].str()?,r[2].str()?,whole(&r[3])?);total.entry(a).or_default();total.entry(b).or_default();
  if age.is_none()||age==Some(g){seen=true;if a!=b{total.get_mut(b).unwrap().0+=n;total.get_mut(a).unwrap().1+=n}}}
 need(seen)?;Ok(J::List(total.into_iter().map(|(k,(i,o))|arr![k,i,o,i-o]).collect()))
}
fn position(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],4)?;need(!r.is_empty())?;let who=heads(&r)?;let n=r.iter().map(|a|a[1..].iter().map(whole).collect::<Res<Vec<i64>>>()).collect::<Res<Vec<_>>>()?;
 let lead=|k:usize|{let top=n.iter().map(|a|a[k]).max();let mut s:Vec<&str>=(0..n.len()).filter(|i|Some(n[*i][k])==top).map(|i|who[i]).collect();s.sort();J::List(s.into_iter().map(J::from).collect())};
 Ok(obj!{"residents":lead(0),"arrivals":lead(1),"departures":lead(2),"net":(0..n.len()).map(|i|arr![who[i],n[i][1]-n[i][2]]).collect::<Vec<J>>()})
}
fn composition(x:&V)->Res<J>{Ok(compare(keyed(&x.arity(1)?[0],4)?.iter().map(|r|Ok((r[2].str()?,1-r[1].bit()?,r[3].bit()? as f64))).collect::<Res<_>>()?))}
fn pathway(x:&V)->Res<J>{
 let x=x.arity(3)?;let(a,c,b)=(range(&x[0],-1.,1.)?,range(&x[1],-1.,1.)?,range(&x[2],-1.,1.)?);
 need(a.abs()<1.&&fits(a,b,c))?;let(rest,second)=(exact(&[1.,1.,a,-a]),exact(&[b,1.,a,-c]));let second=second/rest;
 Ok(obj!{"direct":exact(&[c,1.,a,-b])/rest,"second":second,"through":a*second})
}
// Whether 1+2abc-a*a-b*b-c*c+1e-12 is nought or more, from every digit of the numbers as written. Near one a float would lose them.
fn fits(a:f64,b:f64,c:f64)->bool{
 let mut z=vec![0i64;1100];              // the digit of 1e-1000 comes first
 for(w,xs)in[(1,[1.,1.,1.]),(2,[a,b,c]),(-1,[a,a,1.]),(-1,[b,b,1.]),(-1,[c,c,1.]),(1,[1e-12,1.,1.])]{
  let(mut d,mut last)=(vec![w as i64],1000);if xs.contains(&0.){continue}
  for x in xs{let(f,p)=written(x);last+=p;let mut e=vec![0;d.len()+f.len()-1];for(i,u)in d.iter().enumerate(){for(j,v)in f.iter().rev().enumerate(){e[i+j]+=u*v}}d=e}
  let turned=xs.iter().filter(|x|**x<0.).count()%2==1;for(i,u)in d.iter().enumerate(){z[last as usize+i]+=if turned{-u}else{*u}}
 }
 for k in 0..1099{z[k+1]+=z[k].div_euclid(10);z[k]=z[k].rem_euclid(10)}
 z[1099]>=0
}
fn main(){serve(|id,x|match &id[2..]{"C07.moves"=>moves(x),"C07.position"=>position(x),"C09.composition"=>composition(x),"C09.pathway"=>pathway(x),_=>panic!("no rule {id}")})}
