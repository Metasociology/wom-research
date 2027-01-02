// Three comparison programs as functions of their inputs. A request is [operation, parameters].
using System;using System.Collections.Generic;using System.Linq;
class Rules:A{
 const long TOP=(1L<<53)-1;
 static readonly Dictionary<string,Func<V,object>> ops=new Dictionary<string,Func<V,object>>(StringComparer.Ordinal);
 static void Op(string name,int n,Func<V,object> f){ops[name]=p=>f(p.Arity(n));}
 static string Group(V v){return v.IsNull?null:v.Str;}
 static string Role(string[] g){
  if(g.Contains(null))return "unknown";
  int kinds=g.Distinct(StringComparer.Ordinal).Count();
  return kinds==1?"coordinator":kinds==3?"liaison":g[0]==g[1]?"representative":g[0]==g[2]?"itinerant":"gatekeeper";
 }
 static object Tally(V p){
  Need(p[0].Len<=8);var g=p[0].L.Select(Group).ToList();Need(g.Distinct().Count()==g.Count);
  var n=(from a in g from b in g from c in g select Role(new[]{a,b,c})).GroupBy(r=>r).ToDictionary(r=>r.Key,r=>r.Count());
  return new Obj(new[]{"coordinator","representative","itinerant","gatekeeper","liaison","unknown"}.SelectMany(r=>new object[]{r,n.ContainsKey(r)?n[r]:0}).ToArray());
 }
 static object Pairs(V p){
  var r=Rows(p[0],2).Select(q=>q.L.Select(w=>w.Arity(2).L.Select(s=>s.Str).ToArray()).ToArray()).ToList();
  Func<Func<string[][],bool>,object> part=f=>V.Ratio(r.Count(f),r.Count);Func<string[][],bool> near=q=>q[0][0]==q[1][0],apart=q=>q[0][1]!=q[1][1];
  return new Obj("same_area",part(near),"different_job",part(apart),"both",part(q=>near(q)&&apart(q)));
 }
 static object Matrix(V p){
  int n=p[0].Len;Need(n>=1&&n<=30);int who=(int)p[1].Count(n-1);var m=Rows(p[0],n).Select(r=>r.L.Select(v=>v.Bit).ToArray()).ToArray();
  for(int i=0;i<n;i++)Need(Convert.ToInt32(m[i][i])==0);
  return new Obj("in",m.Sum(r=>Convert.ToInt32(r[who])),"out",m[who].Sum(v=>Convert.ToInt32(v)));
 }
 static object Choices(V p){
  var who=Names(p[0]);var g=Graph(who,Rows(p[1],2),true);int k=At(who,p[2]);var all=Enumerable.Range(0,who.Count);
  return new Obj("in",all.Count(i=>g[i,k]),"out",all.Count(i=>g[k,i]));
 }
 static object Claims(V p){
  var r=Rows(p[0],3).Select(x=>Tuple.Create(x[0].Str,x[1].Str,x[2].Count(TOP))).ToList();Need(r.Select(x=>Tuple.Create(x.Item1,x.Item2)).Distinct().Count()==r.Count);
  return r.GroupBy(x=>x.Item2,x=>x.Item3,StringComparer.Ordinal).Where(g=>g.Max()>g.Min()).OrderBy(g=>g.Key,TEXT).Select(g=>(object)new object[]{g.Key,g.Max()-g.Min()}).ToArray();
 }
 // The person whose friends are counted belongs to the group but not to the friends.
 static object Scene(V[] v,string name=null){
  long m=v[0].Count(TOP),h=v[1].Count(TOP),f=v[2].Count(TOP),g=v[3].Count(TOP);Need(g<=h&&g<=f&&f-g<=m-h-1);
  double? p=null;if(f>0)p=(double)g/f;double e=(double)h/m;double? bias=null;if(h>0)bias=1-p/e;
  var rest=new object[]{"p",p,"e",e,"twice_p",2*p,"bias",bias};return new Obj(name==null?rest:new object[]{"scenario",name}.Concat(rest).ToArray());
 }
 static object Table(V p){return Keyed(p[0],5).OrderBy(r=>r[0].Str,TEXT).Select(r=>Scene(r.L.Skip(1).ToArray(),r[0].Str)).ToArray();}
 // y(u,a) is attendance on the second day for the invitation u and attendance a on the first.
 static object World(Func<int,int,double> y){
  double no=.5*y(0,0)+.5*y(1,0),yes=.5*y(0,1)+.5*y(1,1);
  return new Obj("observed_AB",new object[]{new object[]{0,y(0,0)},new object[]{1,y(1,1)}},"B_rate_if_A_0",no,"B_rate_if_A_1",yes,"difference",yes-no);
 }
 static object Rates(V p){var t=Rows(p[0].Arity(2),2).Select(r=>r.L.Select(Share).ToArray()).ToArray();return World((u,a)=>t[u][a]);}
 static object Story(V p){
  switch(p[0].Str){case "common_cause":return World((u,a)=>u);case "influence":return World((u,a)=>a);default:Need(false);return null;}
 }
 static void Main(){
  Op("compare role",1,p=>Role(p[0].Arity(3).L.Select(Group).ToArray()));Op("compare tally",1,Tally);Op("compare pairs",1,Pairs);Op("compare matrix",2,Matrix);Op("compare choices",3,Choices);Op("compare claims",1,Claims);
  Op("exposure measures",4,p=>Scene(p.L.ToArray()));Op("exposure table",1,Table);Op("twins story",1,Story);Op("twins world",1,Rates);
  foreach(var id in new[]{"compare","exposure","twins"}){var home=id;On(home,x=>{Func<V,object> f;Need(ops.TryGetValue(home+" "+x.Arity(2)[0].Str,out f));return f(x[1]);});}
  Serve();
 }
}
