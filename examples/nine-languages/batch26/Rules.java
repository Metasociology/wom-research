// Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
import java.math.BigInteger;
import java.util.*;
import java.util.function.*;
import java.util.stream.*;

class Rules extends A {
  static Map<String,Function<V,Object>> group;
  static void op(String name,int n,Function<V,Object> f){group.put(name,p->f.apply(p.arity(n)));}
  static long in(V v,long lo,long hi){double d=number(v,lo,hi);need(d==Math.rint(d));return (long)d;}
  static long[] list(V v,int a,int b,long lo,long hi){need(v.len()>=a&&v.len()<=b);return v.list().stream().mapToLong(x->in(x,lo,hi)).toArray();}
  static long[] row(V v,int n,long lo,long hi){return list(v,n,n,lo,hi);}
  static long[][] table(V v,int a,int b,int n,long lo,long hi){need(v.len()>=a&&v.len()<=b);return v.list().stream().map(x->row(x,n,lo,hi)).toArray(long[][]::new);}
  static long sum(long[] x){return LongStream.of(x).sum();}
  static long gcd(long a,long b){return b==0?Math.abs(a):gcd(b,a%b);}
  static String frac(long a,long b){long g=gcd(a,b);return b==g?""+a/g:a/g+"/"+b/g;}
  static BigInteger big(long x){return BigInteger.valueOf(x);}
  static BigInteger times(long... x){BigInteger p=BigInteger.ONE;for(long v:x)p=p.multiply(big(v));return p;}
  static boolean between(BigInteger a,BigInteger b,BigInteger c){return a.compareTo(b)<=0&&b.compareTo(c)<=0;}
  // top/bottom prints as so many thousandths. Both half units are allowed.
  static boolean rounded(long a,long b,long p){return (2*p-1)*b<=2000*a&&2000*a<=(2*p+1)*b;}
  static boolean root(long a,long b,long p){long lo=Math.max(0,2*p-1),hi=2*p+1;return between(times(lo,lo,b),times(4000000,a),times(hi,hi,b));}

