// Domain checks, graphs and comparisons that the argument rules share.
import java.util.*;
import java.util.function.*;

class A {
  static void need(boolean ok){V.need(ok);}
  static Map<String,Object> obj(Object... kv){return V.obj(kv);}
  static List<Object> arr(Object... xs){return V.arr(xs);}
  static double number(V v,double lo,double hi){double d=v.real();need(d>=lo&&d<=hi);return d;}
  static double number(V v){return number(v,-1e9,1e9);}
  static double share(V v){return number(v,0,1);}
  static long whole(V v){return v.count(1000000);}
  static List<V> rows(V x,int n){for(V r:x.list())r.arity(n);return x.list();}
  static List<V> keyed(V x,int n){Set<String> s=new HashSet<>();for(V r:rows(x,n))need(s.add(r.at(0).str()));return x.list();}
  static List<String> names(V x){Set<String> s=new LinkedHashSet<>();for(V v:x.list())need(s.add(v.str()));return new ArrayList<>(s);}
  static List<String> heads(List<V> rows){List<String> s=new ArrayList<>();for(V r:rows)s.add(r.at(0).str());return s;}
  // String.compareTo orders UTF-16 units. Code points give the order of the other languages.
  static final Comparator<String> TEXT=(a,b)->Arrays.compare(a.codePoints().toArray(),b.codePoints().toArray());
  static int at(List<String> names,V v){int i=names.indexOf(v.str());need(i>=0);return i;}
  static boolean[][] graph(List<String> names,List<V> ties,boolean directed){
    boolean[][] g=new boolean[names.size()][names.size()];
    for(V t:ties){int i=at(names,t.at(0)),j=at(names,t.at(1));need(i!=j&&!g[i][j]);g[i][j]=true;if(!directed)g[j][i]=true;}
    return g;
  }
  static int[] steps(boolean[][] g,int s){
    int[] d=new int[g.length];Arrays.fill(d,-1);d[s]=0;ArrayDeque<Integer> q=new ArrayDeque<>(List.of(s));
    while(!q.isEmpty()){int i=q.poll();for(int j=0;j<d.length;j++)if(g[i][j]&&d[j]<0){d[j]=d[i]+1;q.add(j);}}
    return d;
  }
  static List<List<Integer>> components(boolean[] in,boolean[][] g){
    int n=g.length;boolean[][] h=new boolean[n][n];for(int i=0;i<n;i++)for(int j=0;j<n;j++)h[i][j]=g[i][j]&&in[i]&&in[j];
    List<List<Integer>> out=new ArrayList<>();boolean[] seen=new boolean[n];
    for(int i=0;i<n;i++)if(in[i]&&!seen[i]){int[] d=steps(h,i);List<Integer> c=new ArrayList<>();for(int j=0;j<n;j++)if(d[j]>=0){c.add(j);seen[j]=true;}out.add(c);}
    return out;
  }
  // Neumaier's sum. It keeps the digits that a small number loses beside a large one.
  static class Sum{double s,c;void add(double v){double t=s+v;c+=Math.abs(s)>=Math.abs(v)?s-t+v:v-t+s;s=t;}double get(){return s+c;}}
  // Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
  static double exact(double... v){
    java.math.BigDecimal t=java.math.BigDecimal.ZERO;for(int i=0;i<v.length;i+=2)t=t.add(written(v[i]).multiply(written(v[i+1])));return t.doubleValue();
  }
  static java.math.BigDecimal written(double x){
    java.math.BigDecimal exact=new java.math.BigDecimal(x);for(int p=1;;p++){java.math.BigDecimal s=exact.round(new java.math.MathContext(p));if(s.doubleValue()==x)return s;}
  }
  static double sum(double... xs){Sum s=new Sum();for(double x:xs)s.add(x);return s.get();}
  static class Mean{final Sum sum=new Sum();long n;void add(double v){sum.add(v);n++;}Double get(){return V.ratio(sum.get(),n);}}
  static Double mean(Collection<? extends Number> xs){Mean m=new Mean();for(Number x:xs)m.add(x.doubleValue());return m.get();}
  static Double minus(Double a,Double b){return a==null||b==null?null:Double.valueOf(a-b);}
  // Rows of [stratum, first or second group, outcome]. The gap within strata is weighted by their size.
  static class Compare{
    final Map<Object,Mean[]> cells=new LinkedHashMap<>();final Mean[] all={new Mean(),new Mean()};
    void add(Object stratum,int second,double y){cells.computeIfAbsent(stratum,k->new Mean[]{new Mean(),new Mean()})[second].add(y);all[second].add(y);}
    Map<String,Object> get(){
      Sum s=new Sum();long n=0;int k=0;
      for(Mean[] c:cells.values())if(c[0].n>0&&c[1].n>0){long m=c[0].n+c[1].n;s.add((c[0].get()-c[1].get())*m);n+=m;k++;}
      return obj("raw",minus(all[0].get(),all[1].get()),"adjusted",V.ratio(s.get(),n),"strata",k);
    }
  }
  static Map<String,Object> jointly(List<int[]> factors,List<Double> y,String... names){
    Map<String,Object> out=new LinkedHashMap<>();
    for(int k=0;k<names.length;k++){Compare c=new Compare();
      for(int i=0;i<y.size();i++){int cell=0;for(int j=0;j<names.length;j++)if(j!=k)cell=cell*2+factors.get(i)[j];c.add(cell,1-factors.get(i)[k],y.get(i));}
      out.put(names[k],c.get());}
    return out;
  }
  static final Map<String,Function<V,Object>> RULES=new HashMap<>();
  static void on(String id,Function<V,Object> f){RULES.put("1/"+id,f);}
  static void serve()throws Exception{V.serve((id,x)->RULES.get("1/"+id.substring(2)).apply(x));}
}
