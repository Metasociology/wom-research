// The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
use std::collections::{BTreeMap,BTreeSet,HashMap,HashSet};
type Rows=Vec<Vec<i64>>;
fn count(v:&V,lo:i64,hi:i64)->Res<i64>{let n=v.upto(hi)?;need(n>=lo)?;Ok(n)}
fn sized(v:&V,lo:usize,hi:usize)->Res<&Vec<V>>{let l=v.list()?;need(l.len()>=lo&&l.len()<=hi)?;Ok(l)}
fn reals(v:&V,lo:f64,hi:f64)->Res<Vec<f64>>{all(v,|x|range(x,lo,hi))}
fn counts(v:&V,lo:i64,hi:i64)->Res<Vec<i64>>{all(v,|x|count(x,lo,hi))}
fn three(v:&V,hi:i64)->Res<Vec<i64>>{v.arity(3)?;counts(v,0,hi)}
fn word<'a>(v:&'a V,ok:&[&str])->Res<&'a str>{let s=v.str()?;need(ok.contains(&s))?;Ok(s)}
fn pairs(v:&V)->Res<Vec<(&str,&str)>>{rows(v,2)?.iter().map(|r|Ok((r[0].str()?,r[1].str()?))).collect()}
fn less(a:f64,b:f64)->f64{exact(&[a,1.,b,-1.])}
fn plus(x:&[f64])->f64{exact(&x.iter().flat_map(|v|[*v,1.]).collect::<Vec<_>>())}
fn risk(x:f64)->f64{1./(1.+(-x).exp())}
fn pct(a:i64,b:i64)->Option<f64>{ratio(100.*a as f64,b as f64)}
fn sorted<T:Ord>(x:impl IntoIterator<Item=T>)->Vec<T>{x.into_iter().collect::<BTreeSet<_>>().into_iter().collect()}
fn permute(x:&[i64],n:usize)->Rows{if n==0{return vec![vec![]]}x.iter().flat_map(|a|{let rest:Vec<i64>=x.iter().copied().filter(|b|b!=a).collect();permute(&rest,n-1).into_iter().map(move|p|[vec![*a],p].concat())}).collect()}
fn near(k:i64,n:i64,printed:i64,unit:i64)->bool{(2*unit*k+n)/(2*n)==printed}   // half goes up
fn matching(n:i64,printed:i64,unit:i64)->Vec<i64>{(0..=n).filter(|k|near(*k,n,printed,unit)).collect()}
fn show(x:&[[bool;4]])->J{x.iter().map(|r|r.to_vec()).collect::<Vec<_>>().into()}

fn jobs(v:&V)->Res<Vec<Option<i64>>>{all(v,|x|opt(x,|y|y.upto(20)))}
fn people(v:&V,n:usize)->Res<Vec<(usize,usize)>>{
 let e=rows(v,2)?.iter().map(|r|Ok((r[0].upto(20)?as usize,r[1].upto(20)?as usize))).collect::<Res<Vec<_>>>()?;
 need(e.iter().all(|&(i,j)|i<n&&j<n&&i!=j))?;distinct(&e.iter().map(|&(i,j)|(i.min(j),i.max(j))).collect::<Vec<_>>())?;Ok(e)
}
fn across(e:&[(usize,usize)],jobs:&[Option<i64>],areas:&[Option<i64>])->i64{e.iter().filter(|(i,j)|areas[*i]==areas[*j]&&jobs[*i]!=jobs[*j]).count()as i64}
fn rates(v:&V)->Res<Vec<(f64,f64)>>{sized(v,1,20)?;rows(v,2)?.iter().map(|r|{let(a,n)=(whole(&r[0])?,count(&r[1],1,1000000)?);need(a<=n)?;Ok((a as f64,n as f64))}).collect()}

