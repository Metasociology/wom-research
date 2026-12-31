fn kin(x:&V)->Res<J>{
 let mut n=[0i64;5];for r in keyed(&x.arity(1)?[0],2)?{n[match opt(&r[1],V::str)?{None=>4,Some("none")=>0,Some("not asked")=>1,Some("refused")=>2,Some("helped")=>3,_=>return Err(Reject)}]+=1}
 Ok(obj!{"none":n[0],"notAsked":n[1],"refused":n[2],"helped":n[3],"unknown":n[4],"helpedIfAsked":ratio(n[3] as f64,(n[2]+n[3])as f64)})
}
fn disposable(x:&V)->Res<J>{
 let x=x.arity(8)?;let b=x[..5].iter().map(|v|opt(v,V::bit)).collect::<Res<Vec<_>>>()?;let(start,end,seen)=(number(&x[5])?,opt(&x[6],number)?,number(&x[7])?);need(start<=seen&&end.map_or(true,|e|start<=e&&e<=seen))?;let has=|r:&[Option<i64>],v:Option<i64>|r.contains(&v);
 let candidate=if has(&b[..4],Some(0)){J::from(false)}else if has(&b[..4],None){J::Null}else{J::from(true)};let apart=if has(&b[1..],Some(0))&&has(&b[1..],Some(1)){J::from(true)}else if has(&b[1..],None){J::Null}else{J::from(false)};
 Ok(obj!{"candidate":candidate,"days":end.unwrap_or(seen)-start,"ended":end.is_some(),"apart":apart})
}
fn baselines(x:&V)->Res<J>{
 let x=x.arity(2)?;let r=keyed(&x[0],3)?;let c=r.iter().map(|v|Ok((v[1].str()?,v[2].str()?))).collect::<Res<Vec<_>>>()?;let g=graph(&heads(&r)?,&rows(&x[1],2)?,false)?;let mut pairs=vec![];for i in 0..c.len(){for j in 0..i{pairs.push((c[i].0==c[j].0,c[i].1==c[j].1,g[i][j]))}}
 let share=|tied:bool,within:bool|{let p:Vec<bool>=pairs.iter().filter(|p|(p.2||!tied)&&(p.1||!within)).map(|p|p.0).collect();ratio(p.iter().filter(|s|**s).count()as f64,p.len()as f64)};
 let report=|w:bool|{let(seen,chance)=(share(true,w),share(false,w));obj!{"observed":seen,"expected":chance,"excess":seen.zip(chance).map(|p|p.0-p.1)}};Ok(obj!{"whole":report(false),"within":report(true),"crossing":pairs.iter().filter(|p|p.2&&!p.1).count()})
}
fn consolidation(x:&V)->Res<J>{Ok(compare(rows(&x.arity(1)?[0],3)?.iter().map(|r|Ok((r[1].bit()?,1-r[0].bit()?,r[2].bit()?as f64))).collect::<Res<Vec<_>>>()?))}
fn turnover(x:&V)->Res<J>{
 let mut n=[[0f64;2];2];for r in rows(&x.arity(1)?[0],2)?{n[r[0].bit()?as usize][r[1].bit()?as usize]+=1.}let[[d,de],[s,se]]=n;Ok(obj!{"formed":ratio(s+se,s+se+d+de),"remaining":ratio(s,s+d),"endedSame":ratio(se,s+se),"endedDifferent":ratio(de,d+de)})
}
fn formation(x:&V)->Res<J>{
 let x=x.arity(3)?;let r=keyed(&x[0],2)?;let who=heads(&r)?;let(a,b)=(graph(&who,&rows(&x[1],2)?,true)?,graph(&who,&rows(&x[2],2)?,true)?);let mut n=[[[0f64;2];2];2];
 for(i,v)in r.iter().enumerate(){let h=v[1].bit()?as usize;for j in 0..who.len(){if i!=j{n[h][a[i][j]as usize][b[i][j]as usize]+=1.}}}let level=|m:[[f64;2];2]|obj!{"formed":ratio(m[0][1],m[0][0]+m[0][1]),"kept":ratio(m[1][1],m[1][0]+m[1][1])};Ok(obj!{"high":level(n[1]),"low":level(n[0])})
}
fn synthesis(x:&V)->Res<J>{
 let x=x.arity(3)?;let(trait_,measure)=(x[1].str()?,x[2].str()?);let(mut seen,mut studies)=(std::collections::HashSet::new(),std::collections::HashSet::new());let mut n=[0i64;3];
 for r in rows(&x[0],5)?{let k=(r[0].str()?,r[1].str()?,r[2].str()?,r[3].str()?);let z=match r[4].str()?{"+"=>0,"-"=>1,"ns"=>2,_=>return Err(Reject)};need(seen.insert(k))?;if k.2==trait_&&k.3==measure{n[z]+=1;studies.insert(k.0);}}
 let reading=match(n[0]>0,n[1]>0,n[2]>0){(true,true,_)=>"conflicting",(false,false,false)=>"not assessed",(false,false,true)=>"not significant",(_,_,true)=>"mixed",(true,_,_)=>"positive",_=>"negative"};
 Ok(obj!{"studies":studies.len(),"positive":n[0],"negative":n[1],"ns":n[2],"reading":reading})
}
fn main(){serve(|id,x|match &id[2..]{"R07.kin"=>kin(x),"R07.disposable"=>disposable(x),"R08.baselines"=>baselines(x),"R08.consolidation"=>consolidation(x),"R08.turnover"=>turnover(x),"R22.formation"=>formation(x),"R22.synthesis"=>synthesis(x),_=>panic!("no rule {id}")})}
