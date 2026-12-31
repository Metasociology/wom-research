import java.util.*;
import java.util.function.*;
import java.util.stream.*;

class Rules {
  static final int M=1000000;
  static void need(boolean ok){V.need(ok);}
  static Object obj(Object... kv){return V.obj(kv);}
  static List<V> rows(V x,int width){for(V r:x.list())r.arity(width);return x.list();}
  static List<V> sample(V x,int width){List<V> r=rows(x,width);need(r.size()>=1&&r.size()<=1000);return r;}
  static LinkedHashSet<String> names(V x){LinkedHashSet<String> s=new LinkedHashSet<>();for(V v:x.list())need(s.add(v.str()));return s;}
  static LinkedHashMap<String,V> index(List<V> rows){LinkedHashMap<String,V> m=new LinkedHashMap<>();for(V r:rows)need(m.put(r.at(0).str(),r)==null);return m;}
  static class Mean{double sum;long n;void add(double v){sum+=v;n++;}Double get(){return V.ratio(sum,n);}
    static Double gap(Mean a,Mean b){return a.n==0||b.n==0?null:a.get()-b.get();}}

  static Object moves(V x){
    x.arity(4);Set<String> city=names(x.at(0));String z=x.at(1).str();boolean wide=x.at(3).flag();need(city.contains(z));
    long in=0,out=0;
    for(V r:rows(x.at(2),4)){
      String a=r.at(0).str(),b=r.at(1).str();boolean head=r.at(2).flag();long n=r.at(3).count();
      if(!head||a.equals(b)||!wide&&!(city.contains(a)&&city.contains(b)))continue;
      if(b.equals(z))in+=n;
      if(a.equals(z))out+=n;
      need(Math.max(in,out)<=V.MAX);
    }
    return obj("inbound",in,"outbound",out,"net",in-out);
  }
  static Object nonmembers(V x){
    x.arity(3);long n=x.at(0).count(M),m=x.at(1).count(M),h=x.at(2).count(M);
    need(n>0&&m<=n&&h<=n);long rest=n-m;
    return V.arr(V.ratio(Math.max(0,h-m),rest),V.ratio(Math.min(rest,h),rest));
  }
  static Set<List<String>> arcs(V x,boolean directed){
    Set<List<String>> s=new HashSet<>();
    for(V r:rows(x,2)){String a=r.at(0).str(),b=r.at(1).str();need(!a.equals(b));s.add(directed||a.compareTo(b)<0?List.of(a,b):List.of(b,a));}
    return s;
  }
  static Object closure(V x){
    x.arity(2);var p=arcs(x.at(0),false);
    if(x.at(1).isNull())return obj("eligible",p.size(),"closed",null);
    var q=arcs(x.at(1),false);return obj("eligible",p.size(),"closed",p.stream().filter(q::contains).count());
  }
  static Object support(V x){
    x.arity(1);long s=0,p=0,j=0;
    for(V r:rows(x.at(0),4)){int strong=r.at(0).bit()+r.at(1).bit()+(r.at(2).count(9)>=3?1:0)>=2?1:0,h=r.at(3).bit();s+=strong;p+=h;j+=strong*h;}
    return obj("strong",s,"providers",p,"joint",j,"helpGivenStrong",V.ratio(j,s),"strongGivenHelp",V.ratio(j,p));
  }
  static Object loan(V x){
    x.arity(2);boolean got=x.at(1).bit()==1,can=false;long w=0;index(rows(x.at(0),3));
    for(V r:x.at(0).list()){int a=r.at(1).bit(),b=r.at(2).bit();w+=a;can|=a*b==1;}
    return obj("willing",w,"feasible",can,"received",got,"unlisted",got&&!can);
  }
  static Object resources(V x){
    x.arity(2);var m=index(rows(x.at(0),2));Long top=null;
    for(V r:m.values()){long s=r.at(1).count(100);top=top==null?s:Math.max(top,s);}
    V u=x.at(1);need(u.isNull()||m.containsKey(u.str()));
    return obj("reachable",top,"mobilized",u.isNull()?null:(Object)m.get(u.str()).at(1).count(100));
  }
  static Object attainment(V x){
    x.arity(1);Map<String,Mean> g=Map.of("formal",new Mean(),"low",new Mean(),"high",new Mean());Mean both=new Mean();
    for(V r:rows(x.at(0),2)){Mean m=g.get(r.at(0).str());need(m!=null);long s=r.at(1).count(100);m.add(s);if(m!=g.get("formal"))both.add(s);}
    return obj("between",Mean.gap(both,g.get("formal")),"within",Mean.gap(g.get("high"),g.get("low")));
  }
  static Object dimensions(V x){
    x.arity(1);long a=0,b=0,j=0;for(V r:rows(x.at(0),2)){int u=r.at(0).bit(),v=r.at(1).bit();a+=u;b+=v;j+=u*v;}
    return obj("n",x.at(0).len(),"local",a,"across",b,"joint",j);
  }
  static Object change(V x){
    x.arity(2);List<Object> reports=new ArrayList<>();List<Map<String,V>> w=new ArrayList<>();
    for(V v:x.list()){long s=0;need(v.len()<=5);for(V r:rows(v,3)){r.at(1).bit();s+=r.at(2).bit();}w.add(index(v.list()));reports.add(s);}
    long gone=0,moved=0,told=0,kept=0;
    for(var e:w.get(0).entrySet()){V p=e.getValue(),q=w.get(1).get(e.getKey());if(q==null){gone++;continue;}kept++;
      if(p.at(1).bit()!=q.at(1).bit())moved++;else if(p.at(2).bit()!=q.at(2).bit())told++;}
    return obj("reports",reports,"exits",gone,"entries",w.get(1).size()-kept,"behavior",moved,"reportsOnly",told);
  }
  static final Set<String> EVENTS=Set.of("A>B","B>A","close","time","promise","withdraw","end");
  static Object exchange(V x){
    x.arity(1);List<String> seen=new ArrayList<>();int due=0;
    for(V v:x.at(0).list()){String e=v.str();need(EVENTS.contains(e)&&!seen.contains("end"));
      due+=e.equals("promise")?1:e.equals("withdraw")?-1:0;need(due>=0);seen.add(e);}
    return obj("phases",seen,"reciprocal",seen.containsAll(List.of("A>B","B>A")),"intensive",seen.containsAll(List.of("close","time")),"endpoint",seen.contains("end")?"observed":"censored");
  }
  static Object perception(V x){
    x.arity(3);String ego=x.at(0).str();var r=arcs(x.at(1),true);var s=arcs(x.at(2),true);
    return obj("outgoing",r.stream().filter(e->e.get(0).equals(ego)).count(),"incoming",r.stream().filter(e->e.get(1).equals(ego)).count(),
      "added",s.stream().filter(e->!r.contains(e)).count(),"omitted",r.stream().filter(e->!s.contains(e)).count());
  }
  static Object composition(V x){
    x.arity(2);String ego=x.at(0).str();List<String> a=new ArrayList<>();for(V v:x.at(1).list())a.add(v.str());int n=a.size();need(n<=5);
    long d=a.stream().filter(s->!s.equals(ego)).count(),t=0;for(int i=0;i<n;i++)for(int j=0;j<i;j++)if(!a.get(i).equals(a.get(j)))t++;
    return obj("egoDifference",V.ratio(d,n),"pairDifference",V.ratio(t,n*(n-1)/2));
  }
  static Object opportunities(V x){
    x.arity(4);Set<String> all=names(x.at(0)),a=names(x.at(1)),b=names(x.at(2)),c=names(x.at(3));need(all.containsAll(a)&&all.containsAll(b)&&all.containsAll(c));
    var closed=all.stream().filter(t->!a.contains(t)&&b.contains(t)).toList();
    return obj("openBefore",all.size()-a.size(),"openAfter",all.size()-b.size(),"closed",closed.size(),"introducedAndClosed",closed.stream().filter(c::contains).count());
  }
  static Object quadratic(V x){
    x.arity(5);double b=x.at(0).real(),c=x.at(1).real(),lo=x.at(2).real(),hi=x.at(3).real();long lag=x.at(4).count();
    need(0<=lo&&lo<hi&&c<=0);if(lag!=1)return null;double l=b+2*c*lo,r=b+2*c*hi;
    return l>0?r<0?"interior peak":"increasing":r<0?"decreasing":"flat";
  }
  static Object billing(V x){
    x.arity(6);String z=x.at(0).str();List<String> now=new ArrayList<>(names(x.at(2)));long p=x.at(3).count(),w=x.at(4).count();boolean d=x.at(5).flag();
    need(now.contains(z)&&p<now.size());long in=0;
    for(V r:rows(x.at(1),2)){long y=r.at(0).count();List<String> cast=new ArrayList<>(names(r.at(1)));if(y>=1&&y<=5&&cast.contains(z))in+=cast.size()-1-cast.indexOf(z);}
    boolean ok=now.indexOf(z)<10;
    return obj("incoming",in,"eligible",ok,"teamLogOdds",ok?(Object)((163*p+359*w+(d?1224:0))/1000.0):null);
  }
  static Object retention(V x){
    x.arity(2);long sum=0;boolean miss=false;index(rows(x.at(0),2));
    for(V r:x.at(0).list()){V s=r.at(1);if(s.isNull())miss=true;else{long k=s.count(4);need(k>=1);sum+=k;}}
    int n=x.at(1).len(),stop=n;for(int i=n-1;i>=0;i--)if(!x.at(1).at(i).flag())stop=i;
    return obj("n",x.at(0).len(),"score",miss?null:(Object)sum,"relativeHazard",miss?null:(Object)Math.exp(-0.103*sum),"time",Math.min(stop+1,n),"event",stop<n);
  }
  static List<Integer> top(V x,long k){
    int n=x.len();int[] deg=new int[n];
    for(int i=0;i<n;i++){Set<Integer> s=new HashSet<>();need(x.at(i).len()<=5);for(V v:x.at(i).list()){int j=(int)v.count(n-1);need(j!=i&&s.add(j));deg[j]++;}}
    return IntStream.range(0,n).filter(j->deg[j]>0&&Arrays.stream(deg).filter(d->d>deg[j]).distinct().count()<k).boxed().toList();
  }
  static Object nominations(V x){
    x.arity(3);long k=x.at(2).count();need(k>0&&x.at(0).len()==x.at(1).len());var p=top(x.at(0),k);var q=top(x.at(1),k);
    return obj("study",p,"friendship",q,"overlap",p.stream().filter(q::contains).toList());
  }
  static Object destinations(V x){
    x.arity(2);int n=x.at(0).len();long cut=x.at(1).count();need(cut>0);long[][] m=new long[n][n];
    for(int i=0;i<n;i++){x.at(0).at(i).arity(n);for(int j=0;j<n;j++)m[i][j]=x.at(0).at(i).at(j).count();need(m[i][i]==0);}
    List<Object> out=new ArrayList<>();
    for(int j=0;j<n;j++){long s=0,o=0,p=0;
      for(int i=0;i<n;i++){s+=m[i][j];need(s<=V.MAX);if(m[i][j]<cut)continue;o++;for(int h=0;h<n;h++)if(h!=j&&m[h][i]>=cut)p++;}
      out.add(obj("students",s,"origins",o,"paths",p));}
    return out;
  }
  static Object efficacy(V x){
    x.arity(3);long n=x.at(1).count(M),k=x.at(2).count(M);need(k<=n);Mean a=new Mean(),b=new Mean();
    for(V r:sample(x.at(0),2)){a.add(r.at(0).bit());b.add(r.at(1).bit());}
    return V.arr(a.get(),b.get(),V.ratio(k,n));
  }
  static double within(V v){double d=v.real();need(Math.abs(d)<=10);return d;}
  static Object groups(V x){
    x.arity(3);long cut=x.at(1).count(M);x.at(2).arity(2);double u=within(x.at(2).at(0)),v=within(x.at(2).at(1));long[] w=new long[3];
    for(V r:sample(x.at(0),3)){long n=r.at(0).count(M),k=r.at(2).count(M);String g=r.at(1).str();need(k>0&&g.matches("[SD]{3}"));w[n<cut?2:g.equals("SSS")?0:g.equals("DDD")?1:2]+=k;}
    double t=w[0]+w[1]+w[2];
    return V.arr(V.arr(w[0]/t,w[1]/t,w[2]/t),V.arr(-0.151*u,-0.053*v));
  }
  static Object cessation(V x){
    x.arity(4);String g=x.at(0).str();x.at(1).arity(2);long[] env={x.at(1).at(0).count(M),x.at(1).at(1).count(M)};long k=x.at(2).count(M),n=x.at(3).count(M);
    need((g.equals("shared")||g.equals("influence"))&&env[0]+env[1]>0&&n>0&&k<=n);
    long[] obs=new long[4],forced=new long[2];long t=0;
    for(int u=0;u<2;u++)for(int e=0;e<2;e++){long w=env[u]*(e==0?n-k:k);t+=w;obs[2*u+(u^e)]+=w;for(int a=0;a<2;a++)forced[a]+=w*((g.equals("shared")?u:a)^e);}
    return V.arr(V.arr(obs[0],obs[1],obs[2],obs[3]),V.arr(V.ratio(forced[0],t),V.ratio(forced[1],t)));
  }
  static Object ageing(V x){
    x.arity(2);long cut=x.at(1).count(M);need(cut>=45);Mean[] m=Stream.generate(Mean::new).limit(5).toArray(Mean[]::new);
    for(V r:sample(x.at(0),8)){
      long[] v=r.list().stream().mapToLong(c->c.count(M)).toArray();need(45<=v[0]&&v[0]<=v[1]&&v[6]>=1&&v[6]<=4&&v[7]>=1&&v[7]<=4);
      if(v[1]>=cut)m[1].add(v[3]);
      if(v[0]<cut)continue;
      long d=v[3]-v[2];m[0].add(v[2]);m[2].add(d);if(v[5]<v[4])m[3].add(d);if(v[7]>v[6])m[4].add(d);
    }
    return V.arr(Mean.gap(m[1],m[0]),m[2].get(),m[3].get(),m[4].get());
  }
  static Object roles(V x){
    x.arity(3);long d=x.at(1).count(9);int wave=x.at(2).bit();Set<String> s=new HashSet<>();
    for(V r:sample(x.at(0),2)){String g=r.at(0).str();need(g.equals("child")||g.equals("club"));if(r.at(1).count(2)>=(g.equals("child")?2:1))s.add(g);}
    d+=s.size();return V.arr(d,d<11?(Object)(6+2*wave-2*d):null);
  }
  static Object community(V x){
    x.arity(1);Mean trust=new Mean(),poor=new Mean();Mean[] g={new Mean(),new Mean()};
    for(V r:sample(x.at(0),3)){
      r.at(0).arity(5);Mean m=new Mean();for(V v:r.at(0).list())if(!v.isNull()){long k=v.count(4);need(k>=1);m.add(k);}
      int s=r.at(1).bit(),y=r.at(2).bit();if(m.n>=3){trust.add(m.get());poor.add(y);g[s].add(y);}
    }
    return V.arr(trust.get(),poor.get(),g[0].n*g[1].n==0?null:(Object)((g[0].get()+g[1].get())/2));
  }
  public static void main(String[] a)throws Exception{
    Map<String,Function<V,Object>> t=new HashMap<>();
    t.put("C07",Rules::moves);t.put("C09",Rules::nonmembers);t.put("F06",Rules::closure);t.put("R05",Rules::support);t.put("F10",Rules::loan);t.put("F11",Rules::resources);
    t.put("F12",Rules::attainment);t.put("F17",Rules::dimensions);t.put("R13",Rules::change);t.put("R07",Rules::exchange);t.put("R22",Rules::perception);t.put("R03",Rules::composition);
    t.put("F15",Rules::opportunities);t.put("C01",Rules::quadratic);t.put("C02",Rules::billing);t.put("C04",Rules::retention);t.put("C05",Rules::nominations);t.put("C06",Rules::destinations);
    t.put("C23",Rules::efficacy);t.put("C10",Rules::groups);t.put("C12",Rules::cessation);t.put("C16",Rules::ageing);t.put("C15",Rules::roles);t.put("C11",Rules::community);
    V.serve((id,x)->t.get(id.substring(2)).apply(x));
  }
}
