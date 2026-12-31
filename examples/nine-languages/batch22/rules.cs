// The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
using System;using System.Collections.Generic;using System.Linq;using System.Numerics;
class Rules:A{
 static readonly Dictionary<string,Func<V,object>> ops=new Dictionary<string,Func<V,object>>(StringComparer.Ordinal);
 static void Op(string name,int n,Func<V,object> f){ops[name]=p=>{p.Arity(n);return f(p);};}
 static int Count(V v,int lo,int hi){int n=(int)v.Count(hi);Need(n>=lo);return n;}
 static List<V> Lst(V v,int lo,int hi){Need(v.Len>=lo&&v.Len<=hi);return v.L;}
 static double[] Reals(V v,double lo,double hi){return v.L.Select(x=>Number(x,lo,hi)).ToArray();}
 static int[] Counts(V v,int lo,int hi){return v.L.Select(x=>Count(x,lo,hi)).ToArray();}
 static List<string> Words(V v){return v.L.Select(x=>x.Str).ToList();}
 static string Word(V v,params string[] ok){var s=v.Str;Need(ok.Contains(s));return s;}
 static object[] Out<T>(IEnumerable<T> x){return x.Select(v=>(object)v).ToArray();}
 static object[] Pack<T>(params T[] x){return Out(x);}
 static double Less(double a,double b){return Exact(a,1,b,-1);}
 static double Plus(IEnumerable<double> x){return Exact(x.SelectMany(v=>new[]{v,1}).ToArray());}
 static double Risk(double x){return 1/(1+Math.Exp(-x));}
 static object Pct(double a,double b){return V.Ratio(100*a,b);}
 static object Minus(double? a,double? b){return a-b;}
 static IEnumerable<int> Range(int n){return Enumerable.Range(0,n);}
 static bool Distinct<T>(List<T> x){return x.Distinct().Count()==x.Count;}
 static string Pair(string a,string b){return a.Length+":"+a+b;}
 // Rows of whole numbers in order, each once.
 static List<int[]> Tidy(IEnumerable<int[]> rows){var o=rows.OrderBy(r=>r[0]).ThenBy(r=>r[1]).ToList();return o.Where((r,i)=>i==0||!r.SequenceEqual(o[i-1])).ToList();}
 static object[] Show(IEnumerable<int[]> rows){return Out(rows.Select(r=>Out(r)));}
 static IEnumerable<int[]> Permute(int[] x,int n){if(n==0)return new[]{new int[0]};return x.SelectMany(a=>Permute(x.Where(b=>b!=a).ToArray(),n-1).Select(p=>new[]{a}.Concat(p).ToArray()));}
 static bool Near(long k,long n,long printed,long unit){return (2*unit*k+n)/(2*n)==printed;}   // half goes up
 static List<int> Matching(int n,int printed,int unit){return Range(n+1).Where(k=>Near(k,n,printed,unit)).ToList();}