fn foundations(op:&str,p:&[V])->Res<J>{match(op,p){
 ("F06.profile",[cut,slope,at,target,h,n])=>{
  let(cut,slope,at,target,h,n)=(range(cut,-10.,10.)?,range(slope,-3.,3.)?,range(at,0.,5.)?,range(target,0.001,0.999)?,range(h,0.,4.)?,count(n,1,6)?);
  // The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
  let b=(1.-2.*target)*h.cosh();let root=(b*b+4.*(1.-target)*target).sqrt();let x=(if b>0.{2.*target/(root+b)}else{(root-b)/(2.*(1.-target))}).ln();
  Ok(obj!{"center":x-slope*at-cut,"rates":(0..n).map(|t|{let m=x+slope*(t as f64-at);50.*(risk(m-h)+risk(m+h))}).collect::<Vec<_>>(),"middle":100.*risk(x-slope*at)})}
 ("F06.steps",[t])=>{let t=counts(t,0,1000000)?;need(!t.is_empty())?;Ok(t.windows(2).map(|w|(w[1]-w[0])as f64/10.).collect::<Vec<_>>().into())}
 ("F02.recover",[n,t])=>{
  let n=count(n,1,1000)?;sized(t,1,6)?;let t=counts(t,0,1000)?;let pick=|ok:&dyn Fn(i64)->bool|->Rows{t.iter().map(|s|(0..=n).filter(|k|ok((2000*k-2*s*n).abs())).collect()).collect()};
  let fits=pick(&|d|d<n);Ok(obj!{"total":if fits.iter().all(|f|f.len()==1){Some(fits.iter().map(|f|f[0]).sum::<i64>())}else{None},"fits":fits,"boundary":pick(&|d|d==n)})}
 ("F02.splits",[f,l])=>{
  let(f,l)=(three(f,40)?,l.upto(120)?);need(f[2]>0&&f[0]+f[1]>0)?;let mut r:Rows=vec![];for a in 0..=f[0]{for b in 0..=f[1]{let c=l-a-b;if c>=0&&c<=f[2]{r.push(vec![a,b,c])}}}
  let gaps:Vec<f64>=sorted(r.iter().map(|x|x[2])).iter().map(|c|*c as f64/f[2]as f64-(l-c)as f64/(f[0]+f[1])as f64).collect();Ok(obj!{"count":r.len(),"total":f.iter().sum::<i64>(),"splits":r,"gaps":gaps})}
 ("F08.bounds",[t,c,h,s])=>{
  let(c,h,s)=(range(c,0.,1000.)?,range(h,0.,10.)?,range(s,0.,1.)?);need(c>h)?;sized(t,1,6)?;
  let b=rows(t,2)?.iter().map(|r|{let(n,y)=(count(&r[0],2,1000000)?as f64,range(&r[1],0.,100.)?);need(y>s)?;Ok(vec![(less(c,h)/plus(&[y,s])).ln()/n.ln(),(plus(&[c,h])/less(y,s)).ln()/n.ln()])}).collect::<Res<Vec<_>>>()?;
  Ok(obj!{"low":b.iter().map(|r|r[0]).fold(f64::MIN,f64::max),"high":b.iter().map(|r|r[1]).fold(f64::MAX,f64::min),"bounds":b})}
 ("F08.curve",[c,b,n])=>{let(c,b)=(range(c,0.01,1000.)?,range(b,0.2,3.)?);sized(n,1,6)?;Ok(obj!{"at":counts(n,1,1000000)?.iter().map(|n|c*(*n as f64).powf(-b)).collect::<Vec<_>>(),"cutoff":c.powf(1./b)})}
 ("F08.deviations",[c,b,seen])=>{let c=range(c,0.01,1000.)?;sized(b,1,4)?;sized(seen,1,6)?;let b=reals(b,0.2,3.)?;Ok(rows(seen,2)?.iter().map(|r|{let(n,v)=(count(&r[0],1,1000000)?as f64,range(&r[1],0.,1000.)?);Ok(b.iter().map(|x|(c*n.powf(-x)-v).abs()).collect::<Vec<_>>())}).collect::<Res<Vec<_>>>()?.into())}
 ("F20.reports",[known,nested])=>{
  known.arity(4)?;let(known,nested)=(all(known,|v|opt(v,V::flag))?,nested.flag()?);
  let r:Vec<[bool;4]>=(0..16).map(|m|[m&8>0,m&4>0,m&2>0,m&1>0]).filter(|r|(0..4).all(|i|known[i].map_or(true,|k|k==r[i]))&&(!nested||r[0]>=r[1]&&r[2]>=r[3])).collect();
  let o:Vec<Vec<bool>>=r.iter().map(|&[a,b,c,d]|vec![a&&b&&c&&d,a&&c||b&&d,(a||b)&&(c||d)]).collect();let differ:Vec<[bool;4]>=r.iter().zip(&o).filter(|(_,o)|o[1]!=o[2]).map(|(r,_)|*r).collect();
  Ok(obj!{"rows":show(&r),"counts":(0..3).map(|i|o.iter().filter(|o|o[i]).count()).collect::<Vec<_>>(),"differ":show(&differ),"distinct":sorted(o.clone()),"outcomes":o})}
 ("F20.openings",[x])=>Ok(all(x,V::str)?.iter().collect::<HashSet<_>>().len().into()),
 ("F17.contacts",[e,a,b])=>{let(a,b)=(jobs(a)?,jobs(b)?);need(a.len()==b.len()&&!a.contains(&None)&&!b.contains(&None))?;Ok(across(&people(e,a.len())?,&a,&b).into())}
 ("F17.assignments",[k,e,a,b])=>{
  let k=count(k,1,5)?;sized(a,0,12)?;let(mut a,b)=(jobs(a)?,jobs(b)?);need(a.len()==b.len()&&!b.contains(&None))?;let e=people(e,a.len())?;let blank:Vec<usize>=(0..a.len()).rev().filter(|i|a[*i].is_none()).collect();need(blank.len()<=4)?;
  let c:Vec<i64>=(0..k.pow(blank.len()as u32)).map(|m|{let mut m=m;for i in &blank{a[*i]=Some(m%k);m/=k}across(&e,&a,&b)}).collect();Ok(obj!{"distinct":sorted(c.clone()),"counts":c})}
 ("F10.rates",[r,w])=>{
  let(r,w)=(rates(r)?,rates(w)?);need(r.len()==w.len())?;let own=|r:&Vec<(f64,f64)>|r.iter().map(|x|x.0).sum::<f64>()/r.iter().map(|x|x.1).sum::<f64>();let s=total(&r.iter().zip(&w).map(|(x,y)|x.0*y.1/x.1).collect::<Vec<_>>())/w.iter().map(|x|x.1).sum::<f64>();
  Ok(obj!{"overall":own(&r),"standardized":s,"change":s-own(&w),"each":r.iter().map(|x|x.0/x.1).collect::<Vec<_>>()})}
 ("F11.joint",[r])=>{
  let level=|v:&V|Ok(match opt(v,V::str)?{None=>-1,Some("no")=>0,Some("yes*")=>1,Some("yes")=>2,_=>return Err(Reject)});let low=rows(r,2)?.iter().map(|r|{let(a,b)=(level(&r[0])?,level(&r[1])?);Ok(a.min(b))}).collect::<Res<Vec<i32>>>()?;
  let n=|k:i32|low.iter().filter(|v|**v>=k).count();Ok(obj!{"both":n(0),"strict":n(2),"inclusive":n(1)})}
 ("F11.block",[n,l,r,k])=>{
  let(n,l,r,k)=(n.upto(30)?,three(l,8)?,three(r,8)?,k.upto(8)?);let(x,y)=(l.iter().sum::<i64>(),r.iter().sum::<i64>());need(k<=x&&k<=y&&x+y-k<=n)?;let mut o=BTreeSet::new();
  // The four cells without a "no". The other reported pairs need a "no" on at least one side.
  for a in 0..=l[0].min(r[0]){for b in 0..=(l[0]-a).min(r[1]){for c in 0..=l[1].min(r[0]-a){for d in 0..=(l[1]-c).min(r[1]-b){
   let q=a+b+c+d;let(right,below)=((l[0]+l[1]-q).min(r[2]),(r[0]+r[1]-q).min(l[2]));if q<=k&&k<=q+right+below+(r[2]-right).min(l[2]-below){o.insert(vec![a,q]);}}}}}
  Ok(sorted(o).into())}
 ("F11.totals",[b])=>{
  let mut t:BTreeSet<Vec<i64>>=BTreeSet::from([vec![0,0]]);for x in sized(b,0,6)?{sized(x,1,12)?;let x=rows(x,2)?.iter().map(|r|Ok((r[0].upto(20)?,r[1].upto(20)?))).collect::<Res<Vec<_>>>()?;t=t.iter().flat_map(|s|x.iter().map(move|r|vec![s[0]+r.0,s[1]+r.1])).collect()}
  Ok(obj!{"totals":sorted(t.clone()),"strict":sorted(t.iter().map(|s|s[0])),"inclusive":sorted(t.iter().map(|s|s[1]))})}
 _=>Err(Reject)}}

