use std::collections::{BTreeMap,BTreeSet};
const M:i64=1000000;
fn rows(x:&V,n:usize)->Res<Vec<&Vec<V>>>{x.list()?.iter().map(|r|r.arity(n)).collect()}
fn sample(x:&V,n:usize)->Res<Vec<&Vec<V>>>{let r=rows(x,n)?;need((1..=1000).contains(&r.len()))?;Ok(r)}
fn names(x:&V)->Res<Vec<&str>>{let v=x.list()?.iter().map(|s|s.str()).collect::<Res<Vec<_>>>()?;need(v.iter().collect::<BTreeSet<_>>().len()==v.len())?;Ok(v)}
fn index<'a>(r:&[&'a Vec<V>])->Res<BTreeMap<&'a str,&'a Vec<V>>>{let mut m=BTreeMap::new();for &v in r{need(m.insert(v[0].str()?,v).is_none())?}Ok(m)}
fn mean(v:&[f64])->Option<f64>{ratio(v.iter().sum(),v.len()as f64)}
fn gap(a:&[f64],b:&[f64])->Option<f64>{Some(mean(a)?-mean(b)?)}
fn moves(x:&V)->Res<J>{
 let x=x.arity(4)?;let city=names(&x[0])?;let z=x[1].str()?;let wide=x[3].flag()?;need(city.contains(&z))?;let(mut i,mut o)=(0i64,0i64);
 for r in rows(&x[2],4)?{let(a,b,head,n)=(r[0].str()?,r[1].str()?,r[2].flag()?,r[3].count()?);
  if !head||a==b||!wide&&!(city.contains(&a)&&city.contains(&b)){continue}
  if b==z{i+=n}
  if a==z{o+=n}
  need(i.max(o)<=MAX)?;}
 Ok(obj!{"inbound":i,"outbound":o,"net":i-o})
}
fn nonmembers(x:&V)->Res<J>{
 let x=x.arity(3)?;let(n,m,h)=(x[0].upto(M)?,x[1].upto(M)?,x[2].upto(M)?);need(n>0&&m<=n&&h<=n)?;let rest=n-m;
 Ok(arr![ratio((h-m).max(0)as f64,rest as f64),ratio(rest.min(h)as f64,rest as f64)])
}
fn arcs(x:&V,directed:bool)->Res<BTreeSet<(&str,&str)>>{
 let mut s=BTreeSet::new();for r in rows(x,2)?{let(a,b)=(r[0].str()?,r[1].str()?);need(a!=b)?;s.insert(if directed||a<b{(a,b)}else{(b,a)});}Ok(s)
}
fn closure(x:&V)->Res<J>{
 let x=x.arity(2)?;let p=arcs(&x[0],false)?;if x[1].is_null(){return Ok(obj!{"eligible":p.len(),"closed":J::Null})}
 let q=arcs(&x[1],false)?;Ok(obj!{"eligible":p.len(),"closed":p.intersection(&q).count()})
}
fn support(x:&V)->Res<J>{
 let x=x.arity(1)?;let(mut s,mut p,mut j)=(0,0,0);
 for r in rows(&x[0],4)?{let k=(r[0].bit()?+r[1].bit()?+(r[2].upto(9)?>=3)as i64>=2)as i64;let h=r[3].bit()?;s+=k;p+=h;j+=k*h}
 Ok(obj!{"strong":s,"providers":p,"joint":j,"helpGivenStrong":ratio(j as f64,s as f64),"strongGivenHelp":ratio(j as f64,p as f64)})
}
fn loan(x:&V)->Res<J>{
 let x=x.arity(2)?;let got=x[1].bit()?==1;let r=rows(&x[0],3)?;index(&r)?;let(mut w,mut can)=(0,false);
 for v in r{let(a,b)=(v[1].bit()?,v[2].bit()?);w+=a;can|=a*b==1}
 Ok(obj!{"willing":w,"feasible":can,"received":got,"unlisted":got&&!can})
}
fn resources(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=rows(&x[0],2)?;let m=index(&r)?;let s=r.iter().map(|v|v[1].upto(100)).collect::<Res<Vec<_>>>()?;
 let u=if x[1].is_null(){None}else{Some(m.get(x[1].str()?).ok_or(Reject)?[1].upto(100)?)};
 Ok(obj!{"reachable":s.into_iter().max(),"mobilized":u})
}
fn attainment(x:&V)->Res<J>{
 let x=x.arity(1)?;let mut g=[vec![],vec![],vec![]];
 for r in rows(&x[0],2)?{let k=match r[0].str()?{"formal"=>0,"low"=>1,"high"=>2,_=>return Err(Reject)};g[k].push(r[1].upto(100)?as f64)}
 Ok(obj!{"between":gap(&g[1..].concat(),&g[0]),"within":gap(&g[2],&g[1])})
}
fn dimensions(x:&V)->Res<J>{
 let x=x.arity(1)?;let r=rows(&x[0],2)?;let(mut a,mut b,mut j)=(0,0,0);for v in &r{let(p,q)=(v[0].bit()?,v[1].bit()?);a+=p;b+=q;j+=p*q}
 Ok(obj!{"n":r.len(),"local":a,"across":b,"joint":j})
}
fn change(x:&V)->Res<J>{
 let x=x.arity(2)?;let mut reports=vec![];let mut w=vec![];
 for v in x{let r=rows(v,3)?;need(r.len()<=5)?;let mut s=0;for t in &r{t[1].bit()?;s+=t[2].bit()?}reports.push(s);w.push(index(&r)?)}
 let(mut kept,mut moved,mut told)=(0,0,0);
 for(k,p)in &w[0]{if let Some(q)=w[1].get(k){kept+=1;if p[1].bit()?!=q[1].bit()?{moved+=1}else if p[2].bit()?!=q[2].bit()?{told+=1}}}
 Ok(obj!{"reports":reports,"exits":w[0].len()-kept,"entries":w[1].len()-kept,"behavior":moved,"reportsOnly":told})
}
fn exchange(x:&V)->Res<J>{
 let x=x.arity(1)?;let mut seen:Vec<&str>=vec![];let mut due=0;
 for v in x[0].list()?{let e=v.str()?;need(!seen.contains(&"end"))?;
  due+=match e{"promise"=>1,"withdraw"=>-1,"A>B"|"B>A"|"close"|"time"|"end"=>0,_=>return Err(Reject)};need(due>=0)?;seen.push(e)}
 let has=|s|seen.contains(&s);
 Ok(obj!{"phases":seen.clone(),"reciprocal":has("A>B")&&has("B>A"),"intensive":has("close")&&has("time"),"endpoint":if has("end"){"observed"}else{"censored"}})
}
fn perception(x:&V)->Res<J>{
 let x=x.arity(3)?;let ego=x[0].str()?;let r=arcs(&x[1],true)?;let s=arcs(&x[2],true)?;
 Ok(obj!{"outgoing":r.iter().filter(|e|e.0==ego).count(),"incoming":r.iter().filter(|e|e.1==ego).count(),"added":s.difference(&r).count(),"omitted":r.difference(&s).count()})
}
fn composition(x:&V)->Res<J>{
 let x=x.arity(2)?;let ego=x[0].str()?;let a=x[1].list()?.iter().map(|v|v.str()).collect::<Res<Vec<_>>>()?;let n=a.len();need(n<=5)?;
 let t:usize=(0..n).map(|i|a[..i].iter().filter(|q|**q!=a[i]).count()).sum();
 Ok(obj!{"egoDifference":ratio(a.iter().filter(|q|**q!=ego).count()as f64,n as f64),"pairDifference":ratio(t as f64,(n*n.saturating_sub(1)/2)as f64)})
}
fn opportunities(x:&V)->Res<J>{
 let s=x.arity(4)?.iter().map(names).collect::<Res<Vec<_>>>()?;for g in &s{need(g.iter().all(|t|s[0].contains(t)))?}
 let closed:Vec<_>=s[0].iter().filter(|t|!s[1].contains(t)&&s[2].contains(t)).collect();
 Ok(obj!{"openBefore":s[0].len()-s[1].len(),"openAfter":s[0].len()-s[2].len(),"closed":closed.len(),"introducedAndClosed":closed.iter().filter(|t|s[3].contains(t)).count()})
}
fn quadratic(x:&V)->Res<J>{
 let x=x.arity(5)?;let(b,c,lo,hi,lag)=(x[0].real()?,x[1].real()?,x[2].real()?,x[3].real()?,x[4].count()?);need(0.<=lo&&lo<hi&&c<=0.)?;
 if lag!=1{return Ok(J::Null)}
 Ok(match(b+2.*c*lo>0.,b+2.*c*hi<0.){(true,true)=>"interior peak",(true,false)=>"increasing",(false,true)=>"decreasing",_=>"flat"}.into())
}
fn billing(x:&V)->Res<J>{
 let x=x.arity(6)?;let z=x[0].str()?;let now=names(&x[2])?;let(p,w,d)=(x[3].count()?,x[4].count()?,x[5].flag()?);let at=now.iter().position(|t|*t==z).ok_or(Reject)?;need(p<now.len()as i64)?;
 let mut n=0;for r in rows(&x[1],2)?{let y=r[0].count()?;let cast=names(&r[1])?;if let(true,Some(i))=((1..=5).contains(&y),cast.iter().position(|t|*t==z)){n+=cast.len()-1-i}}
 Ok(obj!{"incoming":n,"eligible":at<10,"teamLogOdds":(at<10).then_some((163*p+359*w+1224*d as i64)as f64/1000.)})
}
fn retention(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=rows(&x[0],2)?;index(&r)?;let mut s=Some(0);
 for v in &r{if v[1].is_null(){s=None}else{let k=v[1].upto(4)?;need(k>=1)?;s=s.map(|t|t+k)}}
 let t=x[1].list()?.iter().map(|v|v.flag()).collect::<Res<Vec<_>>>()?;let stop=t.iter().position(|v|!v);
 Ok(obj!{"n":r.len(),"score":s,"relativeHazard":s.map(|v|(-0.103*v as f64).exp()),"time":stop.map_or(t.len(),|i|i+1),"event":stop.is_some()})
}
fn top(x:&V,k:i64)->Res<Vec<usize>>{
 let l=x.list()?;let mut deg=vec![0;l.len()];
 for(i,r)in l.iter().enumerate(){let mut s=BTreeSet::new();need(r.len()?<=5)?;for v in r.list()?{let j=v.upto(l.len()as i64-1)?as usize;need(j!=i&&s.insert(j))?;deg[j]+=1}}
 Ok((0..l.len()).filter(|&j|deg[j]>0&&(deg.iter().filter(|d|**d>deg[j]).collect::<BTreeSet<_>>().len()as i64)<k).collect())
}
fn nominations(x:&V)->Res<J>{
 let x=x.arity(3)?;let k=x[2].count()?;need(k>0&&x[0].len()?==x[1].len()?)?;let(p,q)=(top(&x[0],k)?,top(&x[1],k)?);
 let both:Vec<usize>=p.iter().copied().filter(|j|q.contains(j)).collect();Ok(obj!{"study":p,"friendship":q,"overlap":both})
}
fn destinations(x:&V)->Res<J>{
 let x=x.arity(2)?;let n=x[0].len()?;let cut=x[1].count()?;need(cut>0)?;
 let m=rows(&x[0],n)?.into_iter().map(|r|r.iter().map(|v|v.count()).collect::<Res<Vec<_>>>()).collect::<Res<Vec<_>>>()?;for i in 0..n{need(m[i][i]==0)?}
 let mut out=vec![];
 for j in 0..n{let s=m.iter().map(|r|r[j]as i128).sum::<i128>();need(s<=MAX as i128)?;let from:Vec<usize>=(0..n).filter(|&i|m[i][j]>=cut).collect();
  let p:usize=from.iter().map(|&i|(0..n).filter(|&h|h!=j&&m[h][i]>=cut).count()).sum();out.push(obj!{"students":s as i64,"origins":from.len(),"paths":p})}
 Ok(J::List(out))
}
fn efficacy(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=sample(&x[0],2)?;let(n,k)=(x[1].upto(M)?,x[2].upto(M)?);need(k<=n)?;let(mut a,mut b)=(0,0);for v in &r{a+=v[0].bit()?;b+=v[1].bit()?}
 let t=r.len()as f64;Ok(arr![a as f64/t,b as f64/t,ratio(k as f64,n as f64)])
}
fn groups(x:&V)->Res<J>{
 let x=x.arity(3)?;let cut=x[1].upto(M)?;let d=x[2].arity(2)?;let(u,v)=(d[0].real()?,d[1].real()?);need(u.abs()<=10.&&v.abs()<=10.)?;let mut w=[0;3];
 for r in sample(&x[0],3)?{let(n,g,k)=(r[0].upto(M)?,r[1].str()?,r[2].upto(M)?);need(k>0&&g.len()==3&&g.chars().all(|c|c=='S'||c=='D'))?;
  w[match g{_ if n<cut=>2,"SSS"=>0,"DDD"=>1,_=>2}]+=k}
 let t=w.iter().sum::<i64>()as f64;Ok(arr![w.iter().map(|k|*k as f64/t).collect::<Vec<_>>(),arr![-0.151*u,-0.053*v]])
}
fn cessation(x:&V)->Res<J>{
 let x=x.arity(4)?;let g=x[0].str()?;let e=x[1].arity(2)?;let env=[e[0].upto(M)?,e[1].upto(M)?];let(k,n)=(x[2].upto(M)?,x[3].upto(M)?);
 need((g=="shared"||g=="influence")&&env[0]+env[1]>0&&n>0&&k<=n)?;let mut obs=[0i64;4];let mut forced=[0i64;2];
 for u in 0..2usize{for err in 0..2usize{let w=env[u]*if err==0{n-k}else{k};obs[2*u+(u^err)]+=w;for a in 0..2{forced[a]+=w*((if g=="shared"{u}else{a})^err)as i64}}}
 let t=obs.iter().sum::<i64>()as f64;Ok(arr![obs.to_vec(),arr![forced[0]as f64/t,forced[1]as f64/t]])
}
fn ageing(x:&V)->Res<J>{
 let x=x.arity(2)?;let cut=x[1].upto(M)?;need(cut>=45)?;let mut z:[Vec<f64>;5]=Default::default();
 for r in sample(&x[0],8)?{let v=r.iter().map(|c|c.upto(M)).collect::<Res<Vec<_>>>()?;need(45<=v[0]&&v[0]<=v[1]&&(1..=4).contains(&v[6])&&(1..=4).contains(&v[7]))?;
  if v[1]>=cut{z[1].push(v[3]as f64)}
  if v[0]<cut{continue}
  let d=(v[3]-v[2])as f64;z[0].push(v[2]as f64);z[2].push(d);if v[5]<v[4]{z[3].push(d)}if v[7]>v[6]{z[4].push(d)}}
 Ok(arr![gap(&z[1],&z[0]),mean(&z[2]),mean(&z[3]),mean(&z[4])])
}
fn roles(x:&V)->Res<J>{
 let x=x.arity(3)?;let(o,wave)=(x[1].upto(9)?,x[2].bit()?);let mut s=BTreeSet::new();
 for r in sample(&x[0],2)?{let g=r[0].str()?;let min=match g{"child"=>2,"club"=>1,_=>return Err(Reject)};if r[1].upto(2)?>=min{s.insert(g);}}
 let d=o+s.len()as i64;Ok(arr![d,(d<11).then_some(6+2*wave-2*d)])
}
fn community(x:&V)->Res<J>{
 let x=x.arity(1)?;let(mut trust,mut g)=(vec![],[vec![],vec![]]);
 for r in sample(&x[0],3)?{let mut a=vec![];for v in r[0].arity(5)?{if !v.is_null(){let k=v.upto(4)?;need(k>=1)?;a.push(k as f64)}}
  let(s,y)=(r[1].bit()?,r[2].bit()?);if a.len()>=3{trust.push(mean(&a).unwrap());g[s as usize].push(y as f64)}}
 Ok(arr![mean(&trust),mean(&g.concat()),mean(&g[0]).zip(mean(&g[1])).map(|(p,q)|(p+q)/2.)])
}
fn main(){serve(|id,x|match &id[2..]{"C07"=>moves(x),"C09"=>nonmembers(x),"F06"=>closure(x),"R05"=>support(x),"F10"=>loan(x),"F11"=>resources(x),"F12"=>attainment(x),"F17"=>dimensions(x),
 "R13"=>change(x),"R07"=>exchange(x),"R22"=>perception(x),"R03"=>composition(x),"F15"=>opportunities(x),"C01"=>quadratic(x),"C02"=>billing(x),"C04"=>retention(x),"C05"=>nominations(x),"C06"=>destinations(x),
 "C23"=>efficacy(x),"C10"=>groups(x),"C12"=>cessation(x),"C16"=>ageing(x),"C15"=>roles(x),"C11"=>community(x),_=>panic!("no rule {id}")})}