 static void Foundations(){
  Op("F06.profile",6,p=>{
   double cut=Number(p[0],-10,10),slope=Number(p[1],-3,3),at=Number(p[2],0,5),target=Number(p[3],.001,.999),h=Number(p[4],0,4);int n=Count(p[5],1,6);
   // The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
   double b=(1-2*target)*Math.Cosh(h),root=Math.Sqrt(b*b+4*(1-target)*target),x=Math.Log(b>0?2*target/(root+b):(root-b)/(2*(1-target)));
   return new Obj("center",x-slope*at-cut,"rates",Out(Range(n).Select(t=>50*(Risk(x+slope*(t-at)-h)+Risk(x+slope*(t-at)+h)))),"middle",100*Risk(x-slope*at));});
  Op("F06.steps",1,p=>{var x=Counts(p[0],0,1000000);Need(x.Length>0);return Out(x.Skip(1).Select((v,i)=>(v-x[i])/10.0));});
  Op("F02.recover",2,p=>{
   int n=Count(p[0],1,1000);Lst(p[1],1,6);var t=Counts(p[1],0,1000);Func<int,int,int> far=(k,s)=>Math.Abs(2000*k-2*s*n);var fits=t.Select(s=>Range(n+1).Where(k=>far(k,s)<n).ToList()).ToList();
   return new Obj("fits",Out(fits.Select(f=>Out(f))),"boundary",Out(t.Select(s=>Out(Range(n+1).Where(k=>far(k,s)==n)))),"total",fits.All(f=>f.Count==1)?(object)fits.Sum(f=>f[0]):null);});
  Op("F02.splits",2,p=>{
   p[0].Arity(3);var f=Counts(p[0],0,40);int l=Count(p[1],0,120);Need(f[2]>0&&f[0]+f[1]>0);var rows=(from a in Range(f[0]+1) from b in Range(f[1]+1) let c=l-a-b where c>=0&&c<=f[2] select new[]{a,b,c}).ToList();
   return new Obj("count",rows.Count,"total",f.Sum(),"splits",Show(rows),"gaps",Out(rows.Select(r=>r[2]).Distinct().OrderBy(c=>c).Select(c=>(double)c/f[2]-(double)(l-c)/(f[0]+f[1]))));});
  Op("F08.bounds",4,p=>{
   double c=Number(p[1],0,1000),h=Number(p[2],0,10),s=Number(p[3],0,1);Need(c>h);Lst(p[0],1,6);
   var b=Rows(p[0],2).Select(r=>{double n=Count(r[0],2,1000000),y=Number(r[1],0,100);Need(y>s);return new[]{Math.Log(Less(c,h)/Plus(new[]{y,s}))/Math.Log(n),Math.Log(Plus(new[]{c,h})/Less(y,s))/Math.Log(n)};}).ToList();
   return new Obj("bounds",Out(b.Select(r=>Out(r))),"low",b.Max(r=>r[0]),"high",b.Min(r=>r[1]));});
  Op("F08.curve",3,p=>{double c=Number(p[0],.01,1000),b=Number(p[1],.2,3);Lst(p[2],1,6);return new Obj("at",Out(Counts(p[2],1,1000000).Select(n=>c*Math.Pow(n,-b))),"cutoff",Math.Pow(c,1/b));});
  Op("F08.deviations",3,p=>{double c=Number(p[0],.01,1000);Lst(p[1],1,4);Lst(p[2],1,6);var b=Reals(p[1],.2,3);return Out(Rows(p[2],2).Select(r=>{double n=Count(r[0],1,1000000),v=Number(r[1],0,1000);return Out(b.Select(x=>Math.Abs(c*Math.Pow(n,-x)-v)));}));});
  Op("F20.reports",2,p=>{
   p[0].Arity(4);var known=p[0].L.Select(v=>v.IsNull?(bool?)null:v.Flag).ToArray();bool nested=p[1].Flag;
   var rows=Range(16).Select(m=>new[]{(m&8)>0,(m&4)>0,(m&2)>0,(m&1)>0}).Where(r=>Range(4).All(i=>known[i]==null||known[i]==r[i])&&(!nested||(r[0]||!r[1])&&(r[2]||!r[3]))).ToList();
   var o=rows.Select(r=>new[]{r.All(v=>v),r[0]&&r[2]||r[1]&&r[3],(r[0]||r[1])&&(r[2]||r[3])}).ToList();
   return new Obj("rows",Out(rows.Select(r=>Out(r))),"outcomes",Out(o.Select(r=>Out(r))),"counts",Out(Range(3).Select(i=>o.Count(r=>r[i]))),"differ",Out(rows.Where((r,i)=>o[i][1]!=o[i][2]).Select(r=>Out(r))),
    "distinct",Out(o.Select(r=>(r[0]?4:0)+(r[1]?2:0)+(r[2]?1:0)).Distinct().OrderBy(c=>c).Select(c=>Pack((c&4)>0,(c&2)>0,(c&1)>0))));});
  Op("F20.openings",1,p=>Words(p[0]).Distinct(StringComparer.Ordinal).Count());
  Op("F17.contacts",3,p=>{int?[] jobs=Jobs(p[1]),areas=Jobs(p[2]);Need(jobs.Length==areas.Length&&jobs.All(v=>v!=null)&&areas.All(v=>v!=null));return Across(People(p[0],jobs.Length),jobs,areas);});
  Op("F17.assignments",4,p=>{
   int k=Count(p[0],1,5);Lst(p[2],0,12);int?[] jobs=Jobs(p[2]),areas=Jobs(p[3]);Need(jobs.Length==areas.Length&&areas.All(v=>v!=null));var e=People(p[1],jobs.Length);var blank=Range(jobs.Length).Where(i=>jobs[i]==null).Reverse().ToList();Need(blank.Count<=4);
   var c=Range((int)Math.Round(Math.Pow(k,blank.Count))).Select(m=>{foreach(int i in blank){jobs[i]=m%k;m/=k;}return Across(e,jobs,areas);}).ToList();return new Obj("counts",Out(c),"distinct",Out(c.Distinct().OrderBy(v=>v)));});
  Op("F10.rates",2,p=>{
   double[][] r=Rates(p[0]),w=Rates(p[1]);Need(r.Length==w.Length);double n=w.Sum(x=>x[1]),s=Total(r.Select((x,i)=>x[0]*w[i][1]/x[1]))/n;return new Obj("overall",r.Sum(x=>x[0])/r.Sum(x=>x[1]),"standardized",s,"change",s-w.Sum(x=>x[0])/n,"each",Out(r.Select(x=>x[0]/x[1])));});
  Op("F11.joint",1,p=>{var low=Rows(p[0],2).Select(r=>r.L.Select(v=>v.IsNull?-1:Array.IndexOf(new[]{"no","yes*","yes"},Word(v,"yes","yes*","no"))).Min()).ToList();return new Obj("both",low.Count(v=>v>=0),"strict",low.Count(v=>v==2),"inclusive",low.Count(v=>v>=1));});
  Op("F11.block",4,p=>{
   int n=Count(p[0],0,30),k=Count(p[3],0,8);p[1].Arity(3);p[2].Arity(3);int[] l=Counts(p[1],0,8),r=Counts(p[2],0,8);Need(k<=l.Sum()&&k<=r.Sum()&&l.Sum()+r.Sum()-k<=n);
   // The four cells without a "no". The other reported pairs need a "no" on at least one side.
   return Show(Tidy(from a in Range(Math.Min(l[0],r[0])+1) from b in Range(Math.Min(l[0]-a,r[1])+1) from c in Range(Math.Min(l[1],r[0]-a)+1) from d in Range(Math.Min(l[1]-c,r[1]-b)+1)
    let q=a+b+c+d let right=Math.Min(l[0]+l[1]-q,r[2]) let below=Math.Min(r[0]+r[1]-q,l[2]) where q<=k&&k<=q+right+below+Math.Min(r[2]-right,l[2]-below) select new[]{a,q}));});
  Op("F11.totals",1,p=>{
   var t=new List<int[]>{new[]{0,0}};foreach(var b in Lst(p[0],0,6)){Lst(b,1,12);var x=Rows(b,2).Select(r=>Counts(r,0,20)).ToList();t=Tidy(t.SelectMany(s=>x.Select(r=>new[]{s[0]+r[0],s[1]+r[1]})));}
   return new Obj("totals",Show(t),"strict",Out(t.Select(s=>s[0]).Distinct().OrderBy(v=>v)),"inclusive",Out(t.Select(s=>s[1]).Distinct().OrderBy(v=>v)));});
 }
 static int?[] Jobs(V v){return v.L.Select(x=>x.IsNull?(int?)null:Count(x,0,20)).ToArray();}
 static List<int[]> People(V v,int n){var e=Rows(v,2).Select(r=>Counts(r,0,20)).ToList();Need(e.All(x=>x[0]<n&&x[1]<n&&x[0]!=x[1])&&Distinct(e.Select(x=>x.Min()*100+x.Max()).ToList()));return e;}
 static int Across(List<int[]> e,int?[] jobs,int?[] areas){return e.Count(x=>areas[x[0]]==areas[x[1]]&&jobs[x[0]]!=jobs[x[1]]);}
 static double[][] Rates(V v){Lst(v,1,20);return Rows(v,2).Select(r=>{double a=Whole(r[0]),n=Count(r[1],1,1000000);Need(a<=n);return new[]{a,n};}).ToArray();}

