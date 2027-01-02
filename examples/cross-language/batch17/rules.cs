using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Act(V x){
  x.Arity(7);var who=Names(x[0]).OrderBy(s=>s,TEXT).ToList();int n=who.Count,m=At(who,x[4]);Func<int,bool[,]> net=k=>Graph(who,Rows(x[k],2),false);bool[,] old=net(1),now=net(2),hidden=net(3),met=net(6);var all=Enumerable.Range(0,n).ToList();
  Need(all.All(i=>all.All(j=>!(hidden[i,j]||met[i,j])||i!=m&&j!=m&&!old[i,j]&&(!met[i,j]||old[m,i]))));var passed=new HashSet<string>();
  foreach(var f in Rows(x[5],3)){int i=At(who,f[0]),j=At(who,f[1]);Need(At(who,f[2])==m&&i!=j&&old[m,i]&&old[m,j]);passed.Add(Math.Min(i,j)+" "+Math.Max(i,j));}
  var pairs=all.SelectMany(i=>all.Where(j=>i<j&&old[m,i]&&old[m,j]&&!old[i,j]).Select(j=>new{i,j,hidden=hidden[i,j]})).ToList();
  return new Obj("pairs",pairs.Select(p=>V.Arr(who[p.i],who[p.j],p.hidden?"undetermined":now[p.i,p.j]?met[p.i,p.j]?"catalyst":"closed without record":met[p.i,p.j]?"introduced, no tie yet":passed.Contains(p.i+" "+p.j)?"middleman":"position only")).ToList(),
   "before",pairs.Count(p=>!p.hidden),"after",all.Sum(i=>all.Count(j=>i<j&&now[m,i]&&now[m,j]&&!now[i,j])));
 }
 static object Depend(V x){
  x.Arity(3);var who=Names(x[0]);int n=who.Count,m=At(who,x[2]);var g=Graph(who,Rows(x[1],2),false);var all=Enumerable.Range(0,n).ToList();var d=all.Select(i=>Steps(g,i)).ToList();
  // The number of walks as long as the distance is the number of shortest paths.
  var walks=new List<double[,]>();var one=new double[n,n];foreach(int i in all)one[i,i]=1;walks.Add(one);for(int k=1;k<n;k++){var w=new double[n,n];foreach(int i in all)foreach(int j in all)w[i,j]=all.Sum(h=>g[h,j]?walks[k-1][i,h]:0);walks.Add(w);}
  Func<int,int,double> ways=(i,j)=>walks[d[i][j]][i,j];var pairs=all.SelectMany(i=>all.Where(j=>j<i&&i!=m&&j!=m&&d[i][j]>=0).Select(j=>new{i,j})).ToList();
  return new Obj("through",Total(pairs.Where(p=>d[p.i][m]>=0&&d[p.i][m]+d[m][p.j]==d[p.i][p.j]).Select(p=>ways(p.i,m)*ways(m,p.j)/ways(p.i,p.j))),"lost",pairs.Count(p=>Steps(g,p.i,h=>h!=m)[p.j]<0));
 }
 static object Sides(V x){
  x.Arity(3);var r=Keyed(x[0],2);var who=Heads(r);var side=r.Select(v=>v[1].Str).ToList();var ties=Rows(x[1],2);var g=Graph(who,ties,false);var flows=Rows(x[2],3).Select(f=>f.L.Select(v=>At(who,v)).ToList()).ToList();Need(flows.All(f=>f[0]!=f[1]&&g[f[2],f[0]]&&g[f[2],f[1]]));
  var brokers=new HashSet<int>(flows.Select(f=>f[2]));var direct=ties.Select(t=>t.L.Select(v=>At(who,v)).ToList()).Where(t=>!t.Any(brokers.Contains));
  return flows.Select(f=>new{f,k=0}).Concat(direct.Select(f=>new{f,k=1})).Select(t=>new{p=new[]{side[t.f[0]],side[t.f[1]]}.OrderBy(s=>s,TEXT).ToList(),t.k}).Where(t=>t.p[0]!=t.p[1]).GroupBy(t=>new{a=t.p[0],b=t.p[1]})
   .OrderBy(q=>q.Key.a,TEXT).ThenBy(q=>q.Key.b,TEXT).Select(q=>V.Arr(q.Key.a,q.Key.b,q.Count(t=>t.k==0),q.Count(t=>t.k==1))).ToList();
 }
 // Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
 static object Trust(V x){
  x.Arity(1);var r=Keyed(x[0],4).Select(v=>new{g=v[1].Count(1),c=v[2].Count(1),t=Number(v[3])}).ToList();Func<int,int,double?> at=(g,c)=>Avg(r.Where(v=>v.g==g&&v.c==c).Select(v=>v.t-r[0].t));
  double? close=at(1,1)-at(0,1),loose=at(1,0)-at(0,0);return new Obj("cohesive",close,"loose",loose,"difference",close-loose);
 }
 static void Main(){On("F15.act",Act);On("F15.depend",Depend);On("F15.sides",Sides);On("F15.trust",Trust);Serve();}
}