// One for the person and alpha for each step further down. A circle has no end.
fn walk<'a>(a:&'a str,e:&[(&'a str,&'a str)],alpha:f64,known:&mut HashMap<&'a str,f64>,above:&mut Vec<&'a str>)->Res<f64>{
 need(!above.contains(&a))?;if let Some(v)=known.get(a){return Ok(*v)}
 above.push(a);let mut s=vec![];for x in e{if x.0==a{s.push(walk(x.1,e,alpha,known,above)?)}}above.pop();known.insert(a,1.+alpha*total(&s));Ok(known[a])
}
fn applications(op:&str,p:&[V])->Res<J>{match(op,p){
 ("F15.open",[x,d])=>{let(x,d)=(sorted(all(x,V::str)?),pairs(d)?);let mut n=0;for i in 0..x.len(){for j in 0..i{if !d.contains(&(x[i],x[j]))&&!d.contains(&(x[j],x[i])){n+=1}}}Ok(n.into())}
 ("F15.followups",[a,s,d])=>{
  sized(a,0,5)?;sized(s,0,5)?;let a=keyed(a,2)?.iter().map(|r|Ok((r[0].str()?,whole(&r[1])?))).collect::<Res<Vec<_>>>()?;let s=rows(s,2)?.iter().map(|r|Ok((whole(&r[0])?,r[1].str()?))).collect::<Res<Vec<_>>>()?;
  let d=rows(d,3)?.iter().map(|r|Ok((whole(&r[0])?,r[1].str()?,r[2].str()?))).collect::<Res<Vec<_>>>()?;distinct(&s.iter().map(|r|r.1).collect::<Vec<_>>())?;need(s.len()<=a.len())?;
  let mut o:Vec<usize>=permute(&(0..a.len()as i64).collect::<Vec<_>>(),s.len()).iter().map(|m|m.iter().map(|i|a[*i as usize]).zip(&s).collect::<Vec<_>>()).filter(|m|m.iter().all(|(q,s)|q.1<s.0)).map(|m|m.iter().filter(|(q,s)|d.iter().any(|d|d.0>s.0&&d.1==s.1&&d.2==q.0)).count()).collect();
  o.sort();Ok(o.into())}
 ("C01.ratio",[b,s,h])=>{let(b,s,h)=(range(b,0.,1e6)?,range(s,0.,1e6)?,range(h,0.,1e6)?);need(b.min(s)>h)?;Ok(obj!{"ratio":b/s,"range":vec![less(b,h)/plus(&[s,h]),plus(&[b,h])/less(s,h)]})}
 ("C02.scores",[c,alpha,repeat,ask])=>{
  sized(c,1,20)?;sized(ask,1,8)?;let(mut e,alpha)=(pairs(c)?,share(alpha)?);if !repeat.flag()?{let mut seen=HashSet::new();e.retain(|x|seen.insert(*x))}
  let mut known=HashMap::new();for x in &e{walk(x.0,&e,alpha,&mut known,&mut vec![])?;}Ok(all(ask,V::str)?.iter().map(|a|known.get(a).copied().ok_or(Reject)).collect::<Res<Vec<_>>>()?.into())}
 ("C02.odds",[x,b])=>{sized(x,0,10)?;let(s,b)=(plus(&reals(x,-20.,20.)?),share(b)?);need(b>0.&&b<1.)?;Ok(obj!{"log_odds_change":s,"odds_ratio":s.exp(),"new_pct":100.*risk((b/(1.-b)).ln()+s)})}
 ("C04.retention",[a,n,c])=>{let(a,n)=(whole(a)?,count(n,1,1000000)?);need(a<=n)?;Ok(obj!{"calculated_pct":pct(a,n),"hazard_ratio":range(c,-20.,20.)?.exp()})}
 ("C04.histories",[people,seen])=>{
  let people=people.upto(40)?;sized(seen,1,7)?;let seen=counts(seen,0,40)?;let(mut now,mut end)=(BTreeSet::from([(people,0)]),BTreeSet::new());
  for(w,&n)in seen.iter().enumerate(){let mut next=BTreeSet::new();
   for &(never,once)in &now{let often=people-never-once;for fresh in 0..=never.min(n){for second in 0..=once.min(n-fresh){if n-fresh-second<=often{next.insert((never-fresh,once+fresh-second));if w==seen.len()-1&&fresh==never{end.insert(vec![often+second,fresh]);}}}}}
   now=next}
  Ok(sorted(end).into())}
 ("C05.top",[who,ties,other,k,dense])=>{
  sized(who,1,12)?;let(who,other)=(names(who)?,names(other)?);need(who.len()==other.len()&&who.iter().all(|w|other.contains(w)))?;let g=graph(&who,&rows(ties,2)?,true)?;let(k,dense)=(k.upto(12)?as usize,dense.flag()?);
  let mut n:Vec<usize>=(0..who.len()).map(|j|g.iter().filter(|r|r[j]).count()).collect();let higher=|v:usize|{let h=n.iter().filter(|x|**x>v);if dense{h.collect::<HashSet<_>>().len()}else{h.count()}};
  let top:Vec<usize>=(0..n.len()).filter(|i|n[*i]>0&&higher(n[*i])<k).collect();let a=sorted(top.iter().map(|i|who[*i]));let b=sorted(top.iter().map(|i|other[*i]));let both:Vec<&str>=a.iter().copied().filter(|x|b.contains(x)).collect();
  n.retain(|v|*v>0);n.sort_by(|x,y|y.cmp(x));Ok(obj!{"incoming":n,"first":a,"second":b,"both":both})}
 ("C05.between",[who,ties])=>{
  sized(who,0,7)?;let who=names(who)?;let g=graph(&who,&rows(ties,2)?,true)?;let m=who.len();let d:Vec<_>=(0..m).map(|s|steps(&g,s)).collect();let mut ways=vec![vec![0f64;m];m];
  for s in 0..m{ways[s][s]=1.;for k in 1..m{for v in 0..m{if d[s][v]==Some(k as _){for u in 0..m{if d[s][u]==Some((k-1)as _)&&g[u][v]{ways[s][v]+=ways[s][u]}}}}}}
  Ok((0..m).map(|v|{let mut x=vec![];for s in 0..m{for t in 0..m{if s!=t&&s!=v&&t!=v{if let(Some(a),Some(b),Some(c))=(d[s][t],d[s][v],d[v][t]){if b+c==a{x.push(ways[s][v]*ways[v][t]/ways[s][t])}}}}}total(&x)}).collect::<Vec<_>>().into())}
 ("C06.inflow",[x,h,c])=>{let(x,h,c)=(all(x,whole)?,whole(h)?,count(c,1,1000000)?);need(x.iter().all(|v|*v>=c))?;let(n,s)=(x.len()as i64,x.iter().sum::<i64>());Ok(obj!{"origins_at_threshold":n,"origins_with_arrivals":vec![n,if c>1{n+h}else{n}],"students":vec![s,s+h*(c-1)]})}
 ("C06.minimum",[n,s])=>{let n=count(n,1,20000)?;sized(s,1,5)?;Ok(counts(s,1,1000)?.iter().map(|s|n*(s-1)/(100*s)+1).collect::<Vec<_>>().into())}
 ("C06.scores",[f,cut,beta,ask,into])=>{
  let(cut,beta,into)=(whole(cut)?,range(beta,-1.,1.)?,into.flag()?);sized(ask,0,8)?;let f=rows(f,3)?.iter().map(|r|Ok((r[0].str()?,r[1].str()?,whole(&r[2])?))).collect::<Res<Vec<_>>>()?;need(f.iter().all(|x|x.0!=x.1))?;distinct(&f.iter().map(|x|(x.0,x.1)).collect::<Vec<_>>())?;
  let e:Vec<_>=f.iter().filter(|x|x.2>=cut).map(|x|if into{(x.0,x.1)}else{(x.1,x.0)}).collect();let one=|v:&str|e.iter().filter(|x|x.1==v).count()as f64;Ok(all(ask,V::str)?.iter().map(|v|one(v)+beta*e.iter().filter(|x|x.1==*v).map(|x|one(x.0)).sum::<f64>()).collect::<Vec<_>>().into())}
 ("C06.qualify",[x,c])=>{let(x,c)=(all(x,whole)?,whole(c)?);Ok(x.iter().filter(|v|**v>=c).count().into())}
 ("C07.net",[a,b])=>Ok((a.count()?-b.count()?).into()),
 _=>Err(Reject)}}

