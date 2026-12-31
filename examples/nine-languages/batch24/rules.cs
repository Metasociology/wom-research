// Checks behind eight comparisons of health studies. A request is [operation, parameters].
using System;using System.Collections.Generic;using System.Linq;
class Rules:A{
 static Dictionary<string,Func<V,object>> group;
 static void Op(string name,int n,Func<V,object> f){group[name]=p=>{p.Arity(n);return f(p);};}
 static object[] Arr(params object[] x){return x;}
 static object[] Out(params long[] x){return x.Select(v=>(object)v).ToArray();}
 static bool IsWhole(V v,double lo,double hi){if(!v.IsNum)return false;double d=((Num)v.o).D;return d>=lo&&d<=hi&&d==Math.Floor(d);}
 static long Whole(V v,long lo,long hi){Need(IsWhole(v,lo,hi));return (long)v.Real;}
 static long[] Wholes(V v,int n,long lo,long hi){return v.Arity(n).L.Select(x=>Whole(x,lo,hi)).ToArray();}
 static long? Code(V v,long lo,long hi){return v.IsNull?(long?)null:Whole(v,lo,hi);}
 static long?[] Codes(V v,int n,long hi){return v.Arity(n).L.Select(x=>Code(x,1,hi)).ToArray();}
 static bool? Known(V v){return v.IsNull?(bool?)null:v.Flag;}
 static object Equal(long? x,long y){return x==null?null:(object)(x==y);}
 static object Flip(long? x,long top){return top+1-x;}
 static long Percent(long part,long all){return (2000*part+all)/(2*all);}      // tenths of a percent, half goes up
 static long Hundredths(V v){double x=Number(v,0,100),n=Math.Round(x*100);Need(n/100==x);return (long)n;}

 static void Path(){Op("path",3,p=>{
  V t=p[0],a=p[1],b=p[2];long overall=Hundredths(t["overall"]);double all=Share(t["global_p"]);
  var rate=t["nonreturn_pct"].Arity(6).L.Select(Hundredths).ToArray();var tests=t["p_vs_1"].Arity(6).L.Select(x=>x.IsNull?(double?)null:Share(x)).ToArray();
  var watch=t["watch"].L.Select(x=>Whole(x,1,6)).ToArray();var bound=new Dictionary<int,double>();
  foreach(var e in t["scheffe_upper"].M){var k=e.Key;Need(k.Length==3&&k[1]=='-'&&k[0]>='1'&&k[0]<='6'&&k[2]>='1'&&k[2]<='6'&&k[0]!=k[2]);int u=k[0]-'0',v=k[2]-'0',at=Math.Min(u,v)*10+Math.Max(u,v);Need(!bound.ContainsKey(at));bound[at]=Share(e.Value);}
  if(!IsWhole(a,1,6)||!IsWhole(b,1,6)||a.Real==b.Real)return null;
  int i=(int)a.Real,j=(int)b.Real,lo=Math.Min(i,j),hi=Math.Max(i,j);
  return new Obj("watch",watch.Contains(i),"delta_pp",(rate[i-1]-rate[j-1])/100.0,"vs_overall_pp",(rate[i-1]-overall)/100.0,"global_p",all,"vs_1_p",lo==1?tests[hi-1]:null,"scheffe_p_below",bound.ContainsKey(lo*10+hi)?(object)bound[lo*10+hi]:null);
 });}

 static readonly string[] marks={"","\u2021","*","**","***"};
 static void Child(){Op("child",2,p=>{
  V t=p[0];var names=Names(t["columns"]);V with=t["partner_child"],without=t["single_child"];
  Func<V,int> mark=r=>Array.IndexOf(marks,r[1].Text);
  foreach(var rows in new[]{with,without})foreach(var r in rows.Arity(names.Count).L){r.Arity(2);double x=Number(r[0],-1e6,1e6);int m=mark(r);Need(m>=0&&(m<2||x!=0));}
  if(!p[1].IsBool)return null;
  bool partner=p[1].Flag;var row=(partner?with:without).L;
  Func<int,bool> starred=i=>mark(row[i])>1,good=i=>row[i][0].Real>0!=(names[i]=="demand"||names[i]=="disorder");
  Func<Func<int,bool>,object> pick=f=>Enumerable.Range(0,names.Count).Where(f).Select(i=>(object)names[i]).ToArray();
  return new Obj("reference",partner?"partner_only":"alone","gains",pick(i=>starred(i)&&good(i)),"losses",pick(i=>starred(i)&&!good(i)),"marginal",pick(i=>mark(row[i])==1),"hypothesis",null);
 });}

