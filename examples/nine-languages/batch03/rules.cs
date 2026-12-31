using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;
class Rules:A{
 static readonly BigInteger Unit=BigInteger.Pow(10,120),Small=BigInteger.Pow(10,50);
 // The coefficients of det(tI-M) and of adj(tI-M)1 are whole numbers. Newton steps on t start above every root.
 static double[] Leading(int[,] w,int n){
  if(n==0)return new double[0];var at=Enumerable.Range(0,n).ToArray();
  var b=new BigInteger[n,n];foreach(int i in at)b[i,i]=1;var c=new BigInteger[n+1];c[n]=1;var v=new BigInteger[n,n];
  for(int k=1;k<=n;k++){
   var a=new BigInteger[n,n];BigInteger trace=0;
   foreach(int i in at){foreach(int j in at){v[n-k,i]+=b[i,j];foreach(int h in at)if(w[i,h]!=0)a[i,j]+=w[i,h]*b[h,j];}trace+=a[i,i];}
   c[n-k]=-trace/k;foreach(int i in at)a[i,i]+=c[n-k];b=a;
  }
  BigInteger t=at.Max(i=>at.Sum(j=>w[i,j]))*Unit;int stride=2;
  while(true){
   BigInteger p=Unit,q=0;for(int e=n-1;e>=0;e--){q=q*t/Unit+p;p=p*t/Unit+c[e]*Unit;}
   if(p.Sign<0)stride=1; // a double step went past the leading root
   var d=p*Unit*stride/q;t-=d;if(BigInteger.Abs(d)<=Small)break;
  }
  var y=at.Select(i=>{BigInteger s=0;for(int e=n-1;e>=0;e--)s=s*t/Unit+v[e,i]*Unit;return s;}).ToArray();var top=y.Max();
  return y.Select(s=>(double)(s*BigInteger.Pow(10,60)/top)/1e60).ToArray();
 }
 static object Project(V x){
  x.Arity(2);long year=Whole(x[1]);var all=Rows(x[0],3).Select(r=>Tuple.Create(r[0].Str,r[1].Str,Whole(r[2]))).ToList();Need(all.Distinct().Count()==all.Count);
  var crew=all.Where(r=>r.Item3<=year&&r.Item3>=year-2).GroupBy(r=>r.Item1).OrderBy(g=>g.Key,TEXT).Select(g=>new{g.Key,Set=new HashSet<string>(g.Select(r=>r.Item2),StringComparer.Ordinal)}).ToList();
  int n=crew.Count;Need(n>=1&&n<=12);var w=new int[n,n];var g2=new bool[n,n];var linked=new HashSet<int>();var shared=new List<object>();
  for(int i=0;i<n;i++)for(int j=i+1;j<n;j++){int s=crew[i].Set.Count(crew[j].Set.Contains);if(s==0)continue;w[i,j]=w[j,i]=s;g2[i,j]=g2[j,i]=true;linked.Add(i);linked.Add(j);shared.Add(V.Arr(crew[i].Key,crew[j].Key,s));}
  if(Components(linked.Contains,g2).Count>1)return new Obj("shared",shared,"centrality",null);
  var on=linked.OrderBy(i=>i).ToList();var m=new int[on.Count,on.Count];for(int i=0;i<on.Count;i++)for(int j=0;j<on.Count;j++)m[i,j]=w[on[i],on[j]];
  var v=Leading(m,on.Count);return new Obj("shared",shared,"centrality",crew.Select((c,i)=>V.Arr(c.Key,linked.Contains(i)?v[on.IndexOf(i)]:0.0)).ToList());
 }
 static object Status(V x){
  x.Arity(2);double w=Number(x[1],0,1e9);var below=new SortedDictionary<string,HashSet<string>>(TEXT);
  foreach(var c in x[0].L){var s=Names(c);for(int i=0;i<s.Count;i++){if(!below.ContainsKey(s[i]))below[s[i]]=new HashSet<string>(StringComparer.Ordinal);below[s[i]].UnionWith(s.Skip(i+1));}}
  var names=below.Keys.ToList();int n=names.Count;Need(n>=1&&n<=12);var m=new double[n,n+1];
  for(int i=0;i<n;i++){for(int j=0;j<n;j++)m[i,j]=(i==j?1:0)-(below[names[i]].Contains(names[j])?w:0);m[i,n]=1;}
  for(int k=0;k<n;k++){Need(m[k,k]>1e-12);for(int i=0;i<n;i++){double f=m[i,k]/m[k,k];if(i!=k&&f!=0)for(int j=0;j<=n;j++)m[i,j]-=f*m[k,j];}}
  return names.Select((s,i)=>V.Arr(s,m[i,n]/m[i,i],below[s].Count)).ToList();
 }
 static void Main(){On("C01.project",Project);On("C02.status",Status);Serve();}
}
