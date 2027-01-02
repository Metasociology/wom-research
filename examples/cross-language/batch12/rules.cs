using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static List<int> Sizes(List<List<int>> g){return g.Select(c=>c.Count).OrderBy(c=>c).ToList();}
 static object Structure(V x){
  x.Arity(2);var who=Names(x[0]);int n=who.Count;var ties=Rows(x[1],3);Need(ties.All(t=>t[2].Count(2)>0));var hard=ties.Where(t=>t[2].Count(2)==2).ToList();
  var all=Graph(who,ties,false);var strong=Graph(who,hard,false);var at=Enumerable.Range(0,n);var near=at.Select(a=>at.Where(b=>strong[a,b]).ToList()).ToList();
  Func<bool[,],int> open=g=>near.Sum(s=>s.Sum(b=>s.Count(c=>c<b&&!g[b,c])));
  var odd=hard.Select(t=>new[]{At(who,t[0]),At(who,t[1])}).Where(t=>!at.Any(c=>all[t[0],c]&&all[t[1],c])&&near[t[0]].Count+near[t[1]].Count>2).Select(t=>t.Select(i=>who[i]).OrderBy(s=>s,TEXT).ToList()).OrderBy(t=>t[0],TEXT).ThenBy(t=>t[1],TEXT).ToList();
  var groups=Components(i=>true,strong);return new Obj("forbidden",open(all),"strongForbidden",open(strong),"exceptions",odd,"groups",Sizes(Components(i=>true,all)),"strongGroups",Sizes(groups),"cliques",groups.All(g=>g.All(i=>near[i].Count==g.Count-1)));
 }
 static int Ones(int x){int k=0;for(;x!=0;x&=x-1)k++;return k;}
 static object Transmission(V x){
  x.Arity(4);var who=Names(x[0]);var ties=Rows(x[1],3);int m=ties.Count;Need(m<=12&&ties.All(t=>t[2].Count(2)>0));double p=Number(x[2],0,1);Need(p>0&&p<1);long steps=x[3].IsNull?m:Whole(x[3]);Graph(who,ties,false);
  var e=ties.Select(t=>new[]{At(who,t[0]),At(who,t[1])}).ToList();var used=e.SelectMany(t=>t).Distinct().ToList();e=e.Select(t=>new[]{used.IndexOf(t[0]),used.IndexOf(t[1])}).ToList();
  // Pairs in reach for every set of working ties. Then what each tie adds, without subtracting two totals.
  var reach=new int[1<<m];
  for(int set=0;set<1<<m;set++){var seen=used.Select((u,i)=>1<<i).ToArray();for(long k=0;k<steps;k++){var now=(int[])seen.Clone();for(int i=0;i<m;i++)if((set>>i&1)==1){now[e[i][0]]|=seen[e[i][1]];now[e[i][1]]|=seen[e[i][0]];}if(now.SequenceEqual(seen))break;seen=now;}reach[set]=seen.Sum(s=>Ones(s)-1);}
  Func<int,int,double> chance=(set,n)=>Math.Pow(p,Ones(set))*Math.Pow(1-p,n-Ones(set));var sets=Enumerable.Range(0,1<<m);
  var loss=ties.Select((t,i)=>new{s=t[2].Count(2),l=p*Total(sets.Where(set=>(set>>i&1)==0).Select(set=>(reach[set|1<<i]-reach[set])/2.0*chance(set,m-1)))}).ToList();
  return new Obj("pairs",Total(sets.Select(set=>reach[set]/2.0*chance(set,m))),"weakLoss",Avg(loss.Where(l=>l.s==1).Select(l=>l.l)),"strongLoss",Avg(loss.Where(l=>l.s==2).Select(l=>l.l)));
 }
 static void Main(){On("F02.structure",Structure);On("F02.transmission",Transmission);Serve();}
}