 static void Applications(){
  Op("F15.open",2,p=>{var tied=new HashSet<string>(Rows(p[1],2).SelectMany(r=>new[]{Pair(r[0].Str,r[1].Str),Pair(r[1].Str,r[0].Str)}),StringComparer.Ordinal);var x=Words(p[0]).Distinct(StringComparer.Ordinal).ToList();return Range(x.Count).Sum(i=>x.Take(i).Count(y=>!tied.Contains(Pair(x[i],y))));});
  Op("F15.followups",3,p=>{
   Lst(p[0],0,5);Lst(p[1],0,5);var asked=Keyed(p[0],2).Select(r=>new{topic=r[0].Str,at=Whole(r[1])}).ToList();var sent=Rows(p[1],2).Select(r=>new{at=Whole(r[0]),who=r[1].Str}).ToList();var met=Rows(p[2],3).Select(r=>new{at=Whole(r[0]),who=r[1].Str,topic=r[2].Str}).ToList();
   Unique(sent.Select(s=>s.who));Need(sent.Count<=asked.Count);
   return Out(Permute(Range(asked.Count).ToArray(),sent.Count).Where(m=>sent.Select((s,i)=>asked[m[i]].at<s.at).All(v=>v)).Select(m=>sent.Where((s,i)=>met.Any(d=>d.at>s.at&&string.Equals(d.who,s.who)&&string.Equals(d.topic,asked[m[i]].topic))).Count()).OrderBy(v=>v));});
  Op("C01.ratio",3,p=>{var x=Reals(p,0,1e6);double h=x[2];Need(Math.Min(x[0],x[1])>h);return new Obj("ratio",x[0]/x[1],"range",Pack(Less(x[0],h)/Plus(new[]{x[1],h}),Plus(new[]{x[0],h})/Less(x[1],h)));});
  Op("C02.scores",4,p=>{
   Lst(p[0],1,20);Lst(p[3],1,8);double alpha=Share(p[1]);var e=Rows(p[0],2).Select(r=>new[]{r[0].Str,r[1].Str}).ToList();if(!p[2].Flag)e=e.GroupBy(x=>Pair(x[0],x[1]),StringComparer.Ordinal).Select(g=>g.First()).ToList();
   var known=new Dictionary<string,double>(StringComparer.Ordinal);foreach(var x in e)foreach(var a in x)Walk(a,e,alpha,known,new HashSet<string>(StringComparer.Ordinal));var ask=Words(p[3]);Need(ask.All(known.ContainsKey));return Out(ask.Select(a=>known[a]));});
  Op("C02.odds",2,p=>{Lst(p[0],0,10);double s=Plus(Reals(p[0],-20,20)),b=Share(p[1]);Need(b>0&&b<1);return new Obj("log_odds_change",s,"odds_ratio",Math.Exp(s),"new_pct",100*Risk(Math.Log(b/(1-b))+s));});
  Op("C04.retention",3,p=>{double a=Whole(p[0]),n=Count(p[1],1,1000000);Need(a<=n);return new Obj("calculated_pct",100*a/n,"hazard_ratio",Math.Exp(Number(p[2],-20,20)));});
  Op("C04.histories",2,p=>{
   int people=Count(p[0],0,40);Lst(p[1],1,7);var seen=Counts(p[1],0,40);var now=new List<int[]>{new[]{people,0}};var end=new List<int[]>();
   for(int w=0;w<seen.Length;w++){var next=new List<int[]>();
    foreach(var s in now){int never=s[0],once=s[1],often=people-never-once;for(int fresh=0;fresh<=Math.Min(never,seen[w]);fresh++)for(int second=0;second<=Math.Min(once,seen[w]-fresh);second++)if(seen[w]-fresh-second<=often){next.Add(new[]{never-fresh,once+fresh-second});if(w==seen.Length-1&&fresh==never)end.Add(new[]{often+second,fresh});}}
    now=Tidy(next);}
   return Show(Tidy(end));});
  Op("C05.top",5,p=>{
   Lst(p[0],1,12);List<string> who=Names(p[0]),other=Names(p[2]);Need(who.Count==other.Count&&who.All(w=>other.IndexOf(w)>=0));var g=Graph(who,Rows(p[1],2),true);int k=Count(p[3],0,12);bool dense=p[4].Flag;
   var n=Range(who.Count).Select(j=>Range(who.Count).Count(i=>g[i,j])).ToArray();var top=Range(n.Length).Where(i=>{var higher=n.Where(v=>v>n[i]);return n[i]>0&&(dense?higher.Distinct():higher).Count()<k;}).ToList();
   var a=top.Select(i=>who[i]).OrderBy(s=>s,TEXT).ToList();var b=top.Select(i=>other[i]).OrderBy(s=>s,TEXT).ToList();return new Obj("incoming",Out(n.Where(v=>v>0).OrderByDescending(v=>v)),"first",Out(a),"second",Out(b),"both",Out(a.Where(s=>b.IndexOf(s)>=0)));});
  Op("C05.between",2,p=>{
   Lst(p[0],0,7);var who=Names(p[0]);var g=Graph(who,Rows(p[1],2),true);int m=who.Count;var d=Range(m).Select(s=>Steps(g,s)).ToArray();var ways=new double[m,m];
   foreach(int s in Range(m)){ways[s,s]=1;for(int k=1;k<m;k++)for(int v=0;v<m;v++)if(d[s][v]==k)for(int u=0;u<m;u++)if(d[s][u]==k-1&&g[u,v])ways[s,v]+=ways[s,u];}
   return Out(Range(m).Select(v=>Total(from s in Range(m) from t in Range(m) where s!=t&&s!=v&&t!=v&&d[s][t]>0&&d[s][v]>0&&d[v][t]>0&&d[s][v]+d[v][t]==d[s][t] select ways[s,v]*ways[v,t]/ways[s,t])));});
  Op("C06.inflow",3,p=>{long h=Whole(p[1]),c=Count(p[2],1,1000000);var x=p[0].L.Select(v=>Whole(v)).ToList();Need(x.All(v=>v>=c));long n=x.Count,s=x.Sum();return new Obj("origins_at_threshold",n,"origins_with_arrivals",Pack(n,n+(c>1?h:0)),"students",Pack(s,s+h*(c-1)));});
  Op("C06.minimum",2,p=>{long n=Count(p[0],1,20000);Lst(p[1],1,5);return Out(Counts(p[1],1,1000).Select(s=>n*(s-1)/(100L*s)+1));});
  Op("C06.scores",5,p=>{
   long cut=Whole(p[1]);double beta=Number(p[2],-1,1);bool into=p[4].Flag;Lst(p[3],0,8);var x=Rows(p[0],3).Select(r=>new{a=r[0].Str,b=r[1].Str,n=Whole(r[2])}).ToList();Need(x.All(r=>!string.Equals(r.a,r.b)));Unique(x.Select(r=>Pair(r.a,r.b)));
   var near=x.Where(r=>r.n>=cut).ToLookup(r=>into?r.b:r.a,r=>into?r.a:r.b,StringComparer.Ordinal);return Out(Words(p[3]).Select(v=>near[v].Count()+beta*near[v].Sum(u=>near[u].Count())));});
  Op("C06.qualify",2,p=>{long c=Whole(p[1]);return p[0].L.Select(v=>Whole(v)).ToList().Count(v=>v>=c);});
  Op("C07.net",2,p=>p[0].Count()-p[1].Count());
 }
 // One for the person and alpha for each step further down. A circle has no end.
 static double Walk(string a,List<string[]> e,double alpha,Dictionary<string,double> known,HashSet<string> above){
  Need(!above.Contains(a));if(known.ContainsKey(a))return known[a];above.Add(a);double s=Total(e.Where(x=>string.Equals(x[0],a)).Select(x=>Walk(x[1],e,alpha,known,above)).ToList());above.Remove(a);return known[a]=1+alpha*s;
 }

