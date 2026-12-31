// Checks behind eight comparisons of health studies. A request is [operation, parameters].
use std::collections::HashMap;
type Ps=[V];
fn whole_in(v:&V,lo:i64,hi:i64)->Option<i64>{match v{V::Num(_,d) if *d>=lo as f64&&*d<=hi as f64&&d.fract()==0.=>Some(*d as i64),_=>None}}
fn code(v:&V,lo:i64,hi:i64)->Res<i64>{whole_in(v,lo,hi).ok_or(Reject)}
fn wholes(v:&V,n:usize,lo:i64,hi:i64)->Res<Vec<i64>>{v.arity(n)?.iter().map(|x|code(x,lo,hi)).collect()}
fn codes(v:&V,n:usize,hi:i64)->Res<Vec<Option<i64>>>{v.arity(n)?.iter().map(|x|opt(x,|y|code(y,1,hi))).collect()}
fn flip(x:Option<i64>,top:i64)->J{x.map(|x|top+1-x).into()}
fn percent(part:i64,all:i64)->i64{(2000*part+all)/(2*all)}      // tenths of a percent, half goes up
fn hundredths(v:&V)->Res<i64>{let x=range(v,0.,100.)?;let n=(x*100.).round();need(n/100.==x)?;Ok(n as i64)}

fn path(t:&V,a:&V,b:&V)->Res<J>{
 let overall=hundredths(t.get("overall")?)?;let all_p=share(t.get("global_p")?)?;
 let rate=t.get("nonreturn_pct")?.arity(6)?.iter().map(hundredths).collect::<Res<Vec<_>>>()?;let tests=t.get("p_vs_1")?.arity(6)?.iter().map(|x|opt(x,share)).collect::<Res<Vec<_>>>()?;
 let watch=all(t.get("watch")?,|x|code(x,1,6))?;let mut bound:HashMap<(i64,i64),f64>=HashMap::new();
 for(k,v)in t.get("scheffe_upper")?.pairs()?{let c=k.as_bytes();need(c.len()==3&&c[1]==b'-'&&(b'1'..=b'6').contains(&c[0])&&(b'1'..=b'6').contains(&c[2])&&c[0]!=c[2])?;
  let(i,j)=((c[0]-b'0')as i64,(c[2]-b'0')as i64);need(bound.insert((i.min(j),i.max(j)),share(v)?).is_none())?}
 let(Some(i),Some(j))=(whole_in(a,1,6),whole_in(b,1,6))else{return Ok(J::Null)};if i==j{return Ok(J::Null)}
 let r=rate[i as usize-1];let(lo,hi)=(i.min(j),i.max(j));
 Ok(obj!{"watch":watch.contains(&i),"delta_pp":(r-rate[j as usize-1])as f64/100.,"vs_overall_pp":(r-overall)as f64/100.,"global_p":all_p,"vs_1_p":if lo==1{tests[hi as usize-1]}else{None},"scheffe_p_below":bound.get(&(lo,hi)).copied()})
}
fn child(t:&V,partner:&V)->Res<J>{
 let names=names(t.get("columns")?)?;
 let read=|k:&str|->Res<Vec<(f64,&str)>>{t.get(k)?.arity(names.len())?.iter().map(|r|{let r=r.arity(2)?;let(x,m)=(range(&r[0],-1e6,1e6)?,r[1].text()?);need(["","\u{2021}","*","**","***"].contains(&m)&&(x!=0.||!m.starts_with('*')))?;Ok((x,m))}).collect()};
 let(with,without)=(read("partner_child")?,read("single_child")?);let V::Bool(partner)=partner else{return Ok(J::Null)};
 let(mut gains,mut losses,mut marginal)=(vec![],vec![],vec![]);
 for(n,(x,m))in names.iter().zip(if *partner{with}else{without}){let harm=matches!(*n,"demand"|"disorder");
  if m=="\u{2021}"{marginal.push(*n)}else if m!=""{if (x<0.)==harm{gains.push(*n)}else{losses.push(*n)}}}
 Ok(obj!{"reference":if *partner{"partner_only"}else{"alone"},"gains":gains,"losses":losses,"marginal":marginal,"hypothesis":J::Null})
}
fn theory(r:&V,m:&V,both:&V)->Res<J>{
 let(V::Num(_,x),V::Str(m),V::Bool(both))=(r,m,both)else{return Ok(J::Null)};
 Ok(match(m.as_str(),both){_ if !(x.is_finite()&&*x>0.)=>J::Null,(""|"\u{2020}",_)=>"insufficient_at_05".into(),("*"|"**"|"***",_)if *x==1.=>J::Null,
  ("*"|"**"|"***",true)=>if *x<1.{"ratio_decreases"}else{"ratio_increases"}.into(),("*"|"**"|"***",false)=>if *x>1.{"strain_direction"}else{"support_or_control_direction"}.into(),_=>J::Null})
}