  static final long[] SHARE={20160,6720,1680,336,56,8,1}; // 8!/(size+1)!
  static long[] cells(long n,long m,long s,long d){return LongStream.rangeClosed(0,n).filter(i->rounded(i,n,m)&&root(i*(n-i),n*(n-d),s)).toArray();}
  static class Tables{
    final long n,mean,sd;long minus,low=Long.MAX_VALUE,high=-1;final long[] counts={0,0};long[][] c;Set<Long> head;
    Tables(long n,long mean,long sd){this.n=n;this.mean=mean;this.sd=sd;}
    void add(int i,long left,long s,long ss,long q){
      if(i<c.length){long w=i+1;for(long k:c[i])add(i+1,left-k,s+k*w,ss+k*w*w,q+k*SHARE[i]);return;}
      if(!head.contains(left))return;s+=left;ss+=left;q+=left*SHARE[0];
      if(rounded(s,n,mean)&&root(ss*n-s*s,n*(n-minus),sd)){counts[(int)minus]++;low=Math.min(low,q);high=Math.max(high,q);}
    }
  }
  static Object tables(V p){
    long n=in(p.at(0),2,30000);long[] m=list(p.at(1),2,7,0,1000),s=list(p.at(2),2,7,0,1000);need(m.length==s.length);Tables t=new Tables(n,in(p.at(3),0,7000),in(p.at(4),0,3000));long[][][] all=new long[2][m.length][];
    for(int d=0;d<2;d++){double size=1;for(int i=0;i<m.length;i++){all[d][i]=cells(n,m[i],s[i],d);if(i>0)size*=all[d][i].length;}need(size<=50000);}
    for(int d=0;d<2;d++){t.minus=d;t.c=all[d];t.head=LongStream.of(all[d][0]).boxed().collect(Collectors.toSet());t.add(1,n,0,0,0);}
    return arr(t.counts,t.high<0?null:frac(t.low,40320*n),t.high<0?null:frac(t.high,40320*n));
  }
  static void sizes(){
    op("cells",4,p->{long n=in(p.at(0),1,30000),d=in(p.at(3),0,1);need(n>d);return cells(n,in(p.at(1),0,1000),in(p.at(2),0,1000),d);});
    op("ordered",1,p->{long[] x=list(p.at(0),1,7,0,1000000);long n=sum(x),q=0;need(n>0);for(int i=0;i<x.length;i++)q+=x[i]*SHARE[i];return frac(q,40320*n);});
    op("tables",5,Rules::tables);
  }
  record Parts(long[] p,long[] a,long[] c,long r){
    static Parts of(V v){Parts z=new Parts(list(v.at(0),1,8,1,1000),list(v.at(1),1,8,-1000,1000),list(v.at(2),1,8,-1000,1000),in(v.at(3),-1000,1000));need(z.p.length==z.a.length&&z.p.length==z.c.length&&2*Math.abs(sum(z.p)-1000)<=z.p.length);return z;}
    long across(long[] x,long[] y){long s=0;for(int i=0;i<p.length;i++)s+=(1000-p[i])*x[i]*y[i];return s;}
    // The least and the most when every printed number may be off by half a unit, in units of 1/8,000,000,000.
    long[] band(long[] x,long[] y){long lo=0,hi=0;for(int i=0;i<p.length;i++){LongSummaryStatistics s=new LongSummaryStatistics();for(int k=0;k<8;k++)s.accept((1999-2*p[i]+(k&1)*2)*(2*x[i]-1+(k&2))*(2*y[i]-1+(k>>2)*2));lo+=s.getMin();hi+=s.getMax();}return new long[]{lo,hi};}
  }
  static void pooled(){
    op("residual",4,v->{Parts z=Parts.of(v);long a=1000000000-z.across(z.a,z.a),c=1000000000-z.across(z.c,z.c);need(a>0&&c>0);return (z.r*1000000-z.across(z.a,z.c))/Math.sqrt((double)a*c);});
    op("interval",4,v->{
      Parts z=Parts.of(v);long unit=8000000000L;long[] x=z.band(z.a,z.c),a=z.band(z.a,z.a),c=z.band(z.c,z.c),rest={(2*z.r-1)*4000000-x[1],(2*z.r+1)*4000000-x[0]},va={unit-a[1],unit-a[0]},vc={unit-c[1],unit-c[0]};need(va[0]>0&&vc[0]>0);
      double small=Math.sqrt((double)va[0]*vc[0]),large=Math.sqrt((double)va[1]*vc[1]);double[] e={rest[0]/(rest[0]<0?small:large),rest[1]/(rest[1]>0?small:large)};
      return obj("cross",x,"rest",rest,"va",va,"vc",vc,"ends",e,"outward",new long[]{(long)Math.floor(e[0]*1000),(long)Math.ceil(e[1]*1000)});
    });
  }
  static long[] fill(long people,long more,long[] tail){long second=more;for(int j=0;j<tail.length;j++)second-=(j+2)*tail[j];long[] r=LongStream.concat(LongStream.of(people-second-sum(tail),second),LongStream.of(tail)).toArray();for(long x:r)need(x>=0);return r;}
  static class Field{
    final long[] z;long m,u,v,ss,sa;
    Field(V f){
      f.arity(2);long[] a=list(f.at(0),1,7,0,1000000),b=list(f.at(1),1,7,0,1000000);need(a.length==b.length);z=new long[a.length];
      for(int i=0;i<a.length;i++){long j=i+1;z[i]=a[i]+b[i];m+=z[i];u+=a[i];v+=j*z[i];ss+=j*j*z[i];sa+=j*a[i];}need(m>0);
    }
  }
  static List<Field> fields(V v){need(v.len()>=1&&v.len()<=8);List<Field> f=v.list().stream().map(Field::new).toList();need(f.stream().allMatch(x->x.z.length==f.get(0).z.length)&&total(f,x->x.m)<=1000000);return f;}
  static long total(List<Field> f,ToLongFunction<Field> g){return f.stream().mapToLong(g).sum();}
  static Double corr(double top,double a,double b){return a==0||b==0?null:Double.valueOf(top/Math.sqrt(a*b));}
  static void worlds(){
    op("rows",6,p->{long[] x=new long[4];int[] at={0,1,2,5};for(int i=0;i<4;i++)x[i]=whole(p.at(at[i]));long[] hi=list(p.at(3),1,5,0,1000000),lo=list(p.at(4),1,5,0,1000000);need(hi.length==lo.length);return arr(fill(x[1],x[3],hi),fill(x[0]-x[1],x[2]-x[0]-x[3],lo));});
    op("within",1,p->{
      List<Object> out=arr();long[] in=new long[3];Sum[] part={new Sum(),new Sum(),new Sum()};
      for(Field f:fields(p.at(0))){long[] q={f.u*(f.m-f.u),f.m*f.ss-f.v*f.v,f.m*f.sa-f.u*f.v};out.add(corr(q[2],q[0],q[1]));for(int i=0;i<3;i++){in[i]+=q[i]/f.m;part[i].add((double)(q[i]%f.m)/f.m);}}
      double[] s=new double[3];for(int i=0;i<3;i++)s[i]=in[i]+part[i].get();return obj("within",out,"pooled",corr(s[2],s[0],s[1]),"scatter",s);
    });
    op("margins",1,p->{
      List<Field> f=fields(p.at(0));long n=total(f,x->x.m),a=total(f,x->x.u),s=total(f,x->x.v),va=a*(n-a),vs=n*total(f,x->x.ss)-s*s;long[] sizes=new long[f.get(0).z.length];List<Object> each=arr(),pairs=arr();ToLongFunction<Field> own=x->x.m*(n-x.m);
      for(Field x:f){for(int i=0;i<sizes.length;i++)sizes[i]+=x.z[i];each.add(arr((double)x.m/n,corr(n*x.u-a*x.m,va,own.applyAsLong(x)),corr(n*x.v-s*x.m,vs,own.applyAsLong(x))));for(Field y:f){if(y==x)break;pairs.add(corr(-x.m*y.m,own.applyAsLong(x),own.applyAsLong(y)));}}
      return obj("n",n,"sizes",sizes,"first",a,"total",s,"both",corr(n*total(f,x->x.sa)-a*s,va,vs),"fields",each,"pairs",pairs);
    });
  }

