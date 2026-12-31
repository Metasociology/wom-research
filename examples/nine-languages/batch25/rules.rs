// Fourteen comparisons of health studies. A request is [operation, parameters].
use std::collections::BTreeMap;
type Ps=[V];
const STARS:&[&str]=&["","*","**","***"];const PLUS:&[&str]=&["","+","*","**","***"];
fn wide(v:&V)->Res<f64>{range(v,-1e300,1e300)}
fn code(v:&V,lo:i64,hi:i64)->Res<i64>{let d=range(v,lo as f64,hi as f64)?;need(d.fract()==0.)?;Ok(d as i64)}
fn some(v:&V,lo:i64,hi:i64)->Res<Option<i64>>{opt(v,|x|code(x,lo,hi))}
fn word<'a>(v:&'a V,of:&[&str])->Res<&'a str>{let s=v.text()?;need(of.contains(&s))?;Ok(s)}
fn printed(v:&V,k:i32)->Res<f64>{let(x,t)=(range(v,-1e6,1e6)?,10f64.powi(k));need((x*t).round()/t==x)?;Ok(x)}
fn less(a:f64,b:f64)->f64{exact(&[a,1.,b,-1.])}
fn list(v:&[V],f:impl Fn(&V)->Res<i64>)->Res<Vec<i64>>{v.iter().map(f).collect()}
fn table<'a,T>(v:&'a V,f:impl Fn(&'a V)->Res<T>)->Res<Vec<(&'a str,T)>>{v.pairs()?.iter().map(|(k,x)|{need(!k.is_empty())?;Ok((&k[..],f(x)?))}).collect()}
type Mark<'a>=(f64,&'a str);
fn marked<'a>(v:&'a V,of:&[&str])->Res<Mark<'a>>{let r=v.arity(2)?;Ok((wide(&r[0])?,word(&r[1],of)?))}
fn star(m:&str)->bool{m.starts_with('*')}

fn marks(v:&V)->Res<J>{
 let r=v.arity(4)?.iter().map(|x|marked(x,STARS)).collect::<Res<Vec<_>>>()?;let up:Vec<bool>=r[1..].iter().map(|(x,m)|*x>0.&&star(m)).collect();
 let both=|x:bool|if up[0]&&up[1]{Some(x)}else{None};Ok(arr![star(r[0].1),up[0],up[1],up[2],J::Null,obj!{"1a":both(true),"1b":both(false)}])
}
fn deficit(v:&V)->Res<J>{let x=v.arity(6)?.iter().map(|x|printed(x,5)).collect::<Res<Vec<_>>>()?;Ok(arr![x[0].max(x[1])<0.&&x[2]>0.,exact(&[x[2],1.,x[3],1.]),x[4]<0.,x[5]>0.])}
fn means(v:&V)->Res<J>{let x=v.arity(4)?.iter().map(|x|printed(x,6)).collect::<Res<Vec<_>>>()?;let(a,b)=(less(x[1],x[0]),less(x[3],x[2]));Ok(arr![a,b,b.abs()>a.abs()])}
fn dimensions(v:&V)->Res<J>{
 let v=v.arity(5)?;let n=list(&v[..3],whole)?;let(p,q)=(number(&v[3])?,number(&v[4])?);
 Ok(arr![n.iter().sum::<i64>(),p>0.&&q<0.,p.abs().max(q.abs())<1.,J::Null,if n==[5,3,5]{Some(vec!["PRQ","NRQ","shared_activities"])}else{None}])
}
fn single(r:&V,u:&V)->Res<J>{let(x,m)=marked(r,STARS)?;let u=word(u,&["IRR","B"])?;let line=if u=="IRR"{1.}else{0.};need(line==0.||x>0.)?;Ok(arr![u,x,m,if x==line{"equal"}else if x>line{"above"}else{"below"},J::Null])}
fn pairs(v:&V)->Res<J>{
 let t=table(v,|x|marked(x,STARS))?;let(mut men,mut women)=(vec![],BTreeMap::new());
 for(k,(x,m))in t{need(match k.rsplit('/').next(){Some("IRR")=>x>0.,Some("B")=>true,_=>false})?;if let Some(z)=k.strip_prefix("M/"){men.push((z,m))}else{women.insert(k.strip_prefix("F/").ok_or(Reject)?,m);}}
 Ok(J::Obj(men.into_iter().map(|(k,m)|Ok((k.to_string(),arr![m,*women.get(k).ok_or(Reject)?,J::Null]))).collect::<Res<Vec<_>>>()?))
}