 static void Theory(){Op("theory",3,p=>{
  V r=p[0],m=p[1],both=p[2];
  if(!r.IsNum||r.Real<=0||!m.IsStr||!new[]{"","\u2020","*","**","***"}.Contains(m.Text)||!both.IsBool)return null;
  if(!m.Text.Contains('*'))return "insufficient_at_05";
  double x=r.Real;if(x==1)return null;
  return both.Flag?x<1?"ratio_decreases":"ratio_increases":x>1?"strain_direction":"support_or_control_direction";
 });}

 static readonly string[] periods={"pre_gt7","pre_3_7","pre_1_3","pre_le1","post_le1","post_1_3","post_3_7","post_gt7"},pairs={"1 2 main","2 3 main","2 3 interaction","5 6 men","7 8 women"};
 static readonly string[] cells={"source_id","page","table","model","term","contrast_group"},reports={"source_id","page","from_model","to_model","term","contrast_group"};
 static V Only(V rows,string[] keys,params string[] want){var f=rows.L.Where(r=>want.Select((w,i)=>r[keys[i]].Text==w).All(x=>x)).ToList();return f.Count==1?f[0]:null;}
 static long? Milli(V v){
  if(!v.IsStr)return null;var s=v.Text;bool minus=s.StartsWith("-",StringComparison.Ordinal);var d=minus?s.Substring(1):s;
  if(d.Length!=5||d[1]!='.'||!d.Remove(1,1).All(c=>c>='0'&&c<='9'))return null;long n=long.Parse(d.Remove(1,1));return minus?-n:n;
 }
 static long[] Cell(V data,int model,string term,string period){
  string page=model<5?"1027":"1030",table=model<5?"2":"3",m=model.ToString();
  V row=Only(data["values"],cells,"H20",page,table,m,term,period),err=Only(data["rmse"],cells,"H20",page,table,m);if(row==null||err==null)return null;
  long? b=Milli(row["estimate"]),s=Milli(row["se"]),e=Milli(err["rmse"]);return b==null||!(s>0)||!(e>0)?null:new[]{b.Value,s.Value,e.Value};
 }
 // Squared points as numerator and denominator. Every printed number may be off by half of its last digit.
 static long[] Edge(long full,long less,long n,long d,int s){
  long m=2*d+s,x=(2*full+s)*m,y=(2*less-s)*(2*n-s),top=(x-y)*(x+y),low=2000*m;Need(Math.Abs(top)<=V.MAX);return new[]{top,low*low};
 }
 static Obj Edges(long full,long less,long n,long d){return new Obj("lower",Edge(full,less,n,d,-1),"printed",Edge(full,less,n,d,0),"upper",Edge(full,less,n,d,1));}
 static void Nested(){Op("nested",5,p=>{
  V data=p[0],a=p[1],b=p[2];
  foreach(var r in data["values"].L){foreach(var k in cells){var s=r[k].Text;}Need(r.Has("estimate")&&r.Has("se"));}
  foreach(var r in data["rmse"].L){foreach(var k in cells.Take(4)){var s=r[k].Text;}Need(r.Has("rmse"));}
  foreach(var r in data["reports"].L)foreach(var k in reports.Concat(new[]{"printed_p","prose"})){var s=r[k].Text;}
  if(!IsWhole(a,1,8)||!IsWhole(b,1,8)||!p[3].IsStr||!p[4].IsStr||!periods.Contains(p[4].Text))return null;
  int i=(int)a.Real,j=(int)b.Real;string term=p[3].Text,period=p[4].Text,page=i<5?"1028":"1029";if(!pairs.Contains(i+" "+j+" "+term))return null;
  var said=Only(data["reports"],reports,"H20",page,i.ToString(),j.ToString(),term,period);
  object author=said==null?null:new Obj("page",page,"prose",said["prose"].Text,"p",said["printed_p"].Text==""?null:said["printed_p"].Text),sums=null,test=null;
  long[] x=Cell(data,i,term,period),y=Cell(data,j,term,period);
  if(x!=null&&y!=null){long[] f=i==2?x:y,g=i==2?y:x;long change=y[0]-x[0];
   sums=new Obj("full_model",i==2?i:j,"change",change/1000.0,"direct",Edges(f[1],g[1],f[2],g[2]),"reciprocal",Edges(f[1],g[1],g[2],f[2]));
   var z=Edge(f[1],g[1],f[2],g[2],0);if(z[0]>0)test=new Obj("approx_abs_ratio",Math.Round(Math.Abs(change)*1000*Math.Sqrt((double)z[1]/z[0]))/1e6);}
  return new Obj("author_report",author,"arithmetic",sums,"difference_test",test);
 });}

