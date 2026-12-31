using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static Obj With(Compare c,int missing){var o=c.Get();o.P.Add(new KeyValuePair<string,object>("missing",missing));return o;}
 static object Forward(V x){
  x.Arity(3);string view=x[1].Str,other=x[2].Str;Need(view!=other);var r=Keyed(x[0],4).Select(v=>new{w=v[1].Str,a=v[2].Count(5),b=v[3].IsNull?(long?)null:v[3].Count(5)}).ToList();var c=new Compare();
  foreach(var v in r.Where(v=>v.b!=null&&(v.w==view||v.w==other)))c.Add(v.a.ToString(),v.w==view?0:1,v.b.Value);return With(c,r.Count(v=>v.b==null));
 }
 static object Reverse(V x){
  x.Arity(2);string view=x[1].Str;var r=Keyed(x[0],4).Select(v=>new{w=v[1].Str,n=v[2].Count(5),z=v[3].IsNull?null:v[3].Str}).ToList();var c=new Compare();foreach(var v in r.Where(v=>v.z!=null))c.Add(v.w,v.n>0?0:1,v.z==view?1:0);return With(c,r.Count(v=>v.z==null));
 }
 // Table 1, printed page 1606, in thousandths. true stands for p < .05 against the community response.
 static readonly Dictionary<string,Tuple<int,bool>> TABLE1=new Dictionary<string,Tuple<int,bool>>{
  {"substances/expressive",Tuple.Create(129,true)},{"substances/utilitarian",Tuple.Create(80,false)},{"substances/theistic",Tuple.Create(-211,true)},{"trouble/expressive",Tuple.Create(203,true)},{"trouble/utilitarian",Tuple.Create(77,false)},{"trouble/theistic",Tuple.Create(-226,true)},
  {"volunteering/expressive",Tuple.Create(-305,true)},{"volunteering/utilitarian",Tuple.Create(-303,true)},{"volunteering/theistic",Tuple.Create(27,false)}};
 static object Published(V x){
  x.Arity(3);string o=x[0].Str,v=x[1].Str,w=x[2].Str;Need(v!=w&&!o.Contains("/")&&!(v+w).Contains("/"));Func<string,Tuple<int,bool>> cell=k=>{Tuple<int,bool> t;if(k=="community"&&TABLE1.Keys.Any(q=>q.StartsWith(o+"/",StringComparison.Ordinal)))return Tuple.Create(0,false);Need(TABLE1.TryGetValue(o+"/"+k,out t));return t;};
  var a=cell(v);var b=cell(w);return new Obj("ratio",Math.Exp((a.Item1-b.Item1)/1000.0),"differs",w=="community"?a.Item2:v=="community"?b.Item2:(bool?)null);
 }
 // Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
 static readonly object[][] TABLE2={
  new object[]{"expressivist",1106,3,876,3,25,0,3},new object[]{"utilitarian",534,2,848,3,205,0,2},new object[]{"theistic",553,2,733,2,1242,3,3},new object[]{"moral relativist",225,0,-120,0,-391,2,3},new object[]{"friends using substances",-9,0,-81,0,15,0,0},
  new object[]{"friends in trouble",-6,0,-172,0,-67,0,0},new object[]{"friends volunteering",49,0,-20,0,82,0,0},new object[]{"friends of the same religion",18,0,-40,0,58,0,0},new object[]{"adult network closure",-162,2,-168,1,61,0,2},new object[]{"dating",35,0,34,0,-150,0,0},new object[]{"number of friends",177,0,270,1,-28,0,0}};
 static object Second(V x){
  x.Arity(1);string p=x[0].Str;var r=TABLE2.FirstOrDefault(t=>(string)t[0]==p);Need(r!=null);Func<int,string> stars=i=>new string('*',(int)r[i]);Func<int,object> pair=i=>V.Arr((int)r[i]/1000.0,stars(i+1));return new Obj("expressive",pair(1),"utilitarian",pair(3),"theistic",pair(5),"joint",stars(7));
 }
 static void Main(){On("R13.forward",Forward);On("R13.reverse",Reverse);On("R13.published",Published);On("R13.second",Second);Serve();}
}
