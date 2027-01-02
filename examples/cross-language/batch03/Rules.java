import java.math.BigInteger;
import java.util.*;

class Rules extends A {
  static final BigInteger UNIT=BigInteger.TEN.pow(120),SMALL=BigInteger.TEN.pow(50);
  static BigInteger times(BigInteger a,BigInteger b){return a.multiply(b).divide(UNIT);}
  // The coefficients of det(tI-M) and of adj(tI-M)1 are whole numbers. Newton steps on t start above every root.
  static double[] leading(long[][] w){
    int n=w.length;if(n==0)return new double[0];
    BigInteger[][] b=new BigInteger[n][n];BigInteger[] c=new BigInteger[n+1];BigInteger[][] v=new BigInteger[n][n];
    for(BigInteger[] r:b)Arrays.fill(r,BigInteger.ZERO);for(int i=0;i<n;i++)b[i][i]=BigInteger.ONE;c[n]=BigInteger.ONE;
    for(int k=1;k<=n;k++){
      BigInteger[][] a=new BigInteger[n][n];BigInteger trace=BigInteger.ZERO;
      for(int i=0;i<n;i++){v[n-k][i]=Arrays.stream(b[i]).reduce(BigInteger.ZERO,BigInteger::add);
        for(int j=0;j<n;j++){BigInteger s=BigInteger.ZERO;for(int h=0;h<n;h++)if(w[i][h]!=0)s=s.add(b[h][j].multiply(BigInteger.valueOf(w[i][h])));a[i][j]=s;}
        trace=trace.add(a[i][i]);}
      c[n-k]=trace.divide(BigInteger.valueOf(-k));for(int i=0;i<n;i++)a[i][i]=a[i][i].add(c[n-k]);b=a;
    }
    long top=0;for(long[] r:w)top=Math.max(top,Arrays.stream(r).sum());
    BigInteger t=BigInteger.valueOf(top).multiply(UNIT);int stride=2;
    while(true){
      BigInteger p=UNIT,q=BigInteger.ZERO;for(int e=n-1;e>=0;e--){q=times(q,t).add(p);p=times(p,t).add(c[e].multiply(UNIT));}
      if(p.signum()<0)stride=1;   // a double step went past the leading root
      BigInteger d=p.multiply(UNIT).multiply(BigInteger.valueOf(stride)).divide(q);t=t.subtract(d);if(d.abs().compareTo(SMALL)<=0)break;
    }
    BigInteger[] y=new BigInteger[n];BigInteger max=BigInteger.ZERO;
    for(int i=0;i<n;i++){y[i]=BigInteger.ZERO;for(int e=n-1;e>=0;e--)y[i]=times(y[i],t).add(v[e][i].multiply(UNIT));max=max.max(y[i]);}
    double[] x=new double[n];for(int i=0;i<n;i++)x[i]=y[i].multiply(BigInteger.TEN.pow(60)).divide(max).doubleValue()/1e60;return x;
  }
  static Object project(V x){
    x.arity(2);long year=whole(x.at(1));Set<List<Object>> seen=new HashSet<>();TreeMap<String,Set<String>> crew=new TreeMap<>(TEXT);
    for(V r:rows(x.at(0),3)){String c=r.at(0).str(),p=r.at(1).str();long y=whole(r.at(2));need(seen.add(List.of(c,p,y)));if(y<=year&&y>=year-2)crew.computeIfAbsent(c,k->new HashSet<>()).add(p);}
    List<String> names=new ArrayList<>(crew.keySet());int n=names.size();need(n>=1&&n<=12);
    long[][] w=new long[n][n];boolean[][] g=new boolean[n][n];boolean[] linked=new boolean[n];List<Object> shared=new ArrayList<>();
    for(int i=0;i<n;i++)for(int j=i+1;j<n;j++){Set<String> s=new HashSet<>(crew.get(names.get(i)));s.retainAll(crew.get(names.get(j)));
      if(s.isEmpty())continue;w[i][j]=w[j][i]=s.size();g[i][j]=g[j][i]=linked[i]=linked[j]=true;shared.add(arr(names.get(i),names.get(j),s.size()));}
    if(components(linked,g).size()>1)return obj("shared",shared,"centrality",null);
    List<Integer> in=new ArrayList<>();for(int i=0;i<n;i++)if(linked[i])in.add(i);
    long[][] m=new long[in.size()][in.size()];for(int i=0;i<m.length;i++)for(int j=0;j<m.length;j++)m[i][j]=w[in.get(i)][in.get(j)];
    double[] v=leading(m);List<Object> out=new ArrayList<>();for(int i=0;i<n;i++)out.add(arr(names.get(i),linked[i]?v[in.indexOf(i)]:0.0));
    return obj("shared",shared,"centrality",out);
  }
  static Object status(V x){
    x.arity(2);double w=number(x.at(1),0,1e9);TreeMap<String,Set<String>> below=new TreeMap<>(TEXT);
    for(V c:x.at(0).list()){List<String> s=names(c);for(int i=0;i<s.size();i++)below.computeIfAbsent(s.get(i),k->new HashSet<>()).addAll(s.subList(i+1,s.size()));}
    List<String> names=new ArrayList<>(below.keySet());int n=names.size();need(n>=1&&n<=12);double[][] m=new double[n][n+1];
    for(int i=0;i<n;i++){for(int j=0;j<n;j++)m[i][j]=(i==j?1:0)-(below.get(names.get(i)).contains(names.get(j))?w:0);m[i][n]=1;}
    for(int k=0;k<n;k++){need(m[k][k]>1e-12);for(int i=0;i<n;i++){double f=m[i][k]/m[k][k];if(i!=k&&f!=0)for(int j=0;j<=n;j++)m[i][j]-=f*m[k][j];}}
    List<Object> out=new ArrayList<>();for(int i=0;i<n;i++)out.add(arr(names.get(i),m[i][n]/m[i][i],below.get(names.get(i)).size()));return out;
  }
  public static void main(String[] z)throws Exception{on("C01.project",Rules::project);on("C02.status",Rules::status);serve();}
}