 static void Health(){
  Op("C09.gaps",2,p=>{Lst(p[0],1,20);double h=Number(p[1],0,100);var x=Rows(p[0],2).Select(r=>Reals(r,-1e9,1e9)).ToList();return new Obj("differences",Out(x.Select(r=>Less(r[0],r[1]))),"minimum_first",Exact(x[0][0],1,x[0][1],-1,h,-2));});
  Op("C09.partial",3,p=>{double t=Number(p[0],-1e6,1e6)/Number(p[1],1e-3,1e6);return t/Math.Sqrt(t*t+Count(p[2],3,1000000)-2);});
  Op("C23.sizes",2,p=>{p[0].Arity(2);var f=Counts(p[0],1,1000000);long l=Whole(p[1]);return new Obj("printed_gap",f.Max()-f.Min(),"size_ratios",Out(f.Select(n=>(double)l/n)),"possible_overlap",Pack(0,Math.Min(l,f.Min())));});
  Op("C23.rate",2,p=>{long a=Whole(p[0]),n=Whole(p[1]);Need(a<=n);return V.Ratio(a,n);});
  Op("C10.contrast",6,p=>{
   double a=Number(p[0]),s=Number(p[1],.001,100),b=Number(p[2]),t=Number(p[3],.001,100),z=Number(p[4],.01,100),d=Less(a,b),q=Less(s,t);Lst(p[5],0,10);
   return new Obj("difference",d,"absolute_z",Out(Reals(p[5],-1,1).Select(r=>V.Ratio(Math.Abs(d),Math.Sqrt(q*q+2*Less(1,r)*s*t)))),"critical_rho",(s*s+t*t-d/z*(d/z))/(2*s*t));});
  Op("C12.reverse",1,p=>{Lst(p[0],1,20);var x=Reals(p[0],-1e6,100);Need(x.All(v=>v<100));return new Obj("remaining",Out(x.Select(v=>Less(100,v))),"reversed",Out(x.Select(v=>100*v/Less(100,v))));});
  Op("C16.bounds",4,p=>{Lst(p[0],1,10);var t=Reals(p[0],-1e9,1e9);double r=Number(p[1]),a=Number(p[2],0,1e6),b=Number(p[3],0,1e6),c=Plus(t),lo=Math.Abs(Less(a,b));return new Obj("change",c,"reference_contrast",Plus(t.Concat(new[]{r})),"se",Pack(lo,Plus(new[]{a,b})),"cap",V.Ratio(Math.Abs(c),lo));});
  Op("C16.overlap",3,p=>{int n=(int)Whole(p[0]),b=(int)Whole(p[2]),a=Count(p[1],0,3000000)-2*n;Need(a>=0&&a<=n&&b<=n);return Out(new[]{Math.Min(a,b),Math.Max(0,a+b-n)}.Select(x=>Pack(x,a-x,b-x)));});
  Op("C15.roles",1,p=>Rows(p[0],2).Select(r=>new[]{Word(r[0],"child","association"),Word(r[1],"monthly","fortnightly")}).ToList().Where(r=>r[0]=="association"||r[1]=="fortnightly").Select(r=>r[0]).Distinct().Count());
  Op("C15.curves",5,p=>{
   int a=Count(p[0],0,100),step=Count(p[1],0,10),last=Count(p[2],1,30),at=Count(p[3],0,30);Need(at<last);Lst(p[4],0,8);
   return Out(Counts(p[4],0,50).Select(t=>{var y=Range(last+1).Select(d=>a*d-d*d+step*t*d).ToList();return new object[]{Out(Range(last+1).Where(d=>y[d]==y.Max())),y[at+1]-y[at]};}));});
  Op("C11.means",2,p=>{int least=Count(p[1],0,30);var x=Lst(p[0],1,20).Select(r=>{Lst(r,Math.Max(1,least),30);return Counts(r,0,100);}).ToList();return Pack(Avg(x.Select(r=>(double)r.Sum()/r.Length)),Avg(x.SelectMany(r=>r.Select(v=>(double)v))));});
  Op("C11.values",2,p=>{Lst(p[0],0,10);double s=Number(p[1],-20,20);return Out(Reals(p[0],-20,20).Select(c=>Math.Exp(Less(s,c))));});
  Op("C11.interval",4,p=>{double v=Number(p[0],0,1000),h=Number(p[1],0,100),b=Number(p[2],-20,20),k=Number(p[3],0,10);Need(v>h);return Pack(Math.Log(Less(v,h))-b-k,Math.Log(Plus(new[]{v,h}))-b+k);});
 }

