// Three comparison programs as functions of their inputs. A request is [operation, parameters].
use std::collections::{BTreeMap,BTreeSet};
const TOP:i64=(1<<53)-1;
const ROLES:[&str;6]=["coordinator","representative","itinerant","gatekeeper","liaison","unknown"];
fn group(v:&V)->Res<Option<&str>>{opt(v,V::str)}
fn role(a:Option<&str>,b:Option<&str>,c:Option<&str>)->usize{match(a,b,c){(Some(a),Some(b),Some(c))=>match(a==b,b==c,a==c){(true,true,_)=>0,(true,..)=>1,(_,_,true)=>2,(_,true,_)=>3,_=>4},_=>5}}
fn tally(v:&V)->Res<J>{
 let g=all(v,group)?;need(g.len()<=8)?;distinct(&g)?;let mut n=[0i64;6];
 for a in &g{for b in &g{for c in &g{n[role(*a,*b,*c)]+=1}}}
 Ok(obj!{"coordinator":n[0],"representative":n[1],"itinerant":n[2],"gatekeeper":n[3],"liaison":n[4],"unknown":n[5]})
}
fn pairs(v:&V)->Res<J>{
 let mut n=[0i64;4];
 for r in rows(v,2)?{
  let p=r.iter().map(|q|{let q=q.arity(2)?;Ok((q[0].str()?,q[1].str()?))}).collect::<Res<Vec<_>>>()?;let(near,apart)=(p[0].0==p[1].0,p[0].1!=p[1].1);
  n[0]+=1;n[1]+=near as i64;n[2]+=apart as i64;n[3]+=(near&&apart)as i64;
 }
 let part=|k:usize|ratio(n[k]as f64,n[0]as f64);
 Ok(obj!{"same_area":part(1),"different_job":part(2),"both":part(3)})
}
fn matrix(m:&V,who:&V)->Res<J>{
 let n=m.list()?.len();need((1..=30).contains(&n))?;let who=who.upto(n as i64-1)?as usize;let(mut came,mut went)=(0i64,0i64);
 for(i,r)in rows(m,n)?.iter().enumerate(){for(j,x)in r.iter().enumerate(){if x.upto(1)?==1{need(i!=j)?;came+=(j==who)as i64;went+=(i==who)as i64}}}
 Ok(obj!{"in":came,"out":went})
}
fn choices(n:&V,ties:&V,who:&V)->Res<J>{
 let n=names(n)?;let g=graph(&n,&rows(ties,2)?,true)?;let k=at(&n,who)?;
 Ok(obj!{"in":g.iter().filter(|r|r[k]).count()as i64,"out":g[k].iter().filter(|x|**x).count()as i64})
}
fn claims(v:&V)->Res<J>{
 let mut seen=BTreeSet::new();let mut by:BTreeMap<&str,(i64,i64)>=BTreeMap::new();
 for r in rows(v,3)?{let(place,claim,n)=(r[0].str()?,r[1].str()?,r[2].upto(TOP)?);need(seen.insert((place,claim)))?;let e=by.entry(claim).or_insert((n,n));*e=(e.0.min(n),e.1.max(n))}
 Ok(J::List(by.iter().filter(|(_,e)|e.1>e.0).map(|(k,e)|arr![*k,e.1-e.0]).collect()))
}
// The person whose friends are counted belongs to the group but not to the friends.
fn scene(v:&[V])->Res<(Option<f64>,f64,Option<f64>,Option<f64>)>{
 let n=v.iter().map(|x|x.upto(TOP)).collect::<Res<Vec<_>>>()?;let(m,h,f,g)=(n[0],n[1],n[2],n[3]);need(g<=h&&g<=f&&f-g<=m-h-1)?;
 let(p,e)=(ratio(g as f64,f as f64),h as f64/m as f64);Ok((p,e,p.map(|p|2.*p),p.filter(|_|h>0).map(|p|1.-p/e)))
}
fn table(v:&V)->Res<J>{
 let mut r=keyed(v,5)?;r.sort_by(|a,b|a[0].str().ok().cmp(&b[0].str().ok()));
 r.iter().map(|r|{let(p,e,t,b)=scene(&r[1..])?;Ok(obj!{"scenario":r[0].str()?,"p":p,"e":e,"twice_p":t,"bias":b})}).collect::<Res<Vec<J>>>().map(J::List)
}
// y(u,a) is attendance on the second day for the invitation u and attendance a on the first.
fn world(y:impl Fn(usize,usize)->f64)->J{
 let rate=|a|(y(0,a)+y(1,a))/2.;
 obj!{"observed_AB":arr![arr![0i64,y(0,0)],arr![1i64,y(1,1)]],"B_rate_if_A_0":rate(0),"B_rate_if_A_1":rate(1),"difference":rate(1)-rate(0)}
}
fn rates(v:&V)->Res<J>{v.arity(2)?;let t=all(v,|r|{r.arity(2)?;all(r,share)})?;Ok(world(|u,a|t[u][a]))}
fn story(v:&V)->Res<J>{match v.str()?{"common_cause"=>Ok(world(|u,_|u as f64)),"influence"=>Ok(world(|_,a|a as f64)),_=>Err(Reject)}}

fn main(){serve(|id,x|{
 let x=x.arity(2)?;let(op,p)=(x[0].str()?,x[1].list()?);
 match(&id[2..],op,p.len()){
  ("compare","role",1)=>{let t=p[0].arity(3)?;Ok(J::from(ROLES[role(group(&t[0])?,group(&t[1])?,group(&t[2])?)]))}
  ("compare","tally",1)=>tally(&p[0]),("compare","pairs",1)=>pairs(&p[0]),("compare","matrix",2)=>matrix(&p[0],&p[1]),("compare","choices",3)=>choices(&p[0],&p[1],&p[2]),("compare","claims",1)=>claims(&p[0]),
  ("exposure","measures",4)=>{let(p,e,t,b)=scene(p)?;Ok(obj!{"p":p,"e":e,"twice_p":t,"bias":b})}
  ("exposure","table",1)=>table(&p[0]),("twins","story",1)=>story(&p[0]),("twins","world",1)=>rates(&p[0]),_=>Err(Reject)}
})}
