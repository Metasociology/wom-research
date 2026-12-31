using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Access(V x){
  x.Arity(2);var r=Keyed(x[0],2);var v=r.Select(c=>Number(c[1],0)).ToList();double? used=x[1].IsNull?(double?)null:v[At(Heads(r),x[1])];bool any=v.Count>0;
  return new Obj("highest",any?v.Max():(double?)null,"count",v.Count,"range",any?v.Max()-v.Min():(double?)null,"used",used);
 }
 // Figure 1, printed page 473: from, to, sign.
 static readonly string[] ARROWS="origin network +|education network +|extensity network +|network tie -|network contact +|education contact +|tie contact -|education attained +|network attained +|contact attained +".Split('|');
 static object Routes(V x){
  x.Arity(2);string a=x[0].Str,b=x[1].Str;var e=ARROWS.Select(s=>s.Split(' ')).ToList();Func<string,bool> known=n=>e.Any(t=>t[0]==n||t[1]==n);Need(known(a)&&known(b)&&a!=b);
  var open=new Queue<Tuple<string,string,int>>();open.Enqueue(Tuple.Create(a,a,1));var done=new List<Tuple<string,int>>();
  while(open.Count>0){var p=open.Dequeue();foreach(var t in e.Where(t=>t[0]==p.Item2)){int sign=t[2]=="-"?-p.Item3:p.Item3;string path=p.Item1+">"+t[1];if(t[1]==b)done.Add(Tuple.Create(path,sign));else open.Enqueue(Tuple.Create(path,t[1],sign));}}
  return done.OrderBy(t=>t.Item1,TEXT).Select(t=>V.Arr(t.Item1,t.Item2)).ToList();
 }
 // Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
 static object Propositions(V x){
  x.Arity(1);var r=Keyed(x[0],5).Select(v=>new{o=(int)v[1].Count(1),w=v[2].IsNull?-1:(int)v[2].Count(1),c=v[3].IsNull?-1:(int)v[3].Count(1),y=Number(v[4],0)}).ToList();Need(r.All(v=>(v.w<0)==(v.c<0)));
  var users=r.Where(v=>v.c>=0).ToList();double from=r.Count>0?r[0].y:0;var contact=new Compare();var tie=new Compare();foreach(var v in users){contact.Add(v.o.ToString(),1-v.c,v.y-from);tie.Add(v.o.ToString(),1-v.w,v.c);}
  return new Obj("resources",contact.Get(),"tie",tie.Get(),"position",Avg(users.Where(v=>v.o==1).Select(v=>(double)v.c))-Avg(users.Where(v=>v.o==0).Select(v=>(double)v.c)),"informal",Avg(users.Select(v=>v.y-from))-Avg(r.Where(v=>v.c<0).Select(v=>v.y-from)));
 }
 static object Process(V x){
  x.Arity(4);var v=new[]{0,1,2}.Select(i=>x[i].Count(1)).ToList();v.Add(x[3].IsNull?0:x[3].Count(1));Need(v.Zip(v.Skip(1),(p,q)=>p>=q).All(b=>b));return new Obj("capital",v[2]==1,"processed",v[1]+v[2],"returned",x[3].IsNull?(bool?)null:v[3]==1);
 }
 static void Main(){On("F11.access",Access);On("F11.routes",Routes);On("F11.propositions",Propositions);On("F12.process",Process);Serve();}
}
