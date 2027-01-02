using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Network(V x){
  x.Arity(1);var seen=new HashSet<Tuple<string,string>>();var sure=new List<string>();var maybe=new List<string>();
  foreach(var r in Rows(x[0],4)){string role=r[0].Str,k=r[1].Str;Need(k=="tie"||k=="club");Need(seen.Add(Tuple.Create(role,r[2].Str)));double? n=r[3].IsNull?(double?)null:Number(r[3],0,366);
   bool often=n>=(k=="tie"?24:12);if(often)sure.Add(role);if(often||n==null)maybe.Add(role);}
  Func<List<string>,int> kinds=l=>new HashSet<string>(l,StringComparer.Ordinal).Count;return new Obj("size",V.Arr(sure.Count,maybe.Count),"diversity",V.Arr(kinds(sure),kinds(maybe)));
 }
 static double? Change(List<double[]> p){return p.Count==0?(double?)null:Total(p.SelectMany(v=>new[]{v[1],-v[0]}))/p.Count;}
 static object Added(V x){
  x.Arity(1);var g=Enumerable.Range(0,4).Select(k=>new List<double[]>()).ToList();
  foreach(var r in Keyed(x[0],7)){var w=Enumerable.Range(1,4).Select(i=>Whole(r[i])).ToList();var y=new[]{Number(r[5]),Number(r[6])};Need(w[0]<=w[2]&&w[1]<=w[3]);g[w[1]>w[0]?0:w[1]<w[0]||w[3]<w[2]?3:w[3]>w[2]?1:2].Add(y);}
  return new Obj("newRole",Change(g[0])-Change(g[2]),"sameRoles",Change(g[1])-Change(g[2]),"other",g[3].Count);
 }
 static object Trajectory(V x){x.Arity(2);double d=Number(x[0],0,8),b=509+61*Number(x[1],0,6);return new Obj("turn",b/152,"againstNone",d*(b-76*d)/1000,"yearly",(61*d-491)/1000);}
 // Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
 static List<double> About(IEnumerable<double> d,double unit){var u=d.Select(v=>v/unit).ToList();double m=Avg(u).Value;return u.Select(v=>v-m).ToList();}
 static double Most(IEnumerable<double> d){return d.Select(Math.Abs).DefaultIfEmpty(0).Max();}
 static double Dot(IEnumerable<double> a,IEnumerable<double> b){return Total(a.Zip(b,(p,q)=>p*q));}
 static double? Correlation(List<double> x,List<double> y){double p=Most(x),q=Most(y);if(p==0||q==0)return null;var u=About(x,p);var v=About(y,q);return Dot(u,v)/(Math.Sqrt(Dot(u,u))*Math.Sqrt(Dot(v,v)));}
 static object Items(V x){
  x.Arity(1);var r=Rows(x[0],2).Select(p=>new[]{Number(p[0]),Number(p[1])}).ToList();var a=r.Select(p=>p[0]-r[0][0]).ToList();var b=r.Select(p=>p[1]-r[0][1]).ToList();
  bool same=r.All(p=>Exact(p[0],1,p[1],1,r[0][0],-1,r[0][1],-1)==0);return new Obj("included",same?null:Correlation(a,a.Zip(b,(p,q)=>p+q).ToList()),"excluded",Correlation(a,b));
 }
 static object Apart(V x){
  x.Arity(1);return Keyed(x[0],8).Select(r=>new{g=r[1].Str,v=Enumerable.Range(2,6).Select(i=>Number(r[i])).ToArray()}).ToList().GroupBy(r=>r.g,StringComparer.Ordinal).OrderBy(g=>g.Key,TEXT)
   .Select(g=>V.Arr(g.Key,Change(g.Select(r=>new[]{r.v[0],r.v[1]}).ToList()),Change(g.Select(r=>new[]{r.v[2],r.v[3]}).ToList()),Change(g.Select(r=>new[]{r.v[4],r.v[5]}).ToList()),(double)g.Count(r=>r.v[1]<r.v[0]&&r.v[3]<r.v[2])/g.Count())).ToList();
 }
 static double? Slope(IEnumerable<List<double[]>> groups){
  var d=groups.Select(g=>g.Select(v=>new[]{v[0]-g[0][0],v[1]-g[0][1]}).ToList()).ToList();double p=Most(d.SelectMany(g=>g.Select(v=>v[0]))),q=Most(d.SelectMany(g=>g.Select(v=>v[1])));if(p==0)return null;if(q==0)return 0;
  var u=d.Select(g=>About(g.Select(v=>v[0]),p)).ToList();return Total(d.Select((g,k)=>Dot(u[k],g.Select(v=>v[1]/q))))/Total(u.Select(g=>Dot(g,g)))*(q/p);
 }
 static object Fixed(V x){
  x.Arity(1);var r=Rows(x[0],3).Select(v=>new{who=v[0].Str,v=new[]{Number(v[1]),Number(v[2])}}).ToList();var by=r.GroupBy(v=>v.who,StringComparer.Ordinal).Select(g=>g.Select(v=>v.v).ToList()).ToList();
  return new Obj("within",Slope(by),"pooled",Slope(new[]{r.Select(v=>v.v).ToList()}),"repeated",by.Count(g=>g.Count>1));
 }
 static object Periods(V x){
  x.Arity(1);int k=Array.IndexOf(new[]{"45-64","65-74","75+"},x[0].Str);Need(k>=0);
  var v=new[]{new[]{42,46,-88,68,4092,396,7054,1000},new[]{107,60,-37,61,6332,503,6074,882},new[]{37,70,-2,67,8651,480,7774,692}}[k];Func<int,object> p=i=>V.Arr(v[i]/1e4,v[i+1]/1e4);
  return new Obj("socializing",V.Arr(p(0),p(2)),"loneliness",V.Arr(p(4),p(6)),"change",(v[6]-v[4])/1e4);
 }
 static void Main(){On("C15.network",Network);On("C15.added",Added);On("C15.trajectory",Trajectory);On("C16.items",Items);On("C16.apart",Apart);On("C16.fixed",Fixed);On("C16.periods",Periods);Serve();}
}
