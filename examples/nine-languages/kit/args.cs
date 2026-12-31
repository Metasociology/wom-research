// Domain checks, graphs and comparisons that the argument rules share.
using System;
using System.Collections.Generic;
using System.Linq;
// Neumaier's sum. It keeps the digits that a small number loses beside a large one.
class Mean{double s,c;public long N;public double Sum{get{return s+c;}}public void Add(double v){double t=s+v;c+=Math.Abs(s)>=Math.Abs(v)?s-t+v:v-t+s;s=t;N++;}public double? Get{get{return N==0?(double?)null:Sum/N;}}}
// Rows of [stratum, first or second group, outcome]. The gap within strata is weighted by their size.
class Compare{
 readonly Dictionary<string,Mean[]> cells=new Dictionary<string,Mean[]>(StringComparer.Ordinal);readonly Mean[] all={new Mean(),new Mean()};
 public void Add(string stratum,int second,double y){if(!cells.ContainsKey(stratum))cells[stratum]=new[]{new Mean(),new Mean()};cells[stratum][second].Add(y);all[second].Add(y);}
 public object[] Parts(){var c=cells.Values.Where(m=>m[0].N>0&&m[1].N>0).ToList();var sum=new Mean();foreach(var m in c)sum.Add((m[0].Get.Value-m[1].Get.Value)*(m[0].N+m[1].N));double s=sum.Sum;long n=c.Sum(m=>m[0].N+m[1].N);
  return new object[]{all[0].Get-all[1].Get,n==0?null:(object)(s/n),c.Count};}
 public Obj Get(){var p=Parts();return new Obj("raw",p[0],"adjusted",p[1],"strata",p[2]);}
}
class A{
 protected static void Need(bool ok){V.Need(ok);}
 protected static double Number(V v,double lo=-1e9,double hi=1e9){double d=v.Real;Need(d>=lo&&d<=hi);return d;}
 protected static double Share(V v){return Number(v,0,1);}
 protected static long Whole(V v){return v.Count(1000000);}
 protected static List<V> Rows(V x,int n){foreach(var r in x.L)r.Arity(n);return x.L;}
 protected static List<string> Unique(IEnumerable<string> xs){var s=xs.ToList();Need(new HashSet<string>(s,StringComparer.Ordinal).Count==s.Count);return s;}
 protected static List<string> Names(V x){return Unique(x.L.Select(v=>v.Str));}
 protected static List<string> Heads(List<V> rows){return rows.Select(r=>r[0].Str).ToList();}
 protected static List<V> Keyed(V x,int n){Unique(Heads(Rows(x,n)));return x.L;}
 // CompareOrdinal orders UTF-16 units. UTF-32 gives the order of the other languages.
 class ByPoint:IComparer<string>{public int Compare(string a,string b){int i=0,j=0;while(i<a.Length&&j<b.Length){int x=char.ConvertToUtf32(a,i),y=char.ConvertToUtf32(b,j);if(x!=y)return x.CompareTo(y);i+=x>65535?2:1;j+=y>65535?2:1;}return (a.Length-i).CompareTo(b.Length-j);}}
 protected static readonly IComparer<string> TEXT=new ByPoint();
 protected static int At(List<string> names,V v){int i=names.IndexOf(v.Str);Need(i>=0);return i;}
 protected static bool[,] Graph(List<string> names,List<V> ties,bool directed){
  var g=new bool[names.Count,names.Count];
  foreach(var t in ties){int i=At(names,t[0]),j=At(names,t[1]);Need(i!=j&&!g[i,j]);g[i,j]=true;if(!directed)g[j,i]=true;}
  return g;
 }
 protected static int[] Steps(bool[,] g,int s,Func<int,bool> inside=null){
  int n=g.GetLength(0);var d=Enumerable.Repeat(-1,n).ToArray();d[s]=0;var q=new Queue<int>();q.Enqueue(s);
  while(q.Count>0){int i=q.Dequeue();for(int j=0;j<n;j++)if(g[i,j]&&d[j]<0&&(inside==null||inside(j))){d[j]=d[i]+1;q.Enqueue(j);}}
  return d;
 }
 protected static List<List<int>> Components(Func<int,bool> inside,bool[,] g){
  var o=new List<List<int>>();var seen=new HashSet<int>();
  for(int i=0;i<g.GetLength(0);i++)if(inside(i)&&!seen.Contains(i)){var d=Steps(g,i,inside);var c=Enumerable.Range(0,d.Length).Where(j=>d[j]>=0).ToList();seen.UnionWith(c);o.Add(c);}
  return o;
 }
 // The shortest decimal that stands for a number, as its digits and the power of ten of the last digit.
 // ToString rounds to 17 digits first and then to 16, which can end one step away. So the 16 digits come from the exact value of the float.
 protected static Tuple<long,int> Written(double x){
  var c=System.Globalization.CultureInfo.InvariantCulture;long sign=x<0?-1:1;x=Math.Abs(x);
  for(int p=0;;p++){
   var s=x.ToString("E"+p,c);var e=s.Split('E');long d=long.Parse(e[0].Replace(".",""));int last=int.Parse(e[1],c)-p;
   if(p==15){
    long bits=BitConverter.DoubleToInt64Bits(x),m=bits&((1L<<52)-1);int two=(int)(bits>>52);if(two>0)m|=1L<<52;else two=1;two-=1075;
    System.Numerics.BigInteger over=m*System.Numerics.BigInteger.Pow(2,Math.Max(two,0))*System.Numerics.BigInteger.Pow(10,Math.Max(-last,0)),under=System.Numerics.BigInteger.Pow(2,Math.Max(-two,0))*System.Numerics.BigInteger.Pow(10,Math.Max(last,0));
    d=(long)((2*over+under)/(2*under));s=d+"E"+last;
   }
   if(p==16||V.Nearest(s)==x)return Tuple.Create(sign*d,last);
  }
 }
 // Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
 protected static double Exact(params double[] v){
  var c=System.Globalization.CultureInfo.InvariantCulture;var z=System.Numerics.BigInteger.Zero;
  for(int i=0;i<v.Length;i+=2){var a=Written(v[i]);var b=Written(v[i+1]);if(a.Item1!=0&&b.Item1!=0)z+=System.Numerics.BigInteger.Multiply(a.Item1,b.Item1)*System.Numerics.BigInteger.Pow(10,720+a.Item2+b.Item2);}
  return V.Nearest(z.ToString()+"E-720");
 }
 protected static double Total(IEnumerable<double> xs){var m=new Mean();foreach(var x in xs)m.Add(x);return m.Sum;}
 protected static double? Avg(IEnumerable<double> xs){var m=new Mean();foreach(var x in xs)m.Add(x);return m.Get;}
 protected static Obj Jointly(List<int[]> f,List<double> y,params string[] names){
  var kv=new List<object>();
  for(int k=0;k<names.Length;k++){var c=new Compare();for(int i=0;i<y.Count;i++)c.Add(string.Concat(f[i].Where((v,j)=>j!=k)),1-f[i][k],y[i]);kv.Add(names[k]);kv.Add(c.Get());}
  return new Obj(kv.ToArray());
 }
 static readonly Dictionary<string,Func<V,object>> rules=new Dictionary<string,Func<V,object>>();
 protected static void On(string id,Func<V,object> f){rules["1/"+id]=f;}
 protected static void Serve(){V.Serve((id,x)=>rules["1/"+id.Substring(2)](x));}
}