fn health(op:&str,p:&[V])->Res<J>{match(op,p){
 ("C09.gaps",[x,h])=>{sized(x,1,20)?;let h=range(h,0.,100.)?;let x=rows(x,2)?.iter().map(|r|Ok((number(&r[0])?,number(&r[1])?))).collect::<Res<Vec<_>>>()?;Ok(obj!{"differences":x.iter().map(|r|less(r.0,r.1)).collect::<Vec<_>>(),"minimum_first":exact(&[x[0].0,1.,x[0].1,-1.,h,-2.])})}
 ("C09.partial",[b,s,n])=>{let(b,s,n)=(range(b,-1e6,1e6)?,range(s,1e-3,1e6)?,count(n,3,1000000)?);Ok((b/b.hypot(((n-2)as f64).sqrt()*s)).into())}
 ("C23.sizes",[f,l])=>{f.arity(2)?;let(f,l)=(counts(f,1,1000000)?,whole(l)?);Ok(obj!{"printed_gap":(f[0]-f[1]).abs(),"size_ratios":f.iter().map(|n|l as f64/ *n as f64).collect::<Vec<_>>(),"possible_overlap":vec![0,l.min(f[0]).min(f[1])]})}
 ("C23.rate",[a,n])=>{let(a,n)=(whole(a)?,whole(n)?);need(a<=n)?;Ok(ratio(a as f64,n as f64).into())}
 ("C10.contrast",[a,s,b,t,z,r])=>{
  let(d,s,t,z)=(less(number(a)?,number(b)?),range(s,0.001,100.)?,range(t,0.001,100.)?,range(z,0.01,100.)?);sized(r,0,10)?;let q=less(s,t);
  Ok(obj!{"difference":d,"absolute_z":reals(r,-1.,1.)?.iter().map(|r|ratio(d.abs(),(q*q+2.*less(1.,*r)*s*t).sqrt())).collect::<Vec<_>>(),"critical_rho":(s*s+t*t-(d/z)*(d/z))/(2.*s*t)})}
 ("C12.reverse",[x])=>{sized(x,1,20)?;let x=reals(x,-1e6,100.)?;need(x.iter().all(|v|*v<100.))?;Ok(obj!{"remaining":x.iter().map(|v|less(100.,*v)).collect::<Vec<_>>(),"reversed":x.iter().map(|v|100.*v/less(100.,*v)).collect::<Vec<_>>()})}
 ("C16.bounds",[t,r,a,b])=>{sized(t,1,10)?;let(mut t,r,a,b)=(reals(t,-1e9,1e9)?,number(r)?,range(a,0.,1e6)?,range(b,0.,1e6)?);let(c,lo)=(plus(&t),less(a,b).abs());t.push(r);Ok(obj!{"change":c,"reference_contrast":plus(&t),"se":vec![lo,plus(&[a,b])],"cap":ratio(c.abs(),lo)})}
 ("C16.overlap",[n,s,b])=>{let(n,b)=(whole(n)?,whole(b)?);let a=s.upto(3000000)?-2*n;need(a>=0&&a<=n&&b<=n)?;Ok([a.min(b),(a+b-n).max(0)].iter().map(|x|vec![*x,a-x,b-x]).collect::<Vec<_>>().into())}
 ("C15.roles",[x])=>{let mut o=HashSet::new();for r in rows(x,2)?{let(k,d)=(word(&r[0],&["child","association"])?,word(&r[1],&["monthly","fortnightly"])?);if k=="association"||d=="fortnightly"{o.insert(k);}}Ok(o.len().into())}
 ("C15.curves",[a,step,last,at,times])=>{
  let(a,step,last,at)=(a.upto(100)?,step.upto(10)?,count(last,1,30)?,at.upto(30)?);need(at<last)?;sized(times,0,8)?;
  Ok(J::List(counts(times,0,50)?.iter().map(|t|{let y=|d:i64|a*d-d*d+step*t*d;let top=(0..=last).map(y).max();arr![(0..=last).filter(|d|Some(y(*d))==top).collect::<Vec<_>>(),y(at+1)-y(at)]}).collect()))}
 ("C11.means",[x,least])=>{let least=least.upto(30)?as usize;let r=sized(x,1,20)?.iter().map(|r|{sized(r,least.max(1),30)?;Ok(counts(r,0,100)?.iter().map(|v|*v as f64).collect::<Vec<_>>())}).collect::<Res<Vec<_>>>()?;Ok(vec![mean(&r.iter().map(|r|r.iter().sum::<f64>()/r.len()as f64).collect::<Vec<_>>()),mean(&r.concat())].into())}
 ("C11.values",[c,s])=>{sized(c,0,10)?;let s=range(s,-20.,20.)?;Ok(reals(c,-20.,20.)?.iter().map(|c|less(s,*c).exp()).collect::<Vec<_>>().into())}
 ("C11.interval",[v,h,b,k])=>{let(v,h,b,k)=(range(v,0.,1000.)?,range(h,0.,100.)?,range(b,-20.,20.)?,range(k,0.,10.)?);need(v>h)?;Ok(vec![less(v,h).ln()-b-k,plus(&[v,h]).ln()-b+k].into())}
 _=>Err(Reject)}}

