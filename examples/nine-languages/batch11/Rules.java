import java.util.*;

class Rules extends A {
  static Object control(V x){
    Compare e=new Compare(),t=new Compare();
    for(V r:keyed(x.arity(1).at(0),5)){int tie=(int)r.at(1).count(1),high=(int)(r.at(2).count(1)*r.at(3).count(1));double y=number(r.at(4),0,1e9);e.add(tie,1-high,y);t.add(high,1-tie,y);}
    return obj("efficacy",e.get(),"ties",t.get());
  }
  static Object tasks(V x){
    Set<List<String>> seen=new HashSet<>();TreeMap<String,int[]> m=new TreeMap<>(TEXT);
    for(V r:rows(x.arity(1).at(0),3)){String t=r.at(1).str();need(seen.add(List.of(r.at(0).str(),t)));int[] c=m.computeIfAbsent(t,k->new int[2]);if(!r.at(2).isNull()){c[0]+=(int)r.at(2).count(1);c[1]++;}}
    List<Object> out=new ArrayList<>();m.forEach((t,c)->out.add(arr(t,V.ratio(c[0],c[1]),c[1])));return out;
  }
  static Object places(V x){
    x.arity(2);List<V> areas=keyed(x.at(1),2);List<String> names=heads(areas);int[][] n=new int[names.size()][2];
    for(V a:areas)need(whole(a.at(1))>0);for(V e:rows(x.at(0),2)){n[at(names,e.at(1))][0]++;n[at(names,e.at(0))][1]++;}
    List<Object> out=new ArrayList<>();for(int i=0;i<n.length;i++){double size=whole(areas.get(i).at(1));out.add(arr(names.get(i),n[i][0]/size,n[i][1]/size));}return out;
  }
  static Object feedback(V x){
    x.arity(6);double[] v=new double[5];for(int i=0;i<5;i++)v[i]=number(x.at(i),-10,10);long n=x.at(5).count(50);need(n>0);
    // Two paths that cancel must leave nothing, since later periods multiply what is left.
    double whole=exact(v[1],1,v[2],v[3]),first=whole*v[0],r=v[3]*v[4],grown=0;List<Object> e=new ArrayList<>(),y=new ArrayList<>();
    for(int k=0;k<n;k++){e.add(v[2]*v[0]+v[4]*(first*grown));grown=1+r*grown;y.add(first*grown);}
    return obj("efficacy",e,"violence",y,"mediated",first==0?null:exact(v[2],v[3])/whole);
  }
  public static void main(String[] z)throws Exception{on("C23.control",Rules::control);on("C23.tasks",Rules::tasks);on("C23.places",Rules::places);on("C23.feedback",Rules::feedback);serve();}
}