 static void Scale(){
  Op("rounding",3,p=>{if(!p.L.All(v=>IsWhole(v,0,1e6))||p[1].Real==0)return null;long n=(long)p[0].Real,d=(long)p[1].Real,r=(long)p[2].Real;return (2*n-1)*20000<=(2*r+1)*(2*d+1)&&(2*n+1)*20000>=(2*r-1)*(2*d-1);});
  Op("orientation",2,p=>{V x=p[0];if(!p[1].IsBool||!p[1].Flag||!x.IsList||x.Len!=3||!x.L.All(v=>v.IsNum))return null;return x.L.Select((v,i)=>(object)(v.Real==0?"same":v.Real>0==(i==0)?"favourable":"unfavourable")).ToArray();});
  Op("risk",2,p=>{V x=p[0],n=p[1];if(!IsWhole(n,1,V.MAX)||!x.IsList||x.Len!=2||!x.L.All(r=>r.IsList&&r.Len==3&&r.L.All(v=>IsWhole(v,0,n.Real))))return null;
   if(x.L.Sum(r=>r.L.Sum(v=>v.Real))!=n.Real)return null;long a=(long)x[0][2].Real,b=(long)x[1][2].Real;return Out(a+b,b,a);});
 }

 static long[] Ranking(V v,int top){Need(v.Len>0);var x=Wholes(v,v.Len,1,top);Need(x.Distinct().Count()==x.Length);return x;}
 static void Survey(){
  Op("rates",1,p=>{var x=Wholes(p[0],6,0,10000000);long extra=x[3]+x[4]+x[5],n=x[2]+extra;Need(n>0&&n<=x[1]&&x[1]<=x[0]);return Out(extra,n,Percent(n,x[0]),Percent(n,x[1]));});
  Op("age",1,p=>{long n=Whole(p[0],0,130);return Arr(n>=19&&n<80,n>=18&&n<80,n>=20&&n<65,n>=19&&n<65);});
  Op("screening",1,p=>{var v=p[0].Arity(3).L.Select(Known).ToArray();return v[1]==null||v[2]==null?null:(object)(1+(v[1].Value?0:2)+(v[2].Value?0:1));});
  Op("a02",1,p=>{var x=Codes(p[0],3,5);return Arr(Flip(x[0],5),Flip(x[1],5),Flip(x[2],5),x[0]==null||x[2]==null?null:(object)(x[0]>=4&&x[2]>=4));});
  Op("companions",1,p=>{var x=Ranking(p[0],12).Select(k=>k==8?2:k).ToArray();return Arr(x[0],Out(x.Distinct().OrderBy(k=>k).ToArray()));});
  Op("concordance",1,p=>{
   var top=new[]{12,20,25};var v=p[0].Arity(3).L;var o=new List<object>();long? sum=0;
   for(int i=0;i<3;i++){v[i].Arity(2);var x=Ranking(v[i][0],top[i]);int last=top[i]+(i==0?1:0);long w=Whole(v[i][1],1,last);
    if(w==last||i==0&&w==6){o.Add(null);sum=null;continue;}
    long s=1+Array.IndexOf(x,i==0&&w>6?w-1:w);s=s==0?0:s==1?2:1;o.Add(s);sum+=s;}
   o.Add(sum);return o;});
  Op("gap",1,p=>{var x=Wholes(p[0],3,0,1000);return Arr(x[1]-x[0],Math.Abs(x[1]-x[0])==x[2]);});
  Op("a11",1,p=>{p[0].Arity(2);if(Whole(p[0][0],1,9)==9){Need(p[0][1].IsNull);return null;}
   var x=Codes(p[0][1],9,5);return Arr(Arr(Flip(x[0],5),x[1],Flip(x[2],5),Flip(x[3],5),Flip(x[5],5),x[6],x[7]),Equal(x[4],2));});
  Op("chronic",1,p=>{var x=Codes(p[0],13,2);int yes=x.Count(k=>k==2);return Out(Math.Min(4,yes),Math.Min(4,yes+x.Count(k=>k==null)));});
  Op("c3",1,p=>{var x=Codes(p[0],11,4);var look=Equal(x[5],3);var rest=Enumerable.Range(0,11).Where(i=>i!=5).ToArray();
   if(rest.Any(i=>x[i]==null))return Arr(null,null,look);return Arr(rest.Sum(i=>x[i]),rest.Sum(i=>i==4||i==8?5-x[i]:x[i]),look);});
  Op("loneliness",1,p=>Codes(p[0],3,4).Select(x=>Flip(x,4)).ToArray());
  Op("support",1,p=>p[0].Arity(4).L.Select((v,i)=>{var from=i<3?new[]{0,1,3,5,10}:new[]{0,1,3,6,11,21};var k=Code(v,1,from.Length);return k==null?null:(object)Arr(from[k.Value-1],k==from.Length?null:(object)(from[k.Value]-1));}).ToArray());
  Op("indicators",1,p=>{var top=new[]{-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5};       // minus: reversed
   return p[0].Arity(14).L.Select((v,i)=>{int t=Math.Abs(top[i]);var x=Code(v,t==10?0:1,t);return top[i]<0?Flip(x,t):(object)x;}).ToArray();});
  Op("external",1,p=>{var x=Codes(p[0],3,5);return Arr(Flip(x[2],5),Flip(x[0],5),Flip(x[1],5));});
  Op("directions",1,p=>{var sign=new[]{1,-1,1,1,1,-1,-1};var item=new[]{1,2,3,4,6,7,8};
   return p[0].Arity(4).L.SelectMany((r,i)=>Wholes(r,7,-1,1).Select((x,j)=>new{x,i,j})).ToList().Where(c=>c.x!=(c.i==0?sign[c.j]:-sign[c.j])).Select(c=>(object)Out(c.i+1,item[c.j])).ToArray();});
  Op("targeted",1,p=>{var x=Wholes(p[0],4,0,1000);return Arr(x[0]-x[3],x[1]-x[3],x[2]-x[3],x[2]>200);});
  Op("paths",1,p=>{var x=Wholes(p[0],5,-10000,10000);long a=x[1]*x[2],b=x[3]*x[4];return Out(100*x[0],a,b,a+b,100*x[0]+a+b);});
 }