 static void Relations(){
  Op("F12.gaps",2,p=>{
   bool mixed=p[1].Flag;var x=Rows(p[0],3).Select(r=>new{y=(double)Count(r[0],0,1000),f=r[1].Flag,h=r[2].IsNull?null:Word(r[2],"low","high")}).ToList();var helped=x.Where(r=>r.h!=null&&(mixed||!r.f)).ToList();
   return new Obj("route",Minus(Avg(helped.Select(r=>r.y)),Avg(x.Where(r=>r.f&&r.h==null).Select(r=>r.y))),"helper",Minus(Avg(helped.Where(r=>r.h=="high").Select(r=>r.y)),Avg(helped.Where(r=>r.h=="low").Select(r=>r.y))));});
  Op("R05.tables",6,p=>{
   int n=Count(p[0],2,400),asked=Count(p[5],0,400);var r=p.L.Skip(1).Take(4).Select(v=>Count(v,0,100)).ToArray();
   var o=(from s in Enumerable.Range(1,n-1) from a in Matching(s,r[2],100) from b in Matching(n-s,r[3],100) where a+b>0&&Near(a+b,n,r[0],100)&&Near(a,a+b,r[1],100) select new[]{s,a,b}).ToList();
   return new Obj("candidates",Show(o),"count",o.Count,"low",o.Count==0?null:(object)o[0][0],"high",o.Count==0?null:(object)o.Last()[0],"asked",o.Count(x=>x[0]==asked));});
  Op("R05.sum",1,p=>p[0].L.Sum(v=>Whole(v)));
  Op("R07.status",4,p=>{var x=p.L.Select(v=>Whole(v)).ToArray();Need(x[0]<x[2]&&x[2]<=x[3]);return x[2]>x[1]?"compatible":x[3]<=x[1]?"conflict":"unknown";});
  Op("R07.flows",4,p=>{var e=Rows(p[0],4).Select(r=>Words(r)).ToList();var k=Words(p[1]);string a=p[2].Str,b=p[3].Str;return e.Count(x=>x[0]=="transfer"&&k.IndexOf(x[1])>=0&&string.Equals(x[2],a)&&string.Equals(x[3],b));});
  Op("R08.losses",3,p=>{
   int g=Count(p[0],2,4);var n=new List<long[]>();
   for(int k=0;k<2;k++){var x=Counts(p[k+1],0,7);bool within=k==0;Need(x.Length==2*g&&x.Distinct().Count()==2*g&&Range(2*g).All(i=>x[i]<2*g&&Allowed(i,x[i],g,within)));var c=new long[2*g+1];Lost(0,0,0,g,within,x,c);n.Add(c);}
   var kv=new List<object>();for(int i=0;i<=2*g;i++)for(int j=0;j<=2*g;j++)if(n[0][i]*n[1][j]>0){kv.Add(i+","+j);kv.Add(n[0][i]*n[1][j]);}return new Obj(kv.ToArray());});
  Op("R08.counts",4,p=>{int n=Count(p[0],1,3000);var c=Range(3).Select(i=>Matching(n,Count(p[i+1],0,1000),1000)).ToList();return Show(from a in c[0] from b in c[1] where c[2].Contains(n-a-b) select new[]{a,b,n-a-b});});
  Op("R13.adjusted",2,p=>{double o=Share(p[0]),c=Share(p[1]);Need(c<1);
   // Six places, and a value in the middle goes up. Decided on the numbers as written, since a float moves the middle.
   Func<double,BigInteger> units=v=>{var w=Written(v);return w.Item1==0?0:w.Item1*BigInteger.Pow(10,330+w.Item2);};
   BigInteger rest=units(1)-units(c),left,places=BigInteger.DivRem(200000000*(units(o)-units(c))+rest,2*rest,out left);if(left.Sign<0)places-=1;
   return new Obj("pct",100*Less(o,c)/Less(1,c),"rounded",V.Nearest(places+"E-6"));});
  Op("R13.mass",4,p=>{
   double q=Share(p[0]),c=Share(p[1]),o=Share(p[2]),k=Number(p[3],-1,1);Need(q!=.5);double[] a=Cells(q,c,o),b=Cells(q,c,Exact(c,1,k,1,k,-c));
   return new Obj("p2",Exact(c,1,q,1,1,-1)/Exact(q,2,1,-1),"tables",Pack(Out(a),Out(b)),"shifted",Total(a.Select((v,i)=>Math.Abs(v-b[i])))/2);});
  Op("R13.marks",1,p=>{var r=p[0].L.Select(x=>x.L.Sum(v=>v.Bit)).ToList();return new Obj("rows",Out(r),"total",r.Sum());});
  Op("R13.change",1,p=>{double b=Number(p[0],-20,20),h=Math.Exp(b/2);return 100*2*h*Math.Sinh(b/2);});       // exp(b)-1 without a difference
  Op("R22.compare",2,p=>{
   var x=Range(2).Select(k=>Rows(p[k],2).Select(r=>r.L.Select(v=>Word(v,"+","-","ns","?")).ToArray()).ToList()).ToList();Need(x[0].Count==x[1].Count);Func<string,string> turn=s=>s=="+"?"-":s=="-"?"+":s;
   return Out(Range(4).Select(m=>{var n=new int[3];for(int i=0;i<x[0].Count;i++)for(int j=0;j<2;j++){string a=x[0][i][m>1?1-j:j],b=x[1][i][j];if(m%2==1)a=turn(a);if(b!="?")n[a=="?"?2:a==b?0:1]++;}return Out(n);}));});
  Op("R03.weights",4,p=>{
   Lst(p[0],1,6);Lst(p[3],1,10);double[] l=Reals(p[0],0,1),known=Reals(p[1],0,1),b=Reals(p[3],0,1);int miss=Count(p[2],0,3),n=known.Length+miss;Need(n>0);
   IEnumerable<double[]> all=new[]{known};for(int i=0;i<miss;i++)all=all.SelectMany(x=>l.Select(v=>x.Concat(new[]{v}).ToArray())).ToList();
   var c=new int[3];foreach(var x in all)c[1+Math.Sign(Exact(x.SelectMany(v=>new[]{v,b.Length}).Concat(b.SelectMany(v=>new[]{v,-n})).ToArray()))]++;
   return new Obj("range",Pack(all.Min(x=>Plus(x)/n),all.Max(x=>Plus(x)/n)),"counts",Out(c),"other",Plus(b)/b.Length);});
  Op("R03.variance",1,p=>{Lst(p[0],2,50);var x=Counts(p[0],0,1000);long n=x.Length,s=x.Sum(),ss=n*x.Sum(v=>(long)v*v)-s*s;var o=new[]{(double)ss/(n*n),(double)ss/(n*(n-1))};return new Obj("variances",Out(o),"sd",Out(o.Select(v=>Math.Floor(Math.Sqrt(v)*1000+.5)/1000)));});
 }
 static bool Allowed(int i,int j,int g,bool within){return i!=j&&(i/g==j/g)==within;}
 static void Lost(int i,int taken,int gone,int g,bool within,int[] old,long[] n){if(i==2*g){n[gone]++;return;}for(int j=0;j<2*g;j++)if((taken&1<<j)==0&&Allowed(i,j,g,within))Lost(i+1,taken|1<<j,gone+(old[i]==j?0:1),g,within,old,n);}
 // Four cells times 2(2q-1), so that nothing is divided before the signs are known.
 static double[] Cells(double q,double c,double a){
  double[] both={a,q,a,q,q,q,q,q,a,-1,c,1,q,-2},off=both.Select((v,i)=>i%2==0?-v:v).ToArray();double twice=2*Exact(q,2,1,-1);
  var o=new[]{Exact(both),Exact(new[]{q,q,q,q,q,q,q,q,q,-2}.Concat(off).ToArray()),Exact(new[]{c,2,q,2,1,-2}.Concat(off).ToArray()),Exact(new[]{a,q,a,q,a,q,a,q,a,-2}.Concat(off).ToArray())}.Select(v=>100000*(v/twice)).ToArray();
  Need(o.All(v=>v>=0));return o;
 }

