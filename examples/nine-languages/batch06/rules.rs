// Table 5, thousandths of log odds and standard errors.
const FORMS:[&str;2]=["bonding","bridging"];const MODELS:[&str;4]=["alone","together","own ties","race"];const GROUPS:[&str;4]=["Black","Asian","Native","Other"];
const MAIN:[[(i32,i32);4];2]=[[(-127,32),(-151,35),(-101,36),(-196,39)],[(21,41),(-53,39),(-43,39),(-70,43)]];
const MORE:[[(i32,i32);4];2]=[[(296,107),(-190,224),(-20,216),(248,101)],[(153,96),(-179,226),(-44,241),(-35,110)]];
fn association(x:&V)->Res<J>{
 let x=x.arity(2)?;let(e,s)=MAIN[at(&FORMS,&x[0])?][at(&MODELS,&x[1])?];let(lo,hi)=(100*e-196*s,100*e+196*s);let(b,l,h)=(e as f64/1e3,lo as f64/1e5,hi as f64/1e5);
 Ok(obj!{"logOdds":b,"interval":arr![l,h],"oddsRatio":b.exp(),"oddsInterval":arr![l.exp(),h.exp()],"differs":lo>0||hi<0})
}
fn race(x:&V)->Res<J>{
 let x=x.arity(2)?;let f=at(&FORMS,&x[0])?;let(e,s)=MORE[f][at(&GROUPS,&x[1])?];let b=(MAIN[f][3].0+e)as f64/1e3;
 Ok(obj!{"logOdds":b,"oddsRatio":b.exp(),"interaction":arr![e as f64/1e3,s as f64/1e3]})
}
fn levels(x:&V)->Res<J>{
 let r=keyed(&x.arity(1)?[0],4)?;let f=r.iter().map(|p|Ok(vec![p[1].bit()?,p[2].bit()?])).collect::<Res<Vec<_>>>()?;let y=r.iter().map(|p|Ok(p[3].bit()? as f64)).collect::<Res<Vec<_>>>()?;
 Ok(jointly(&f,&y,&["community","own"]))
}
fn main(){serve(|id,x|match &id[2..]{"C10.association"=>association(x),"C10.race"=>race(x),"C10.levels"=>levels(x),_=>panic!("no rule {id}")})}