  // A first group with s yes among ns and a second one with i yes among ni.
  record Two(long s,long ns,long i,long ni){
    static Two of(V v){Two t=new Two(whole(v.at(0)),in(v.at(1),1,1000000),whole(v.at(2)),in(v.at(3),1,1000000));need(t.s<=t.ns&&t.i<=t.ni);return t;}
    long gap(){return s*ni-i*ns;}
    // The smallest contrast after exactly k changes of records of the second group, or null when there is none.
    Long worst(long k,String rule){
      long from=k-(ni-i);
      if(rule.equals("kept")){long x=Math.max(1,from);return x>k||x>i||k>=ni?null:Long.valueOf(new Two(s+x,ns+k,i-x,ni-k).gap());}
      long least=Math.max(rule.equals("one")?1:0,from);if(least>k||least>i)return null;
      // x of the q records that move and z of the others are a yes before the change.
      return LongStream.rangeClosed(0,Math.min(k,ni-1)).map(q->{long x=Math.min(q,least),z=least-x;return new Two(s,ns+q,i-x-z+(k-q-z),ni-q).gap();}).min().getAsLong();
    }
  }
  static String rule(V v){String s=v.text();need(List.of("any","one","kept").contains(s));return s;}
  static void requests(){
    op("contrast",4,p->Two.of(p).gap());
    op("shares",5,p->{Two t=Two.of(p);long n=in(p.at(4),1,2000000);need(n>=t.ns&&n>=t.ni);return arr(t.gap(),t.s+"/"+t.ns,t.i+"/"+t.ni,(t.s-t.i)+"/"+n,100.0*t.gap()/(t.ns*t.ni));});
    op("floor",6,p->Two.of(p).worst(in(p.at(4),0,30),rule(p.at(5))));
    op("turning",5,p->{Two t=Two.of(p);String r=rule(p.at(4));for(long k=0;k<=30;k++){Long w=t.worst(k,r);if(w!=null&&w<0)return k;}return null;});
    op("move",5,p->{Two t=Two.of(p);long m=whole(p.at(4));need(m<=t.ni-t.i&&m<t.ni);return arr(t.s+"/"+(t.ns+m),t.i+"/"+(t.ni-m),new Two(t.s,t.ns+m,t.i,t.ni-m).gap());});
    op("least",4,p->{Two t=Two.of(p);if(t.s+t.i==0)return null;long m=Math.max(0,Math.floorDiv(t.gap(),t.s+t.i)+1);return m<=t.ni-t.i&&m<t.ni?m:null;});
  }

  static void prestige(){
    op("without",1,p->{long[] g=list(p.at(0),2,100,-4,4);long s=sum(g);long[] sign=new long[3];List<Object> out=arr();for(long x:g){out.add(frac(s-x,g.length-1));sign[Long.signum(s-x)+1]++;}return obj("mean",frac(s,g.length),"without",out,"signs",sign);});
    op("compare",2,p->{long[][] g=table(p.at(0),2,50,2,1,5);p.at(1).arity(g.length);long s=0;int yes=0;for(int i=0;i<g.length;i++){boolean f=p.at(1).at(i).flag();s+=(f?1:-1)*(g[i][0]-g[i][1]);if(f)yes++;}need(2*yes==g.length);return frac(s,yes);});
    op("splits",1,p->{
      long[] g=list(p.at(0),2,50,-4,4);need(g.length%2==0);int n=g.length/2,mid=4*n;long[][] w=new long[n+1][8*n+1];w[0][mid]=1;
      for(long v:g)for(int k=n;k>0;k--)for(int s=0;s<w[k].length;s++){long from=s-v;if(from>=0&&from<w[k].length)w[k][s]+=w[k-1][(int)from];}
      List<Object> out=arr();for(int s=0;s<w[n].length;s++)if(w[n][s]>0)out.add(arr(frac(2L*(s-mid)-sum(g),n),w[n][s]));return obj("values",out,"all",sum(w[n]));
    });
  }

