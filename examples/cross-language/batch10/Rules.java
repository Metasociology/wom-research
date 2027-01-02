import java.util.*;

class Rules extends A {
  static Object network(V x){
    x.arity(1);Set<List<String>> seen=new HashSet<>();List<Set<String>> roles=List.of(new HashSet<>(),new HashSet<>());long[] size=new long[2];
    for(V r:rows(x.at(0),4)){String role=r.at(0).str(),k=r.at(1).str();need(k.equals("tie")||k.equals("club"));need(seen.add(List.of(role,r.at(2).str())));
      Double n=r.at(3).isNull()?null:number(r.at(3),0,366);boolean often=n!=null&&n>=(k.equals("tie")?24:12);
      if(often){size[0]++;roles.get(0).add(role);}if(often||n==null){size[1]++;roles.get(1).add(role);}}
    return obj("size",arr(size[0],size[1]),"diversity",arr(roles.get(0).size(),roles.get(1).size()));
  }
  static Object added(V x){
    Sum[] s={new Sum(),new Sum(),new Sum()};int[] n=new int[3];int other=0;
    for(V r:keyed(x.arity(1).at(0),7)){long d0=whole(r.at(1)),d1=whole(r.at(2)),s0=whole(r.at(3)),s1=whole(r.at(4));double y0=number(r.at(5)),y1=number(r.at(6));need(d0<=s0&&d1<=s1);
      int k=d1>d0?0:d1<d0||s1<s0?-1:s1>s0?1:2;if(k<0)other++;else{s[k].add(y1);s[k].add(-y0);n[k]++;}}
    Double[] m=new Double[3];for(int k=0;k<3;k++)m[k]=V.ratio(s[k].get(),n[k]);
    return obj("newRole",minus(m[0],m[2]),"sameRoles",minus(m[1],m[2]),"other",other);
  }
  static Object trajectory(V x){
    double d=number(x.arity(2).at(0),0,8),b=509+61*number(x.at(1),0,6);
    return obj("turn",b/152,"againstNone",d*(b-76*d)/1000,"yearly",(61*d-491)/1000);
  }
  // Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
  static double[] about(double[] d){Mean m=new Mean();for(double v:d)m.add(v);double[] o=new double[d.length];for(int i=0;i<o.length;i++)o[i]=d[i]-m.get();return o;}
  static double most(double... d){double t=0;for(double v:d)t=Math.max(t,Math.abs(v));return t;}
  static double[] scale(double[] d,double by){double[] o=new double[d.length];for(int i=0;i<o.length;i++)o[i]=d[i]/by;return o;}
  static double dot(double[] a,double[] b){Sum s=new Sum();for(int i=0;i<a.length;i++)s.add(a[i]*b[i]);return s.get();}
  static Double correlation(double[] x,double[] y){
    double p=most(x),q=most(y);if(p==0||q==0)return null;double[] u=about(scale(x,p)),v=about(scale(y,q));return dot(u,v)/(Math.sqrt(dot(u,u))*Math.sqrt(dot(v,v)));
  }
  static Object items(V x){
    List<V> r=rows(x.arity(1).at(0),2);int n=r.size();double[] a=new double[n],b=new double[n],t=new double[n];boolean same=true;double[][] v=new double[n][];
    for(int i=0;i<n;i++){v[i]=new double[]{number(r.get(i).at(0)),number(r.get(i).at(1))};a[i]=v[i][0]-v[0][0];b[i]=v[i][1]-v[0][1];t[i]=a[i]+b[i];same&=exact(v[i][0],1,v[i][1],1,v[0][0],-1,v[0][1],-1)==0;}
    return obj("included",same?null:correlation(a,t),"excluded",correlation(a,b));
  }
  static Object apart(V x){
    TreeMap<String,Sum[]> m=new TreeMap<>(TEXT);Map<String,int[]> c=new HashMap<>();
    for(V r:keyed(x.arity(1).at(0),8)){String g=r.at(1).str();double[] v=new double[6];for(int i=0;i<6;i++)v[i]=number(r.at(i+2));
      Sum[] s=m.computeIfAbsent(g,k->new Sum[]{new Sum(),new Sum(),new Sum()});int[] n=c.computeIfAbsent(g,k->new int[2]);
      for(int k=0;k<3;k++){s[k].add(v[2*k+1]);s[k].add(-v[2*k]);}n[0]++;if(v[1]<v[0]&&v[3]<v[2])n[1]++;}
    List<Object> out=new ArrayList<>();m.forEach((g,s)->{double n=c.get(g)[0];out.add(arr(g,s[0].get()/n,s[1].get()/n,s[2].get()/n,c.get(g)[1]/n));});return out;
  }
  static Double slope(Collection<List<double[]>> groups){
    List<double[]> xs=new ArrayList<>(),ys=new ArrayList<>();double p=0,q=0;
    for(List<double[]> g:groups){double[] a=new double[g.size()],b=new double[g.size()];for(int i=0;i<a.length;i++){a[i]=g.get(i)[0]-g.get(0)[0];b[i]=g.get(i)[1]-g.get(0)[1];}xs.add(a);ys.add(b);p=Math.max(p,most(a));q=Math.max(q,most(b));}
    if(p==0)return null;if(q==0)return 0.0;Sum xy=new Sum(),xx=new Sum();
    for(int k=0;k<xs.size();k++){double[] u=about(scale(xs.get(k),p));xy.add(dot(u,scale(ys.get(k),q)));xx.add(dot(u,u));}
    return xy.get()/xx.get()*(q/p);
  }
  static Object fixed(V x){
    Map<String,List<double[]>> by=new LinkedHashMap<>();List<double[]> all=new ArrayList<>();
    for(V r:rows(x.arity(1).at(0),3)){double[] v={number(r.at(1)),number(r.at(2))};by.computeIfAbsent(r.at(0).str(),k->new ArrayList<>()).add(v);all.add(v);}
    return obj("within",slope(by.values()),"pooled",slope(all.isEmpty()?List.of():List.of(all)),"repeated",by.values().stream().filter(g->g.size()>1).count());
  }
  static Object periods(V x){
    int k=List.of("45-64","65-74","75+").indexOf(x.arity(1).at(0).str());need(k>=0);
    int[] v=new int[][]{{42,46,-88,68,4092,396,7054,1000},{107,60,-37,61,6332,503,6074,882},{37,70,-2,67,8651,480,7774,692}}[k];Object[] p=new Object[4];
    for(int i=0;i<4;i++)p[i]=arr(v[2*i]/1e4,v[2*i+1]/1e4);
    return obj("socializing",arr(p[0],p[1]),"loneliness",arr(p[2],p[3]),"change",(v[6]-v[4])/1e4);
  }
  public static void main(String[] z)throws Exception{on("C15.network",Rules::network);on("C15.added",Rules::added);on("C15.trajectory",Rules::trajectory);on("C16.items",Rules::items);on("C16.apart",Rules::apart);on("C16.fixed",Rules::fixed);on("C16.periods",Rules::periods);serve();}
}
