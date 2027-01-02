using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Control(V x){
  x.Arity(1);var e=new Compare();var t=new Compare();
  foreach(var r in Keyed(x[0],5)){int tie=(int)r[1].Count(1),high=(int)(r[2].Count(1)*r[3].Count(1));double y=Number(r[4],0);e.Add(tie.ToString(),1-high,y);t.Add(high.ToString(),1-tie,y);}
  return new Obj("efficacy",e.Get(),"ties",t.Get());
 }
 static object Tasks(V x){
  x.Arity(1);var r=Rows(x[0],3).Select(v=>new{who=v[0].Str,task=v[1].Str,yes=v[2].IsNull?-1:(int)v[2].Count(1)}).ToList();Need(r.Select(v=>Tuple.Create(v.who,v.task)).Distinct().Count()==r.Count);
  return r.GroupBy(v=>v.task,StringComparer.Ordinal).OrderBy(g=>g.Key,TEXT).Select(g=>V.Arr(g.Key,Avg(g.Where(v=>v.yes>=0).Select(v=>(double)v.yes)),g.Count(v=>v.yes>=0))).ToList();
 }
 static object Places(V x){
  x.Arity(2);var areas=Keyed(x[1],2);var names=Heads(areas);var size=areas.Select(a=>Whole(a[1])).ToList();Need(size.All(s=>s>0));var e=Rows(x[0],2).Select(v=>new[]{At(names,v[0]),At(names,v[1])}).ToList();
  return names.Select((a,i)=>V.Arr(a,(double)e.Count(v=>v[1]==i)/size[i],(double)e.Count(v=>v[0]==i)/size[i])).ToList();
 }
 static object Feedback(V x){
  x.Arity(6);var v=Enumerable.Range(0,5).Select(i=>Number(x[i],-10,10)).ToArray();long n=x[5].Count(50);Need(n>0);
  // Two paths that cancel must leave nothing, since later periods multiply what is left.
  double whole=Exact(v[1],1,v[2],v[3]),first=whole*v[0],r=v[3]*v[4],grown=0;var e=new List<object>();var y=new List<object>();
  for(int k=0;k<n;k++){e.Add(v[2]*v[0]+v[4]*(first*grown));grown=1+r*grown;y.Add(first*grown);}
  return new Obj("efficacy",e,"violence",y,"mediated",first==0?null:(object)(Exact(v[2],v[3])/whole));
 }
 static void Main(){On("C23.control",Control);On("C23.tasks",Tasks);On("C23.places",Places);On("C23.feedback",Feedback);Serve();}
}