fn allowed(i:i64,j:i64,g:i64,within:bool)->bool{i!=j&&(i/g==j/g)==within}
fn lost(i:i64,taken:i64,gone:usize,g:i64,within:bool,old:&[i64],n:&mut Vec<i64>){if i==2*g{n[gone]+=1;return}for j in 0..2*g{if taken>>j&1==0&&allowed(i,j,g,within){lost(i+1,taken|1<<j,gone+(old[i as usize]!=j)as usize,g,within,old,n)}}}
// Four cells times 2(2q-1), so that nothing is divided before the signs are known.
fn cells(q:f64,c:f64,a:f64)->Res<Vec<f64>>{
 let both=[a,q,a,q,q,q,q,q,a,-1.,c,1.,q,-2.];let off:Vec<f64>=both.chunks(2).flat_map(|t|[-t[0],t[1]]).collect();let twice=2.*exact(&[q,2.,1.,-1.]);let rest=|x:&[f64]|exact(&[x,&off].concat());
 let o:Vec<f64>=[exact(&both),rest(&[q,q,q,q,q,q,q,q,q,-2.]),rest(&[c,2.,q,2.,1.,-2.]),rest(&[a,q,a,q,a,q,a,q,a,-2.])].iter().map(|v|100000.*(v/twice)).collect();need(o.iter().all(|v|*v>=0.))?;Ok(o)
}
fn relations(op:&str,p:&[V])->Res<J>{match(op,p){
 ("F12.gaps",[x,mixed])=>{
  let mixed=mixed.flag()?;let mut n:[Vec<f64>;4]=Default::default();      // formal alone, low, high, any help
  for r in rows(x,3)?{let(y,f,h)=(r[0].upto(1000)?as f64,r[1].flag()?,opt(&r[2],|v|word(v,&["low","high"]))?);match h{None=>if f{n[0].push(y)},Some(h)=>if mixed||!f{n[if h=="low"{1}else{2}].push(y);n[3].push(y)}}}
  Ok(obj!{"route":args::gap(&n[3],&n[0]),"helper":args::gap(&n[2],&n[1])})}
 ("R05.tables",[n,a,b,c,d,ask])=>{
  let n=count(n,2,400)?;let r=[a,b,c,d].iter().map(|v|v.upto(100)).collect::<Res<Vec<_>>>()?;let ask=ask.upto(400)?;let mut o:Rows=vec![];
  for s in 1..n{for a in matching(s,r[2],100){for b in matching(n-s,r[3],100){if a+b>0&&near(a+b,n,r[0],100)&&near(a,a+b,r[1],100){o.push(vec![s,a,b])}}}}
  Ok(obj!{"count":o.len(),"low":o.first().map(|r|r[0]),"high":o.last().map(|r|r[0]),"asked":o.iter().filter(|r|r[0]==ask).count(),"candidates":o})}
 ("R05.sum",[x])=>Ok(all(x,whole)?.iter().sum::<i64>().into()),
 ("R07.status",[talk,through,first,last])=>{let(talk,through,first,last)=(whole(talk)?,whole(through)?,whole(first)?,whole(last)?);need(talk<first&&first<=last)?;Ok(if last<=through{"conflict"}else if first>through{"compatible"}else{"unknown"}.into())}
 ("R07.flows",[e,k,a,b])=>{let(k,a,b)=(all(k,V::str)?,a.str()?,b.str()?);let e=rows(e,4)?.iter().map(|r|r.iter().map(|v|v.str()).collect::<Res<Vec<_>>>()).collect::<Res<Vec<_>>>()?;Ok(e.iter().filter(|r|r[0]=="transfer"&&k.contains(&r[1])&&r[2]==a&&r[3]==b).count().into())}
 ("R08.losses",[g,w,c])=>{
  let g=count(g,2,4)?;let mut n=vec![];for(x,within)in[(w,true),(c,false)]{let x=counts(x,0,7)?;need(x.len()as i64==2*g)?;distinct(&x)?;need(x.iter().enumerate().all(|(i,j)|*j<2*g&&allowed(i as i64,*j,g,within)))?;let mut h=vec![0i64;x.len()+1];lost(0,0,0,g,within,&x,&mut h);n.push(h)}
  let mut o=vec![];for(i,a)in n[0].iter().enumerate(){for(j,b)in n[1].iter().enumerate(){if a*b>0{o.push((format!("{i},{j}"),J::from(a*b)))}}}Ok(J::Obj(o))}
 ("R08.counts",[n,a,b,c])=>{let n=count(n,1,3000)?;let r=[a,b,c].iter().map(|v|Ok(matching(n,v.upto(1000)?,1000))).collect::<Res<Vec<_>>>()?;let mut o:Rows=vec![];for a in &r[0]{for b in &r[1]{if r[2].contains(&(n-a-b)){o.push(vec![*a,*b,n-a-b])}}}Ok(o.into())}
 ("R13.adjusted",[o,c])=>{let(o,c)=(share(o)?,share(c)?);need(c<1.)?;let x=100.*less(o,c)/less(1.,c);
  // Six places, and a value in the middle goes up. x*1e6 may miss the middle by a few steps in floats, so the step is settled on the numbers as written.
  let reached=|k:f64|exact(&[2e8,o,-2e8,c,1.,1.,-1.,c,-2.*k,1.,2.*k,c])>=0.;let mut k=(x*1e6+0.5).floor();
  if k.abs()<9007199254740992.{while !reached(k){k-=1.}while reached(k+1.){k+=1.}}      // beyond this a float holds no six places
  Ok(obj!{"pct":x,"rounded":k/1e6})}
 ("R13.mass",[q,c,o,k])=>{
  let(q,c,o,k)=(share(q)?,share(c)?,share(o)?,range(k,-1.,1.)?);need(q!=0.5)?;let(a,b)=(cells(q,c,o)?,cells(q,c,exact(&[c,1.,k,1.,k,-c]))?);
  Ok(obj!{"p2":exact(&[c,1.,q,1.,1.,-1.])/exact(&[q,2.,1.,-1.]),"shifted":total(&a.iter().zip(&b).map(|(x,y)|(x-y).abs()).collect::<Vec<_>>())/2.,"tables":vec![a,b]})}
 ("R13.marks",[x])=>{let r=all(x,|r|Ok(all(r,V::bit)?.iter().sum::<i64>()))?;Ok(obj!{"total":r.iter().sum::<i64>(),"rows":r})}
 ("R13.change",[b])=>Ok((100.*range(b,-20.,20.)?.exp_m1()).into()),
 ("R22.compare",[t,s])=>{
  let read=|v|rows(v,2)?.iter().map(|r|Ok([word(&r[0],&["+","-","ns","?"])?,word(&r[1],&["+","-","ns","?"])?])).collect::<Res<Vec<_>>>();let(t,s)=(read(t)?,read(s)?);need(t.len()==s.len())?;let mut o:Rows=vec![];
  for swap in[0,1]{for turn in[false,true]{let mut n=vec![0i64;3];for(x,y)in t.iter().zip(&s){for j in 0..2{let a=match(x[j^swap],turn){("+",true)=>"-",("-",true)=>"+",(a,_)=>a};if y[j]!="?"{n[if a=="?"{2}else if a==y[j]{0}else{1}]+=1}}}o.push(n)}}
  Ok(o.into())}
 ("R03.weights",[l,known,miss,b])=>{
  sized(l,1,6)?;sized(b,1,10)?;let(l,known,miss,b)=(all(l,share)?,all(known,share)?,miss.upto(3)?,all(b,share)?);let n=known.len()+miss as usize;need(n>0)?;let mut x=vec![known];for _ in 0..miss{x=x.iter().flat_map(|k|l.iter().map(move|v|[&k[..],&[*v]].concat())).collect()}
  let mut c=vec![0i64;3];for k in &x{let d=exact(&k.iter().flat_map(|v|[*v,b.len()as f64]).chain(b.iter().flat_map(|v|[*v,-(n as f64)])).collect::<Vec<_>>());c[if d<0.{0}else if d>0.{2}else{1}]+=1}
  let m:Vec<f64>=x.iter().map(|k|plus(k)/n as f64).collect();Ok(obj!{"range":vec![m.iter().copied().fold(2.,f64::min),m.iter().copied().fold(-1.,f64::max)],"counts":c,"other":plus(&b)/b.len()as f64})}
 ("R03.variance",[x])=>{sized(x,2,50)?;let x=counts(x,0,1000)?;let(n,s)=(x.len()as i64,x.iter().sum::<i64>());let ss=(n*x.iter().map(|v|v*v).sum::<i64>()-s*s)as f64;let v=vec![ss/(n*n)as f64,ss/(n*(n-1))as f64];Ok(obj!{"sd":v.iter().map(|v|(v.sqrt()*1000.).round()/1000.).collect::<Vec<_>>(),"variances":v})}
 _=>Err(Reject)}}

