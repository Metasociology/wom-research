using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static int Ones(int x){int k=0;for(;x!=0;x&=x-1)k++;return k;}
 static int[][] Marks(List<V> r,int k){return r.Select(p=>Enumerable.Range(1,k).Select(j=>(int)p[j].Count(1)).ToArray()).ToArray();}
 static object Clustering(V x){
  x.Arity(3);var r=Keyed(x[0],2);int n=r.Count;Need(n>=1&&n<=12);var s=Marks(r,1);long d=Whole(x[2]);Need(d>=1);var g=Graph(Heads(r),Rows(x[1],2),false);
  var near=new int[n];int now=0;for(int i=0;i<n;i++){var far=Steps(g,i);for(int j=0;j<n;j++)if(far[j]==d)near[i]|=1<<j;now|=s[i][0]<<i;}
  // Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
  Func<int,long[]> count=set=>{long h=0,a=0;for(int i=0;i<n;i++)if((set>>i&1)==1){h+=Ones(near[i]&set);a+=Ones(near[i]);}return new[]{h,a};};
  var o=count(now);if(o[1]==0)return new Obj("observed",null,"expected",null,"excess",null,"asClustered",null);
  var all=Enumerable.Range(0,1<<n).Where(set=>Ones(set)==Ones(now)).Select(count).Where(c=>c[1]>0).ToList();double obs=(double)o[0]/o[1],e=Avg(all.Select(c=>(double)c[0]/c[1])).Value;
  return new Obj("observed",obs,"expected",e,"excess",e==0?null:(object)(obs/e-1),"asClustered",(double)all.Count(c=>c[0]*o[1]>=o[0]*c[1])/all.Count);
 }
 static double? Ratio(int a,int b){return b==0?(double?)null:(double)a/b;}
 // Cells are both quit, ego only, alter only, neither.
 static Obj Lag(List<int[][]> pairs,int k){
  var t=new int[4];foreach(var p in pairs)if(p[0][1]==1&&p[1][k]==1)t[2*p[0][2]+p[1][k+1]]++;
  return new Obj("table",t.ToList(),"difference",Ratio(t[0],t[0]+t[2])-Ratio(t[1],t[1]+t[3]));
 }
 static object Direction(V x){
  x.Arity(2);var r=Keyed(x[0],4);var s=Marks(r,3);var g=Graph(Heads(r),Rows(x[1],2),true);var roles=new[]{new List<int[][]>(),new List<int[][]>(),new List<int[][]>()};
  for(int i=0;i<s.Length;i++)for(int j=0;j<s.Length;j++)if(g[i,j]){if(g[j,i])roles[2].Add(new[]{s[i],s[j]});else{roles[0].Add(new[]{s[i],s[j]});roles[1].Add(new[]{s[j],s[i]});}}
  var z=roles.Select(p=>new Obj("same",Lag(p,1),"prior",Lag(p,0))).ToList();return new Obj("named",z[0],"namedBy",z[1],"mutual",z[2]);
 }
 static object Collective(V x){
  x.Arity(3);var r=Keyed(x[0],3);int n=r.Count;Need(n>0);var s=Marks(r,2);
  var w=new[]{0,1}.Select(k=>Components(i=>s[i][k]==1,Graph(Heads(r),Rows(x[k+1],2),false))).ToList();var kept=w[0].Select(c=>c.Count(i=>s[i][1]==1)).ToList();
  return new Obj("prevalence",w.Select(c=>(double)c.Sum(q=>q.Count)/n).ToList(),"sizes",w.Select(c=>c.Select(q=>q.Count).OrderBy(q=>q).ToList()).ToList(),"meanSize",w.Select(c=>Avg(c.Select(q=>(double)q.Count))).ToList(),
   "whole",kept.Count(k=>k==0),"partial",kept.Where((k,i)=>k>0&&k<w[0][i].Count).Count());
 }
 static object Position(V x){
  x.Arity(2);var r=Keyed(x[0],2);int n=r.Count;Need(n>=2&&n<=12);var s=Marks(r,1);var g=Graph(Heads(r),Rows(x[1],2),false);Need(Steps(g,0).All(d=>d>=0));
  // Square A+I again and again. A power of a million separates nearly equal roots.
  var m=new double[n,n];for(int i=0;i<n;i++)for(int j=0;j<n;j++)m[i,j]=g[i,j]||i==j?1:0;
  for(int t=0;t<20;t++){var q=new double[n,n];double top=0;for(int i=0;i<n;i++)for(int j=0;j<n;j++){for(int k=0;k<n;k++)q[i,j]+=m[i,k]*m[k,j];top=Math.Max(top,q[i,j]);}
   for(int i=0;i<n;i++)for(int j=0;j<n;j++)m[i,j]=q[i,j]/top;}
  var at=Enumerable.Range(0,n);double max=at.Max(i=>m[i,0]);Func<int,double?> of=k=>Avg(at.Where(i=>s[i][0]==k).Select(i=>m[i,0]/max));return new Obj("smokers",of(1),"others",of(0),"difference",of(1)-of(0));
 }
 static object Explanations(V x){
  x.Arity(2);int k=Array.IndexOf(new[]{"selection","shared","influence"},x[0].Str);Need(k>=0);double e=Number(x[1],0,.5);
  return new Obj("observed",1-e,"assignedTies",k==0?.5:1-e,"separateSettings",k==1?.5:1-e,"contactEffect",k==2?1-2*e:0.0);
 }
 static void Main(){On("C12.clustering",Clustering);On("C12.direction",Direction);On("C12.collective",Collective);On("C12.position",Position);On("C12.explanations",Explanations);Serve();}
}
