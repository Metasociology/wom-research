// Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
using System;using System.Collections.Generic;using System.Linq;
using Big=System.Numerics.BigInteger;
class Rules:A{
 static Dictionary<string,Func<V,object>> group;
 static void Op(string name,int n,Func<V,object> f){group[name]=p=>{p.Arity(n);return f(p);};}
 static object[] Arr(params object[] x){return x;}
 static long In(V v,long lo,long hi){double d=Number(v,lo,hi);Need(d==Math.Floor(d));return (long)d;}
 static List<V> Between(V v,int a,int b){Need(v.Len>=a&&v.Len<=b);return v.L;}
 static long[] List(V v,int a,int b,long lo=0,long hi=1000000){return Between(v,a,b).Select(x=>In(x,lo,hi)).ToArray();}
 static List<long[]> Table(V v,int a,int b,int n,long lo=0,long hi=1000000){return Between(v,a,b).Select(x=>List(x,n,n,lo,hi)).ToList();}
 static long Gcd(long a,long b){while(b!=0){long c=a%b;a=b;b=c;}return Math.Abs(a);}
 static string Frac(long a,long b){long g=Gcd(a,b);return b==g?(a/g).ToString():a/g+"/"+b/g;}
 static long Floor(long a,long b){long q=a/b;return a%b!=0&&a<0?q-1:q;}
 static Big Times(params long[] x){return x.Aggregate(Big.One,(p,v)=>p*v);}
 // a/b prints as p thousandths. Both half units are allowed.
 static bool Rounded(long a,long b,long p){return Math.Abs(2000*a-2*p*b)<=b;}
 static bool Root(long a,long b,long p){long lo=Math.Max(0,2*p-1);Big v=Times(4000000,a);return Times(lo,lo,b)<=v&&v<=Times(2*p+1,2*p+1,b);}

