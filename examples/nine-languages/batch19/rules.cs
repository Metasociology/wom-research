using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Available(V x){
  x.Arity(3);var r=Keyed(x[0],2);var who=Heads(r);var size=r.Select(v=>Whole(v[1])).ToList();int own=At(who,x[1]);long all=size.Sum();Need(size[own]>=1&&all>1);var met=x[2].L.Select(c=>At(who,c)).ToList();
  Need(size.Select((n,g)=>met.Count(c=>c==g)<=n-(g==own?1:0)).All(b=>b));double? seen=Avg(met.Select(c=>c==own?0.0:1.0));double expected=(double)(all-size[own])/(all-1);return new Obj("observed",seen,"expected",expected,"excess",seen-expected);
 }
 static object Density(V x){
  x.Arity(1);var close=new Dictionary<string,double>{{"friends",1},{"family",.75},{"acquaintances",.5},{"strangers",0},{"dislike",0}};var p=x[0].L.Select(v=>{double d;if(v.IsNull)return (double?)null;Need(close.TryGetValue(v.Str,out d));return d;}).ToList();
  return new Obj("density",Avg(p.Where(v=>v!=null).Select(v=>v.Value)),"missing",p.Count(v=>v==null),"ifZero",Avg(p.Select(v=>v??0)));
 }
 // Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
 static object Order(V x){
  x.Arity(1);var r=Keyed(x[0],4).Select(v=>new{t=v[1].Count(1),f=v[2].Count(1),y=Number(v[3])}).ToList();Func<int,double?> gap=f=>Avg(r.Where(v=>v.f==f&&v.t==1).Select(v=>v.y-r[0].y))-Avg(r.Where(v=>v.f==f&&v.t==0).Select(v=>v.y-r[0].y));
  double? before=gap(1),after=gap(0);return new Obj("before",before,"after",after,"interaction",after-before);
 }
 // Table 2, printed page 370. A capital marks preference or ability, an exclamation mark a coefficient printed without an asterisk.
 static readonly string[] TABLE={"known:black -1,hispanic -1,Pextroversion 1","discuss:black -1,female -1,hispanic -1,Pextroversion 1","density:asian -1,Pextroversion 1,Aquality 1,!openness -1","sex:age squared 1,female -1",
  "race:asian 1,black 1,hispanic 1,native -1,other 1,Popenness 1,Aaccuracy 1","age:asian -1,Pextroversion -1"};
 static object Related(V x){
  x.Arity(1);string o=x[0].Str;var row=TABLE.FirstOrDefault(t=>t.Split(':')[0]==o);Need(row!=null);var all=row.Split(':')[1].Split(',');
  Func<string,object> pick=k=>all.Where(s=>k=="" ?char.IsLower(s[0]):s.StartsWith(k,StringComparison.Ordinal)).Select(s=>{int i=s.LastIndexOf(' ');return V.Arr(s.Substring(k.Length,i-k.Length),int.Parse(s.Substring(i+1)));}).ToList();
  return new Obj("opportunity",pick(""),"preference",pick("P"),"ability",pick("A"),"unmarked",pick("!"));
 }
 static object Joint(V x,bool bits,params string[] names){
  x.Arity(1);var r=Keyed(x[0],5);var f=r.Select(v=>new[]{1,2,3}.Select(k=>(int)v[k].Count(1)).ToArray()).ToList();var y=r.Select(v=>bits?v[4].Count(1):Number(v[4])).ToList();return Jointly(f,y.Select(v=>v-y[0]).ToList(),names);
 }
 static object Supply(V x){
  x.Arity(1);var r=Keyed(x[0],3).Select(v=>new{k=v[0].Str,n=(double)Whole(v[1]),p=Share(v[2])}).ToList();Need(r.Count>0);
  return new Obj("supply",r.Select(v=>V.Arr(v.k,v.n*v.p)).ToList(),"total",Total(r.Select(v=>v.n*v.p)),"likeliest",r.Where(v=>v.p==r.Max(w=>w.p)).Select(v=>v.k).OrderBy(k=>k,TEXT).ToList(),"largest",r.Where(v=>r.All(w=>Exact(v.n,v.p,-w.n,w.p)>=0)).Select(v=>v.k).OrderBy(k=>k,TEXT).ToList());
 }
 static void Main(){On("R03.available",Available);On("R03.density",Density);On("R03.order",Order);On("R03.related",Related);On("R03.together",x=>Joint(x,false,"opportunity","preference","ability"));On("R05.explain",x=>Joint(x,true,"strength","parentChild","woman"));On("R05.supply",Supply);Serve();}
}