struct Site<'a>{id:i64,place:&'a str,people:Option<i64>,sum:i64}
fn site(v:&V,lo:i64,hi:i64)->Res<Site>{let r=v.arity(4)?;Ok(Site{id:code(&r[0],lo,hi)?,place:word(&r[1],&["street","park","high","center"])?,people:some(&r[2],1,50)?,sum:code(&r[3],0,6)?})}
struct Group<'a>{sites:Vec<Site<'a>>,known:i64,blank:i64,marks:i64,people:Option<i64>}
fn places<'a>(rows:&'a V,join:bool,total:&V)->Res<BTreeMap<&'a str,Group<'a>>>{
 let s=all(rows,|r|site(r,1,26))?;need(!s.is_empty())?;distinct(&s.iter().map(|x|x.id).collect::<Vec<_>>())?;
 let mut by:BTreeMap<&str,Vec<Site>>=BTreeMap::new();for x in s{by.entry(if join&&x.place=="center"{"high"}else{x.place}).or_default().push(x)}
 let mut g:BTreeMap<&str,Group>=by.into_iter().map(|(k,sites)|{let known=sites.iter().filter_map(|x|x.people).sum();let blank=sites.iter().filter(|x|x.people.is_none()).count()as i64;let marks=sites.iter().map(|x|x.sum).sum();
  (k,Group{sites,known,blank,marks,people:if blank>0{None}else{Some(known)}})}).collect();
 if let Some(n)=some(total,1,50)?{let park=g.get_mut("park").ok_or(Reject)?;need(if park.blank>0{n>=park.known+park.blank}else{n==park.known})?;park.people=Some(n)}
 Ok(g)
}
fn half_up(a:i64,b:i64)->i64{(2*a+b).div_euclid(2*b)}
fn each(g:BTreeMap<&str,Group>,f:impl Fn(&Group)->J)->J{J::Obj(g.iter().map(|(k,x)|(k.to_string(),f(x))).collect())}
fn sites(g:&Group)->J{let n=g.sites.len();arr![n,g.marks,g.marks as f64/n as f64,g.sites.iter().filter(|x|x.sum>2).count(),g.known,g.blank,g.people.map(|p|p as f64/n as f64)]}
fn figure(g:&Group)->J{let n=g.sites.len()as i64;arr![half_up(100*g.marks,n)as f64/100.,g.people.map(|p|half_up(10*p,n)as f64/10.)]}
fn people(g:&Group)->J{match g.people{None=>arr![J::Null,J::Null],Some(n)=>arr![g.sites.iter().map(|x|x.sum*x.people.unwrap_or(n-g.known)).sum::<i64>(),n]}}