fn bridges(op:&str,p:&[V])->Res<J>{match(op,p){
 ("R23.compare",[r,c])=>{
  let way=|v|word(v,&["higher","lower"]);let r=all(r,|v|opt(v,|v|{let x=v.arity(2)?;Ok(if way(&x[0])?==way(&x[1])?{"higher"}else{"lower"})}))?;let c=all(c,|v|word(v,&["higher","lower","unclear"]))?;need(r.len()==c.len())?;Ok(r.iter().zip(&c).map(|(r,c)|r.map(|s|s==*c)).collect::<Vec<_>>().into())}
 ("R23.tally",[w,who])=>{
  let who=who.str()?;let mut e=vec![];for x in w.list()?{let x=pairs(x)?;need(x.iter().all(|r|r.0!=r.1))?;distinct(&x)?;e.extend(x)}
  let got:Vec<&str>=e.iter().filter(|x|x.1==who).map(|x|x.0).collect();let sent:Vec<&str>=e.iter().filter(|x|x.0==who).map(|x|x.1).collect();Ok(vec![got.len(),sent.len(),sorted(got.clone()).len(),sorted(sent.clone()).len()].into())}
 ("R24.friend",[x])=>Ok(opt(x,|v|Ok(count(v,1,6)?>3))?.into()),
 ("R24.contrast",[e,x,a,b])=>{let(d,a,b)=(less(number(e)?,number(x)?),range(a,0.,1e6)?,range(b,0.,1e6)?);let(lo,hi)=(less(a,b).abs(),plus(&[a,b]));Ok(obj!{"egoMinusAlter":d,"se":vec![lo,hi],"absRatio":vec![ratio(d.abs(),hi),ratio(d.abs(),lo)]})}
 ("R25.turnover",[n,seen,same,other])=>{
  let(n,seen,same,other)=(count(n,1,1000000)?,whole(seen)?,whole(same)?,whole(other)?);need(other<=same&&same<=seen&&seen<=n)?;let c=seen-same+other;
  Ok(obj!{"sameNames":same-other,"differentSize":seen-same,"changed":c,"sameSizePct":pct(other,same),"completePct":pct(c,seen),"missing":n-seen,"allPctIfMissingBinary":vec![pct(c,n),pct(c+n-seen,n)]})}
 ("R25.lists",[k,m])=>{let(k,m)=(k.upto(12)?,m.upto(12)?);need(k<=m)?;let mut n=vec![0i64;k as usize+1];for s in 0u32..1<<m{if s.count_ones()as i64==k{n[(s&((1<<k)-1)).count_ones()as usize]+=1}}Ok(n.into())}
 ("R26.capped",[c,w])=>{sized(c,2,20)?;let(c,w)=(all(c,whole)?,range(w,0.,100.)?);let n=c.iter().sum();let x=pct(c[c.len()-1],n);Ok(obj!{"people":n,"nominations":c.iter().enumerate().map(|(i,v)|i as i64*v).sum::<i64>(),"unweightedPct":x,"weightedMinusUnweightedPp":x.map(|x|w-x)})}
 ("R26.changes",[all_,a,b,f,g])=>{
  sized(all_,0,7)?;let who=names(all_)?;let mut sets=vec![];for(x,f)in[(a,f),(b,g)]{let mut shown=0u32;for s in x.list()?{shown|=1<<at(&who,s)?}names(x)?;let f=opt(f,V::flag)?;sets.push((0..1u32<<who.len()).filter(|m|m&shown==shown&&f.map_or(true,|f|f==(*m!=shown))).collect::<Vec<_>>())}
  Ok(sorted(sets[0].iter().flat_map(|a|sets[1].iter().map(move|b|(a^b).count_ones()as i64))).into())}
 _=>Err(Reject)}}

