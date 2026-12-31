// Raw JSON reader and typed JSON writer. One request per line: ["id",[arguments]].
import java.io.*;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.*;

class Reject extends RuntimeException { Reject(){ super("domain",null,false,false); } }

final class V {
  static final long MAX=9007199254740991L;
  record Num(String raw,boolean integral,double d){}
  final Object o;                       // null, Boolean, Num, String, List<V>, Map<String,V>
  V(Object o){this.o=o;}
  static void need(boolean ok){if(!ok)throw new Reject();}
  boolean isNull(){return o==null;}
  boolean isNum(){return o instanceof Num;}
  boolean isStr(){return o instanceof String;}
  boolean isBool(){return o instanceof Boolean;}
  boolean isList(){return o instanceof List;}
  @SuppressWarnings("unchecked") List<V> list(){need(isList());return (List<V>)o;}
  @SuppressWarnings("unchecked") Map<String,V> map(){need(o instanceof Map);return (Map<String,V>)o;}
  int len(){return list().size();}
  V at(int i){List<V> l=list();need(i>=0&&i<l.size());return l.get(i);}
  V get(String k){V v=map().get(k);need(v!=null);return v;}
  boolean has(String k){return map().containsKey(k);}
  V arity(int n){need(len()==n);return this;}
  double real(){need(isNum());double d=((Num)o).d();need(Double.isFinite(d));return d;}
  long count(long max){double d=real();need(d>=0&&d<=max&&d==Math.rint(d));return (long)d;}
  long count(){return count(MAX);}
  long integer(){double d=real();need(Math.abs(d)<=MAX&&d==Math.rint(d));return (long)d;}
  int bit(){return (int)count(1);}
  boolean flag(){need(isBool());return (Boolean)o;}
  String text(){need(isStr());return (String)o;}
  String str(){String s=text();need(!s.isEmpty());return s;}
  BigDecimal dec(){need(isNum());return new BigDecimal(((Num)o).raw());}

  static final class Reader {
    final String s;int p=0;
    Reader(String s){this.s=s;}
    void ws(){while(p<s.length()&&" \t\r\n".indexOf(s.charAt(p))>=0)p++;}
    V value(){
      ws();char c=s.charAt(p);
      if(c=='['){p++;List<V> l=new ArrayList<>();ws();if(s.charAt(p)==']'){p++;return new V(l);}
        while(true){l.add(value());ws();char e=s.charAt(p++);if(e==']')return new V(l);if(e!=',')throw new IllegalStateException("json");}}
      if(c=='{'){p++;Map<String,V> m=new LinkedHashMap<>();ws();if(s.charAt(p)=='}'){p++;return new V(m);}
        while(true){ws();String k=string();ws();if(s.charAt(p++)!=':')throw new IllegalStateException("json");m.put(k,value());ws();
          char e=s.charAt(p++);if(e=='}')return new V(m);if(e!=',')throw new IllegalStateException("json");}}
      if(c=='"')return new V(string());
      if(s.startsWith("null",p)){p+=4;return new V(null);}
      if(s.startsWith("true",p)){p+=4;return new V(true);}
      if(s.startsWith("false",p)){p+=5;return new V(false);}
      int q=p;while(p<s.length()&&"+-0123456789.eE".indexOf(s.charAt(p))>=0)p++;
      String r=s.substring(q,p);boolean i=r.matches("-?[0-9]+");
      return new V(new Num(r,i,Double.parseDouble(r)));
    }
    String string(){
      StringBuilder b=new StringBuilder();p++;
      while(true){char c=s.charAt(p++);
        if(c=='"')return b.toString();
        if(c!='\\'){b.append(c);continue;}
        c=s.charAt(p++);
        switch(c){case 'n'->b.append('\n');case 't'->b.append('\t');case 'r'->b.append('\r');case 'b'->b.append('\b');case 'f'->b.append('\f');
          case 'u'->{b.append((char)Integer.parseInt(s.substring(p,p+4),16));p+=4;}default->b.append(c);}
      }
    }
  }
  static V parse(String s){Reader r=new Reader(s);V v=r.value();r.ws();if(r.p!=s.length())throw new IllegalStateException("json");return v;}

  static Map<String,Object> obj(Object... kv){Map<String,Object> m=new LinkedHashMap<>();for(int i=0;i<kv.length;i+=2)m.put((String)kv[i],kv[i+1]);return m;}
  static List<Object> arr(Object... xs){return new ArrayList<>(Arrays.asList(xs));}
  static Double ratio(double a,double b){return b==0?null:Double.valueOf(a/b);}
  static void put(StringBuilder b,Object x){
    if(x==null)b.append("null");
    else if(x instanceof V v){if(v.o instanceof Num n)b.append(n.raw());else put(b,v.o);}
    else if(x instanceof Boolean||x instanceof Long||x instanceof Integer||x instanceof java.math.BigInteger)b.append(x);
    else if(x instanceof Double d){if(d.isNaN()||d.isInfinite())throw new ArithmeticException("nonfinite");b.append(d);}
    else if(x instanceof CharSequence s){
      b.append('"');for(int i=0;i<s.length();i++){char c=s.charAt(i);if(c=='"'||c=='\\')b.append('\\').append(c);else if(c<32)b.append(String.format("\\u%04x",(int)c));else b.append(c);}b.append('"');}
    else if(x instanceof Map<?,?> m){b.append('{');String z="";for(var e:m.entrySet()){b.append(z);put(b,e.getKey());b.append(':');put(b,e.getValue());z=",";}b.append('}');}
    else if(x instanceof Iterable<?> l){b.append('[');String z="";for(Object e:l){b.append(z);put(b,e);z=",";}b.append(']');}
    else throw new IllegalStateException("writer "+x.getClass());
  }
  interface Rule{Object run(String id,V x);}
  static void serve(Rule f)throws IOException{
    BufferedReader in=new BufferedReader(new InputStreamReader(System.in,StandardCharsets.UTF_8));
    PrintStream out=new PrintStream(new BufferedOutputStream(System.out,65536),false,"UTF-8");
    for(String line;(line=in.readLine())!=null;){
      StringBuilder b=new StringBuilder();
      try{V r=parse(line);Object y=f.run(r.at(0).text(),r.at(1));b.append("{\"s\":\"ok\",\"v\":");put(b,y);b.append('}');}
      catch(Reject e){b.setLength(0);b.append("{\"s\":\"reject\"}");}
      catch(Exception e){b.setLength(0);b.append("{\"s\":\"error\",\"e\":");put(b,e.getClass().getSimpleName()+": "+e.getMessage());b.append('}');}
      out.print(b);out.print('\n');
    }
    out.flush();
  }
}