 static void Episodes(){
  Op("classify",2,p=>{int k=(int)Whole(p[0],1,6);var d=p[1].Arity(3).L.Select(Known).ToArray();
   var worlds=Enumerable.Range(0,8).Select(w=>new[]{w/4,w/2%2,w%2}).Where(w=>d.Select((x,i)=>x==null||x==(w[i]==1)).All(x=>x)).ToList();int low=worlds.Min(w=>w.Sum()),high=worlds.Max(w=>w.Sum());
   return new Obj("group",new[]{"alone","close","close","organized","organized",null}[k-1],"possible",worlds.Select(w=>string.Concat(w)).ToArray(),"lower",low,"upper",high,"overlap",Arr(low>=2,high>=2));});
  Op("compare",1,p=>{var x=Wholes(p[0],3,-10000,10000);return new Obj("direction",x.Select(v=>(object)Math.Sign(v)).ToArray(),"residual",x.Sum());});
 }

 static int Kind(bool partner,bool child,bool other){return (partner?1:5)+(child?1:0)+(other?2:0);}
 static int Change(int a,int b){return a!=1&&a!=5?3:a==b?0:a==1&&b==5?2:1;}
 static long[] Home(V v){var x=Wholes(v,4,0,10000);Need(x[0]<=1);return new[]{1+x.Sum(),Kind(x[0]==1,x[1]>0,x[2]+x[3]>0),x[2],x[3]};}
 static object Between(long[] u,long[] v){
  int a=(int)u[1],b=(int)v[1],s=Change(a,b),more=a==b?0:a==2&&b==1?2:(a==2||a==6)&&b==a+2&&v[2]>0&&v[3]==0?1:s;return Out(v[0]-u[0],a,b,s,more);
 }
 static long Gcd(long a,long b){return b==0?Math.Abs(a):Gcd(b,a%b);}
 static object Fraction(long a,long b){long g=Gcd(a,b);return Out(a/g,b/g);}
 static readonly int[][][] plots={
  new[]{new[]{0,-2,4},new[]{0,-9,22},new[]{0,-8,-29},new[]{0,0,0},new[]{0,0,0}},new[]{new[]{0,1,11},new[]{0,-11,23},new[]{0,0,-19},new[]{0,-16,-12},new[]{0,-23,-42}},
  new[]{new[]{0,-3,3},new[]{0,-8,22},new[]{0,-8,-29},new[]{0,0,0},new[]{0,0,0}},new[]{new[]{0,0,9},new[]{0,-11,22},new[]{0,1,-18},new[]{0,-15,-17},new[]{0,-24,-36}}};
 static int Plot(V axis,V model){int a=Array.IndexOf(new[]{"complexity","size"},axis.Text);Need(a>=0);return 2*a+(int)Whole(model,1,2)-1;}
 static void Homes(){
  Op("living",3,p=>p.L.All(v=>v.IsBool)?Kind(p[0].Flag,p[1].Flag,p[2].Flag):0);
  Op("change",2,p=>p.L.All(v=>IsWhole(v,1,8))?Change((int)p[0].Real,(int)p[1].Real):4);
  Op("roster",1,p=>Home(p[0]).Take(2).ToArray());
  Op("observed",2,p=>Between(Home(p[0]),Home(p[1])));
  Op("panel",2,p=>{var w=p.L.Select(r=>Keyed(r,2)).ToArray();var d=w.Select(r=>r.ToDictionary(x=>x[0].Str,x=>Home(x[1]),StringComparer.Ordinal)).ToArray();Func<int,bool,IEnumerable<string>> list=(i,both)=>Heads(w[i]).Where(k=>d[1-i].ContainsKey(k)==both);
   return Arr(list(0,true).Select(k=>Arr(k,Between(d[0][k],d[1][k]))).ToArray(),list(0,false).ToArray(),list(1,false).ToArray());});
  Op("needs",2,p=>{var x=p.L.Select(w=>{w.Arity(2);long? a=Code(w[0],-10000000,10000000),b=Code(w[1],1,10000000);return a==null||b==null?null:new[]{a.Value,b.Value};}).ToArray();long[] u=x[0],v=x[1];
   Func<long[],object> f=w=>w==null?null:Fraction(w[0],w[1]),low=w=>w==null?null:(object)(w[0]<w[1]);return Arr(f(u),f(v),u==null||v==null?null:Fraction(v[0]*u[1]-u[0]*v[1],u[1]*v[1]),low(u),low(v));});
  Op("trend",1,p=>{var x=Wholes(p[0],3,1,10000000);Func<long,long> pct=n=>(2000*x[2]+n)/(2*n)-1000;return Out(pct(x[0]),pct(x[1]),100*x[1]-112*x[0]);});
  Op("totals",2,p=>{long[] n=Wholes(p[0],3,0,1000000),r=Wholes(p[1],3,0,1000);long all=n.Sum(),moved=all-n[0];Need(all>0);return Out(all,moved,Percent(moved,all),r[1]+r[2],r.Sum()-1000);});
  Op("relative_deltas",1,p=>{var x=Wholes(p[0],3,-10000,10000);return Out(Math.Sign(x[1]),x[1]-x[0],x[2]-x[0]);});
  Op("linear",3,p=>{int k=Plot(p[0],p[1]),later=k%2;var c=plots[k];var lo=new[]{0,0,0,0,0,0,-10000,-100,0,1};var hi=new[]{2,2,2,130,1,1,10000,100,1,10000};var x=p[2].Arity(10).L.Select((v,i)=>(int)Whole(v,lo[i],hi[i])).ToArray();int m=x[0],g=x[2];
   return 100*(674-3*later+c[0][m]+c[1][x[1]]+c[2][g]+(m==0?0:c[2+m][g])-x[3]-9*x[4]+32*x[5]+9*x[7]-9*x[8]+(2+later)*x[9])+39*x[6];});
  Op("comparisons",4,p=>{int k=Plot(p[0],p[1]),g=(int)Whole(p[2],0,2),m=(int)Whole(p[3],1,2);var c=plots[k];int extra=c[2+m][g],within=c[0][m]+extra;return Arr(k%2==1&&g>0?(object)extra:null,within,c[2][g]+within,c[2][g]+extra);});
  Op("percentage",1,p=>(long)Math.Floor(1000*(Math.Exp(Whole(p[0],-500,500)/100.0)-1)+.5));
 }

 static void Main(){
  Action<string,Action> on=(g,f)=>{var mine=group=new Dictionary<string,Func<V,object>>(StringComparer.Ordinal);f();On("contrast."+g,x=>{x.Arity(2);var k=x[0].Str;Need(mine.ContainsKey(k));return mine[k](x[1]);});};
  on("H08",Path);on("H09",Child);on("H12",Theory);on("nested",Nested);on("scale",Scale);on("H31",Survey);on("H33",Episodes);on("H34",Homes);Serve();
 }
}