fn comparisons(op:&str,p:&[V])->Res<J>{match(op,p){
 ("F04.unions",[a,b])=>{let(a,b)=(a.upto(1000)?,b.upto(1000)?);Ok((a.max(b)..=a+b).collect::<Vec<_>>().into())}
 ("R28.paths",[n])=>{let n=count(n,1,4)?;Ok(permute(&(0..n).collect::<Vec<_>>(),n as usize).iter().map(|o|(0..=n as usize).map(|k|(0..n).map(|e|o[..k].contains(&e)as i64).collect()).collect()).collect::<Vec<Rows>>().into())}
 ("R29.concentration",[x])=>{
  sized(x,2,30)?;let x=reals(x,0.,1e9)?;if x.iter().all(|v|*v==0.){return Ok(J::Null)}
  let s=|i:usize|mean(&x.iter().enumerate().filter(|(j,y)|*j!=i&&x[i].max(**y)>0.).map(|(_,y)|{let t=x[i].max(*y);x[i]/t/(x[i]/t+y/t)}).collect::<Vec<_>>()).unwrap()-0.5;Ok(mean(&(0..x.len()).map(|i|s(i)*s(i)).collect::<Vec<_>>()).into())}
 ("R30.losses",[x])=>{sized(x,0,50)?;let x=all(x,number)?;Ok(vec![plus(&x.iter().map(|e|e.abs()).collect::<Vec<_>>()),exact(&x.iter().flat_map(|e|[*e,*e]).collect::<Vec<_>>())].into())}
 _=>Err(Reject)}}

