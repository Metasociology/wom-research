fn sizes(g:&[Vec<usize>])->J{let mut z:Vec<usize>=g.iter().map(Vec::len).collect();z.sort();J::List(z.into_iter().map(J::from).collect())}
fn structure(x:&V)->Res<J>{
 let x=x.arity(2)?;let who=names(&x[0])?;let n=who.len();let ties=rows(&x[1],3)?;let kind=ties.iter().map(|t|t[2].upto(2)).collect::<Res<Vec<_>>>()?;need(kind.iter().all(|k|*k>0))?;
 let hard:Rows=ties.iter().zip(&kind).filter(|t|*t.1==2).map(|t|*t.0).collect();let all=graph(&who,&ties,false)?;let strong=graph(&who,&hard,false)?;let deg:Vec<usize>=strong.iter().map(|r|r.iter().filter(|b|**b).count()).collect();
 let open=|g:&Net|(0..n).map(|a|(0..n).filter(|b|strong[a][*b]).map(|b|(0..b).filter(|c|strong[a][*c]&&!g[b][*c]).count()).sum::<usize>()).sum::<usize>();
 let mut odd=vec![];for t in &hard{let(a,b)=(at(&who,&t[0])?,at(&who,&t[1])?);if deg[a]+deg[b]>2&&!(0..n).any(|c|all[a][c]&&all[b][c]){let mut p=[who[a],who[b]];p.sort();odd.push(p)}}odd.sort();
 let groups=components(&strong,&|_|true);
 Ok(obj!{"forbidden":open(&all),"strongForbidden":open(&strong),"exceptions":J::List(odd.iter().map(|p|arr![p[0],p[1]]).collect()),"groups":sizes(&components(&all,&|_|true)),"strongGroups":sizes(&groups),"cliques":groups.iter().all(|g|g.iter().all(|i|deg[*i]+1==g.len()))})
}
fn transmission(x:&V)->Res<J>{
 let x=x.arity(4)?;let who=names(&x[0])?;let ties=rows(&x[1],3)?;let m=ties.len();need(m<=12)?;let kind=ties.iter().map(|t|t[2].upto(2)).collect::<Res<Vec<_>>>()?;need(kind.iter().all(|k|*k>0))?;
 let p=range(&x[2],0.,1.)?;need(p>0.&&p<1.)?;let steps=opt(&x[3],whole)?.unwrap_or(m as i64);graph(&who,&ties,false)?;
 let e=ties.iter().map(|t|Ok((at(&who,&t[0])?,at(&who,&t[1])?))).collect::<Res<Vec<_>>>()?;let mut used:Vec<usize>=e.iter().flat_map(|t|[t.0,t.1]).collect();used.sort();used.dedup();let no=|v:usize|used.binary_search(&v).unwrap();let e:Vec<_>=e.iter().map(|t|(no(t.0),no(t.1))).collect();
 // Pairs in reach for every set of working ties. Then what each tie adds, without subtracting two totals.
 let reach:Vec<i64>=(0..1usize<<m).map(|set|{let mut seen:Vec<u32>=(0..used.len()).map(|i|1<<i).collect();for _ in 0..steps{let mut now=seen.clone();for(i,(a,b))in e.iter().enumerate(){if set>>i&1==1{now[*a]|=seen[*b];now[*b]|=seen[*a]}}if now==seen{break}seen=now}seen.iter().map(|s|s.count_ones()as i64-1).sum()}).collect();
 let chance=|set:usize,n:usize|p.powi(set.count_ones()as i32)*(1.-p).powi(n as i32-set.count_ones()as i32);
 let loss:Vec<f64>=(0..m).map(|i|p*total(&(0..1usize<<m).filter(|s|s>>i&1==0).map(|s|(reach[s|1<<i]-reach[s])as f64/2.*chance(s,m-1)).collect::<Vec<_>>())).collect();
 let of=|k:i64|mean(&(0..m).filter(|i|kind[*i]==k).map(|i|loss[i]).collect::<Vec<_>>());
 Ok(obj!{"pairs":total(&reach.iter().enumerate().map(|(s,r)|*r as f64/2.*chance(s,m)).collect::<Vec<_>>()),"weakLoss":of(1),"strongLoss":of(2)})
}
fn main(){serve(|id,x|match &id[2..]{"F02.structure"=>structure(x),"F02.transmission"=>transmission(x),_=>panic!("no rule {id}")})}
