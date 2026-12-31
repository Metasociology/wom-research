// Raw JSON reader and typed JSON writer for C# 5. One request per line: ["id",[arguments]].
using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;

class Reject:Exception{public Reject():base("domain"){}}
class Num{public string Raw;public bool Integral;public double D;}
class Obj{public List<KeyValuePair<string,object>> P=new List<KeyValuePair<string,object>>();
 public Obj(params object[] kv){for(int i=0;i<kv.Length;i+=2)P.Add(new KeyValuePair<string,object>((string)kv[i],kv[i+1]));}}
class V{
 public const long MAX=9007199254740991L;
 static readonly CultureInfo C=CultureInfo.InvariantCulture;
 public readonly object o; // null, bool, Num, string, List<V>, Dictionary<string,V>
 public V(object x){o=x;}
 public static void Need(bool ok){if(!ok)throw new Reject();}
 public bool IsNull{get{return o==null;}}
 public bool IsNum{get{return o is Num;}}
 public bool IsStr{get{return o is string;}}
 public bool IsBool{get{return o is bool;}}
 public bool IsList{get{return o is List<V>;}}
 public List<V> L{get{Need(IsList);return (List<V>)o;}}
 public Dictionary<string,V> M{get{Need(o is Dictionary<string,V>);return (Dictionary<string,V>)o;}}
 public int Len{get{return L.Count;}}
 public V this[int i]{get{var l=L;Need(i>=0&&i<l.Count);return l[i];}}
 public V this[string k]{get{V v;Need(M.TryGetValue(k,out v));return v;}}
 public bool Has(string k){return M.ContainsKey(k);}
 public V Arity(int n){Need(Len==n);return this;}
 public double Real{get{Need(IsNum);double d=((Num)o).D;Need(!double.IsNaN(d)&&!double.IsInfinity(d));return d;}}
 public long Count(long max=MAX){double d=Real;Need(d>=0&&d<=max&&d==Math.Floor(d));return (long)d;}
 public long Integer{get{double d=Real;Need(Math.Abs(d)<=MAX&&d==Math.Floor(d));return (long)d;}}
 public int Bit{get{return (int)Count(1);}}
 public bool Flag{get{Need(IsBool);return (bool)o;}}
 public string Text{get{Need(IsStr);return (string)o;}}
 public string Str{get{var s=Text;Need(s.Length>0);return s;}}
 public decimal Dec{get{Need(IsNum);return decimal.Parse(((Num)o).Raw,NumberStyles.Float,C);}}