 static readonly long[] share={20160,6720,1680,336,56,8,1}; // 8!/(size+1)!
 static List<long> Cells(long n,long m,long s,long d){var r=new List<long>();for(long i=0;i<=n;i++)if(Rounded(i,n,m)&&Root(i*(n-i),n*(n-d),s))r.Add(i);return r;}
 static object Tables(V p){
  long n=In(p[0],2,30000);var m=List(p[1],2,7,0,1000);var s=List(p[2],2,7,0,1000);Need(m.Length==s.Length);long mean=In(p[3],0,7000),sd=In(p[4],0,3000);var counts=new long[2];long low=long.MaxValue,high=-1;
  var all=Enumerable.Range(0,2).Select(d=>m.Select((x,i)=>Cells(n,x,s[i],d)).ToList()).ToList();foreach(var c in all)Need(c.Skip(1).Aggregate(1.0,(a,x)=>a*x.Count)<=50000);
  for(int d=0;d<2;d++){
   var c=all[d];var head=new HashSet<long>(c[0]);Action<int,long,long,long,long> add=null;
   add=(i,left,sum,squares,q)=>{
    if(i<c.Count){long w=i+1;foreach(var k in c[i])add(i+1,left-k,sum+k*w,squares+k*w*w,q+k*share[i]);return;}
    if(!head.Contains(left))return;sum+=left;squares+=left;q+=left*share[0];if(Rounded(sum,n,mean)&&Root(squares*n-sum*sum,n*(n-d),sd)){counts[d]++;low=Math.Min(low,q);high=Math.Max(high,q);}
   };
   add(1,n,0,0,0);
  }
  return Arr(counts,high<0?null:Frac(low,40320*n),high<0?null:Frac(high,40320*n));
 }
 static void Sizes(){
  Op("cells",4,p=>{long n=In(p[0],1,30000),d=In(p[3],0,1);Need(n>d);return Cells(n,In(p[1],0,1000),In(p[2],0,1000),d);});
  Op("ordered",1,p=>{var x=List(p[0],1,7);Need(x.Sum()>0);return Frac(x.Select((k,i)=>k*share[i]).Sum(),40320*x.Sum());});
  Op("tables",5,Tables);
 }
 class Parts{
  public long[] P,A,C;public long R;
  public Parts(V v){P=List(v[0],1,8,1,1000);A=List(v[1],1,8,-1000,1000);C=List(v[2],1,8,-1000,1000);R=In(v[3],-1000,1000);Need(P.Length==A.Length&&P.Length==C.Length&&2*Math.Abs(P.Sum()-1000)<=P.Length);}
  public long Across(long[] x,long[] y){return P.Select((p,i)=>(1000-p)*x[i]*y[i]).Sum();}
  // The least and the most when every printed number may be off by half a unit, in units of 1/8,000,000,000.
  public long[] Band(long[] x,long[] y){
   var s=new long[]{-1,1};var z=P.Select((p,i)=>(from a in s from b in s from c in s select (2000-2*p+a)*(2*x[i]+b)*(2*y[i]+c)).ToList()).ToList();return new[]{z.Sum(e=>e.Min()),z.Sum(e=>e.Max())};
  }
 }
 static void Pooled(){
  Op("residual",4,v=>{var z=new Parts(v);long a=1000000000-z.Across(z.A,z.A),c=1000000000-z.Across(z.C,z.C);Need(a>0&&c>0);return (z.R*1000000-z.Across(z.A,z.C))/Math.Sqrt((double)a*c);});
  Op("interval",4,v=>{
   var z=new Parts(v);const long unit=8000000000L;long[] x=z.Band(z.A,z.C),a=z.Band(z.A,z.A),c=z.Band(z.C,z.C),rest={(2*z.R-1)*4000000-x[1],(2*z.R+1)*4000000-x[0]},va={unit-a[1],unit-a[0]},vc={unit-c[1],unit-c[0]};Need(va[0]>0&&vc[0]>0);
   double small=Math.Sqrt((double)va[0]*vc[0]),large=Math.Sqrt((double)va[1]*vc[1]),lo=rest[0]/(rest[0]<0?small:large),hi=rest[1]/(rest[1]>0?small:large);
   return new Obj("cross",x,"rest",rest,"va",va,"vc",vc,"ends",Arr(lo,hi),"outward",Arr((long)Math.Floor(lo*1000),(long)Math.Ceiling(hi*1000)));
  });
 }
 static long[] Fill(long people,long more,long[] tail){long second=more-tail.Select((k,i)=>k*(i+2)).Sum();var r=new[]{people-second-tail.Sum(),second}.Concat(tail).ToArray();Need(r.Min()>=0);return r;}
 static long Weighted(long[] x){return x.Select((k,i)=>k*(i+1)).Sum();}
 class Field{
  public long[] Z;public long M,U,S,SS,SA;
  public Field(V f){f.Arity(2);var a=List(f[0],1,7);var b=List(f[1],1,7);Need(a.Length==b.Length);Z=a.Zip(b,(x,y)=>x+y).ToArray();M=Z.Sum();U=a.Sum();S=Weighted(Z);SS=Z.Select((k,i)=>k*(i+1)*(i+1)).Sum();SA=Weighted(a);Need(M>0);}
 }
 static List<Field> Fields(V v){var f=Between(v,1,8).Select(x=>new Field(x)).ToList();Need(f.All(x=>x.Z.Length==f[0].Z.Length)&&f.Sum(x=>x.M)<=1000000);return f;}
 static object Corr(double top,double a,double b){return a==0||b==0?null:(object)(top/Math.Sqrt(a*b));}
 static void Worlds(){
  Op("rows",6,p=>{long n=Whole(p[0]),a=Whole(p[1]),c=Whole(p[2]),d=Whole(p[5]);var hi=List(p[3],1,5);var lo=List(p[4],1,5);Need(hi.Length==lo.Length);return Arr(Fill(a,d,hi),Fill(n-a,c-n-d,lo));});
  Op("within",1,p=>{
   var q=Fields(p[0]).Select(f=>new[]{f.U*(f.M-f.U),f.M*f.SS-f.S*f.S,f.M*f.SA-f.U*f.S,f.M}).ToList();
   var s=Enumerable.Range(0,3).Select(i=>q.Sum(x=>x[i]/x[3])+Total(q.Select(x=>(double)(x[i]%x[3])/x[3]))).ToArray();return new Obj("within",q.Select(x=>Corr(x[2],x[0],x[1])),"pooled",Corr(s[2],s[0],s[1]),"scatter",s);
  });
  Op("margins",1,p=>{
   var f=Fields(p[0]);long n=f.Sum(x=>x.M),a=f.Sum(x=>x.U),s=f.Sum(x=>x.S),va=a*(n-a),vs=n*f.Sum(x=>x.SS)-s*s;Func<Field,long> own=x=>x.M*(n-x.M);
   return new Obj("n",n,"sizes",f[0].Z.Select((k,i)=>f.Sum(x=>x.Z[i])),"first",a,"total",s,"both",Corr(n*f.Sum(x=>x.SA)-a*s,va,vs),"fields",f.Select(x=>Arr((double)x.M/n,Corr(n*x.U-a*x.M,va,own(x)),Corr(n*x.S-s*x.M,vs,own(x)))),"pairs",f.SelectMany((x,i)=>f.Take(i).Select(y=>Corr(-x.M*y.M,own(x),own(y)))));
  });
 }

