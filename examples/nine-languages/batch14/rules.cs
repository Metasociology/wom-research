using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Brokerage(V x){
  x.Arity(4);var who=Names(x[0]);int ego=At(who,x[2]);var g=Graph(who,Rows(x[1],2),false);var near=Enumerable.Range(0,who.Count).Where(i=>g[ego,i]).ToList();
  var holes=new HashSet<Tuple<int,int>>(near.SelectMany(a=>near.Where(b=>a<b&&!g[a,b]).Select(b=>Tuple.Create(a,b))));int all=holes.Count;
  var used=Rows(x[3],2);foreach(var p in used){int a=At(who,p[0]),b=At(who,p[1]);Need(holes.Remove(Tuple.Create(Math.Min(a,b),Math.Max(a,b))));}return new Obj("opportunities",all,"used",used.Count);
 }
 // Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
 static double Unit(double x){return Math.Pow(2,Math.Floor(Math.Log(x,2)));}
 static object Category(V x){
  x.Arity(1);var by=Keyed(x[0],4).Select(r=>new{h=r[1].Str,v=new[]{Number(r[2]),Number(r[3])}}).ToList().GroupBy(r=>r.h,StringComparer.Ordinal).Select(g=>g.Select(r=>r.v).ToList()).ToList();
  var m=new[]{0,1}.Select(k=>by.SelectMany(g=>g.Select(v=>Math.Abs(v[k]-g[0][k]))).DefaultIfEmpty(0).Max()).ToList();if(m[0]==0||m[1]==0)return new Obj("correlation",null,"value",null,"slope",m[0]==0?(object)null:0.0);
  double p=Unit(m[0]),q=Unit(m[1]);Func<int,int,double> sum=(a,b)=>Total(by.Select(g=>Total(g.SelectMany((v,i)=>g.Take(i).Select(w=>(v[a]-w[a])/(a==0?p:q)*((v[b]-w[b])/(b==0?p:q)))))/g.Count));
  double xx=sum(0,0),xy=sum(0,1),c=xy/Math.Sqrt(xx*sum(1,1));return new Obj("correlation",c,"value",Math.Abs(c),"slope",xy/xx*(q/p));
 }
 static object Contingency(V x){x.Arity(2);long few=Whole(x[1]);var c=new Compare();foreach(var v in Keyed(x[0],5))c.Add(v[2].Count(1)+" "+v[3].Count(1),Whole(v[1])>few?1:0,Share(v[4]));return c.Get();}
 static void Main(){On("F08.brokerage",Brokerage);On("F08.category",Category);On("F08.contingency",Contingency);Serve();}
}