type Word<'a>=(f64,f64,&'a str);
fn words(p:&V)->Res<Vec<Word>>{let w=all(p,|w|{let w=w.arity(3)?;Ok((range(&w[0],-1e6,1e6)?,range(&w[1],-1e6,1e6)?,w[2].text()?))})?;need(!w.is_empty())?;Ok(w)}
// The number that ASCII digits write.
fn digits(t:&str)->Option<i64>{if t.is_empty()||!t.bytes().all(|c|c.is_ascii_digit()){None}else{Some(t.bytes().fold(0,|n,c|(10*n+(c-b'0')as i64).min(1000000000000)))}}
fn near(a:f64,b:f64,d:f64)->bool{(a-b).abs()<d}
fn cell(row:&[&Word],x:f64)->Res<Option<i64>>{let w:Vec<_>=row.iter().filter(|w|near(w.0,x,0.2)).collect();match w[..]{[]=>Ok(None),[w]=>digits(w.2).ok_or(Reject).map(Some),_=>Err(Reject)}}
fn layout(v:&V)->Res<J>{
 let v=v.arity(2)?;let raw=[words(&v[0])?,words(&v[1])?];
 let only=|t:&str|{let h:Vec<_>=raw[0].iter().filter(|w|w.2==t).collect();if h.len()==1{Ok(*h[0])}else{Err(Reject)}};let(a,z)=(only("A")?,only("SUM")?);
 let(ux,uy)=((z.0-a.0)/6.,(z.1-a.1)/6.);let size=ux*ux+uy*uy;need(size>0.)?;
 // Moves A to zero and turns the page so that one step to the right is the distance of two columns.
 let turn=|w|{let w:Word=w;let(p,q)=(w.0-a.0,w.1-a.1);((p*ux+q*uy)/size,(q*ux-p*uy)/size,w.2)};
 let column=["A","B","C","D","E","F","SUM"].iter().map(|t|only(t).map(turn)).collect::<Res<Vec<_>>>()?;for(i,c)in column.iter().enumerate(){need(near(c.0,i as f64,0.2)&&c.1.abs()<0.15)?}
 let(count,place)=(turn(only("Participants")?).0,turn(only("Gathering/interview")?).0);let pages=raw.map(|p|p.into_iter().map(turn).collect::<Vec<_>>());
 let left:Vec<f64>=pages[0].iter().filter(|w|w.2=="location"&&w.0<count).map(|w|w.0).collect();need(left.len()==1&&left[0]<count-1.&&count< -1.&&column[6].0+2.<place)?;
 let mut found=vec![];
 for(page,words)in pages.iter().enumerate(){let before=found.len();
  for at in words{let Some(id)=digits(at.2)else{continue};if !near(at.0,left[0],0.2)||page==0&&at.1<=0.2{continue}need(id<1000000000)?;
   let mut row:Vec<_>=words.iter().filter(|w|near(w.1,at.1,0.16)).collect();let n=cell(&row,count)?;need(n.map_or(true,|n|(1..=50).contains(&n)))?;
   let mut sum=0;for c in &column[..6]{match cell(&row,c.0)?{None=>(),Some(1)=>sum+=1,_=>return Err(Reject)}}need(cell(&row,column[6].0)?==Some(sum))?;
   row.retain(|w|near(w.0,place,1.28));row.sort_by(|a,b|a.0.total_cmp(&b.0));let name=match &row.iter().map(|w|w.2).collect::<Vec<_>>().join(" ")[..]{"Public park"=>"park","Park (in high-rise)"=>"high","Senior center"=>"center","Neighborhood street"=>"street",_=>return Err(Reject)};found.push((id,arr![id,name,n,sum]))}
  need(found.len()>before)?}
 found.sort_by_key(|r|r.0);Ok(J::List(found.into_iter().map(|r|r.1).collect()))
}
fn agree(a:&V,b:&V)->Res<J>{
 let read=|v|all(v,|r|site(r,0,999999999));let(a,b)=(read(a)?,read(b)?);let ids=|s:&[Site]|s.iter().map(|x|x.id).collect::<Vec<_>>();let(i,mut j)=(ids(&a),ids(&b));distinct(&j)?;need(i.windows(2).all(|w|w[0]<=w[1]))?;j.sort();
 if i!=j{let mut once=i.clone();once.dedup();let twice:Vec<i64>=once.iter().copied().filter(|k|i.iter().filter(|x|*x==k).count()>1).collect();
  return Ok(arr!["sites",i.len(),j.len(),j.iter().copied().filter(|k|!i.contains(k)).collect::<Vec<_>>(),once.into_iter().filter(|k|!j.contains(k)).collect::<Vec<_>>(),twice])}
 for x in &a{let y=b.iter().find(|y|y.id==x.id).unwrap();if x.place!=y.place{return Ok(arr!["cell",x.id,"place",x.place,y.place])}if x.people!=y.people{return Ok(arr!["cell",x.id,"participants",x.people,y.people])}if x.sum!=y.sum{return Ok(arr!["cell",x.id,"SUM",x.sum,y.sum])}}
 Ok(J::Null)
}