const CELL:[&str;6]=["source_id","page","table","model","term","contrast_group"];
const SAID:[&str;8]=["source_id","page","from_model","to_model","term","contrast_group","printed_p","prose"];
fn only<'a>(rows:&'a V,keys:&[&str],want:&[&str])->Res<Option<&'a V>>{let mut f=vec![];for r in rows.list()?{if keys.iter().zip(want).map(|(k,w)|Ok(r.get(k)?.text()?==*w)).collect::<Res<Vec<_>>>()?.iter().all(|x|*x){f.push(r)}}Ok(if f.len()==1{Some(f[0])}else{None})}
fn milli(v:&V)->Option<i64>{let V::Str(s)=v else{return None};let d=s.strip_prefix('-').unwrap_or(s).as_bytes();
 if d.len()==5&&d[1]==b'.'&&[0,2,3,4].iter().all(|i|d[*i].is_ascii_digit()){let n=[0,2,3,4].iter().fold(0,|n,i|10*n+(d[*i]-b'0')as i64);Some(if s.starts_with('-'){-n}else{n})}else{None}}
fn cell(data:&V,model:i64,term:&str,period:&str)->Res<Option<[i64;3]>>{
 let(page,table)=if model<5{("1027","2")}else{("1030","3")};let m=model.to_string();
 let(Some(r),Some(e))=(only(data.get("values")?,&CELL,&["H20",page,table,&m,term,period])?,only(data.get("rmse")?,&CELL[..4],&["H20",page,table,&m])?)else{return Ok(None)};
 Ok(match(milli(r.get("estimate")?),milli(r.get("se")?),milli(e.get("rmse")?)){(Some(b),Some(s),Some(e))if s>0&&e>0=>Some([b,s,e]),_=>None})
}
// Squared points as [numerator, denominator]. Every printed number may be off by half of its last digit.
fn edge(full:i64,less:i64,n:i64,d:i64,s:i64)->Res<Vec<i64>>{let m=2*d+s;let(x,y)=((2*full+s)*m,(2*less-s)*(2*n-s));let top=(x-y)*(x+y);need(top.abs()<=MAX)?;Ok(vec![top,(2000*m).pow(2)])}
fn nested(data:&V,p:&Ps)->Res<J>{
 for(part,keys,free)in[("values",&CELL[..],&["estimate","se"][..]),("rmse",&CELL[..4],&["rmse"][..]),("reports",&SAID[..],&[][..])]{for r in data.get(part)?.list()?{for k in keys{r.get(k)?.text()?;}for k in free{r.get(k)?;}}}
 let(Some(i),Some(j),V::Str(term),V::Str(period))=(whole_in(&p[0],1,8),whole_in(&p[1],1,8),&p[2],&p[3])else{return Ok(J::Null)};
 if !matches!((i,j,term.as_str()),(1,2,"main")|(2,3,"main"|"interaction")|(5,6,"men")|(7,8,"women"))||!["pre_gt7","pre_3_7","pre_1_3","pre_le1","post_le1","post_1_3","post_3_7","post_gt7"].contains(&period.as_str()){return Ok(J::Null)}
 let page=if i<5{"1028"}else{"1029"};
 let author=match only(data.get("reports")?,&SAID,&["H20",page,&i.to_string(),&j.to_string(),term,period])?{Some(r)=>{let q=r.get("printed_p")?.text()?;obj!{"page":page,"prose":r.get("prose")?.text()?,"p":if q==""{None}else{Some(q)}}}None=>J::Null};
 let(mut sums,mut test)=(J::Null,J::Null);
 if let(Some(x),Some(y))=(cell(data,i,term,period)?,cell(data,j,term,period)?){
  let(full,f,g)=if i==2{(i,x,y)}else{(j,y,x)};let edges=|n,d|->Res<J>{Ok(obj!{"lower":edge(f[1],g[1],n,d,-1)?,"printed":edge(f[1],g[1],n,d,0)?,"upper":edge(f[1],g[1],n,d,1)?})};
  sums=obj!{"full_model":full,"change":(y[0]-x[0])as f64/1000.,"direct":edges(f[2],g[2])?,"reciprocal":edges(g[2],f[2])?};
  let z=edge(f[1],g[1],f[2],g[2],0)?;if z[0]>0{test=obj!{"approx_abs_ratio":((y[0]-x[0]).abs()as f64*1000.*(z[1]as f64/z[0]as f64).sqrt()).round()/1e6}}
 }
 Ok(obj!{"author_report":author,"arithmetic":sums,"difference_test":test})
}

