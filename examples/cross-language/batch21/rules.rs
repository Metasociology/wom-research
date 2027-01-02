fn with(c:J,missing:usize)->J{if let J::Obj(mut p)=c{p.push(("missing".to_string(),J::from(missing)));J::Obj(p)}else{c}}
fn forward(x:&V)->Res<J>{
 let x=x.arity(3)?;let(view,other)=(x[1].str()?,x[2].str()?);need(view!=other)?;let(mut t,mut missing)=(vec![],0);
 for r in keyed(&x[0],4)?{let w=r[1].str()?;let before=r[2].upto(5)?;match opt(&r[3],|v|v.upto(5))?{None=>missing+=1,Some(after)=>if w==view||w==other{t.push((before,(w==other)as i64,after as f64))}}}Ok(with(compare(t),missing))
}
fn reverse(x:&V)->Res<J>{
 let x=x.arity(2)?;let view=x[1].str()?;let(mut t,mut missing)=(vec![],0);for r in keyed(&x[0],4)?{let w=r[1].str()?;let friends=r[2].upto(5)?;match opt(&r[3],V::str)?{None=>missing+=1,Some(z)=>t.push((w,(friends==0)as i64,if z==view{1.}else{0.}))}}Ok(with(compare(t),missing))
}
// Table 1, printed page 1606, in thousandths. true stands for p < .05 against the community response.
fn published(x:&V)->Res<J>{
 let x=x.arity(3)?;let(o,v,w)=(x[0].str()?,x[1].str()?,x[2].str()?);need(v!=w)?;
 let cell=|k:&str|->Res<(i32,bool)>{Ok(match(o,k){("substances"|"trouble"|"volunteering","community")=>(0,false),("substances","expressive")=>(129,true),("substances","utilitarian")=>(80,false),("substances","theistic")=>(-211,true),
  ("trouble","expressive")=>(203,true),("trouble","utilitarian")=>(77,false),("trouble","theistic")=>(-226,true),("volunteering","expressive")=>(-305,true),("volunteering","utilitarian")=>(-303,true),("volunteering","theistic")=>(27,false),_=>return Err(Reject)})};
 let(a,b)=(cell(v)?,cell(w)?);let differs=if w=="community"{J::from(a.1)}else if v=="community"{J::from(b.1)}else{J::Null};Ok(obj!{"ratio":((a.0-b.0)as f64/1000.).exp(),"differs":differs})
}
// Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
fn second(x:&V)->Res<J>{
 let(e,u,t,joint)=match x.arity(1)?[0].str()?{
  "expressivist"=>((1106,"***"),(876,"***"),(25,""),"***"),"utilitarian"=>((534,"**"),(848,"***"),(205,""),"**"),"theistic"=>((553,"**"),(733,"**"),(1242,"***"),"***"),"moral relativist"=>((225,""),(-120,""),(-391,"**"),"***"),
  "friends using substances"=>((-9,""),(-81,""),(15,""),""),"friends in trouble"=>((-6,""),(-172,""),(-67,""),""),"friends volunteering"=>((49,""),(-20,""),(82,""),""),"friends of the same religion"=>((18,""),(-40,""),(58,""),""),
  "adult network closure"=>((-162,"**"),(-168,"*"),(61,""),"**"),"dating"=>((35,""),(34,""),(-150,""),""),"number of friends"=>((177,""),(270,"*"),(-28,""),""),_=>return Err(Reject)};
 let pair=|p:(i32,&str)|arr![p.0 as f64/1000.,p.1];Ok(obj!{"expressive":pair(e),"utilitarian":pair(u),"theistic":pair(t),"joint":joint})
}
fn main(){serve(|id,x|match &id[2..]{"R13.forward"=>forward(x),"R13.reverse"=>reverse(x),"R13.published"=>published(x),"R13.second"=>second(x),_=>panic!("no rule {id}")})}
