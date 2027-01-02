using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static readonly string[] Measures={"received closeness","given closeness","received consultation","given consultation","own closeness","own consultation","conversations","meetings"};
 static readonly int[] Tables={2,2,2,2,3,3,4,4};
 static readonly double[] P={.025,.075,.052,.141,.4,.777,.526,.966};
 // One answer sheet has room for five names.
 static bool[,] Sheet(List<string> who,List<V> ties){var g=Graph(who,ties,true);var at=Enumerable.Range(0,who.Count);Need(at.All(i=>at.Count(j=>g[i,j])<=5));return g;}
 static object Directions(V x){
  x.Arity(3);var who=Names(x[0]);var away=Names(x[1]);Need(away.All(who.Contains));var r=Rows(x[2],3);Sheet(who,r);
  var t=r.Select(a=>Tuple.Create(a[0].Str,a[1].Str,a[2].Count(4))).ToList();Need(t.All(a=>a.Item3>=1&&!away.Contains(a.Item1)));
  return who.Select(p=>V.Arr(p,t.Where(a=>a.Item2==p).Sum(a=>a.Item3),away.Contains(p)?null:(object)t.Where(a=>a.Item1==p).Sum(a=>a.Item3),away.All(a=>a==p))).ToList();
 }
 static object Foretell(V x){
  x.Arity(1);int k=Array.IndexOf(Measures,x[0].Str);Need(k>=0);
  return new Obj("table",Tables[k],"p",P[k],"significant",P[k]<.05,"model",k==0?V.Arr(-.103,.046,.902):null);
 }
 static object Waves(V x){
  x.Arity(3);var who=Names(x[0]);int n=who.Count;Need(n>0);var at=Enumerable.Range(0,n).ToList();
  var asked=Rows(x[1],2).Select(q=>Tuple.Create(q[1].Str,Whole(q[0]))).ToList();Need(asked.Distinct().Count()==asked.Count);
  var rows=Rows(x[2],4);Need(rows.All(r=>asked.Contains(Tuple.Create(r[1].Str,Whole(r[0])))));var o=new List<object>();
  foreach(var q in asked.OrderBy(q=>q.Item1,TEXT).ThenBy(q=>q.Item2)){
   var ties=rows.Where(r=>r[1].Str==q.Item1&&Whole(r[0])==q.Item2).ToList();var g=new bool[n,n];
   foreach(var r in ties){int i=At(who,r[2]),j=At(who,r[3]);Need(i!=j&&!g[i,j]);g[i,j]=true;}
   Need(at.All(i=>at.Count(j=>g[i,j])<=5));var got=at.Select(j=>at.Count(i=>g[i,j])).ToList();int both=at.Sum(i=>at.Count(j=>g[i,j]&&g[j,i])),m=ties.Count;
   o.Add(V.Arr(q.Item1,q.Item2,m,(double)m/n,m==0?null:(object)((double)both/m),at.Where(j=>m>0&&got[j]==got.Max()).Select(j=>who[j]).OrderBy(s=>s,TEXT).ToList()));
  }
  return o;
 }
 static object Alone(V x){
  x.Arity(2);var r=Keyed(x[0],2);var who=Heads(r);var had=r.Select(s=>s[1].IsNull?-1:s[1].Count(1)).ToList();var g=Sheet(who,Rows(x[1],2));var at=Enumerable.Range(0,who.Count);
  var left=at.Where(i=>!at.Any(j=>g[i,j]||g[j,i])).ToList();Func<int,List<string>> pick=w=>left.Where(i=>had[i]==w).Select(i=>who[i]).ToList();
  return new Obj("noProblem",pick(0),"withProblem",pick(1),"unknown",pick(-1));
 }
 static void Main(){On("C04.directions",Directions);On("C04.foretell",Foretell);On("C05.waves",Waves);On("C05.alone",Alone);Serve();}
}
