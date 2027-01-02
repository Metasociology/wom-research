import java.util.*;

class Rules extends A {
  static Object brokerage(V x){
    x.arity(4);List<String> who=names(x.at(0));int ego=at(who,x.at(2)),n=who.size(),holes=0;boolean[][] g=graph(who,rows(x.at(1),2),false),open=new boolean[n][n];
    for(int a=0;a<n;a++)for(int b=0;b<a;b++)if(g[ego][a]&&g[ego][b]&&!g[a][b]){open[a][b]=open[b][a]=true;holes++;}
    List<V> used=rows(x.at(3),2);for(V p:used){int a=at(who,p.at(0)),b=at(who,p.at(1));need(open[a][b]);open[a][b]=open[b][a]=false;}
    return obj("opportunities",holes,"used",used.size());
  }
  // Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
  static double unit(double x){return Math.scalb(1.0,Math.getExponent(Math.max(x,Double.MIN_NORMAL)));}
  static Object category(V x){
    Map<String,List<double[]>> by=new LinkedHashMap<>();double p=0,q=0;for(V r:keyed(x.arity(1).at(0),4)){double[] v={number(r.at(2)),number(r.at(3))};by.computeIfAbsent(r.at(1).str(),k->new ArrayList<>()).add(v);}
    for(List<double[]> g:by.values())for(double[] v:g){p=Math.max(p,Math.abs(v[0]-g.get(0)[0]));q=Math.max(q,Math.abs(v[1]-g.get(0)[1]));}
    if(p==0||q==0)return obj("correlation",null,"value",null,"slope",p==0?null:(Object)0.0);p=unit(p);q=unit(q);Sum[] all={new Sum(),new Sum(),new Sum()};
    for(List<double[]> g:by.values()){Sum[] in={new Sum(),new Sum(),new Sum()};for(double[] v:g)for(double[] w:g){if(v==w)break;double s=(v[0]-w[0])/p,t=(v[1]-w[1])/q;in[0].add(s*s);in[1].add(t*t);in[2].add(s*t);}for(int k=0;k<3;k++)all[k].add(in[k].get()/g.size());}
    double xx=all[0].get(),yy=all[1].get(),xy=all[2].get(),r=xy/Math.sqrt(xx*yy);return obj("correlation",r,"value",Math.abs(r),"slope",xy/xx*(q/p));
  }
  static Object contingency(V x){
    x.arity(2);long few=whole(x.at(1));Compare c=new Compare();for(V r:keyed(x.at(0),5)){long n=whole(r.at(1));c.add(r.at(2).count(1)+" "+r.at(3).count(1),n>few?1:0,share(r.at(4)));}return c.get();
  }
  public static void main(String[] z)throws Exception{on("F08.brokerage",Rules::brokerage);on("F08.category",Rules::category);on("F08.contingency",Rules::contingency);serve();}
}
