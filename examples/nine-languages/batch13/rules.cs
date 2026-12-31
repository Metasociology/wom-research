using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 // Amounts are compared as written, so .1 and .7 together reach .8.
 static double Over(double limit,IEnumerable<double> xs){return Exact(new[]{limit,-1}.Concat(xs.SelectMany(x=>new[]{x,1})).ToArray());}
 static object Sanction(V x){
  x.Arity(3);var r=Keyed(x[0],3);bool tasks=x[1].IsList;var need=tasks?Names(x[1]):null;double limit=tasks?0:Number(x[1],0);Need(tasks?need.Count>0:limit>0);
  var amount=tasks?null:r.Select(v=>Number(v[2],0)).ToList();var held=tasks?r.Select(v=>v[2].L.Select(t=>t.Str).ToList()).ToList():null;var hurt=r.Select(v=>v[1].Count(1)==1).ToList();
  Func<List<int>,bool> enough=g=>tasks?!need.Except(g.SelectMany(i=>held[i]),StringComparer.Ordinal).Any():Over(limit,g.Select(i=>amount[i]))>=0;
  var who=Heads(r);var harmed=Enumerable.Range(0,r.Count).Where(i=>hurt[i]).ToList();var alone=harmed.Where(i=>enough(new List<int>{i})).Select(i=>who[i]).OrderBy(s=>s,TEXT).ToList();
  bool? joint=false;if(x[2].IsNull){if(harmed.Count>1&&enough(harmed))joint=null;}else joint=Components(i=>hurt[i],Graph(who,Rows(x[2],2),false)).Any(g=>g.Count>1&&enough(g));
  return new Obj("externality",harmed.Count>0,"alone",alone,"joint",joint,"possible",alone.Count>0?true:joint);
 }
 static object Credit(V x){
  x.Arity(1);var r=Keyed(x[0],3).Select(v=>new{n=Number(v[1],0),t=v[2].IsNull?(double?)null:Share(v[2])}).ToList();
  return new Obj("outstanding",Total(r.Select(v=>v.n)),"callable",V.Arr(Total(r.Select(v=>v.n*(v.t??0))),Total(r.Select(v=>v.n*(v.t??1)))));
 }
 static object Family(V x){x.Arity(3);double a=Number(x[0],0),b=Number(x[1],0),r=Share(x[2]);Need(a<=b);return new Obj("product",(b-a)*r,"minimum",Math.Min(b,r)-Math.Min(a,r),"additive",b-a);}
 static object Invest(V x){
  x.Arity(3);double cost=Number(x[0],0),own=Number(x[1],0);var others=x[2].L.Select(v=>Number(v,0)).ToList();bool alone=own>cost,together=Over(cost,others.Concat(new[]{own}))>0;
  return new Obj("alone",alone,"together",together,"underinvestment",together&&!alone);
 }
 static void Main(){On("F06.sanction",Sanction);On("F06.credit",Credit);On("F06.family",Family);On("F06.invest",Invest);Serve();}
}