fn five(v:&V)->Res<Vec<Mark>>{v.arity(5)?.iter().map(|x|marked(x,PLUS)).collect()}
fn signs(r:&[Mark],more:bool)->J{let any=|s:f64|r.iter().any(|(x,m)|x*s>0.&&(star(m)||more&&*m=="+"));arr![any(-1.),any(1.)]}
fn groups(rows:&V,said:&V)->Res<J>{let said=table(said,|x|x.flag())?;Ok(J::Obj(table(rows,five)?.into_iter().map(|(k,r)|(k.to_string(),arr![signs(&r,false),signs(&r,true),said.iter().find(|s|s.0==k).map(|s|s.1)])).collect()))}
fn facets(v:&V)->Res<J>{Ok(J::Obj(table(v,|r|{let r=keyed(r,3)?;let mut out=vec![];for x in r{wide(&x[1])?;if star(word(&x[2],STARS)?){out.push(x[0].str()?)}}Ok(J::from(out))})?.into_iter().map(|(k,x)|(k.to_string(),x)).collect()))}
// Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
fn retired(model:&V,group:&V)->Res<[i64;3]>{Ok(match(model.text()?,group.text()?){("main_FE","nonretired"|"not_retired")|("restricted_three","worker")=>[0;3],("main_FE","retired")=>[1457,4622,1525],("restricted_three","retired")=>[1515,3513,1418],("restricted_three","seeker")=>[1063,9380,1501],_=>return Err(Reject)})}
fn comparison(m:&V,a:&V,b:&V)->Res<J>{let(a,b)=(retired(m,a)?,retired(m,b)?);Ok((0..3).map(|i|(a[i]-b[i])as f64/10000.).collect::<Vec<_>>().into())}
fn labels(v:&V)->Res<J>{let v=v.arity(3)?;let(a,b,c)=(wide(&v[0])?,wide(&v[1])?,wide(&v[2])?);Ok(arr![if a>0.{"exercise_up"}else{"exercise_not_up"},if b>0.{"depression_up"}else{"depression_not_up"},if c>0.{"health_worse"}else if c<0.{"health_better"}else{"unchanged"}])}
fn direction(b:&V,good:&V,bad:&V)->Res<J>{let(b,good,bad)=(number(b)?,number(good)?,number(bad)?);need(good!=bad)?;Ok(if b==0.{"unchanged"}else if(b>0.)==(bad>good){"health_worse"}else{"health_better"}.into())}
fn care(u:&V,v:&V)->Res<J>{
 let read=|w:&V|{let w=w.arity(2)?;Ok((range(&w[0],0.,168.)?,range(&w[1],0.,168.)?))};let((f,m),(g,n))=(read(u)?,read(v)?);let(woman,man)=(less(g,f),less(n,m));
 Ok(obj!{"gap":arr![less(m,f),less(n,g)],"change":arr![woman,man],"growth":arr![ratio(woman,f),ratio(man,m)],"ratio":arr![ratio(m,f),ratio(n,g)]})
}
fn margin(v:&V)->Res<J>{
 let g=all(v,|r|list(r.arity(4)?,|x|code(x,-1000,1000)))?;need(g.len()==1||g.len()==2)?;
 for x in &g{let at=[0,x[0],x[2],x[2]+x[1]];need(x[1]-x[0]==x[3]-x[2]&&at.iter().max().unwrap()-at.iter().min().unwrap()<=1000)?}
 let m:Vec<f64>=(0..4).map(|i|g.iter().map(|x|x[i]).sum::<i64>()as f64/g.len()as f64).collect();let a:Vec<f64>=m.iter().map(|x|x.abs()).collect();Ok(arr![m,(a[0]+a[1]-a[2]-a[3])/2.,a[0].min(a[1])>a[2].max(a[3])])
}
fn rested(a:&V,b:&V,x:&V,y:&V)->Res<J>{
 let(a,b,x,y)=(opt(a,|x|x.flag())?,opt(b,|x|x.flag())?,some(x,1,5)?,some(y,1,5)?);let k=x.zip(y).map(|(x,y)|usize::from(x<=3)+usize::from(y<=3));
 Ok(arr![k,match(a,b,k){(Some(true),_,_)=>Some("rested"),(Some(false),Some(true),Some(k))=>Some(["risk","border","insufficient"][k]),_=>None}])
}
fn strata(low:&V,high:&V,mean:&V)->Res<J>{let f=|x:&V|code(x,0,100);let(l,h,m)=(list(low.arity(2)?,f)?,list(high.arity(2)?,f)?,f(mean)?);Ok(vec![l[0]-m,h[1]-m,h[1]-l[0],h[0]-l[0],h[1]-l[1]].into())}
fn risk_gap(v:&V)->Res<J>{let x=list(v.arity(2)?,|x|code(x,0,1000))?;Ok((x[0]-x[1]).into())}
fn rest(v:&V)->Res<J>{let v=v.arity(2)?;let(a,mut n)=(list(v[0].arity(3)?,whole)?,list(v[1].arity(3)?,whole)?);n.insert(0,a.iter().sum());let all:i64=n.iter().sum();need(all>0)?;let share:Vec<i64>=n.iter().map(|x|half_up(1000*x,all)).collect();n.extend(share);Ok(n.into())}
fn classes(u:&V,v:&V)->Res<J>{
 let read=|v|->Res<_>{let v=V::arity(v,6)?;Ok((range(&v[0],1.,5.)?,wide(&v[1])?,star(word(&v[2],STARS)?),(v[3].str()?,v[4].str()?,code(&v[5],1,MAX)?)))};
 let(Ok(a),Ok(b))=(read(u),read(v))else{return Ok(J::Null)};if a.3!=b.3{return Ok(J::Null)}printed(u.at(1)?,8)?;printed(v.at(1)?,8)?;Ok(arr![a.0<b.0&&a.1<b.1,a.2,b.2,less(a.1,b.1),J::Null])
}
// A value that the rule refuses gives null.
fn loose(r:Res<J>)->Res<J>{Ok(r.unwrap_or(J::Null))}