fn rounding(p:&Ps)->J{let x:Vec<_>=p.iter().filter_map(|v|whole_in(v,0,1000000)).collect();if x.len()<3||x[1]==0{return J::Null}let(n,d,r)=(2*x[0],2*x[1],2*x[2]);((n-1)*20000<=(r+1)*(d+1)&&(n+1)*20000>=(r-1)*(d-1)).into()}
fn orientation(x:&V,poorer:&V)->J{
 let(V::List(x),V::Bool(true))=(x,poorer)else{return J::Null};let v:Vec<f64>=x.iter().filter_map(|v|v.real().ok()).collect();if x.len()!=3||v.len()!=3{return J::Null}
 v.iter().enumerate().map(|(i,v)|if *v==0.{"same"}else if(*v>0.)==(i==0){"favourable"}else{"unfavourable"}).collect::<Vec<_>>().into()
}
fn risk(x:&V,n:&V)->Option<Vec<i64>>{
 let n=whole_in(n,1,MAX)?;let r=x.arity(2).ok()?.iter().map(|r|r.arity(3).ok()?.iter().map(|v|whole_in(v,0,n)).collect()).collect::<Option<Vec<Vec<i64>>>>()?;
 if r.iter().flatten().sum::<i64>()!=n{return None}let(a,b)=(r[0][2],r[1][2]);Some(vec![a+b,b,a])
}

