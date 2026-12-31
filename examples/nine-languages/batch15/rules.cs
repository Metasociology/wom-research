using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static bool? Said(V x){return x.IsNull?(bool?)null:x.Count(1)==1;}
 static object Claim(V x){
  x.Arity(5);var d=x[0].L.Select(v=>v.Str).ToList();var o=x[1].L.Select(v=>v.Str).ToList();Need(d.Count>0&&o.Count>0);if(!x[2].IsNull)x[2].Arity(2);
  var c=new bool?[]{!d.Intersect(o,StringComparer.Ordinal).Any(),x[2].IsNull?(bool?)null:Number(x[2][0])<Number(x[2][1]),Said(x[3]),Said(x[4])};
  return new Obj("separate",c[0],"ordered",c[1],"rivals",c[2],"origin",c[3],"ready",c.Contains(false)?false:c.Contains(null)?(bool?)null:true);
 }
 static object Hiring(V x){
  x.Arity(4);long m=Whole(x[0]),o=Whole(x[1]),j=Whole(x[2]);bool closed=x[3].Count(1)==1;long n=closed?m:m+o;double chance=n==0?0:(double)Math.Min(j,n)/n;
  return new Obj("members",m==0?(double?)null:chance,"outsiders",o==0?(double?)null:closed?0:chance);
 }
 static object Loan(V x){
  x.Arity(3);var r=Keyed(x[0],3).Select(v=>new{w=v[1].Count(1),m=v[2].Count(1)}).ToList();bool complete=x[1].Count(1)==1,received=x[2].Count(1)==1,able=r.Any(v=>v.w==1&&v.m==1);Need(able||!received||!complete);
  return new Obj("willing",r.Count(v=>v.w==1),"feasible",able||received?true:complete?false:(bool?)null,"received",received);
 }
 static object Motives(V x){
  x.Arity(4);string who=x[0].IsNull?null:x[0].Str;Need(who==null||new[]{"nobody","recipient","community"}.Contains(who));bool? g=Said(x[1]),b=Said(x[2]),s=Said(x[3]);bool nobody=who==null||who=="nobody",recipient=who==null||who=="recipient";
  return new[]{Tuple.Create("bounded solidarity",nobody&&b!=false),Tuple.Create("enforceable trust",who==null||who=="community"||recipient&&g!=false),Tuple.Create("market exchange",recipient&&g!=true&&s!=false),
   Tuple.Create("reciprocity",recipient&&g!=true&&s!=true),Tuple.Create("value introjection",nobody&&b!=true)}.Where(t=>t.Item2).Select(t=>t.Item1).ToList();
 }
 static void Main(){On("F10.claim",Claim);On("F10.hiring",Hiring);On("F10.loan",Loan);On("F10.motives",Motives);Serve();}
}
