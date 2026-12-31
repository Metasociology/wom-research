import java.util.*;

class Rules extends A {
  // Amounts are compared as written, so .1 and .7 together reach .8.
  static double over(double limit,Collection<Double> xs){double[] v=new double[2*xs.size()+2];v[0]=limit;v[1]=-1;int i=2;for(double x:xs){v[i]=x;v[i+1]=1;i+=2;}return exact(v);}
  static boolean enough(List<V> group,Object need){
    if(need instanceof Double d){List<Double> c=new ArrayList<>();for(V r:group)c.add(r.at(2).real());return over(d,c)>=0;}
    Set<String> held=new HashSet<>();for(V r:group)for(V t:r.at(2).list())held.add(t.str());return held.containsAll((Collection<?>)need);
  }
  static Object sanction(V x){
    x.arity(3);List<V> r=keyed(x.at(0),3);boolean tasks=x.at(1).isList();Object need=tasks?names(x.at(1)):(Object)number(x.at(1),0,1e9);need(tasks?!((List<?>)need).isEmpty():(Double)need>0);
    int n=r.size();boolean[] in=new boolean[n];List<V> harmed=new ArrayList<>();List<String> alone=new ArrayList<>();
    for(int i=0;i<n;i++){V v=r.get(i);in[i]=v.at(1).count(1)==1;if(tasks)for(V t:v.at(2).list())t.str();else number(v.at(2),0,1e9);if(in[i]){harmed.add(v);if(enough(List.of(v),need))alone.add(v.at(0).str());}}
    alone.sort(TEXT);Boolean joint=false;
    if(x.at(2).isNull()){if(harmed.size()>1&&enough(harmed,need))joint=null;}
    else for(List<Integer> g:components(in,graph(heads(r),rows(x.at(2),2),false))){List<V> group=new ArrayList<>();for(int i:g)group.add(r.get(i));if(g.size()>1&&enough(group,need))joint=true;}
    return obj("externality",!harmed.isEmpty(),"alone",alone,"joint",joint,"possible",alone.isEmpty()?joint:Boolean.TRUE);
  }
  static Object credit(V x){
    Sum all=new Sum(),low=new Sum(),high=new Sum();
    for(V r:keyed(x.arity(1).at(0),3)){double n=number(r.at(1),0,1e9);boolean known=!r.at(2).isNull();double t=known?share(r.at(2)):0;all.add(n);low.add(n*t);high.add(known?n*t:n);}
    return obj("outstanding",all.get(),"callable",arr(low.get(),high.get()));
  }
  static Object family(V x){
    x.arity(3);double a=number(x.at(0),0,1e9),b=number(x.at(1),0,1e9),r=share(x.at(2));need(a<=b);
    return obj("product",(b-a)*r,"minimum",Math.min(b,r)-Math.min(a,r),"additive",b-a);
  }
  static Object invest(V x){
    x.arity(3);double cost=number(x.at(0),0,1e9),own=number(x.at(1),0,1e9);List<Double> all=new ArrayList<>(List.of(own));for(V v:x.at(2).list())all.add(number(v,0,1e9));
    boolean alone=own>cost,together=over(cost,all)>0;return obj("alone",alone,"together",together,"underinvestment",together&&!alone);
  }
  public static void main(String[] z)throws Exception{on("F06.sanction",Rules::sanction);on("F06.credit",Rules::credit);on("F06.family",Rules::family);on("F06.invest",Rules::invest);serve();}
}