fn ranking(v:&V,top:i64)->Res<Vec<i64>>{let x=all(v,|x|code(x,1,top))?;need(x.len()>0)?;distinct(&x)?;Ok(x)}
fn survey(op:&str,v:&V)->Res<J>{Ok(match op{
 "rates"=>{let x=wholes(v,6,0,10000000)?;let extra=x[3]+x[4]+x[5];let n=x[2]+extra;need(0<n&&n<=x[1]&&x[1]<=x[0])?;vec![extra,n,percent(n,x[0]),percent(n,x[1])].into()}
 "age"=>{let n=code(v,0,130)?;vec![(19..80).contains(&n),(18..80).contains(&n),(20..65).contains(&n),(19..65).contains(&n)].into()}
 "screening"=>{let x=v.arity(3)?.iter().map(|x|opt(x,V::flag)).collect::<Res<Vec<_>>>()?;x[1].zip(x[2]).map(|(s,o)|1+2*i64::from(!s)+i64::from(!o)).into()}
 "a02"=>{let x=codes(v,3,5)?;arr![flip(x[0],5),flip(x[1],5),flip(x[2],5),x[0].zip(x[2]).map(|(a,b)|a>=4&&b>=4)]}
 "companions"=>{let x:Vec<i64>=ranking(v,12)?.into_iter().map(|k|if k==8{2}else{k}).collect();let mut s=x.clone();s.sort();s.dedup();arr![x[0],s]}
 "concordance"=>{let mut o=vec![];for(i,(r,top))in v.arity(3)?.iter().zip([12,20,25]).enumerate(){let r=r.arity(2)?;let x=ranking(&r[0],top)?;let last=top+i64::from(i==0);let w=code(&r[1],1,last)?;
   let k=if w==last||i==0&&w==6{None}else{Some(if i==0&&w>6{w-1}else{w})};o.push(k.map(|k|match x.iter().position(|c|*c==k){Some(0)=>2i64,Some(_)=>1,None=>0}))}
  let sum:Option<i64>=o.iter().copied().sum();o.push(sum);o.into()}
 "gap"=>{let x=wholes(v,3,0,1000)?;arr![x[1]-x[0],(x[1]-x[0]).abs()==x[2]]}
 "a11"=>{let r=v.arity(2)?;if code(&r[0],1,9)?==9{need(r[1].is_null())?;return Ok(J::Null)}let x=codes(&r[1],9,5)?;arr![arr![flip(x[0],5),x[1],flip(x[2],5),flip(x[3],5),flip(x[5],5),x[6],x[7]],x[4].map(|k|k==2)]}
 "chronic"=>{let x=codes(v,13,2)?;let yes=x.iter().filter(|k|**k==Some(2)).count();let open=x.iter().filter(|k|k.is_none()).count();vec![yes.min(4),(yes+open).min(4)].into()}
 "c3"=>{let mut x=codes(v,11,4)?;let look=x.remove(5).map(|k|k==3);match x.into_iter().collect::<Option<Vec<i64>>>(){Some(x)=>{let raw=x.iter().sum::<i64>();arr![raw,raw+10-2*(x[4]+x[7]),look]}None=>arr![J::Null,J::Null,look]}}
 "loneliness"=>J::List(codes(v,3,4)?.into_iter().map(|x|flip(x,4)).collect()),
 "support"=>{let mut o=vec![];for(i,x)in v.arity(4)?.iter().enumerate(){let from:&[i64]=if i<3{&[0,1,3,5,10]}else{&[0,1,3,6,11,21]};o.push(opt(x,|x|code(x,1,from.len()as i64))?.map(|k|vec![Some(from[k as usize-1]),from.get(k as usize).map(|n|n-1)]))}o.into()}
 "indicators"=>{let top=[-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5i64];       // minus: reversed
  J::List(v.arity(14)?.iter().zip(top).map(|(x,t)|{let x=opt(x,|x|code(x,i64::from(t!=10),t.abs()))?;Ok(if t<0{flip(x,-t)}else{x.into()})}).collect::<Res<_>>()?)}
 "external"=>{let x=codes(v,3,5)?;arr![flip(x[2],5),flip(x[0],5),flip(x[1],5)]}
 "directions"=>{let mut o=vec![];for(i,r)in v.arity(4)?.iter().enumerate(){for((x,s),item)in wholes(r,7,-1,1)?.iter().zip([1,-1,1,1,1,-1,-1i64]).zip([1,2,3,4,6,7,8]){if *x!=if i==0{s}else{-s}{o.push(vec![i as i64+1,item])}}}o.into()}
 "targeted"=>{let x=wholes(v,4,0,1000)?;arr![x[0]-x[3],x[1]-x[3],x[2]-x[3],x[2]>200]}
 "paths"=>{let x=wholes(v,5,-10000,10000)?;let(d,a,b)=(100*x[0],x[1]*x[2],x[3]*x[4]);vec![d,a,b,a+b,d+a+b].into()}
 _=>return Err(Reject)})}

