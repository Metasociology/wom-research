fn act(x:&V)->Res<J>{
 let x=x.arity(7)?;let mut who=names(&x[0])?;who.sort();let n=who.len();let m=at(&who,&x[4])?;let net=|k:usize|graph(&who,&rows(&x[k],2)?,false);let(old,now,hidden,met)=(net(1)?,net(2)?,net(3)?,net(6)?);
 for i in 0..n{for j in 0..n{if hidden[i][j]||met[i][j]{need(i!=m&&j!=m&&!old[i][j])?}if met[i][j]{need(old[m][i])?}}}
 let mut passed=vec![vec![false;n];n];for f in rows(&x[5],3)?{let(i,j)=(at(&who,&f[0])?,at(&who,&f[1])?);need(at(&who,&f[2])?==m&&i!=j&&old[m][i]&&old[m][j])?;passed[i][j]=true;passed[j][i]=true}
 let(mut pairs,mut before,mut after)=(vec![],0,0);
 for i in 0..n{for j in i+1..n{if now[m][i]&&now[m][j]&&!now[i][j]{after+=1}if old[m][i]&&old[m][j]&&!old[i][j]{
  let kind=match(hidden[i][j],now[i][j],met[i][j],passed[i][j]){(true,..)=>"undetermined",(_,true,true,_)=>"catalyst",(_,true,..)=>"closed without record",(_,_,true,_)=>"introduced, no tie yet",(_,_,_,true)=>"middleman",_=>"position only"};
  if !hidden[i][j]{before+=1}pairs.push(arr![who[i],who[j],kind])}}}
 Ok(obj!{"pairs":J::List(pairs),"before":before as i64,"after":after as i64})
}
fn ways(g:&Net,d:&[Option<usize>],s:usize)->Vec<f64>{let n=d.len();let mut c=vec![0.;n];c[s]=1.;for k in 1..n{for j in 0..n{if d[j]==Some(k){c[j]=(0..n).filter(|i|g[*i][j]&&d[*i]==Some(k-1)).map(|i|c[i]).sum()}}}c}
fn depend(x:&V)->Res<J>{
 let x=x.arity(3)?;let who=names(&x[0])?;let n=who.len();let g=graph(&who,&rows(&x[1],2)?,false)?;let m=at(&who,&x[2])?;let dm=steps(&g,m);let cm=ways(&g,&dm,m);let(mut through,mut lost)=(vec![],0i64);
 for a in (0..n).filter(|a|*a!=m){let d=steps(&g,a);let c=ways(&g,&d,a);let cut=steps_in(&g,a,&|j|j!=m);for b in (0..a).filter(|b|*b!=m){if let Some(far)=d[b]{if let(Some(p),Some(q))=(d[m],dm[b]){if p+q==far{through.push(c[m]*cm[b]/c[b])}}if cut[b].is_none(){lost+=1}}}}
 Ok(obj!{"through":total(&through),"lost":lost})
}
fn sides(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],2)?;let who=heads(&r)?;let side=r.iter().map(|v|v[1].str()).collect::<Res<Vec<_>>>()?;let ties=rows(&x[1],2)?;let g=graph(&who,&ties,false)?;let mut brokers=std::collections::BTreeSet::new();let mut count:std::collections::BTreeMap<(&str,&str),[i64;2]>=Default::default();
 let mut add=|i:usize,j:usize,k:usize|if side[i]!=side[j]{count.entry((side[i].min(side[j]),side[i].max(side[j]))).or_default()[k]+=1};
 for f in rows(&x[2],3)?{let(i,j,m)=(at(&who,&f[0])?,at(&who,&f[1])?,at(&who,&f[2])?);need(i!=j&&g[m][i]&&g[m][j])?;brokers.insert(m);add(i,j,0)}
 for t in &ties{let(i,j)=(at(&who,&t[0])?,at(&who,&t[1])?);if !brokers.contains(&i)&&!brokers.contains(&j){add(i,j,1)}}
 Ok(J::List(count.iter().map(|(k,v)|arr![k.0,k.1,v[0],v[1]]).collect()))
}
// Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
fn trust(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],4)?.iter().map(|r|Ok((r[1].bit()?,r[2].bit()?,number(&r[3])?))).collect::<Res<Vec<_>>>()?;let at=|g:i64,c:i64|mean(&r.iter().filter(|v|v.0==g&&v.1==c).map(|v|v.2-r[0].2).collect::<Vec<_>>());let cost=|c:i64|at(1,c).zip(at(0,c)).map(|p|p.0-p.1);
 Ok(obj!{"cohesive":cost(1),"loose":cost(0),"difference":cost(1).zip(cost(0)).map(|p|p.0-p.1)})
}
fn main(){serve(|id,x|match &id[2..]{"F15.act"=>act(x),"F15.depend"=>depend(x),"F15.sides"=>sides(x),"F15.trust"=>trust(x),_=>panic!("no rule {id}")})}
