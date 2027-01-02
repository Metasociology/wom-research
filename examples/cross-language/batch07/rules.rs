fn composition(x:&V)->Res<J>{Ok(compare(keyed(&x.arity(1)?[0],4)?.iter().map(|r|Ok((r[2].str()?,1-r[1].bit()?,r[3].bit()? as f64))).collect::<Res<_>>()?))}
fn main(){serve(|id,x|match &id[2..]{"C11.composition"=>composition(x),_=>panic!("no rule {id}")})}