fn classify(k:&V,d:&V)->Res<J>{
 let k=code(k,1,6)?;let d=d.arity(3)?.iter().map(|x|opt(x,V::flag)).collect::<Res<Vec<_>>>()?;
 let worlds:Vec<i64>=(0..8).filter(|w|(0..3).all(|i|d[i].map_or(true,|x|x==(w>>(2-i)&1==1)))).collect();let ones=||worlds.iter().map(|w|w.count_ones()as i64);let(low,high)=(ones().min().unwrap(),ones().max().unwrap());
 Ok(obj!{"group":[Some("alone"),Some("close"),Some("close"),Some("organized"),Some("organized"),None][k as usize-1],"possible":worlds.iter().map(|w|format!("{w:03b}")).collect::<Vec<_>>(),"lower":low,"upper":high,"overlap":vec![low>=2,high>=2]})
}
fn compare_ticks(v:&V)->Res<J>{let x=wholes(v,3,-10000,10000)?;Ok(obj!{"direction":x.iter().map(|v|v.signum()).collect::<Vec<_>>(),"residual":x.iter().sum::<i64>()})}

fn kind(partner:bool,child:bool,other:bool)->i64{(if partner{1}else{5})+i64::from(child)+2*i64::from(other)}
fn change(a:i64,b:i64)->i64{match(a,b){(1,1)|(5,5)=>0,(1,5)=>2,(1|5,_)=>1,_=>3}}
fn home(v:&V)->Res<[i64;4]>{let x=wholes(v,4,0,10000)?;need(x[0]<2)?;Ok([1+x.iter().sum::<i64>(),kind(x[0]==1,x[1]>0,x[2]+x[3]>0),x[2],x[3]])}
fn between(u:[i64;4],v:[i64;4])->Vec<i64>{let(a,b)=(u[1],v[1]);let s=change(a,b);let more=match(a,b){_ if a==b=>0,(2,1)=>2,(2,4)|(6,8)if v[2]>0&&v[3]==0=>1,_=>s};vec![v[0]-u[0],a,b,s,more]}
fn fraction(a:i64,b:i64)->Vec<i64>{fn gcd(a:i64,b:i64)->i64{if b==0{a.abs()}else{gcd(b,a%b)}}let g=gcd(a,b);vec![a/g,b/g]}
type Plot=([i64;3],[i64;3],[i64;3],[[i64;3];2]);
fn plot(axis:&V,model:&V)->Res<(Plot,bool)>{let later=code(model,1,2)?==2;Ok((match(axis.text()?,later){
 ("complexity",false)=>([0,-2,4],[0,-9,22],[0,-8,-29],[[0;3];2]),("complexity",true)=>([0,1,11],[0,-11,23],[0,0,-19],[[0,-16,-12],[0,-23,-42]]),
 ("size",false)=>([0,-3,3],[0,-8,22],[0,-8,-29],[[0;3];2]),("size",true)=>([0,0,9],[0,-11,22],[0,1,-18],[[0,-15,-17],[0,-24,-36]]),_=>return Err(Reject)},later))}