 static void Bridges(){
  Op("R23.compare",2,p=>{
   var r=p[0].L.Select(v=>{if(v.IsNull)return null;v.Arity(2);return string.Equals(Word(v[0],"higher","lower"),Word(v[1],"higher","lower"))?"higher":"lower";}).ToList();var c=p[1].L.Select(v=>Word(v,"higher","lower","unclear")).ToList();Need(r.Count==c.Count);
   return Out(r.Select((s,i)=>s==null?null:(object)(s==c[i])));});
  Op("R23.tally",2,p=>{
   string who=p[1].Str;var e=p[0].L.SelectMany(w=>{var x=Rows(w,2).Select(r=>new[]{r[0].Str,r[1].Str}).ToList();Need(x.All(r=>!string.Equals(r[0],r[1])));Unique(x.Select(r=>Pair(r[0],r[1])));return x;}).ToList();
   var got=e.Where(r=>string.Equals(r[1],who)).Select(r=>r[0]).ToList();var sent=e.Where(r=>string.Equals(r[0],who)).Select(r=>r[1]).ToList();return Pack(got.Count,sent.Count,got.Distinct().Count(),sent.Distinct().Count());});
  Op("R24.friend",1,p=>p[0].IsNull?null:(object)(Count(p[0],1,6)>3));
  Op("R24.contrast",4,p=>{double d=Less(Number(p[0]),Number(p[1])),a=Number(p[2],0,1e6),b=Number(p[3],0,1e6),lo=Math.Abs(Less(a,b)),hi=Plus(new[]{a,b});return new Obj("egoMinusAlter",d,"se",Pack(lo,hi),"absRatio",Pack(V.Ratio(Math.Abs(d),hi),V.Ratio(Math.Abs(d),lo)));});
  Op("R25.turnover",4,p=>{long n=Count(p[0],1,1000000),seen=Whole(p[1]),same=Whole(p[2]),other=Whole(p[3]);Need(other<=same&&same<=seen&&seen<=n);long c=seen-same+other;
   return new Obj("sameNames",same-other,"differentSize",seen-same,"changed",c,"sameSizePct",Pct(other,same),"completePct",Pct(c,seen),"missing",n-seen,"allPctIfMissingBinary",Pack(Pct(c,n),Pct(c+n-seen,n)));});
  Op("R25.lists",2,p=>{int k=Count(p[0],0,12),m=Count(p[1],0,12);Need(k<=m);Func<int,int,long> choose=(a,b)=>{long c=b<0||b>a?0:1;for(int i=0;i<b&&c>0;i++)c=c*(a-i)/(i+1);return c;};return Out(Range(k+1).Select(i=>choose(k,i)*choose(m-k,k-i)));});
  Op("R26.capped",2,p=>{Lst(p[0],2,20);var c=Counts(p[0],0,1000000);double w=Number(p[1],0,100);long n=c.Sum();double? x=n==0?(double?)null:100.0*c.Last()/n;return new Obj("people",n,"nominations",c.Select((v,i)=>(long)i*v).Sum(),"unweightedPct",x,"weightedMinusUnweightedPp",Minus(w,x));});
  Op("R26.changes",5,p=>{
   Lst(p[0],0,7);var all=Names(p[0]);
   var sets=new[]{1,2}.Select(k=>{int shown=Names(p[k]).Select(s=>{int i=all.IndexOf(s);Need(i>=0);return 1<<i;}).Sum();bool? more=p[k+2].IsNull?(bool?)null:p[k+2].Flag;return Range(1<<all.Count).Where(m=>(m&shown)==shown&&(more==null||more==(m!=shown))).ToList();}).ToList();
   return Out((from a in sets[0] from b in sets[1] select Range(7).Count(i=>((a^b)>>i&1)==1)).Distinct().OrderBy(v=>v));});
 }