 static long[] Four(V p){long s=Whole(p[0]),ns=In(p[1],1,1000000),i=Whole(p[2]),ni=In(p[3],1,1000000);Need(s<=ns&&i<=ni);return new[]{s,ns,i,ni};}
 static long Gap(long s,long ns,long i,long ni){return s*ni-i*ns;}
 // The smallest contrast after exactly k changes of records of the second group, or null when there is none.
 static long? Worst(long[] v,long k,string rule){
  long s=v[0],ns=v[1],i=v[2],ni=v[3],from=k-(ni-i);if(rule=="kept"){long x=Math.Max(1,from);return x>Math.Min(k,i)||k>=ni?(long?)null:Gap(s+x,ns+k,i-x,ni-k);}
  long least=Math.Max(rule=="one"?1:0,from);long? best=null;if(least>Math.Min(k,i))return best;
  // x of the q records that move and z of the others are a yes before the change.
  for(long q=0;q<=k&&q<ni;q++){long x=Math.Min(q,least),z=least-x,g=Gap(s,ns+q,i-x-z+(k-q-z),ni-q);if(best==null||g<best)best=g;}
  return best;
 }
 static string Rule(V v){var s=v.Text;Need(s=="any"||s=="one"||s=="kept");return s;}
 static string Over(long a,long b){return a+"/"+b;}
 static void Contrast(){
  Op("contrast",4,p=>{var v=Four(p);return Gap(v[0],v[1],v[2],v[3]);});
  Op("shares",5,p=>{var v=Four(p);long n=In(p[4],1,2000000),g=Gap(v[0],v[1],v[2],v[3]);Need(n>=v[1]&&n>=v[3]);return Arr(g,Over(v[0],v[1]),Over(v[2],v[3]),Over(v[0]-v[2],n),100.0*g/(v[1]*v[3]));});
 }
 static void Floors(){
  Op("floor",6,p=>Worst(Four(p),In(p[4],0,30),Rule(p[5])));
  Op("turning",5,p=>{var v=Four(p);var r=Rule(p[4]);for(int k=0;k<=30;k++)if(Worst(v,k,r)<0)return k;return null;});
 }
 static void Moves(){
  Op("move",5,p=>{var v=Four(p);long m=Whole(p[4]);Need(m<=v[3]-v[2]&&m<v[3]);return Arr(Over(v[0],v[1]+m),Over(v[2],v[3]-m),Gap(v[0],v[1]+m,v[2],v[3]-m));});
  Op("least",4,p=>{var v=Four(p);if(v[0]+v[2]==0)return null;long m=Math.Max(0,Floor(Gap(v[0],v[1],v[2],v[3]),v[0]+v[2])+1);return m<=v[3]-v[2]&&m<v[3]?(object)m:null;});
 }