fn homes(op:&str,p:&Ps)->Res<J>{Ok(match(op,p){
 ("living",[a,b,c])=>if let(V::Bool(a),V::Bool(b),V::Bool(c))=(a,b,c){kind(*a,*b,*c)}else{0}.into(),
 ("change",[a,b])=>whole_in(a,1,8).zip(whole_in(b,1,8)).map_or(4,|(a,b)|change(a,b)).into(),
 ("roster",[v])=>home(v)?[..2].to_vec().into(),
 ("observed",[u,v])=>between(home(u)?,home(v)?).into(),
 ("panel",[u,v])=>{let read=|x|->Res<Vec<(String,[i64;4])>>{keyed(x,2)?.iter().map(|r|Ok((r[0].str()?.to_string(),home(&r[1])?))).collect()};let(u,v)=(read(u)?,read(v)?);
  let find=|w:&Vec<(String,[i64;4])>,k:&str|w.iter().find(|r|r.0==k).map(|r|r.1);let alone=|a:&Vec<(String,[i64;4])>,b|a.iter().filter(|r|find(b,&r.0).is_none()).map(|r|r.0.clone()).collect::<Vec<_>>();
  arr![u.iter().filter_map(|(k,a)|Some(arr![k.clone(),between(*a,find(&v,k)?)])).collect::<Vec<J>>(),alone(&u,&v),alone(&v,&u)]}
 ("needs",[u,v])=>{let read=|w:&V|->Res<Option<(i64,i64)>>{let w=w.arity(2)?;Ok(opt(&w[0],|x|code(x,-10000000,10000000))?.zip(opt(&w[1],|x|code(x,1,10000000))?))};let(u,v)=(read(u)?,read(v)?);
  arr![u.map(|(a,b)|fraction(a,b)),v.map(|(a,b)|fraction(a,b)),u.zip(v).map(|((a,b),(c,d))|fraction(c*b-a*d,b*d)),u.map(|(a,b)|a<b),v.map(|(a,b)|a<b)]}
 ("trend",[v])=>{let x=wholes(v,3,1,10000000)?;let pct=|n:i64|(2000*(x[2]-n)+n).div_euclid(2*n);vec![pct(x[0]),pct(x[1]),100*x[1]-112*x[0]].into()}
 ("totals",[n,r])=>{let(n,r)=(wholes(n,3,0,1000000)?,wholes(r,3,0,1000)?);let moved=n[1]+n[2];let all=n[0]+moved;need(all>0)?;vec![all,moved,percent(moved,all),r[1]+r[2],r.iter().sum::<i64>()-1000].into()}
 ("relative_deltas",[v])=>{let x=wholes(v,3,-10000,10000)?;vec![x[1].signum(),x[1]-x[0],x[2]-x[0]].into()}
 ("linear",[axis,model,v])=>{let((c,s,g,more),later)=plot(axis,model)?;let limits=[(0,2),(0,2),(0,2),(0,130),(0,1),(0,1),(-10000,10000),(-100,100),(0,1),(1,10000)];
  let x=v.arity(10)?.iter().zip(limits).map(|(v,(lo,hi))|code(v,lo,hi)).collect::<Res<Vec<_>>>()?;let(m,z)=(x[0]as usize,x[2]as usize);let l=i64::from(later);
  (100*(674-3*l+c[m]+s[x[1]as usize]+g[z]+if m>0{more[m-1][z]}else{0}-x[3]-9*x[4]+32*x[5]+9*x[7]-9*x[8]+(2+l)*x[9])+39*x[6]).into()}
 ("comparisons",[axis,model,g,m])=>{let((c,_,own,more),later)=plot(axis,model)?;let(g,m)=(code(g,0,2)?as usize,code(m,1,2)?as usize);let extra=more[m-1][g];let within=c[m]+extra;arr![if later&&g>0{Some(extra)}else{None},within,own[g]+within,own[g]+extra]}
 ("percentage",[v])=>((1000.*(code(v,-500,500)?as f64/100.).exp_m1()+0.5).floor()as i64).into(),
 _=>return Err(Reject)})}

fn main(){serve(|id,x|{let x=x.arity(2)?;let(op,p)=(x[0].str()?,&x[1].list()?[..]);match(&id[11..],op,p){
 ("H08","path",[t,a,b])=>path(t,a,b),("H09","child",[t,a])=>child(t,a),("H12","theory",[a,b,c])=>theory(a,b,c),("nested","nested",[d,q@..])if q.len()==4=>nested(d,q),
 ("scale","rounding",[_,_,_])=>Ok(rounding(p)),("scale","orientation",[a,b])=>Ok(orientation(a,b)),("scale","risk",[a,b])=>Ok(risk(a,b).into()),
 ("H31",_,[v])=>survey(op,v),("H33","classify",[k,d])=>classify(k,d),("H33","compare",[v])=>compare_ticks(v),("H34",_,_)=>homes(op,p),_=>Err(Reject)}})}
