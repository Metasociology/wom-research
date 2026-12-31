import java.util.*;

class Rules extends A {
  static Object curve(V x){
    x.arity(3);double b=number(x.at(0)),c=number(x.at(1));List<V> rows=rows(x.at(2),3);need(!rows.isEmpty());
    Double turn=c==0?null:Double.valueOf(-b/(2*c));Set<List<Object>> seen=new HashSet<>();Set<String> past=new HashSet<>();int n=0;double lo=1,hi=0;
    for(V r:rows){double v=share(r.at(2));need(seen.add(List.of(r.at(0).str(),whole(r.at(1)))));lo=Math.min(lo,v);hi=Math.max(hi,v);
      if(turn!=null&&v>turn){past.add(r.at(0).str());n++;}}
    return obj("turn",turn,"inside",turn!=null&&lo<turn&&turn<hi,"beyond",arr(past.size(),n),"slopes",arr(b+2*c*lo,b+2*c*hi));
  }
  static Object stages(V x){
    x.arity(1);double[] k=switch(x.at(0).text()){case "2007-2011"->new double[]{2.58,1.96,-1.64,1.11};case "2012-2017"->new double[]{2.15,1.22,-2.54,1.38};default->throw new Reject();};
    return obj("linear",arr(k[0],k[1]),"squared",arr(k[2],k[3]),"turn",-k[0]/(2*k[2]));
  }
  static final List<String> CRAFTS=List.of("actor","writer","director");
  static List<String> job(V r){String c=r.at(1).str();need(CRAFTS.contains(c));return List.of(r.at(0).str(),c);}
  static Object record(V x){
    x.arity(4);String ego=x.at(0).str();double year=number(x.at(3));Set<List<String>> team=new HashSet<>(),known=new HashSet<>();
    for(V r:rows(x.at(1),2))need(team.add(job(r)));
    need(team.contains(List.of(ego,"actor")));
    for(V r:rows(x.at(2),3)){var k=job(r);if(number(r.at(2))<year&&!k.get(0).equals(ego)&&team.contains(k))known.add(k);}
    long[] n=new long[3];for(var k:known)n[CRAFTS.indexOf(k.get(1))]++;
    return obj("actors",n[0],"writers",n[1],"director",n[2]>0);
  }
  static Object mediated(V x){
    x.arity(1);Compare c=new Compare();for(V r:keyed(x.at(0),4)){int e=r.at(1).bit(),s=r.at(2).bit(),y=r.at(3).bit();c.add(s,1-e,y);}return c.get();
  }
  static Object within(V x){
    x.arity(1);Compare c=new Compare();for(V r:rows(x.at(0),3))c.add(r.at(0).str(),1-r.at(1).bit(),r.at(2).bit());return c.get();
  }
  static double chance(double base,double add){return 1/(1+(1-base)/base*Math.exp(-add));}
  static Object chances(V x){
    x.arity(3);double p=number(x.at(0),1e-9,1-1e-9),a=number(x.at(1),-20,20),b=number(x.at(2),-20,20);
    double u=chance(p,a),v=chance(p,b),w=chance(p,a+b);return obj("own",u,"team",v,"both",w,"excess",w-u-v+p);
  }
  public static void main(String[] z)throws Exception{
    on("C01.curve",Rules::curve);on("C01.stages",Rules::stages);on("C02.record",Rules::record);on("C02.mediated",Rules::mediated);on("C02.within",Rules::within);on("C02.chances",Rules::chances);serve();
  }
}
