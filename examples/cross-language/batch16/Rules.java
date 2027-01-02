import java.util.*;

class Rules extends A {
  static Object access(V x){
    x.arity(2);List<V> r=keyed(x.at(0),2);double lo=Double.MAX_VALUE,hi=-1;for(V v:r){double y=number(v.at(1),0,1e9);lo=Math.min(lo,y);hi=Math.max(hi,y);}boolean none=r.isEmpty();
    Object used=x.at(1).isNull()?null:(Object)number(r.get(at(heads(r),x.at(1))).at(1));return obj("highest",none?null:(Object)hi,"count",r.size(),"range",none?null:(Object)(hi-lo),"used",used);
  }
  // Figure 1, printed page 473. A minus sign marks an arrow printed as negative.
  static final Map<String,List<String>> ARROWS=Map.of("origin",List.of("network"),"extensity",List.of("network"),"education",List.of("network","contact","attained"),"network",List.of("-tie","contact","attained"),"tie",List.of("-contact"),"contact",List.of("attained"),"attained",List.of());
  static void follow(String path,String here,String end,long sign,TreeMap<String,Long> out){
    if(here.equals(end)){out.put(path,sign);return;}for(String s:ARROWS.get(here)){String to=s.replace("-","");follow(path+">"+to,to,end,s.startsWith("-")?-sign:sign,out);}
  }
  static Object routes(V x){
    x.arity(2);String a=x.at(0).str(),b=x.at(1).str();need(ARROWS.containsKey(a)&&ARROWS.containsKey(b)&&!a.equals(b));TreeMap<String,Long> out=new TreeMap<>();follow(a,a,b,1,out);List<Object> z=new ArrayList<>();out.forEach((k,v)->z.add(arr(k,v)));return z;
  }
  // Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
  static Object propositions(V x){
    Compare contact=new Compare(),tie=new Compare();Mean[] by={new Mean(),new Mean()};Mean users=new Mean(),rest=new Mean();Double from=null;
    for(V r:keyed(x.arity(1).at(0),5)){
      long o=r.at(1).count(1);double y=number(r.at(4),0,1e9);if(from==null)from=y;y-=from;need(r.at(2).isNull()==r.at(3).isNull());if(r.at(2).isNull()){rest.add(y);continue;}
      int w=(int)r.at(2).count(1),c=(int)r.at(3).count(1);contact.add(o,1-c,y);tie.add(o,1-w,c);by[(int)o].add(c);users.add(y);}
    return obj("resources",contact.get(),"tie",tie.get(),"position",minus(by[1].get(),by[0].get()),"informal",minus(users.get(),rest.get()));
  }
  static Object process(V x){
    x.arity(4);long r=x.at(0).count(1),i=x.at(1).count(1),m=x.at(2).count(1);boolean unknown=x.at(3).isNull();long g=unknown?0:x.at(3).count(1);need(i<=r&&m<=i&&g<=m);
    return obj("capital",m==1,"processed",i+m,"returned",unknown?null:(Object)(g==1));
  }
  public static void main(String[] z)throws Exception{on("F11.access",Rules::access);on("F11.routes",Rules::routes);on("F11.propositions",Rules::propositions);on("F12.process",Rules::process);serve();}
}