 static void Comparisons(){
  Op("F04.unions",2,p=>{int a=Count(p[0],0,1000),b=Count(p[1],0,1000);return Out(Enumerable.Range(Math.Max(a,b),Math.Min(a,b)+1));});
  Op("R28.paths",1,p=>{int n=Count(p[0],1,4);return Out(Permute(Range(n).ToArray(),n).Select(o=>Out(Range(n+1).Select(k=>Out(Range(n).Select(e=>Array.IndexOf(o,e)<k?1:0))))));});
  Op("R29.concentration",1,p=>{
   Lst(p[0],2,30);var x=Reals(p[0],0,1e9);if(x.All(v=>v==0))return null;
   return Avg(x.Select((a,i)=>{double s=Avg(x.Where((b,j)=>j!=i&&Math.Max(a,b)>0).Select(b=>{double top=Math.Max(a,b);return a/top/(a/top+b/top);})).Value-.5;return s*s;}));});
  Op("R30.losses",1,p=>{Lst(p[0],0,50);var x=Reals(p[0],-1e9,1e9);return Pack(Plus(x.Select(e=>Math.Abs(e))),Exact(x.SelectMany(e=>new[]{e,e}).ToArray()));});
 }

 static void Corrections(){
  Op("R31_X03.increment",3,p=>{double a=Share(p[0]),b=Share(p[1]);p[2].Arity(4);Need(p[2].L.Select(f=>f.Flag).ToList().All(f=>f)&&a<=b);return Less(b,a);});
  Op("R15.times",1,p=>Out(Lst(p[0],0,10).Select(t=>{Lst(t,1,10);return Math.Exp(Plus(Reals(t,-20,20)));})));
  Op("R15.months",4,p=>{double c=Number(p[0],-20,20),s=Number(p[1],-1,1),age=Number(p[2],0,80);Lst(p[3],1,6);var t=Rows(p[3],2).Select(r=>Number(r[0],-.05,.05)*age*age/Count(r[1],1,1000000)).ToList();return new Obj("ageTerm",Out(t),"months",Out(t.Select(v=>Math.Exp(Exact(c,1,s,age)+v))));});
  Op("R32.risk",2,p=>{double r=Number(p[0],0,100),b=Share(p[1]);Need(r>0&&b>0&&Exact(r,b,1,-1)<=0);return Pack(100*Exact(r,b),100*Exact(r,b,1,-b));});
  Op("R32.range",1,p=>{Lst(p[0],1,20);return Out(Rows(p[0],3).Select(r=>{var x=Reals(r,-1e9,1e9);Need(x[1]<=x[2]);return Pack(Less(x[1],x[0]),Less(x[2],x[0]));}));});
 }

 static void Main(){
  var home=new Dictionary<string,string>(StringComparer.Ordinal);
  Action<string,Action> group=(g,f)=>{f();foreach(var k in ops.Keys)if(!home.ContainsKey(k))home[k]=g;On("extra."+g,x=>{x.Arity(2);var k=x[0].Str;Need(home.ContainsKey(k)&&home[k]==g);return ops[k](x[1]);});};
  group("foundations",Foundations);group("applications",Applications);group("health",Health);group("relations",Relations);group("bridges",Bridges);group("comparisons",Comparisons);group("corrections",Corrections);Serve();
 }
}