 static void Without(){Op("without",1,p=>{var g=List(p[0],2,100,-4,4);var rest=g.Select(x=>g.Sum()-x).ToList();return new Obj("mean",Frac(g.Sum(),g.Length),"without",rest.Select(x=>Frac(x,g.Length-1)),"signs",new[]{-1,0,1}.Select(s=>rest.Count(x=>Math.Sign(x)==s)));});}
 static void Pairs(){
  Op("compare",2,p=>{var g=Table(p[0],2,50,2,1,5);p[1].Arity(g.Count);var f=p[1].L.Select(x=>x.Flag).ToList();Need(2*f.Count(x=>x)==f.Count);return Frac(g.Zip(f,(x,y)=>(y?1:-1)*(x[0]-x[1])).Sum(),f.Count/2);});
  Op("splits",1,p=>{
   var g=List(p[0],2,50,-4,4);Need(g.Length%2==0);int n=g.Length/2;var ways=Enumerable.Range(0,n+1).Select(k=>new SortedDictionary<long,long>()).ToArray();ways[0][0]=1;
   foreach(var v in g)for(int k=n;k>0;k--)foreach(var e in ways[k-1]){long c;ways[k].TryGetValue(e.Key+v,out c);ways[k][e.Key+v]=c+e.Value;}
   return new Obj("values",ways[n].Select(e=>Arr(Frac(2*e.Key-g.Sum(),n),e.Value)),"all",ways[n].Values.Sum());
  });
 }

 static double HalfUp(long a,long b,int parts){return Floor(2*a*parts+b,2*b)/(double)(parts/100);}
 static void Units(){Op("units",4,p=>{long a=Whole(p[0]),b=Whole(p[1]),c=Whole(p[2]);var x=List(p[3],1,9);long r=Weighted(x);Need(x.Sum()>0&&a<=r&&b<=c&&c>0);return Arr(Over(a,r),Over(b,c),HalfUp(x[0],x.Sum(),1000));});}
 static void Kept(){Op("kept",3,p=>{long a=In(p[0],1,1000000),b=Whole(p[1]),c=Whole(p[2]);Need(c<=a);return Arr(Over(a+b-c,a+b),Over(a-c,a),HalfUp(a+b-c,a+b,10000),HalfUp(a-c,a,10000));});}
 static List<long[]> Groups(V v){var g=Table(v,1,60,5,0,1000);Need(g.All(x=>x[0]<=2&&x[1]<=3&&x[2]>=1&&x[2]<=5&&x[3]<=x[2]&&x[4]>=1&&(x[1]<3||x[2]==2&&x[3]==2))&&g.Select(x=>Tuple.Create(x[0],x[1],x[2],x[3])).Distinct().Count()==g.Count);return g;}
 static IEnumerable<long> Range(long from,long count){return Enumerable.Range((int)from,(int)count).Select(x=>(long)x);}
 static long[] Seats(long both,long start,long count,IEnumerable<long> extras){
  var more=Range(0,20).SelectMany(k=>extras.Select((z,i)=>z>k?start+i:-1).Where(x=>x>=0)).ToList();var first=Range(0,both).Concat(Range(start,count)).ToList();Need(more.Count<=first.Count);
  return first.SelectMany((x,i)=>i<more.Count?new[]{x,more[i]}:new[]{x}).ToArray();
 }
 // The least turn of the seats that gives nobody the same paper twice and no pair in use.
 static int? Turn(IList<long> who,IList<long> what,HashSet<long> used){
  int n=who.Count;for(int s=0;s<n;s++){var z=new HashSet<long>(used);int i=0;while(i<n&&z.Add(who[(i+s)%n]*2000+what[i]))i++;if(i==n)return s;}return null;
 }
 static IEnumerable<long> Many(int n,long x){return Enumerable.Repeat(x,n);}
 static void Editors(){
  Op("fewest",2,p=>{var x=List(p[0],1,9,0,100000);long left=Whole(p[1]),papers=0;Need(left<=Weighted(x));for(int i=x.Length;i>0;i--){long take=Math.Min(x[i-1],(left+i-1)/i);papers+=take;left=Math.Max(0,left-take*i);}return papers;});
  Op("most",1,p=>Table(p[0],1,20,2).Sum(x=>x.Min()));
  Op("features",1,p=>{var g=Groups(p[0]);var v=new long[26];foreach(var x in g){v[x[2]-1]+=x[4];foreach(var at in new[]{5+3*x[0],14+3*x[1]}){v[at]+=x[4];v[at+1]+=x[4]*x[2];v[at+2]+=x[4]*x[3];}}return new Obj("with",g.Where(x=>x[3]>0).Sum(x=>x[4]),"vector",v);});
  Op("roster",4,p=>{long both=In(p[0],0,1000),start=In(p[1],both,1000),count=In(p[2],0,1000);var e=List(p[3],0,200,0,20);Need(e.Length<=count);return Seats(both,start,count,e);});
  Op("rotate",3,p=>{var a=List(p[0],1,400,0,1000);var b=List(p[1],1,400,0,1000);Need(a.Length==b.Length);return Turn(a,b,new HashSet<long>(Table(p[2],0,1000,2,0,1000).Select(x=>x[0]*2000+x[1])));});
  Op("arrange",1,p=>{
   var g=Groups(p[0]);var have=new List<long>();var lack=new List<long>();long paper=0;foreach(var x in g)for(int k=0;k<x[4];k++,paper++)for(int q=0;q<x[2];q++)(q<x[3]?have:lack).Add(paper);Need(have.Count==176&&lack.Count==182);
   var a=Seats(29,29,107,Many(1,8).Concat(Many(13,2)).Concat(Many(6,1)));var b=Seats(29,136,97,Many(4,3).Concat(Many(22,2)));var s=Turn(a,have,new HashSet<long>());if(s==null)return null;
   var t=Turn(b,lack,new HashSet<long>(have.Select((x,i)=>a[(i+s.Value)%176]*2000+x)));return t==null?null:new Obj("with",g.Where(x=>x[3]>0).Sum(x=>x[4]),"shifts",Arr(s,t));
  });
 }