fn corrections(op:&str,p:&[V])->Res<J>{match(op,p){
 ("R31_X03.increment",[a,b,f])=>{let(a,b)=(share(a)?,share(b)?);f.arity(4)?;need(all(f,V::flag)?.iter().all(|f|*f)&&a<=b)?;Ok(less(b,a).into())}
 ("R15.times",[x])=>Ok(sized(x,0,10)?.iter().map(|t|{sized(t,1,10)?;Ok(plus(&reals(t,-20.,20.)?).exp())}).collect::<Res<Vec<_>>>()?.into()),
 ("R15.months",[c,s,age,w])=>{let(c,s,age)=(range(c,-20.,20.)?,range(s,-1.,1.)?,range(age,0.,80.)?);sized(w,1,6)?;let t=rows(w,2)?.iter().map(|r|Ok(range(&r[0],-0.05,0.05)?*age*age/count(&r[1],1,1000000)?as f64)).collect::<Res<Vec<_>>>()?;let b=exact(&[c,1.,s,age]);Ok(obj!{"months":t.iter().map(|t|(b+t).exp()).collect::<Vec<_>>(),"ageTerm":t})}
 ("R32.risk",[r,b])=>{let(r,b)=(range(r,0.,100.)?,share(b)?);need(r>0.&&b>0.&&exact(&[r,b,1.,-1.])<=0.)?;Ok(vec![100.*exact(&[r,b]),100.*exact(&[r,b,1.,-b])].into())}
 ("R32.range",[x])=>{sized(x,1,20)?;Ok(rows(x,3)?.iter().map(|r|{let(f,lo,hi)=(number(&r[0])?,number(&r[1])?,number(&r[2])?);need(lo<=hi)?;Ok(vec![less(lo,f),less(hi,f)])}).collect::<Res<Vec<_>>>()?.into())}
 _=>Err(Reject)}}

fn main(){serve(|id,x|{let x=x.arity(2)?;let(op,p)=(x[0].str()?,x[1].list()?);match &id[8..]{"foundations"=>foundations(op,p),"applications"=>applications(op,p),"health"=>health(op,p),"relations"=>relations(op,p),"bridges"=>bridges(op,p),"comparisons"=>comparisons(op,p),"corrections"=>corrections(op,p),_=>panic!("no rule {id}")}})}