  static long halfUp(long a,long b){return Math.floorDiv(2*a+b,2*b);}
  static long weighted(long[] x){long s=0;for(int i=0;i<x.length;i++)s+=(i+1)*x[i];return s;}
  static long[][] groups(V v){
    long[][] g=table(v,1,60,5,0,1000);Set<List<Long>> seen=new HashSet<>();
    for(long[] x:g)need(x[0]<=2&&x[1]<=3&&x[2]>=1&&x[2]<=5&&x[3]<=x[2]&&x[4]>=1&&(x[1]<3||x[2]==2&&x[3]==2)&&seen.add(List.of(x[0],x[1],x[2],x[3])));
    return g;
  }
  static long[] seats(long both,long start,long count,long... extras){
    List<Long> more=new ArrayList<>();for(int k=0;k<20;k++)for(int i=0;i<extras.length;i++)if(extras[i]>k)more.add(start+i);
    long[] first=LongStream.concat(LongStream.range(0,both),LongStream.range(start,start+count)).toArray();need(more.size()<=first.length);long[] out=new long[first.length+more.size()];int at=0;for(int i=0;i<first.length;i++){out[at++]=first[i];if(i<more.size())out[at++]=more.get(i);}return out;
  }
  // The least turn of the seats that gives nobody the same paper twice and no pair in use.
  static Long turn(long[] who,long[] what,Set<List<Long>> used){
    int n=who.length;
    for(int s=0;s<n;s++){Set<List<Long>> z=new HashSet<>();int i=0;for(;i<n;i++){List<Long> pair=List.of(who[(i+s)%n],what[i]);if(used.contains(pair)||!z.add(pair))break;}if(i==n)return (long)s;}
    return null;
  }
  static void editors(){
    op("units",4,p->{long a=whole(p.at(0)),b=whole(p.at(1)),c=whole(p.at(2));long[] x=list(p.at(3),1,9,0,1000000);need(sum(x)>0&&a<=weighted(x)&&b<=c&&c>0);return arr(a+"/"+weighted(x),b+"/"+c,halfUp(1000*x[0],sum(x))/10.0);});
    op("kept",3,p->{long a=in(p.at(0),1,1000000),b=whole(p.at(1)),c=whole(p.at(2));need(c<=a);return arr((a+b-c)+"/"+(a+b),(a-c)+"/"+a,halfUp(10000*(a+b-c),a+b)/100.0,halfUp(10000*(a-c),a)/100.0);});
    op("fewest",2,p->{long[] x=list(p.at(0),1,9,0,100000);long left=whole(p.at(1)),papers=0;need(left<=weighted(x));for(int i=x.length;i>0&&left>0;i--){long take=Math.min(x[i-1],(left+i-1)/i);papers+=take;left-=take*i;}return papers;});
    op("most",1,p->Arrays.stream(table(p.at(0),1,20,2,0,1000000)).mapToLong(x->Math.min(x[0],x[1])).sum());
    op("features",1,p->{long[] v=new long[26];long some=0;for(long[] x:groups(p.at(0))){long m=x[4];if(x[3]>0)some+=m;v[(int)x[2]-1]+=m;for(int at:new int[]{(int)(5+3*x[0]),(int)(14+3*x[1])}){v[at]+=m;v[at+1]+=m*x[2];v[at+2]+=m*x[3];}}return obj("with",some,"vector",v);});
    op("roster",4,p->{long both=in(p.at(0),0,1000),start=in(p.at(1),both,1000),count=in(p.at(2),0,1000);return seats(both,start,count,list(p.at(3),0,(int)Math.min(200,count),0,20));});
    op("rotate",3,p->{long[] a=list(p.at(0),1,400,0,1000),b=list(p.at(1),1,400,0,1000);need(a.length==b.length);return turn(a,b,Arrays.stream(table(p.at(2),0,1000,2,0,1000)).map(x->List.of(x[0],x[1])).collect(Collectors.toSet()));});
    op("arrange",1,p->{
      List<Long> a=new ArrayList<>(),b=new ArrayList<>();long paper=0,some=0;for(long[] x:groups(p.at(0))){if(x[3]>0)some+=x[4];for(int k=0;k<x[4];k++,paper++)for(int q=0;q<x[2];q++)(q<x[3]?a:b).add(paper);}
      need(a.size()==176&&b.size()==182);long[] e=new long[20],f=new long[26],have=a.stream().mapToLong(x->x).toArray(),lack=b.stream().mapToLong(x->x).toArray();Arrays.fill(e,1);Arrays.fill(e,1,14,2);e[0]=8;Arrays.fill(f,2);Arrays.fill(f,0,4,3);
      long[] one=seats(29,29,107,e),two=seats(29,136,97,f);Long s=turn(one,have,Set.of());if(s==null)return null;Set<List<Long>> used=new HashSet<>();for(int i=0;i<176;i++)used.add(List.of(one[(int)(i+s)%176],have[i]));Long t=turn(two,lack,used);return t==null?null:obj("with",some,"shifts",arr(s,t));
    });
  }