 static string Agree(long a,long b,long c,long d){long n=a+b+c+d,by=(a+b)*(a+c)+(c+d)*(b+d);return by==n*n?null:Frac(n*(a+d)-by,n*n-by);}
 static long[] Two(V v){return Table(v,2,2,2).SelectMany(x=>x).ToArray();}
 static void Sample(){Op("sample",2,p=>{var r=Table(p[0],1,50,2);long all=In(p[1],0,100000000),n=r.Sum(x=>x[0]);Need(r.All(x=>x[1]<=x[0]));return Arr(n,all,all-n,r.Sum(x=>x[1]));});}
 static void Higher(){Op("higher",1,p=>{var r=Table(p[0],1,50,2,-1000000,1000000);return Arr(Over(r.Count(x=>x[0]>0),r.Count),Over(r.Count(x=>x[1]>0),r.Count));});}
 static void Kappa(){
  Op("kappa",1,p=>{var x=Two(p[0]);return Agree(x[0],x[1],x[2],x[3]);});
  Op("filled",2,p=>{var x=Two(p[0]);long m=In(p[1],0,20);return new[]{Agree(x[0],x[1],x[2],x[3])}.Concat(Range(0,m+1).Select(j=>Agree(x[0],x[1],x[2]+j,x[3]+m-j)));});
  Op("grades",1,p=>{var r=Table(p[0],0,100,2,1,9);long n=r.Count,same=r.Count(x=>x[0]==x[1]),by=r.Sum(x=>(long)r.Count(y=>y[1]==x[0]));return by==n*n?null:(object)((double)(n*same-by)/(n*n-by));});
 }