 string s;int p;
 V(string t,bool reader){s=t;}
 void Ws(){while(p<s.Length&&" \t\r\n".IndexOf(s[p])>=0)p++;}
 V Value(){
  Ws();char c=s[p];
  if(c=='['){p++;var l=new List<V>();Ws();if(s[p]==']'){p++;return new V(l);}
   while(true){l.Add(Value());Ws();char e=s[p++];if(e==']')return new V(l);if(e!=',')throw new FormatException("json");}}
  if(c=='{'){p++;var m=new Dictionary<string,V>(StringComparer.Ordinal);Ws();if(s[p]=='}'){p++;return new V(m);}
   while(true){Ws();var k=Str0();Ws();if(s[p++]!=':')throw new FormatException("json");m[k]=Value();Ws();
    char e=s[p++];if(e=='}')return new V(m);if(e!=',')throw new FormatException("json");}}
  if(c=='"')return new V(Str0());
  if(string.CompareOrdinal(s,p,"null",0,4)==0){p+=4;return new V(null);}
  if(string.CompareOrdinal(s,p,"true",0,4)==0){p+=4;return new V(true);}
  if(string.CompareOrdinal(s,p,"false",0,5)==0){p+=5;return new V(false);}
  int q=p;while(p<s.Length&&"+-0123456789.eE".IndexOf(s[p])>=0)p++;
  var r=s.Substring(q,p-q);
  return new V(new Num{Raw=r,Integral=r.IndexOfAny(".eE".ToCharArray())<0,D=Nearest(r)});
 }
 string Str0(){
  var b=new StringBuilder();p++;
  while(true){char c=s[p++];
   if(c=='"')return b.ToString();
   if(c!='\\'){b.Append(c);continue;}
   c=s[p++];
   switch(c){case 'n':b.Append('\n');break;case 't':b.Append('\t');break;case 'r':b.Append('\r');break;case 'b':b.Append('\b');break;case 'f':b.Append('\f');break;
    case 'u':b.Append((char)int.Parse(s.Substring(p,4),NumberStyles.HexNumber));p+=4;break;default:b.Append(c);break;}
  }
 }
 // double.Parse can end one step away from the float nearest to a long decimal. The step is checked with whole numbers.
 public static double Nearest(string s){
  double x=double.Parse(s,NumberStyles.Float,C);if(x==0||double.IsInfinity(x)||s.IndexOfAny(".eE".ToCharArray())<0)return x;
  var e=s.TrimStart('-').ToLowerInvariant().Split('e');int dot=e[0].IndexOf('.'),q=(e.Length>1?int.Parse(e[1],C):0)-(dot<0?0:e[0].Length-dot-1);var d=System.Numerics.BigInteger.Parse(e[0].Replace(".",""));
  long bits=BitConverter.DoubleToInt64Bits(Math.Abs(x));Func<int,System.Numerics.BigInteger> two=k=>System.Numerics.BigInteger.Pow(2,Math.Max(k,0)),ten=k=>System.Numerics.BigInteger.Pow(10,Math.Max(k,0));
  while(true){
   long m=bits&((1L<<52)-1);int t=(int)(bits>>52);bool edge=m==0&&t>1;if(t>0)m|=1L<<52;else t=1;t-=1077;      // x is 4m steps of 2^t
   System.Numerics.BigInteger a=d*ten(q)*two(-t),b=ten(-q)*two(t),four=4*(System.Numerics.BigInteger)m;int up=a.CompareTo((four+2)*b),down=a.CompareTo((four-(edge?1:2))*b);
   if(up>0||up==0&&m%2==1)bits++;else if(down<0||down==0&&m%2==1)bits--;else break;
  }
  return x<0?-BitConverter.Int64BitsToDouble(bits):BitConverter.Int64BitsToDouble(bits);
 }
 public static V Parse(string t){var r=new V(t,true);var v=r.Value();r.Ws();if(r.p!=t.Length)throw new FormatException("json");return v;}
 public static object[] Arr(params object[] xs){return xs;}
 public static object Ratio(double a,double b){return b==0?null:(object)(a/b);}
 public static void Put(StringBuilder b,object x){
  if(x is V){var v=(V)x;if(v.IsNum){b.Append(((Num)v.o).Raw);return;}x=v.o;}
  if(x==null)b.Append("null");
  else if(x is bool)b.Append((bool)x?"true":"false");
  else if(x is int||x is long)b.Append(Convert.ToInt64(x).ToString(C));
  else if(x is double){double d=(double)x;if(double.IsNaN(d)||double.IsInfinity(d))throw new ArithmeticException("nonfinite");
   var t=d.ToString("R",C);if(double.Parse(t,C)!=d)t=d.ToString("G17",C);if(t.IndexOfAny(".eE".ToCharArray())<0)t+=".0";b.Append(t);}
  else if(x is string){b.Append('"');foreach(char c in (string)x){if(c=='"'||c=='\\')b.Append('\\').Append(c);else if(c<32)b.AppendFormat("\\u{0:x4}",(int)c);else b.Append(c);}b.Append('"');}
  else if(x is Obj){b.Append('{');var z="";foreach(var e in ((Obj)x).P){b.Append(z);Put(b,e.Key);b.Append(':');Put(b,e.Value);z=",";}b.Append('}');}
  else if(x is Dictionary<string,V>){b.Append('{');var z="";foreach(var e in (Dictionary<string,V>)x){b.Append(z);Put(b,e.Key);b.Append(':');Put(b,e.Value);z=",";}b.Append('}');}
  else if(x is IEnumerable){b.Append('[');var z="";foreach(var e in (IEnumerable)x){b.Append(z);Put(b,e);z=",";}b.Append(']');}
  else throw new InvalidOperationException("writer "+x.GetType());
 }
 public static void Serve(Func<string,V,object> f){
  var utf=new UTF8Encoding(false);
  using(var r=new StreamReader(Console.OpenStandardInput(),utf))using(var w=new StreamWriter(Console.OpenStandardOutput(),utf)){
   string line;while((line=r.ReadLine())!=null){
    var b=new StringBuilder();
    try{var v=Parse(line);var y=f(v[0].Text,v[1]);b.Append("{\"s\":\"ok\",\"v\":");Put(b,y);b.Append('}');}
    catch(Reject){b.Clear();b.Append("{\"s\":\"reject\"}");}
    catch(Exception e){b.Clear();b.Append("{\"s\":\"error\",\"e\":");Put(b,e.GetType().Name+": "+e.Message);b.Append('}');}
    w.Write(b.ToString());w.Write('\n');
   }
  }
 }
}
