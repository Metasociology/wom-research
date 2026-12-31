using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
static class Rules{
 const long M=1000000;
 static void Need(bool ok){V.Need(ok);}
 static List<V> Rows(V x,int n){foreach(var r in x.L)r.Arity(n);return x.L;}
 static List<V> Sample(V x,int n){var r=Rows(x,n);Need(r.Count>=1&&r.Count<=1000);return r;}
 static List<string> Names(V x){var s=x.L.Select(v=>v.Str).ToList();Need(s.Distinct(StringComparer.Ordinal).Count()==s.Count);return s;}
 static Dictionary<string,V> Index(List<V> rows){var m=new Dictionary<string,V>(StringComparer.Ordinal);foreach(var r in rows){var k=r[0].Str;Need(!m.ContainsKey(k));m[k]=r;}return m;}
 class Mean{public double Sum;public long N;public void Add(double v){Sum+=v;N++;}public object Get{get{return V.Ratio(Sum,N);}}
  public static object Gap(Mean a,Mean b){return a.N==0||b.N==0?null:(object)(a.Sum/a.N-b.Sum/b.N);}}
 static object Moves(V x){
  x.Arity(4);var city=new HashSet<string>(Names(x[0]),StringComparer.Ordinal);var z=x[1].Str;var wide=x[3].Flag;Need(city.Contains(z));long i=0,o=0;
  foreach(var r in Rows(x[2],4)){string a=r[0].Str,b=r[1].Str;bool head=r[2].Flag;long n=r[3].Count();
   if(!head||a==b||!wide&&!(city.Contains(a)&&city.Contains(b)))continue;
   if(b==z)i+=n;
   if(a==z)o+=n;
   Need(Math.Max(i,o)<=V.MAX);}
  return new Obj("inbound",i,"outbound",o,"net",i-o);
 }
 static object Nonmembers(V x){
  x.Arity(3);long n=x[0].Count(M),m=x[1].Count(M),h=x[2].Count(M);Need(n>0&&m<=n&&h<=n);long rest=n-m;
  return V.Arr(V.Ratio(Math.Max(0,h-m),rest),V.Ratio(Math.Min(rest,h),rest));
 }
 static HashSet<Tuple<string,string>> Arcs(V x,bool directed){
  var s=new HashSet<Tuple<string,string>>();
  foreach(var r in Rows(x,2)){string a=r[0].Str,b=r[1].Str;Need(a!=b);s.Add(directed||string.CompareOrdinal(a,b)<0?Tuple.Create(a,b):Tuple.Create(b,a));}
  return s;
 }
 static object Closure(V x){
  x.Arity(2);var p=Arcs(x[0],false);if(x[1].IsNull)return new Obj("eligible",p.Count,"closed",null);
  var q=Arcs(x[1],false);return new Obj("eligible",p.Count,"closed",p.Count(q.Contains));
 }
 static object Support(V x){
  x.Arity(1);long s=0,p=0,j=0;
  foreach(var r in Rows(x[0],4)){int k=r[0].Bit+r[1].Bit+(r[2].Count(9)>=3?1:0)>=2?1:0,h=r[3].Bit;s+=k;p+=h;j+=k*h;}
  return new Obj("strong",s,"providers",p,"joint",j,"helpGivenStrong",V.Ratio(j,s),"strongGivenHelp",V.Ratio(j,p));
 }
 static object Loan(V x){
  x.Arity(2);bool got=x[1].Bit==1,can=false;long w=0;Index(Rows(x[0],3));
  foreach(var r in x[0].L){int a=r[1].Bit,b=r[2].Bit;w+=a;can|=a*b==1;}
  return new Obj("willing",w,"feasible",can,"received",got,"unlisted",got&&!can);
 }
 static object Resources(V x){
  x.Arity(2);var m=Index(Rows(x[0],2));var s=m.Values.Select(r=>r[1].Count(100)).ToList();var u=x[1];Need(u.IsNull||m.ContainsKey(u.Str));
  return new Obj("reachable",s.Count==0?null:(object)s.Max(),"mobilized",u.IsNull?null:(object)m[u.Str][1].Count(100));
 }
 static object Attainment(V x){
  x.Arity(1);var g=new Dictionary<string,Mean>{{"formal",new Mean()},{"low",new Mean()},{"high",new Mean()}};var both=new Mean();
  foreach(var r in Rows(x[0],2)){var k=r[0].Str;Need(g.ContainsKey(k));long s=r[1].Count(100);g[k].Add(s);if(k!="formal")both.Add(s);}
  return new Obj("between",Mean.Gap(both,g["formal"]),"within",Mean.Gap(g["high"],g["low"]));
 }
 static object Dimensions(V x){
  x.Arity(1);long a=0,b=0,j=0;foreach(var r in Rows(x[0],2)){int u=r[0].Bit,v=r[1].Bit;a+=u;b+=v;j+=u*v;}
  return new Obj("n",x[0].Len,"local",a,"across",b,"joint",j);
 }
 static object Change(V x){
  x.Arity(2);foreach(var w in x.L){Need(w.Len<=5);foreach(var r in Rows(w,3)){int t=r[1].Bit+r[2].Bit;}}
  var p=Index(x[0].L);var q=Index(x[1].L);var both=p.Keys.Where(q.ContainsKey).ToList();
  int moved=both.Count(k=>p[k][1].Bit!=q[k][1].Bit),told=both.Count(k=>p[k][1].Bit==q[k][1].Bit&&p[k][2].Bit!=q[k][2].Bit);
  return new Obj("reports",x.L.Select(w=>w.L.Sum(r=>r[2].Bit)).ToList(),"exits",p.Count-both.Count,"entries",q.Count-both.Count,"behavior",moved,"reportsOnly",told);
 }
 static readonly string[] Events={"A>B","B>A","close","time","promise","withdraw","end"};
 static object Exchange(V x){
  x.Arity(1);var seen=new List<string>();int due=0;
  foreach(var v in x[0].L){var e=v.Str;Need(Events.Contains(e)&&!seen.Contains("end"));due+=e=="promise"?1:e=="withdraw"?-1:0;Need(due>=0);seen.Add(e);}
  return new Obj("phases",seen,"reciprocal",seen.Contains("A>B")&&seen.Contains("B>A"),"intensive",seen.Contains("close")&&seen.Contains("time"),"endpoint",seen.Contains("end")?"observed":"censored");
 }
 static object Perception(V x){
  x.Arity(3);var ego=x[0].Str;var r=Arcs(x[1],true);var s=Arcs(x[2],true);
  return new Obj("outgoing",r.Count(e=>e.Item1==ego),"incoming",r.Count(e=>e.Item2==ego),"added",s.Count(e=>!r.Contains(e)),"omitted",r.Count(e=>!s.Contains(e)));
 }
 static object Composition(V x){
  x.Arity(2);var ego=x[0].Str;var a=x[1].L.Select(v=>v.Str).ToList();int n=a.Count;Need(n<=5);
  int t=a.Select((s,i)=>a.Take(i).Count(q=>q!=s)).Sum();
  return new Obj("egoDifference",V.Ratio(a.Count(s=>s!=ego),n),"pairDifference",V.Ratio(t,n*(n-1)/2));
 }
 static object Opportunities(V x){
  x.Arity(4);var s=x.L.Select(Names).ToList();Need(s.All(g=>g.All(s[0].Contains)));
  var closed=s[0].Where(t=>!s[1].Contains(t)&&s[2].Contains(t)).ToList();
  return new Obj("openBefore",s[0].Count-s[1].Count,"openAfter",s[0].Count-s[2].Count,"closed",closed.Count,"introducedAndClosed",closed.Count(s[3].Contains));
 }
 static object Quadratic(V x){
  x.Arity(5);double b=x[0].Real,c=x[1].Real,lo=x[2].Real,hi=x[3].Real;long lag=x[4].Count();Need(0<=lo&&lo<hi&&c<=0);
  if(lag!=1)return null;double l=b+2*c*lo,r=b+2*c*hi;return l>0?r<0?"interior peak":"increasing":r<0?"decreasing":"flat";
 }
 static object Billing(V x){
  x.Arity(6);var z=x[0].Str;var now=Names(x[2]);long p=x[3].Count(),w=x[4].Count();bool d=x[5].Flag;Need(now.Contains(z)&&p<now.Count);long n=0;
  foreach(var r in Rows(x[1],2)){long y=r[0].Count();var cast=Names(r[1]);int i=cast.IndexOf(z);if(y>=1&&y<=5&&i>=0)n+=cast.Count-1-i;}
  bool ok=now.IndexOf(z)<10;return new Obj("incoming",n,"eligible",ok,"teamLogOdds",ok?(object)((163*p+359*w+(d?1224:0))/1000.0):null);
 }
 static object Retention(V x){
  x.Arity(2);Index(Rows(x[0],2));long sum=0;bool miss=false;
  foreach(var r in x[0].L){if(r[1].IsNull)miss=true;else{long k=r[1].Count(4);Need(k>=1);sum+=k;}}
  var t=x[1].L.Select(v=>v.Flag).ToList();int stop=t.IndexOf(false);
  return new Obj("n",x[0].Len,"score",miss?null:(object)sum,"relativeHazard",miss?null:(object)Math.Exp(-0.103*sum),"time",stop<0?t.Count:stop+1,"event",stop>=0);
 }
 static List<int> Top(V x,long k){
  int n=x.Len;var deg=new int[n];
  for(int i=0;i<n;i++){var s=new HashSet<int>();Need(x[i].Len<=5);foreach(var v in x[i].L){int j=(int)v.Count(n-1);Need(j!=i&&s.Add(j));deg[j]++;}}
  return Enumerable.Range(0,n).Where(j=>deg[j]>0&&deg.Where(d=>d>deg[j]).Distinct().Count()<k).ToList();
 }
 static object Nominations(V x){
  x.Arity(3);long k=x[2].Count();Need(k>0&&x[0].Len==x[1].Len);var p=Top(x[0],k);var q=Top(x[1],k);
  return new Obj("study",p,"friendship",q,"overlap",p.Where(q.Contains).ToList());
 }
 static object Destinations(V x){
  x.Arity(2);int n=x[0].Len;long cut=x[1].Count();Need(cut>0);var m=new long[n,n];
  for(int i=0;i<n;i++){x[0][i].Arity(n);for(int j=0;j<n;j++)m[i,j]=x[0][i][j].Count();Need(m[i,i]==0);}
  var ids=Enumerable.Range(0,n).ToList();
  return ids.Select(j=>{long s=0;foreach(int i in ids){s+=m[i,j];Need(s<=V.MAX);}
   var from=ids.Where(i=>m[i,j]>=cut).ToList();
   return new Obj("students",s,"origins",from.Count,"paths",from.Sum(i=>ids.Count(h=>h!=j&&m[h,i]>=cut)));}).ToList();
 }
 static object Efficacy(V x){
  x.Arity(3);long n=x[1].Count(M),k=x[2].Count(M);Need(k<=n);var a=new Mean();var b=new Mean();
  foreach(var r in Sample(x[0],2)){a.Add(r[0].Bit);b.Add(r[1].Bit);}
  return V.Arr(a.Get,b.Get,V.Ratio(k,n));
 }
 static object Groups(V x){
  x.Arity(3);long cut=x[1].Count(M);x[2].Arity(2);double u=x[2][0].Real,v=x[2][1].Real;Need(Math.Abs(u)<=10&&Math.Abs(v)<=10);var w=new long[3];
  foreach(var r in Sample(x[0],3)){long n=r[0].Count(M),k=r[2].Count(M);var g=r[1].Str;Need(k>0&&g.Length==3&&g.All(c=>c=='S'||c=='D'));w[n<cut?2:g=="SSS"?0:g=="DDD"?1:2]+=k;}
  double t=w.Sum();return V.Arr(V.Arr(w[0]/t,w[1]/t,w[2]/t),V.Arr(-0.151*u,-0.053*v));
 }
 static object Cessation(V x){
  x.Arity(4);var g=x[0].Str;x[1].Arity(2);long[] env={x[1][0].Count(M),x[1][1].Count(M)};long k=x[2].Count(M),n=x[3].Count(M);
  Need((g=="shared"||g=="influence")&&env.Sum()>0&&n>0&&k<=n);var obs=new long[4];var forced=new long[2];
  for(int u=0;u<2;u++)for(int e=0;e<2;e++){long w=env[u]*(e==0?n-k:k);obs[2*u+(u^e)]+=w;for(int a=0;a<2;a++)forced[a]+=w*((g=="shared"?u:a)^e);}
  double t=obs.Sum();return V.Arr(obs,V.Arr(forced[0]/t,forced[1]/t));
 }
 static object Ageing(V x){
  x.Arity(2);long cut=x[1].Count(M);Need(cut>=45);var m=Enumerable.Range(0,5).Select(i=>new Mean()).ToArray();
  foreach(var r in Sample(x[0],8)){
   var v=r.L.Select(c=>c.Count(M)).ToArray();Need(45<=v[0]&&v[0]<=v[1]&&v[6]>=1&&v[6]<=4&&v[7]>=1&&v[7]<=4);
   if(v[1]>=cut)m[1].Add(v[3]);
   if(v[0]<cut)continue;
   long d=v[3]-v[2];m[0].Add(v[2]);m[2].Add(d);if(v[5]<v[4])m[3].Add(d);if(v[7]>v[6])m[4].Add(d);
  }
  return V.Arr(Mean.Gap(m[1],m[0]),m[2].Get,m[3].Get,m[4].Get);
 }
 static object Roles(V x){
  x.Arity(3);long d=x[1].Count(9);int wave=x[2].Bit;var s=new HashSet<string>();
  foreach(var r in Sample(x[0],2)){var g=r[0].Str;Need(g=="child"||g=="club");if(r[1].Count(2)>=(g=="child"?2:1))s.Add(g);}
  d+=s.Count;return V.Arr(d,d<11?(object)(6+2*wave-2*d):null);
 }
 static object Community(V x){
  x.Arity(1);var trust=new Mean();var poor=new Mean();var g=new[]{new Mean(),new Mean()};
  foreach(var r in Sample(x[0],3)){
   var a=r[0].Arity(5).L.Where(v=>!v.IsNull).Select(v=>v.Count(4)).ToList();Need(a.All(v=>v>=1));int s=r[1].Bit,y=r[2].Bit;
   if(a.Count>=3){trust.Add(a.Average());poor.Add(y);g[s].Add(y);}
  }
  return V.Arr(trust.Get,poor.Get,g[0].N*g[1].N==0?null:(object)((g[0].Sum/g[0].N+g[1].Sum/g[1].N)/2));
 }
 static void Main(){
  var t=new Dictionary<string,Func<V,object>>{{"C07",Moves},{"C09",Nonmembers},{"F06",Closure},{"R05",Support},{"F10",Loan},{"F11",Resources},{"F12",Attainment},{"F17",Dimensions},{"R13",Change},{"R07",Exchange},{"R22",Perception},{"R03",Composition},
   {"F15",Opportunities},{"C01",Quadratic},{"C02",Billing},{"C04",Retention},{"C05",Nominations},{"C06",Destinations},{"C23",Efficacy},{"C10",Groups},{"C12",Cessation},{"C16",Ageing},{"C15",Roles},{"C11",Community}};
  V.Serve((id,x)=>t[id.Substring(2)](x));
 }
}