 static SortedDictionary<long,long> Tally(IEnumerable<long[]> rows){var m=new SortedDictionary<long,long>();foreach(var x in rows){long c;m.TryGetValue(x[0],out c);m[x[0]]=c+x[1];}Need(m.Values.Sum()<=10000);return m;}
 static SortedDictionary<long,long> Counts(V v){var r=Between(v,1,2000).Select(x=>{x.Arity(2);return new[]{In(x[0],0,1000000000),In(x[1],1,10000)};}).ToList();var m=Tally(r);Need(m.Count==r.Count);return m;}
 // Twice the distance of each average rank from the middle rank, and the sum of squares.
 class Middle{public Dictionary<long,long> U=new Dictionary<long,long>();public long A;public Middle(SortedDictionary<long,long> m){long n=m.Values.Sum(),at=0;foreach(var e in m){long z=2*at+e.Value-n;U[e.Key]=z;A+=e.Value*z*z;at+=e.Value;}}}
 static object[] Linked(IEnumerable<long[]> pairs,SortedDictionary<long,long> x,SortedDictionary<long,long> y,long p){
  Middle u=new Middle(x),v=new Middle(y);if(u.A==0||v.A==0)return null;long d=pairs.Sum(c=>c[2]*u.U[c[0]]*v.U[c[1]]);Big z=Times(4000000,d,d),w=Times(u.A,v.A);
  return Arr(d,d<=0||z<w*(2*p-1)*(2*p-1)?-1:z>=w*(2*p+1)*(2*p+1)?1:0,d/Math.Sqrt((double)u.A*v.A));
 }
 static List<long[]> Joined(V v){return Between(v,1,2000).Select(r=>{r.Arity(3);long j=In(r[1],0,1000000000);return new[]{In(r[0],0,j),j,In(r[2],1,10000)};}).ToList();}
 static SortedDictionary<long,long> Side(List<long[]> c,int i){return Tally(c.Select(r=>new[]{r[i],r[2]}));}
 static List<long[]> Extreme(SortedDictionary<long,long> x,SortedDictionary<long,long> y,bool high){
  var past=x.Select(e=>new[]{e.Key,e.Value}).ToList();var pile=new LinkedList<long[]>();var o=new List<long[]>();int at=0;
  foreach(var e in y){
   while(at<past.Count&&past[at][0]<=e.Key)pile.AddLast(past[at++]);
   for(long n=e.Value;n>0;){Need(pile.Count>0);var top=high?pile.First.Value:pile.Last.Value;long m=Math.Min(n,top[1]);o.Add(new[]{top[0],e.Key,m});n-=m;top[1]-=m;if(top[1]==0)pile.Remove(top);}
  }
  return o;
 }
 static bool Same(SortedDictionary<long,long> a,SortedDictionary<long,long> b){return a.SequenceEqual(b);}
 static long Part(V v){return In(v,1,1000);}
 static void Ranks(){
  Op("scores",2,p=>{
   var m=Counts(p[0]);var way=p[1].Text;Need(new[]{"mid","min","max","dense"}.Contains(way));long n=m.Values.Sum(),at=0,i=0,all=0;var o=new List<long[]>();
   foreach(var e in m){long k=e.Value,s=way=="mid"?2*at+k+1:way=="min"?at+1:way=="max"?at+k:i+1;i++;at+=k;all+=k*s;o.Add(new[]{e.Key,n*s});}
   return o.Select(x=>new[]{x[0],x[1]-all});
  });
  Op("fixed",2,p=>{var c=Joined(p[0]);return Linked(c,Side(c,0),Side(c,1),Part(p[1]));});
 }
 static void Reached(){
  Op("extremes",3,p=>{var x=Counts(p[0]);var y=Counts(p[1]);long k=Part(p[2]);Need(x.Values.Sum()==y.Values.Sum());var low=Linked(Extreme(x,y,false),x,y,k);var high=Linked(Extreme(x,y,true),x,y,k);return low==null?null:new Obj("low",low,"high",high,"open",(int)low[1]<=0&&(int)high[1]>=0);});
  Op("witness",4,p=>{var c=Joined(p[0]);var x=Side(c,0);var y=Side(c,1);Need(Same(x,Counts(p[1]))&&Same(y,Counts(p[2])));return Linked(c,x,y,Part(p[3]));});
 }

