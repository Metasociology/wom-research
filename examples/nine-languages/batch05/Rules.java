import java.math.BigDecimal;
import java.util.*;

class Rules extends A {
  static Object moves(V x){
    x.arity(2);String age=x.at(1).isNull()?null:x.at(1).str();boolean seen=age==null;TreeMap<String,long[]> total=new TreeMap<>(TEXT);
    for(V r:rows(x.at(0),4)){String a=r.at(0).str(),b=r.at(1).str(),g=r.at(2).str();long n=whole(r.at(3));
      long[] from=total.computeIfAbsent(a,k->new long[2]),to=total.computeIfAbsent(b,k->new long[2]);
      if(age!=null&&!g.equals(age))continue;seen=true;if(!a.equals(b)){to[0]+=n;from[1]+=n;}}
    need(seen);List<Object> z=new ArrayList<>();total.forEach((k,t)->z.add(arr(k,t[0],t[1],t[0]-t[1])));return z;
  }
  static Object position(V x){
    x.arity(1);List<V> r=keyed(x.at(0),4);need(!r.isEmpty());List<Object> lead=new ArrayList<>(),net=new ArrayList<>();
    for(int k=1;k<4;k++){final int c=k;long top=0;for(V a:r)top=Math.max(top,whole(a.at(k)));final long m=top;
      lead.add(r.stream().filter(a->whole(a.at(c))==m).map(a->a.at(0).str()).sorted(TEXT).toList());}
    for(V a:r)net.add(arr(a.at(0).str(),whole(a.at(2))-whole(a.at(3))));
    return obj("residents",lead.get(0),"arrivals",lead.get(1),"departures",lead.get(2),"net",net);
  }
  static Object composition(V x){Compare c=new Compare();for(V r:keyed(x.arity(1).at(0),4))c.add(r.at(2).str(),1-(int)r.at(1).count(1),r.at(3).count(1));return c.get();}
  static Object pathway(V x){
    x.arity(3);double a=number(x.at(0),-1,1),c=number(x.at(1),-1,1),b=number(x.at(2),-1,1);
    // Near one the differences lose their digits in floats. They are taken from the numbers as written and rounded once.
    BigDecimal A=written(a),B=written(b),C=written(c),one=BigDecimal.ONE;
    BigDecimal left=one.add(A.multiply(B).multiply(C).multiply(new BigDecimal(2))).subtract(A.multiply(A)).subtract(B.multiply(B)).subtract(C.multiply(C));
    need(Math.abs(a)<1&&left.compareTo(new BigDecimal("-1e-12"))>=0);double rest=exact(1,1,a,-a),second=exact(b,1,a,-c)/rest;
    return obj("direct",exact(c,1,a,-b)/rest,"second",second,"through",a*second);
  }
  public static void main(String[] z)throws Exception{on("C07.moves",Rules::moves);on("C07.position",Rules::position);on("C09.composition",Rules::composition);on("C09.pathway",Rules::pathway);serve();}
}
