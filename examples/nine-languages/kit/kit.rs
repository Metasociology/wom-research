// Raw JSON reader and typed JSON writer. One request per line: ["id",[arguments]].
#![allow(dead_code)]
use std::io::{BufRead,Write};
pub struct Reject;
pub type Res<T>=Result<T,Reject>;
pub fn need(ok:bool)->Res<()>{if ok{Ok(())}else{Err(Reject)}}
pub const MAX:i64=9007199254740991;
#[derive(Clone,Debug,PartialEq)]
pub enum V{Null,Bool(bool),Num(String,f64),Str(String),List(Vec<V>),Map(Vec<(String,V)>)}
impl V{
 pub fn is_null(&self)->bool{matches!(self,V::Null)}
 pub fn is_num(&self)->bool{matches!(self,V::Num(..))}
 pub fn is_list(&self)->bool{matches!(self,V::List(_))}
 pub fn list(&self)->Res<&Vec<V>>{if let V::List(v)=self{Ok(v)}else{Err(Reject)}}
 pub fn len(&self)->Res<usize>{Ok(self.list()?.len())}
 pub fn at(&self,i:usize)->Res<&V>{self.list()?.get(i).ok_or(Reject)}
 pub fn pairs(&self)->Res<&Vec<(String,V)>>{if let V::Map(v)=self{Ok(v)}else{Err(Reject)}}
 pub fn get(&self,k:&str)->Res<&V>{self.pairs()?.iter().rev().find(|p|p.0==k).map(|p|&p.1).ok_or(Reject)}
 pub fn has(&self,k:&str)->bool{self.get(k).is_ok()}
 pub fn arity(&self,n:usize)->Res<&Vec<V>>{let l=self.list()?;need(l.len()==n)?;Ok(l)}
 pub fn real(&self)->Res<f64>{if let V::Num(_,d)=self{need(d.is_finite())?;Ok(*d)}else{Err(Reject)}}
 pub fn upto(&self,max:i64)->Res<i64>{let d=self.real()?;need(d>=0.&&d<=max as f64&&d.fract()==0.)?;Ok(d as i64)}
 pub fn count(&self)->Res<i64>{self.upto(MAX)}
 pub fn integer(&self)->Res<i64>{let d=self.real()?;need(d.abs()<=MAX as f64&&d.fract()==0.)?;Ok(d as i64)}
 pub fn bit(&self)->Res<i64>{self.upto(1)}
 pub fn flag(&self)->Res<bool>{if let V::Bool(b)=self{Ok(*b)}else{Err(Reject)}}
 pub fn text(&self)->Res<&str>{if let V::Str(s)=self{Ok(s)}else{Err(Reject)}}
 pub fn str(&self)->Res<&str>{let s=self.text()?;need(!s.is_empty())?;Ok(s)}
}
struct Reader<'a>{b:&'a[u8],p:usize}
impl<'a> Reader<'a>{
 fn ws(&mut self){while self.p<self.b.len()&&b" \t\r\n".contains(&self.b[self.p]){self.p+=1}}
 fn value(&mut self)->V{
  self.ws();
  match self.b[self.p]{
   b'['=>{self.p+=1;let mut l=vec![];self.ws();if self.b[self.p]==b']'{self.p+=1;return V::List(l)}
    loop{l.push(self.value());self.ws();self.p+=1;match self.b[self.p-1]{b']'=>return V::List(l),b','=>{},_=>panic!("json")}}}
   b'{'=>{self.p+=1;let mut m=vec![];self.ws();if self.b[self.p]==b'}'{self.p+=1;return V::Map(m)}
    loop{self.ws();let k=self.string();self.ws();assert!(self.b[self.p]==b':');self.p+=1;let v=self.value();m.push((k,v));self.ws();self.p+=1;
     match self.b[self.p-1]{b'}'=>return V::Map(m),b','=>{},_=>panic!("json")}}}
   b'"'=>V::Str(self.string()),
   b'n'=>{self.p+=4;V::Null}
   b't'=>{self.p+=4;V::Bool(true)}
   b'f'=>{self.p+=5;V::Bool(false)}
   _=>{let q=self.p;while self.p<self.b.len()&&b"+-0123456789.eE".contains(&self.b[self.p]){self.p+=1}
    let r=std::str::from_utf8(&self.b[q..self.p]).unwrap();V::Num(r.to_string(),r.parse().expect("number"))}
  }
 }
 fn hex(&mut self)->u32{let r=u32::from_str_radix(std::str::from_utf8(&self.b[self.p..self.p+4]).unwrap(),16).unwrap();self.p+=4;r}
 fn string(&mut self)->String{
  self.p+=1;let mut out:Vec<u8>=vec![];
  loop{let c=self.b[self.p];self.p+=1;
   match c{b'"'=>return String::from_utf8(out).unwrap(),
    b'\\'=>{let e=self.b[self.p];self.p+=1;
     match e{b'n'=>out.push(10),b't'=>out.push(9),b'r'=>out.push(13),b'b'=>out.push(8),b'f'=>out.push(12),
      b'u'=>{let mut u=self.hex();if (0xD800..0xDC00).contains(&u){self.p+=2;u=0x10000+((u-0xD800)<<10)+(self.hex()-0xDC00)}
       out.extend(char::from_u32(u).unwrap().to_string().bytes())}
      _=>out.push(e)}}
    _=>out.push(c)}}
 }
}
pub fn parse(s:&str)->V{let mut r=Reader{b:s.as_bytes(),p:0};let v=r.value();r.ws();assert!(r.p==s.len());v}
#[derive(Clone,Debug)]
pub enum J{Null,Bool(bool),Int(i128),Real(f64),Str(String),List(Vec<J>),Obj(Vec<(String,J)>)}
impl From<bool> for J{fn from(x:bool)->J{J::Bool(x)}}
impl From<i32> for J{fn from(x:i32)->J{J::Int(x as i128)}}
impl From<i64> for J{fn from(x:i64)->J{J::Int(x as i128)}}
impl From<usize> for J{fn from(x:usize)->J{J::Int(x as i128)}}
impl From<f64> for J{fn from(x:f64)->J{J::Real(x)}}
impl From<&str> for J{fn from(x:&str)->J{J::Str(x.to_string())}}
impl From<String> for J{fn from(x:String)->J{J::Str(x)}}
impl<T:Into<J>> From<Option<T>> for J{fn from(x:Option<T>)->J{x.map_or(J::Null,|v|v.into())}}
impl<T:Into<J>> From<Vec<T>> for J{fn from(x:Vec<T>)->J{J::List(x.into_iter().map(|v|v.into()).collect())}}
impl From<&V> for J{fn from(x:&V)->J{match x{V::Null=>J::Null,V::Bool(b)=>J::Bool(*b),V::Str(s)=>J::Str(s.clone()),V::List(l)=>J::List(l.iter().map(|v|v.into()).collect()),
 V::Map(m)=>J::Obj(m.iter().map(|(k,v)|(k.clone(),v.into())).collect()),V::Num(r,d)=>if r.contains(['.','e','E']){J::Real(*d)}else{J::Int(r.parse().unwrap())}}}}
