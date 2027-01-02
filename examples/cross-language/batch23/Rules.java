// Three comparison programs as functions of their inputs. A request is [operation, parameters].
import java.util.*;
import java.util.function.*;

class Rules extends A {
  static final long TOP=(1L<<53)-1;
  static final List<String> ROLES=List.of("unknown","coordinator","representative","itinerant","gatekeeper","liaison");
  static String group(V v){return v.isNull()?null:v.str();}
  static int role(String a,String b,String c){
    if(a==null||b==null||c==null)return 0;
    if(a.equals(b))return b.equals(c)?1:2;
    return a.equals(c)?3:b.equals(c)?4:5;
  }
  static Object tally(V p){
    List<V> x=p.at(0).list();need(x.size()<=8);
    List<String> g=new ArrayList<>();for(V v:x){String s=group(v);need(!g.contains(s));g.add(s);}
    long[] n=new long[6];for(String a:g)for(String b:g)for(String c:g)n[role(a,b,c)]++;
    Map<String,Object> out=obj();for(int i=0;i<6;i++)out.put(ROLES.get(i),n[i]);
    return out;
  }
  static Object pairs(V p){
    long n=0,area=0,job=0,both=0;
    for(V r:rows(p.at(0),2)){
      String[][] s=new String[2][2];
      for(int i=0;i<2;i++){V q=r.at(i).arity(2);for(int j=0;j<2;j++)s[i][j]=q.at(j).str();}
      boolean near=s[0][0].equals(s[1][0]),apart=!s[0][1].equals(s[1][1]);
      n++;if(near)area++;if(apart)job++;if(near&&apart)both++;
    }
    return obj("same_area",V.ratio(area,n),"different_job",V.ratio(job,n),"both",V.ratio(both,n));
  }
  static Object matrix(V p){
    int n=p.at(0).len();need(n>=1&&n<=30);int who=(int)p.at(1).count(n-1),in=0,out=0,i=0;
    for(V r:rows(p.at(0),n)){
      for(int j=0;j<n;j++)if(r.at(j).count(1)==1){need(i!=j);if(j==who)in++;if(i==who)out++;}
      i++;
    }
    return obj("in",in,"out",out);
  }
  static Object choices(V p){
    List<String> who=names(p.at(0));boolean[][] g=graph(who,rows(p.at(1),2),true);int k=at(who,p.at(2)),in=0,out=0;
    for(int i=0;i<who.size();i++){if(g[i][k])in++;if(g[k][i])out++;}
    return obj("in",in,"out",out);
  }
  static Object claims(V p){
    Map<String,long[]> by=new TreeMap<>(TEXT);Set<List<String>> seen=new HashSet<>();
    for(V r:rows(p.at(0),3)){
      need(seen.add(List.of(r.at(0).str(),r.at(1).str())));
      long n=r.at(2).count(TOP);long[] e=by.computeIfAbsent(r.at(1).str(),k->new long[]{n,n});
      e[0]=Math.min(e[0],n);e[1]=Math.max(e[1],n);
    }
    List<Object> out=arr();by.forEach((k,e)->{if(e[1]>e[0])out.add(arr(k,e[1]-e[0]));});
    return out;
  }
  // The person whose friends are counted belongs to the group but not to the friends.
  static Map<String,Object> scene(V v,int from,Map<String,Object> out){
    long m=v.at(from).count(TOP),h=v.at(from+1).count(TOP),f=v.at(from+2).count(TOP),g=v.at(from+3).count(TOP);
    need(g<=h&&g<=f&&f-g<=m-h-1);
    Double p=V.ratio(g,f);double e=(double)h/m;
    out.put("p",p);out.put("e",e);out.put("twice_p",p==null?null:Double.valueOf(2*p));out.put("bias",p==null||h==0?null:Double.valueOf(1-p/e));
    return out;
  }
  static Object table(V p){
    List<V> r=new ArrayList<>(keyed(p.at(0),5));r.sort((a,b)->TEXT.compare(a.at(0).str(),b.at(0).str()));
    List<Object> out=arr();for(V v:r)out.add(scene(v,1,obj("scenario",v.at(0).str())));
    return out;
  }
  // y[u][a] is attendance on the second day for the invitation u and attendance a on the first.
  static Object world(double[][] y){
    double no=(y[0][0]+y[1][0])/2,yes=(y[0][1]+y[1][1])/2;
    return obj("observed_AB",arr(arr(0,y[0][0]),arr(1,y[1][1])),"B_rate_if_A_0",no,"B_rate_if_A_1",yes,"difference",yes-no);
  }
  static Object rates(V p){
    double[][] y=new double[2][2];V t=p.at(0).arity(2);
    for(int u=0;u<2;u++){V r=t.at(u).arity(2);for(int a=0;a<2;a++)y[u][a]=share(r.at(a));}
    return world(y);
  }
  static Object story(V p){
    String s=p.at(0).str();need(s.equals("common_cause")||s.equals("influence"));boolean cause=s.equals("common_cause");
    double[][] y=new double[2][2];for(int u=0;u<2;u++)for(int a=0;a<2;a++)y[u][a]=cause?u:a;
    return world(y);
  }
  static final Map<String,Function<V,Object>> OPS=new HashMap<>();
  static void op(String id,String name,int n,Function<V,Object> f){OPS.put(id+" "+name,p->f.apply(p.arity(n)));}
  public static void main(String[] args)throws Exception{
    op("compare","role",1,p->{V t=p.at(0).arity(3);return ROLES.get(role(group(t.at(0)),group(t.at(1)),group(t.at(2))));});
    op("compare","tally",1,Rules::tally);op("compare","pairs",1,Rules::pairs);op("compare","matrix",2,Rules::matrix);op("compare","choices",3,Rules::choices);op("compare","claims",1,Rules::claims);
    op("exposure","measures",4,p->scene(p,0,obj()));op("exposure","table",1,Rules::table);
    op("twins","story",1,Rules::story);op("twins","world",1,Rules::rates);
    for(String id:List.of("compare","exposure","twins"))on(id,x->{Function<V,Object> f=OPS.get(id+" "+x.arity(2).at(0).str());need(f!=null);return f.apply(x.at(1));});
    serve();
  }
}