fn main(){serve(|id,x|{let x=x.arity(2)?;let(op,p):(&str,&Ps)=(x[0].str()?,&x[1].list()?[..]);match(&id[11..],op,p){
 ("H01","marks",[v])=>marks(v),("H03","deficit",[v])=>deficit(v),("H03","family",[v])=>{let x=list(v.arity(2)?,whole)?;Ok((x[1]-x[0]).into())}
 ("H07","means",[v])=>means(v),("H07","lost",[v])=>{let v=v.arity(3)?;Ok(arr![code(&v[0],0,10000000)?,range(&v[1],0.,100.)?,range(&v[2],0.,100.)?,J::Null])}
 ("H10","dimensions",[v])=>dimensions(v),("H13","single",[a,b])=>loose(single(a,b)),("H13","pairs",[v])=>pairs(v),
 ("H15","sites",[r,j,t])=>Ok(each(places(r,j.flag()?,t)?,sites)),("H15","figure",[r,j,t])=>Ok(each(places(r,j.flag()?,t)?,figure)),("H15","people",[r,t])=>{let g=places(r,true,t)?;need(t.is_null()||g["park"].blank==1)?;Ok(each(g,people))}
 ("H15","layout",[v])=>layout(v),("H15","agree",[a,b])=>agree(a,b),
 ("H16","visits",[v])=>{let v=v.arity(3)?;Ok(arr![wide(&v[0])?<0.,star(word(&v[1],STARS)?),word(&v[2],&["2weeks","12months"])?])}
 ("H22","domains",[r,m])=>loose((||Ok(signs(&five(r)?,m.flag()?)))()),("H22","tally",[v])=>{let t=table(v,|x|x.flag())?;let yes=t.iter().filter(|x|x.1).count();Ok(arr![yes,t.len()-yes])}("H22","groups",[a,b])=>groups(a,b),
 ("H24","age",[a,b])=>{let way=["lower","higher"];Ok(arr![word(a,&way)?!=word(b,&way)?,J::Null])}("H24","facets",[v])=>facets(v),
 ("H26","comparison",[m,a,b])=>loose(comparison(m,a,b)),("H26","labels",[v])=>labels(v),("H26","direction",[a,b,c])=>direction(a,b,c),("H27","care",[a,b])=>care(a,b),("H28","margin",[v])=>loose(margin(v)),
 ("H29","printed",[a,b,x,y])=>loose(rested(a,b,x,y)),("H29","strata",[a,b,c])=>loose(strata(a,b,c)),("H29","risk_gap",[v])=>loose(risk_gap(v)),("H29","rest",[v])=>rest(v),("H30","classes",[a,b])=>classes(a,b),_=>Err(Reject)}})}
