import java.util.*;

class Rules extends A {
  static Object membership(V x){
    x.arity(3);double now=number(x.at(0),0,1e9),leave=share(x.at(1));List<Double> path=new ArrayList<>(List.of(now));for(V v:x.at(2).list()){now=now*(1-leave)+number(v,0,1e9);path.add(now);}
    double top=Collections.max(path);int peak=0;while(path.get(peak)<top-1e-9)peak++;return obj("path",path,"peak",peak);
  }
  static Object reciprocity(V x){
    x.arity(2);String me=x.at(1).str();List<V> e=rows(x.at(0),3);int[][] n=new int[3][3];Set<String> later=new HashSet<>();
    // Read backwards. later holds everybody who helps this person afterwards.
    for(int i=e.size()-1;i>=0;i--){V r=e.get(i);String a=r.at(0).str(),b=r.at(1).str();String kind=r.at(2).isNull()?null:r.at(2).str();need(!a.equals(b)&&(kind==null||kind.equals("receiver")||kind.equals("anyone")));
      if(b.equals(me))later.add(a);if(a.equals(me))n[kind==null?2:kind.equals("anyone")?1:0][later.contains(b)?0:later.isEmpty()?2:1]++;}
    return obj("specific",Arrays.stream(n[0]).boxed().toList(),"generalized",Arrays.stream(n[1]).boxed().toList(),"unknown",Arrays.stream(n[2]).boxed().toList());
  }
  static Object spillover(V x){
    x.arity(3);List<V> r=keyed(x.at(0),3);double own=number(x.at(1),0,1e9),shared=number(x.at(2));Map<String,Long> total=new HashMap<>();boolean lost=false;
    for(V v:r){String area=v.at(1).isNull()?null:v.at(1).str();long n=whole(v.at(2));total.merge(area==null?"":area,n,Long::sum);lost|=area==null&&n>0&&shared!=0;}
    List<Object> z=new ArrayList<>();for(V v:r){long n=whole(v.at(2));boolean known=!lost&&(shared==0||!v.at(1).isNull());z.add(arr(v.at(0).str(),known?(Object)exact(own,n,shared,shared==0?0:total.get(v.at(1).str())-n):null));}return z;
  }
  static Object accumulate(V x){
    x.arity(5);List<V> r=keyed(x.at(0),3);need(r.size()==2);double keep=share(x.at(1)),rate=number(x.at(2),0,10);String kind=x.at(3).str();need(kind.equals("proportional")||kind.equals("equal"));long periods=x.at(4).count(50);List<List<Double>> paths=new ArrayList<>();
    for(V v:r){double now=number(v.at(1),0,1e9),labour=number(v.at(2),0,10);need(now>0);List<Double> p=new ArrayList<>(List.of(now));for(int t=0;t<periods;t++){now=keep*now+rate*labour*(kind.equals("equal")?1:now);p.add(now);}paths.add(p);}
    double[] a={paths.get(0).get(0),paths.get(0).get((int)periods)},b={paths.get(1).get(0),paths.get(1).get((int)periods)};return obj("paths",paths,"gap",arr(a[0]-b[0],a[1]-b[1]),"ratio",arr(V.ratio(a[0],b[0]),V.ratio(a[1],b[1])));
  }
  static Object network(V x){
    x.arity(3);double now=number(x.at(1)),lasts=number(x.at(2),0,1e9);List<String> ready=new ArrayList<>(),unknown=new ArrayList<>();List<Double> amounts=new ArrayList<>();
    for(V r:keyed(x.at(0),5)){
      boolean open=false,no=false;for(int k=1;k<3;k++){if(r.at(k).isNull())open=true;else if(r.at(k).count(1)==0)no=true;}
      // As written, 10.3 less 10 is .3. In floats it is a little more.
      if(r.at(3).isNull())open=true;else{double last=number(r.at(3));need(last<=now);if(exact(now,1,last,-1,lasts,-1)>0)no=true;}double amount=number(r.at(4),0,1e9);if(no)continue;(open?unknown:ready).add(r.at(0).str());if(!open)amounts.add(amount);}
    ready.sort(TEXT);unknown.sort(TEXT);Collections.sort(amounts);return obj("ready",ready,"unknown",unknown,"amounts",amounts);
  }
  public static void main(String[] z)throws Exception{on("F17.membership",Rules::membership);on("F17.reciprocity",Rules::reciprocity);on("F17.spillover",Rules::spillover);on("F20.accumulate",Rules::accumulate);on("F20.network",Rules::network);serve();}
}