  static String agree(long a,long b,long c,long d){long n=a+b+c+d,by=(a+b)*(a+c)+(c+d)*(b+d);return by==n*n?null:frac(n*(a+d)-by,n*n-by);}
  static long[] two(V v){return Arrays.stream(table(v,2,2,2,0,1000000)).flatMapToLong(LongStream::of).toArray();}
  static void reviews(){
    op("sample",2,p->{long n=0,k=0,all=in(p.at(1),0,100000000);for(long[] x:table(p.at(0),1,50,2,0,1000000)){need(x[1]<=x[0]);n+=x[0];k+=x[1];}return arr(n,all,all-n,k);});
    op("higher",1,p->{long[][] r=table(p.at(0),1,50,2,-1000000,1000000);return IntStream.range(0,2).mapToObj(i->Arrays.stream(r).filter(x->x[i]>0).count()+"/"+r.length).toList();});
    op("kappa",1,p->{long[] x=two(p.at(0));return agree(x[0],x[1],x[2],x[3]);});
    op("filled",2,p->{long[] x=two(p.at(0));long m=in(p.at(1),0,20);List<Object> out=arr(agree(x[0],x[1],x[2],x[3]));for(long j=0;j<=m;j++)out.add(agree(x[0],x[1],x[2]+j,x[3]+m-j));return out;});
    op("grades",1,p->{long[][] r=table(p.at(0),0,100,2,1,9);long n=r.length,same=0,by=0;long[] x=new long[10],y=new long[10];for(long[] z:r){x[(int)z[0]]++;y[(int)z[1]]++;if(z[0]==z[1])same++;}for(int i=0;i<10;i++)by+=x[i]*y[i];return by==n*n?null:(Object)((double)(n*same-by)/(n*n-by));});
  }

