use std::collections::BTreeMap;
const FORETOLD:[(&str,i64,f64);8]=[("received closeness",2,0.025),("given closeness",2,0.075),("received consultation",2,0.052),("given consultation",2,0.141),
 ("own closeness",3,0.4),("own consultation",3,0.777),("conversations",4,0.526),("meetings",4,0.966)];
// One answer sheet has room for five names.
fn sheet(who:&[&str],ties:&[(&V,&V)])->Res<Net>{
 let n=who.len();let mut g=vec![vec![false;n];n];
 for(a,b)in ties{let(i,j)=(at(who,a)?,at(who,b)?);need(i!=j&&!g[i][j])?;g[i][j]=true}
 need(g.iter().all(|r|r.iter().filter(|x|**x).count()<=5))?;Ok(g)
}
fn directions(x:&V)->Res<J>{
 let x=x.arity(3)?;let(who,away)=(names(&x[0])?,names(&x[1])?);need(away.iter().all(|a|who.contains(a)))?;let r=rows(&x[2],3)?;
 sheet(&who,&r.iter().map(|t|(&t[0],&t[1])).collect::<Vec<_>>())?;let(mut inn,mut out)=(vec![0;who.len()],vec![0;who.len()]);
 for t in r{let s=t[2].upto(4)?;need(s>=1&&!away.contains(&t[0].str()?))?;out[at(&who,&t[0])?]+=s;inn[at(&who,&t[1])?]+=s}
 Ok(J::List(who.iter().enumerate().map(|(i,p)|{let gone=away.contains(p);arr![*p,inn[i],if gone{None}else{Some(out[i])},away.len()==gone as usize]}).collect()))
}
fn foretell(x:&V)->Res<J>{
 let s=x.arity(1)?[0].str()?;let(k,t,p)=FORETOLD.iter().find(|r|r.0==s).ok_or(Reject)?;
 Ok(obj!{"table":*t,"p":*p,"significant":*p<0.05,"model":if *k=="received closeness"{arr![-0.103,0.046,0.902]}else{J::Null}})
}
fn waves(x:&V)->Res<J>{
 let x=x.arity(3)?;let who=names(&x[0])?;let n=who.len();need(n>0)?;let mut cells:BTreeMap<(&str,i64),Vec<(&V,&V)>>=BTreeMap::new();
 for q in rows(&x[1],2)?{need(cells.insert((q[1].str()?,whole(&q[0])?),vec![]).is_none())?}
 for r in rows(&x[2],4)?{cells.get_mut(&(r[1].str()?,whole(&r[0])?)).ok_or(Reject)?.push((&r[2],&r[3]))}
 let mut o=vec![];
 for((kind,w),ties)in cells{
  let g=sheet(&who,&ties)?;let got:Vec<usize>=(0..n).map(|j|g.iter().filter(|r|r[j]).count()).collect();let top=got.iter().copied().max().unwrap().max(1);
  let both=(0..n).map(|i|(0..n).filter(|j|g[i][*j]&&g[*j][i]).count()).sum::<usize>();
  let mut centre:Vec<&str>=(0..n).filter(|j|got[*j]==top).map(|j|who[j]).collect();centre.sort();let m=ties.len();
  o.push(arr![kind,w,m,m as f64/n as f64,ratio(both as f64,m as f64),J::List(centre.into_iter().map(J::from).collect())]);
 }
 Ok(J::List(o))
}
fn alone(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=keyed(&x[0],2)?;let who=heads(&r)?;let had=r.iter().map(|s|opt(&s[1],|v|v.bit())).collect::<Res<Vec<_>>>()?;
 let ties=rows(&x[1],2)?;let g=sheet(&who,&ties.iter().map(|t|(&t[0],&t[1])).collect::<Vec<_>>())?;let n=who.len();
 let pick=|w:Option<i64>|J::List((0..n).filter(|i|had[*i]==w&&!(0..n).any(|j|g[*i][j]||g[j][*i])).map(|i|J::from(who[i])).collect());
 Ok(obj!{"noProblem":pick(Some(0)),"withProblem":pick(Some(1)),"unknown":pick(None)})
}
fn main(){serve(|id,x|match &id[2..]{"C04.directions"=>directions(x),"C04.foretell"=>foretell(x),"C05.waves"=>waves(x),"C05.alone"=>alone(x),_=>panic!("no rule {id}")})}
