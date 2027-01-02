import java.util.*;

class Rules extends A {
  static double chance(double z){return 1/(1+Math.exp(-z));}
  static Object gap(V x){
    x.arity(6);double[] v=new double[6];for(int i=0;i<6;i++)v[i]=number(x.at(i),-50,50);need(v[4]<v[5]);
    List<Object> odds=new ArrayList<>(),p=new ArrayList<>();
    for(int i=4;i<6;i++){double g=v[2]+v[3]*v[i],z=v[0]+v[1]*v[i];odds.add(g);p.add(chance(z+g)-chance(z));}
    return obj("logOdds",odds,"probability",p);
  }
  static Object pooled(V x){
    x.arity(1);List<V> r=keyed(x.at(0),3);List<Double> t=new ArrayList<>();for(V a:r){a.at(1).str();t.add(a.at(2).isNull()?null:number(a.at(2)));}
    List<Object> z=new ArrayList<>();
    for(V a:r){Mean all=new Mean(),others=new Mean();
      for(int j=0;j<r.size();j++)if(t.get(j)!=null&&r.get(j).at(1).str().equals(a.at(1).str())){all.add(t.get(j));if(r.get(j)!=a)others.add(t.get(j));}
      z.add(arr(a.at(0).str(),all.get(),others.get()));}
    return z;
  }
  public static void main(String[] z)throws Exception{on("C11.gap",Rules::gap);on("C11.pooled",Rules::pooled);serve();}
}