  static TreeMap<Long,Long> tally(V v){need(v.len()>=1&&v.len()<=2000);TreeMap<Long,Long> m=new TreeMap<>();for(V x:v.list()){x.arity(2);need(m.put(in(x.at(0),0,1000000000),in(x.at(1),1,10000))==null);}need(size(m)<=10000);return m;}
  static long size(Map<Long,Long> m){return m.values().stream().mapToLong(x->x).sum();}
  // Twice the distance of each average rank from the middle rank, and the sum of squares.
  static class Middle{final Map<Long,Long> u=new HashMap<>();long a;Middle(TreeMap<Long,Long> m){long n=size(m),at=0;for(var e:m.entrySet()){long k=e.getValue(),z=2*at+k-n;u.put(e.getKey(),z);a+=k*z*z;at+=k;}}}
  static List<Object> linked(List<long[]> pairs,Middle x,Middle y,long p){
    if(x.a==0||y.a==0)return null;long d=0;for(long[] c:pairs)d+=c[2]*x.u.get(c[0])*y.u.get(c[1]);BigInteger z=times(4000000,d,d);
    int s=d<=0||z.compareTo(times(2*p-1,2*p-1,x.a,y.a))<0?-1:z.compareTo(times(2*p+1,2*p+1,x.a,y.a))>=0?1:0;return arr(d,s,d/Math.sqrt((double)x.a*y.a));
  }
  static class Joined{final List<long[]> c=new ArrayList<>();final TreeMap<Long,Long> x=new TreeMap<>(),y=new TreeMap<>();
    Joined(V v){need(v.len()>=1&&v.len()<=2000);for(V r:v.list()){r.arity(3);long j=in(r.at(1),0,1000000000),i=in(r.at(0),0,j),m=in(r.at(2),1,10000);c.add(new long[]{i,j,m});x.merge(i,m,Long::sum);y.merge(j,m,Long::sum);}need(size(x)<=10000);}}
  static List<long[]> pairs(TreeMap<Long,Long> x,TreeMap<Long,Long> y,boolean high){
    TreeMap<Long,Long> left=new TreeMap<>(x);List<long[]> out=new ArrayList<>();
    for(var e:y.entrySet())for(long n=e.getValue();n>0;){var top=high?left.firstEntry():left.floorEntry(e.getKey());need(top!=null&&top.getKey()<=e.getKey());long m=Math.min(n,top.getValue());out.add(new long[]{top.getKey(),e.getKey(),m});n-=m;if(m==top.getValue())left.remove(top.getKey());else left.put(top.getKey(),top.getValue()-m);}
    return out;
  }
  static long part(V v){return in(v,1,1000);}
  static void ranks(){
    op("scores",2,p->{
      TreeMap<Long,Long> m=tally(p.at(0));String way=p.at(1).text();need(List.of("mid","min","max","dense").contains(way));long n=size(m),at=0,all=0,i=0;List<long[]> v=new ArrayList<>();
      for(var e:m.entrySet()){long k=e.getValue(),s=switch(way){case "mid"->2*at+k+1;case "min"->at+1;case "max"->at+k;default->i+1;};i++;at+=k;all+=k*s;v.add(new long[]{e.getKey(),n*s});}
      for(long[] x:v)x[1]-=all;return v;
    });
    op("fixed",2,p->{Joined c=new Joined(p.at(0));return linked(c.c,new Middle(c.x),new Middle(c.y),part(p.at(1)));});
  }
  static void reached(){
    op("extremes",3,p->{TreeMap<Long,Long> x=tally(p.at(0)),y=tally(p.at(1));long k=part(p.at(2));need(size(x)==size(y));Middle u=new Middle(x),v=new Middle(y);var low=linked(pairs(x,y,false),u,v,k);var high=linked(pairs(x,y,true),u,v,k);return low==null?null:obj("low",low,"high",high,"open",(int)low.get(1)<=0&&(int)high.get(1)>=0);});
    op("witness",4,p->{Joined c=new Joined(p.at(0));need(c.x.equals(tally(p.at(1)))&&c.y.equals(tally(p.at(2))));return linked(c.c,new Middle(c.x),new Middle(c.y),part(p.at(3)));});
  }