 static long[] Score(V v){return List(v,4,4,1,1000);}
 static bool Fits(long n,long m,long t,long b,long[] r){
  if(t<=0||t>m||m>=n||b<0||b>n-m)return false;long x=m+t+b,y=2*n-x,v=n-m-b;if(!Rounded(t,t+b,r[0])||!Rounded(t,m,r[1])||!Rounded(2*t,x,r[2]))return false;
  Big all=Times(n,x,y),off=4000*(Times(m,t,y)+Times(n-m,v,x))-2*r[3]*all;return Big.Abs(off)<=all;
 }
 // Rows of t, the first b, the last b and their number.
 static List<long[]> Found(long n,long m,long[] r){
  var o=new List<long[]>();
  for(long t=Math.Max(1,(2*r[1]-1)*m/2000);t<=m&&2000*t<=(2*r[1]+1)*m;t++){long[] z=null;for(long b=Math.Max(0,2000*t/(2*r[0]+1)-t);b<=n-m&&(2*r[0]-1)*(t+b)<=2000*t;b++)if(Fits(n,m,t,b,r)){if(z==null)z=new[]{t,b,b,0};z[2]=b;z[3]++;}if(z!=null)o.Add(z);}
  return o;
 }
 static bool Less(long[] a,long[] b){return a[0]*b[1]<b[0]*a[1];}
 static long[] Least(IEnumerable<long[]> q){return q.Aggregate((a,b)=>Less(b,a)?b:a);}
 static long[] Most(IEnumerable<long[]> q){return q.Aggregate((a,b)=>Less(a,b)?b:a);}
 static void Sentences(){
  Op("matches",5,p=>{var x=Enumerable.Range(1,3).Select(i=>In(p[i],-1000000,1000000)).ToList();return Fits(In(p[0],2,600000),x[0],x[1],x[2],Score(p[4]));});
  Op("band",3,p=>{long n=In(p[0],2,600000);return Found(n,In(p[1],1,n-1),Score(p[2]));});
  Op("points",3,p=>{
   long n=In(p[0],2,600000),m=In(p[1],1,n-1);var r=Between(p[2],2,6).Select(Score).ToList();var z=r.Select(x=>Found(n,m,x)).ToList();if(z.Any(x=>x.Count==0))return null;var last=z.Last();z.RemoveAt(z.Count-1);Need(z.All(g=>last[0][0]>g.Last()[0]));
   var low=Least(last.Select(h=>Most(z.Select(g=>Least(g.Select(o=>new[]{h[1]-o[2],h[0]-o[0]}))))));var high=Most(last.Select(h=>Most(z.Select(g=>Most(g.Select(o=>new[]{h[2]-o[1],h[0]-o[0]}))))));z.Add(last);return Arr(Frac(low[0],low[1]),Frac(high[0],high[1]),z.Select(g=>g.Sum(x=>x[3])));
  });
  Op("gaps",2,p=>{var c=Table(p[0],2,10,2);p[1].Arity(2);long u=In(p[1][0],0,10000),v=In(p[1][1],1,10000);var cost=c.Select(x=>v*x[1]-u*x[0]).ToList();return cost.Take(c.Count-1).Select(x=>Frac(x-cost.Last(),v));});
 }
 // n voters for each of the models with c yes each, of which k are needed.
 class Ballot{
  public long N;public long[] C;public int K;public long Low,High;
  public Ballot(long n,V c,V k){
   Need(n>=1&&n<=1000000);N=n;C=List(c,1,8,0,n);K=(int)In(k,1,C.Length);var d=C.OrderByDescending(x=>x).ToList();High=n;
   for(int s=K;s<=d.Count;s++)Low=Math.Max(Low,-Floor((K-1)*n-d.Take(s).Sum(),s-K+1));for(int j=0;j<K;j++)High=Math.Min(High,d.Skip(j).Sum()/(K-j));
  }
 }
 // Every model takes the seats after those of the model before it, in a circle.
 static void Around(long size,IEnumerable<long> votes,Dictionary<string,long> o){
  if(size==0)return;long at=0;var cuts=new SortedSet<long>{0,size};var arcs=new List<long[]>();foreach(var v in votes){arcs.Add(new[]{at,v});at=(at+v)%size;cuts.Add(at);}
  var z=cuts.ToList();for(int i=1;i<z.Count;i++){var w=string.Concat(arcs.Select(c=>(z[i-1]-c[0]+size)%size<c[1]?"1":"0"));long k;o.TryGetValue(w,out k);o[w]=k+z[i]-z[i-1];}
 }
 static Obj Named(IEnumerable<KeyValuePair<string,long>> m){return new Obj(m.SelectMany(e=>new object[]{e.Key,e.Value}).ToArray());}
 static object[] Loss(long m,long t,long f){return Arr(t,f,Frac(m-t+2*f,2));}
 static int Models(V v){return (int)In(v,1,6);}
 static int Ones(int i){int n=0;for(;i>0;i>>=1)n+=i&1;return n;}
 // Counts by the number that a word of j digits stands for.
 static long[] Votes(int j,V t){var v=new long[1<<j];foreach(var e in t.M){Need(e.Key.Length==j&&e.Key.All(c=>c=='0'||c=='1'));v[Convert.ToInt32(e.Key,2)]=Whole(e.Value);}return v;}
 static long[] ByVotes(int j,long[] v){var h=new long[j+1];for(int i=0;i<v.Length;i++)h[Ones(i)]+=v[i];return h;}
 static string Word(int i,int j){return j==0?"":Convert.ToString(i,2).PadLeft(j,'0');}
 static void Ballots(){
  Op("bounds",3,p=>{var b=new Ballot(In(p[0],1,1000000),p[1],p[2]);return Arr(b.Low,b.High);});
  Op("realize",4,p=>{var b=new Ballot(In(p[0],1,1000000),p[1],p[2]);long y=Whole(p[3]);Need(y>=b.Low&&y<=b.High);var o=new Dictionary<string,long>();Around(y,b.C.Select(x=>Math.Min(x,y)),o);Around(b.N-y,b.C.Select(x=>Math.Max(0,x-y)),o);return Named(o);});
  Op("losses",5,p=>{long n=In(p[0],1,1000000),m=In(p[1],1,1000000);Ballot a=new Ballot(m,p[2],p[4]),b=new Ballot(n-m,p[3],p[4]);Need(a.C.Length==b.C.Length);return Arr(Loss(m,a.High,b.Low),Loss(m,a.Low,b.High));});
  Op("switch",4,p=>{int j=Models(p[0]),k=(int)In(p[3],1,j);return Frac(2*ByVotes(j,Votes(j,p[2]))[k-1]-ByVotes(j,Votes(j,p[1]))[k-1],2);});
 }
 static void Joint(){
  Op("project",3,p=>{
   int j=Models(p[0]);var v=Votes(j,p[1]);var at=List(p[2],0,6,0,j-1);Need(at.Distinct().Count()==at.Length);var o=new long[1<<at.Length];for(int i=0;i<v.Length;i++)o[at.Aggregate(0,(w,a)=>2*w+(i>>(int)(j-1-a)&1))]+=v[i];
   return Named(o.Select((x,w)=>new KeyValuePair<string,long>(Word(w,at.Length),x)));
  });
  Op("inspect",2,p=>{
   int j=Models(p[0]);var v=Votes(j,p[1]);var h=ByVotes(j,v);var s=new long[j+1];for(int r=0;r<=j;r++){long c=1;for(int i=0;i<=r;i++){s[i]+=c*h[r];c=c*(r-i)/(i+1);}}
   Func<int,long> low=odd=>v.Where((x,i)=>(j-Ones(i))%2==odd).Min();return new Obj("hist",h,"S",s,"u_range",Arr(s[j]-low(0),s[j]+low(1)));
  });
  // Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
  Op("proper",3,p=>{int j=Models(p[0]);long[] a=Votes(j,p[1]),b=Votes(j,p[2]);long u=b.Last()-a.Last();return Arr(a.Select((x,i)=>b[i]-x==((j-Ones(i))%2==0?u:-u)).All(x=>x),u);});
  Op("decision",6,p=>{int j=Models(p[0]),k=(int)In(p[3],1,j);long[] a=Votes(j,p[1]),b=Votes(j,p[2]);long t=Whole(p[4]),f=Whole(p[5]);Need(t<=a.Sum()&&f<=b.Sum());return Frac(t-ByVotes(j,a).Skip(k).Sum()+2*(ByVotes(j,b).Skip(k).Sum()-f),2);});
 }
 static void Level(string id,Action fill){group=new Dictionary<string,Func<V,object>>();fill();var mine=group;On(id,x=>{x.Arity(2);Func<V,object> h;Need(mine.TryGetValue(x[0].Str,out h));return h(x[1]);});}
 static void Main(){
  Level("FC-Q",Sizes);Level("FC-P",Pooled);Level("FC-W",Worlds);Level("CR-U",Contrast);Level("CR-S",Floors);Level("CR-M",Moves);Level("PV-B",Without);Level("PV-C",Pairs);Level("EC-U",Units);Level("EC-C",Kept);Level("EC-M",Editors);
  Level("AM-N",Sample);Level("AM-R",Higher);Level("AM-K",Kappa);Level("R-F",Ranks);Level("R-P",Reached);Level("V-L",Sentences);Level("V-K",Ballots);Level("V-J",Joint);Serve();
 }
}
