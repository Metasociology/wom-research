import java.util.*;

class Rules extends A {
  static Boolean said(V x){return x.isNull()?null:Boolean.valueOf(x.count(1)==1);}
  static Object claim(V x){
    x.arity(5);List<String> d=new ArrayList<>(),o=new ArrayList<>();for(V v:x.at(0).list())d.add(v.str());for(V v:x.at(1).list())o.add(v.str());need(!d.isEmpty()&&!o.isEmpty());
    Boolean ordered=x.at(2).isNull()?null:Boolean.valueOf(number(x.at(2).arity(2).at(0))<number(x.at(2).at(1)));List<Boolean> c=Arrays.asList(Collections.disjoint(d,o),ordered,said(x.at(3)),said(x.at(4)));
    return obj("separate",c.get(0),"ordered",c.get(1),"rivals",c.get(2),"origin",c.get(3),"ready",c.contains(false)?Boolean.FALSE:c.contains(null)?null:Boolean.TRUE);
  }
  static Object hiring(V x){
    x.arity(4);long m=whole(x.at(0)),o=whole(x.at(1)),j=whole(x.at(2)),n=x.at(3).count(1)==1?m:m+o;double chance=n==0?0:(double)Math.min(j,n)/n;
    return obj("members",m==0?null:(Object)chance,"outsiders",o==0?null:(Object)(x.at(3).count(1)==1?0.0:chance));
  }
  static Object loan(V x){
    x.arity(3);int willing=0;boolean able=false,complete=x.at(1).count(1)==1,received=x.at(2).count(1)==1;for(V r:keyed(x.at(0),3)){long w=r.at(1).count(1),m=r.at(2).count(1);willing+=w;able|=w+m==2;}
    need(able||!received||!complete);return obj("willing",willing,"feasible",able||received?Boolean.TRUE:complete?Boolean.FALSE:null,"received",received);
  }
  static Object motives(V x){
    x.arity(4);String who=x.at(0).isNull()?null:x.at(0).str();need(who==null||List.of("nobody","recipient","community").contains(who));Boolean g=said(x.at(1)),b=said(x.at(2)),s=said(x.at(3));List<String> z=new ArrayList<>();
    boolean nobody=who==null||who.equals("nobody"),recipient=who==null||who.equals("recipient"),plain=recipient&&!Boolean.TRUE.equals(g);
    if(nobody&&!Boolean.FALSE.equals(b))z.add("bounded solidarity");if(who==null||who.equals("community")||recipient&&!Boolean.FALSE.equals(g))z.add("enforceable trust");
    if(plain&&!Boolean.FALSE.equals(s))z.add("market exchange");if(plain&&!Boolean.TRUE.equals(s))z.add("reciprocity");if(nobody&&!Boolean.TRUE.equals(b))z.add("value introjection");return z;
  }
  public static void main(String[] z)throws Exception{on("F10.claim",Rules::claim);on("F10.hiring",Rules::hiring);on("F10.loan",Rules::loan);on("F10.motives",Rules::motives);serve();}
}