  static long[] score(V v){return row(v,4,1,1000);}
  static boolean fits(long n,long m,long t,long b,long[] r){
    if(!(t>0&&t<=m&&m<n&&b>=0&&b<=n-m))return false;long x=m+t+b,y=2*n-x,v=n-m-b;if(!(rounded(t,t+b,r[0])&&rounded(t,m,r[1])&&rounded(2*t,x,r[2])))return false;
    BigInteger top=big(4000).multiply(times(m,t,y).add(times(n-m,v,x))),all=times(n,x,y);return between(all.multiply(big(2*r[3]-1)),top,all.multiply(big(2*r[3]+1)));
  }
  record Hit(long t,long lo,long hi,long k){}
  static List<Hit> found(long n,long m,long[] r){
    List<Hit> out=new ArrayList<>();
    for(long t=Math.max(1,(2*r[1]-1)*m/2000);t<=m&&2000*t<=(2*r[1]+1)*m;t++){
      long lo=-1,hi=0,k=0;for(long b=Math.max(0,2000*t/(2*r[0]+1)-t);b<=n-m&&(2*r[0]-1)*(t+b)<=2000*t;b++)if(fits(n,m,t,b,r)){if(k++==0)lo=b;hi=b;}
      if(k>0)out.add(new Hit(t,lo,hi,k));
    }
    return out;
  }
  static final Comparator<long[]> QUOTIENT=(a,b)->Long.compare(a[0]*b[1],b[0]*a[1]);
  static Object points(V p){
    long n=in(p.at(0),2,600000),m=in(p.at(1),1,n-1);need(p.at(2).len()>=2&&p.at(2).len()<=6);long[][] r=p.at(2).list().stream().map(Rules::score).toArray(long[][]::new);List<List<Hit>> z=Arrays.stream(r).map(x->found(n,m,x)).toList();
    if(z.stream().anyMatch(List::isEmpty))return null;List<Hit> last=z.get(z.size()-1);var others=z.subList(0,z.size()-1);need(others.stream().allMatch(g->last.get(0).t>g.get(g.size()-1).t));
    long[] low=last.stream().map(h->others.stream().map(g->g.stream().map(o->new long[]{h.lo-o.hi,h.t-o.t}).min(QUOTIENT).get()).max(QUOTIENT).get()).min(QUOTIENT).get();
    long[] high=last.stream().map(h->others.stream().map(g->g.stream().map(o->new long[]{h.hi-o.lo,h.t-o.t}).max(QUOTIENT).get()).max(QUOTIENT).get()).max(QUOTIENT).get();
    return arr(frac(low[0],low[1]),frac(high[0],high[1]),z.stream().map(g->g.stream().mapToLong(Hit::k).sum()).toList());
  }
  static void sentences(){
    op("matches",5,p->{long[] x=new long[3];for(int i=0;i<3;i++)x[i]=in(p.at(i+1),-1000000,1000000);return fits(in(p.at(0),2,600000),x[0],x[1],x[2],score(p.at(4)));});
    op("band",3,p->{long n=in(p.at(0),2,600000);return found(n,in(p.at(1),1,n-1),score(p.at(2))).stream().map(h->arr(h.t,h.lo,h.hi,h.k)).toList();});
    op("points",3,Rules::points);
    op("gaps",2,p->{long[][] c=table(p.at(0),2,10,2,0,1000000);p.at(1).arity(2);long u=in(p.at(1).at(0),0,10000),v=in(p.at(1).at(1),1,10000);long[] cost=Arrays.stream(c).mapToLong(x->v*x[1]-u*x[0]).toArray();return Arrays.stream(cost,0,c.length-1).mapToObj(x->frac(x-cost[c.length-1],v)).toList();});
  }
  // n voters for each of the models with c yes each, of which k are needed.
  record Ballot(long n,long[] c,int k){
    static Ballot of(long n,V c,V k){need(n>=1&&n<=1000000);long[] x=list(c,1,8,0,n);return new Ballot(n,x,(int)in(k,1,x.length));}
    long[] reach(){
      long[] d=c.clone();Arrays.sort(d);int q=d.length;long low=0,high=n,s=0,all=sum(d);
      for(int i=1;i<=q;i++){s+=d[q-i];if(i>=k)low=Math.max(low,-Math.floorDiv((k-1)*n-s,i-k+1));}
      for(int j=0;j<k;j++){high=Math.min(high,all/(k-j));all-=d[q-1-j];}
      return new long[]{low,high};
    }
  }
  // Every model takes the seats after those of the model before it, in a circle.
  static void around(long size,LongStream votes,Map<String,Long> out){
    if(size==0)return;long at=0;TreeSet<Long> cuts=new TreeSet<>(List.of(0L,size));List<long[]> arcs=new ArrayList<>();for(long v:votes.toArray()){arcs.add(new long[]{at,v});at=(at+v)%size;cuts.add(at);}
    for(Long a=0L,b;(b=cuts.higher(a))!=null;a=b){long seat=a;out.merge(arcs.stream().map(c->Math.floorMod(seat-c[0],size)<c[1]?"1":"0").collect(Collectors.joining()),b-a,Long::sum);}
  }
  static List<Object> loss(long m,long t,long f){return arr(t,f,frac(m-t+2*f,2));}
  // Counts by the number that a word of j digits stands for.
  static long[] votes(int j,V t){long[] v=new long[1<<j];t.map().forEach((k,x)->{need(k.length()==j&&k.chars().allMatch(c->c=='0'||c=='1'));v[Integer.parseInt(k,2)]=whole(x);});return v;}
  static long[] byVotes(int j,long[] v){long[] h=new long[j+1];for(int i=0;i<v.length;i++)h[Integer.bitCount(i)]+=v[i];return h;}
  static long won(int j,long[] v,int k){return Arrays.stream(byVotes(j,v),k,j+1).sum();}
  static void counts(){
    op("bounds",3,p->Ballot.of(in(p.at(0),1,1000000),p.at(1),p.at(2)).reach());
    op("realize",4,p->{Ballot b=Ballot.of(in(p.at(0),1,1000000),p.at(1),p.at(2));long y=whole(p.at(3));long[] r=b.reach();need(y>=r[0]&&y<=r[1]);Map<String,Long> out=new TreeMap<>();around(y,LongStream.of(b.c).map(x->Math.min(x,y)),out);around(b.n-y,LongStream.of(b.c).map(x->Math.max(0,x-y)),out);return out;});
    op("losses",5,p->{long n=in(p.at(0),1,1000000),m=in(p.at(1),1,1000000);Ballot a=Ballot.of(m,p.at(2),p.at(4)),b=Ballot.of(n-m,p.at(3),p.at(4));need(a.c.length==b.c.length);long[] t=a.reach(),f=b.reach();return arr(loss(m,t[1],f[0]),loss(m,t[0],f[1]));});
    op("switch",4,p->{int j=(int)in(p.at(0),1,6),k=(int)in(p.at(3),1,j);return frac(2*byVotes(j,votes(j,p.at(2)))[k-1]-byVotes(j,votes(j,p.at(1)))[k-1],2);});
  }
  static void joint(){
    op("project",3,p->{
      int j=(int)in(p.at(0),1,6);long[] v=votes(j,p.at(1)),at=list(p.at(2),0,6,0,j-1);need(LongStream.of(at).distinct().count()==at.length);long[] out=new long[1<<at.length];
      for(int i=0;i<v.length;i++){int w=0;for(long a:at)w=2*w+(i>>(j-1-a)&1);out[w]+=v[i];}
      Map<String,Object> named=new LinkedHashMap<>();for(int w=0;w<out.length;w++)named.put(Integer.toBinaryString(w|1<<at.length).substring(1),out[w]);return named;
    });
    op("inspect",2,p->{
      int j=(int)in(p.at(0),1,6);long[] v=votes(j,p.at(1)),h=byVotes(j,v),s=new long[j+1],low={Long.MAX_VALUE,Long.MAX_VALUE};for(int r=0;r<=j;r++){long c=1;for(int i=0;i<=r;i++){s[i]+=c*h[r];c=c*(r-i)/(i+1);}}
      for(int i=0;i<v.length;i++){int o=(j-Integer.bitCount(i))%2;low[o]=Math.min(low[o],v[i]);}return obj("hist",h,"S",s,"u_range",new long[]{s[j]-low[0],s[j]+low[1]});
    });
    // Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
    op("proper",3,p->{int j=(int)in(p.at(0),1,6),last=(1<<j)-1;long[] a=votes(j,p.at(1)),b=votes(j,p.at(2));long u=b[last]-a[last];return arr(IntStream.rangeClosed(0,last).allMatch(i->b[i]-a[i]==((j-Integer.bitCount(i))%2==0?u:-u)),u);});
    op("decision",6,p->{int j=(int)in(p.at(0),1,6),k=(int)in(p.at(3),1,j);long[] a=votes(j,p.at(1)),b=votes(j,p.at(2));long t=whole(p.at(4)),f=whole(p.at(5));need(t<=sum(a)&&f<=sum(b));return frac(t-won(j,a,k)+2*(won(j,b,k)-f),2);});
  }

