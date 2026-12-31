using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static double Chance(double z){return 1/(1+Math.Exp(-z));}
 static object Gap(V x){
  x.Arity(6);var v=x.L.Select(a=>Number(a,-50,50)).ToList();Need(v[4]<v[5]);var at=new[]{v[4],v[5]};
  return new Obj("logOdds",at.Select(t=>v[2]+v[3]*t).ToList(),"probability",at.Select(t=>{double g=v[2]+v[3]*t,z=v[0]+v[1]*t;return Chance(z+g)-Chance(z);}).ToList());
 }
 static object Pooled(V x){
  x.Arity(1);var r=Keyed(x[0],3).Select(a=>new{who=a[0].Str,place=a[1].Str,t=a[2].IsNull?(double?)null:Number(a[2])}).ToList();
  return r.Select(a=>V.Arr(a.who,Avg(r.Where(b=>b.place==a.place&&b.t!=null).Select(b=>b.t.Value)),Avg(r.Where(b=>b.place==a.place&&b.who!=a.who&&b.t!=null).Select(b=>b.t.Value)))).ToList();
 }
 static void Main(){On("C11.gap",Gap);On("C11.pooled",Pooled);Serve();}
}
