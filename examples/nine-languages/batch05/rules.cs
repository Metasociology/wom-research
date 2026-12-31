using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;
class Rules:A{
 static object Moves(V x){
  x.Arity(2);string age=x[1].IsNull?null:x[1].Str;var r=Rows(x[0],4).Select(t=>new{a=t[0].Str,b=t[1].Str,g=t[2].Str,n=Whole(t[3])}).ToList();
  Need(age==null||r.Any(t=>t.g==age));var use=r.Where(t=>t.a!=t.b&&(age==null||t.g==age)).ToList();
  return r.SelectMany(t=>new[]{t.a,t.b}).Distinct().OrderBy(p=>p,TEXT).Select(p=>{long i=use.Where(t=>t.b==p).Sum(t=>t.n),o=use.Where(t=>t.a==p).Sum(t=>t.n);return V.Arr(p,i,o,i-o);}).ToList();
 }
 static object Position(V x){
  x.Arity(1);var r=Keyed(x[0],4);Need(r.Count>0);Func<int,List<string>> lead=k=>{long top=r.Max(a=>Whole(a[k]));return r.Where(a=>Whole(a[k])==top).Select(a=>a[0].Str).OrderBy(s=>s,TEXT).ToList();};
  return new Obj("residents",lead(1),"arrivals",lead(2),"departures",lead(3),"net",r.Select(a=>V.Arr(a[0].Str,Whole(a[2])-Whole(a[3]))).ToList());
 }
 static object Composition(V x){x.Arity(1);var c=new Compare();foreach(var r in Keyed(x[0],4))c.Add(r[2].Str,1-(int)r[1].Count(1),r[3].Count(1));return c.Get();}
 static object Pathway(V x){
  x.Arity(3);double a=Number(x[0],-1,1),c=Number(x[1],-1,1),b=Number(x[2],-1,1);
  // Near one the differences lose their digits in floats. They are taken from the numbers as written and rounded once.
  Func<double,BigInteger> units=v=>{var w=Written(v);return w.Item1==0?0:w.Item1*BigInteger.Pow(10,330+w.Item2);};
  BigInteger A=units(a),B=units(b),C=units(c),one=units(1);
  Need(Math.Abs(a)<1&&one*(one*one-A*A-B*B-C*C)+2*A*B*C>=-one*one*units(1e-12));double rest=Exact(1,1,a,-a),second=Exact(b,1,a,-c)/rest;
  return new Obj("direct",Exact(c,1,a,-b)/rest,"second",second,"through",a*second);
 }
 static void Main(){On("C07.moves",Moves);On("C07.position",Position);On("C09.composition",Composition);On("C09.pathway",Pathway);Serve();}
}