  // The writer of the kit knows lists. Arrays become lists here.
  static Object plain(Object x){
    if(x instanceof long[] v)return LongStream.of(v).boxed().toList();if(x instanceof double[] v)return DoubleStream.of(v).boxed().toList();
    if(x instanceof Map<?,?> m){Map<Object,Object> out=new LinkedHashMap<>();m.forEach((k,v)->out.put(k,plain(v)));return out;}
    if(x instanceof List<?> l){List<Object> out=new ArrayList<>();for(Object v:l)out.add(plain(v));return out;}return x;
  }
  static void level(String id,Runnable... parts){Map<String,Function<V,Object>> mine=group=new HashMap<>();for(Runnable r:parts)r.run();on(id,x->{x.arity(2);var h=mine.get(x.at(0).str());need(h!=null);return plain(h.apply(x.at(1)));});}
  static void only(String id,Runnable r,String... names){level(id,()->{r.run();group.keySet().retainAll(List.of(names));});}
  public static void main(String[] args)throws Exception{
    level("FC-Q",Rules::sizes);level("FC-P",Rules::pooled);level("FC-W",Rules::worlds);only("CR-U",Rules::requests,"contrast","shares");only("CR-S",Rules::requests,"floor","turning");only("CR-M",Rules::requests,"move","least");
    only("PV-B",Rules::prestige,"without");only("PV-C",Rules::prestige,"compare","splits");only("EC-U",Rules::editors,"units");only("EC-C",Rules::editors,"kept");only("EC-M",Rules::editors,"fewest","most","features","roster","rotate","arrange");
    only("AM-N",Rules::reviews,"sample");only("AM-R",Rules::reviews,"higher");only("AM-K",Rules::reviews,"kappa","filled","grades");level("R-F",Rules::ranks);level("R-P",Rules::reached);level("V-L",Rules::sentences);level("V-K",Rules::counts);level("V-J",Rules::joint);
    serve();
  }
}