#[macro_export] macro_rules! obj{($($k:literal : $v:expr),* $(,)?)=>{J::Obj(vec![$(($k.to_string(),J::from($v))),*])}}
#[macro_export] macro_rules! arr{($($v:expr),* $(,)?)=>{J::List(vec![$(J::from($v)),*])}}
pub fn ratio(a:f64,b:f64)->Option<f64>{if b==0.{None}else{Some(a/b)}}
fn quote(s:&str,b:&mut String){b.push('"');for c in s.chars(){match c{'"'|'\\'=>{b.push('\\');b.push(c)},c if (c as u32)<32=>b.push_str(&format!("\\u{:04x}",c as u32)),c=>b.push(c)}}b.push('"')}
pub fn put(x:&J,b:&mut String){match x{
 J::Null=>b.push_str("null"),J::Bool(t)=>b.push_str(if *t{"true"}else{"false"}),J::Int(n)=>b.push_str(&n.to_string()),
 J::Real(d)=>{assert!(d.is_finite(),"nonfinite");b.push_str(&format!("{:?}",d))},
 J::Str(s)=>quote(s,b),
 J::List(l)=>{b.push('[');for(i,v)in l.iter().enumerate(){if i>0{b.push(',')}put(v,b)}b.push(']')},
 J::Obj(m)=>{b.push('{');for(i,(k,v))in m.iter().enumerate(){if i>0{b.push(',')}quote(k,b);b.push(':');put(v,b)}b.push('}')}}}
pub fn serve(f:fn(&str,&V)->Res<J>){
 std::panic::set_hook(Box::new(|_|{}));
 let out=std::io::stdout();let mut out=std::io::BufWriter::new(out.lock());
 for line in std::io::stdin().lock().lines(){
  let line=line.unwrap();
  let r=std::panic::catch_unwind(||{
   let v=parse(&line);let l=match &v{V::List(l)=>l,_=>panic!("request")};
   let id=match &l[0]{V::Str(s)=>s,_=>panic!("id")};
   match f(id,&l[1]){Ok(j)=>{let mut b=String::from("{\"s\":\"ok\",\"v\":");put(&j,&mut b);b.push('}');b},Err(_)=>"{\"s\":\"reject\"}".to_string()}});
  let text=r.unwrap_or_else(|e|{let m=e.downcast_ref::<String>().cloned().or(e.downcast_ref::<&str>().map(|s|s.to_string())).unwrap_or_default();
   let mut b=String::from("{\"s\":\"error\",\"e\":");quote(&format!("panic: {}",m),&mut b);b.push('}');b});
  out.write_all(text.as_bytes()).unwrap();out.write_all(b"\n").unwrap();
 }
}
