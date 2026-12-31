import java.util.*;

class Rules extends A {
  static Object act(V x){
    x.arity(7);List<String> who=names(x.at(0));who.sort(TEXT);int n=who.size(),m=at(who,x.at(4));boolean[][] old=graph(who,rows(x.at(1),2),false),now=graph(who,rows(x.at(2),2),false),hidden=graph(who,rows(x.at(3),2),false),met=graph(who,rows(x.at(6),2),false),passed=new boolean[n][n];
    for(int i=0;i<n;i++)for(int j=0;j<n;j++){if(hidden[i][j]||met[i][j])need(i!=m&&j!=m&&!old[i][j]);if(met[i][j])need(old[m][i]);}
    for(V f:rows(x.at(5),3)){int i=at(who,f.at(0)),j=at(who,f.at(1));need(at(who,f.at(2))==m&&i!=j&&old[m][i]&&old[m][j]);passed[i][j]=passed[j][i]=true;}
    List<Object> pairs=new ArrayList<>();int before=0,after=0;
    for(int i=0;i<n;i++)for(int j=i+1;j<n;j++){
      if(now[m][i]&&now[m][j]&&!now[i][j])after++;if(!old[m][i]||!old[m][j]||old[i][j])continue;if(!hidden[i][j])before++;
      String k=hidden[i][j]?"undetermined":now[i][j]?met[i][j]?"catalyst":"closed without record":met[i][j]?"introduced, no tie yet":passed[i][j]?"middleman":"position only";pairs.add(arr(who.get(i),who.get(j),k));}
    return obj("pairs",pairs,"before",before,"after",after);
  }
  // Distances and the number of shortest paths from one person.
  static long[] ways(boolean[][] g,int[] d,int s){
    int n=d.length;long[] c=new long[n];c[s]=1;for(int k=1;k<n;k++)for(int j=0;j<n;j++)if(d[j]==k)for(int i=0;i<n;i++)if(g[i][j]&&d[i]==k-1)c[j]+=c[i];return c;
  }
  static Object depend(V x){
    x.arity(3);List<String> who=names(x.at(0));int n=who.size(),m=at(who,x.at(2));boolean[][] g=graph(who,rows(x.at(1),2),false),cut=new boolean[n][n];for(int i=0;i<n;i++)for(int j=0;j<n;j++)cut[i][j]=g[i][j]&&i!=m&&j!=m;
    int[] dm=steps(g,m);long[] cm=ways(g,dm,m);Sum through=new Sum();int lost=0;
    for(int a=0;a<n;a++){if(a==m)continue;int[] d=steps(g,a),e=steps(cut,a);long[] c=ways(g,d,a);for(int b=0;b<a;b++)if(b!=m&&d[b]>=0){if(d[m]>=0&&d[m]+dm[b]==d[b])through.add((double)(c[m]*cm[b])/c[b]);if(e[b]<0)lost++;}}
    return obj("through",through.get(),"lost",lost);
  }
  static Object sides(V x){
    x.arity(3);List<V> r=keyed(x.at(0),2),ties=rows(x.at(1),2),flows=rows(x.at(2),3);List<String> who=heads(r);int n=who.size();List<String> side=new ArrayList<>();for(V v:r)side.add(v.at(1).str());boolean[][] g=graph(who,ties,false);boolean[] broker=new boolean[n];
    Comparator<List<String>> order=Comparator.comparing((List<String> k)->k.get(0),TEXT).thenComparing(k->k.get(1),TEXT);TreeMap<List<String>,int[]> count=new TreeMap<>(order);
    for(V f:flows){int i=at(who,f.at(0)),j=at(who,f.at(1)),m=at(who,f.at(2));need(i!=j&&g[m][i]&&g[m][j]);broker[m]=true;add(count,side.get(i),side.get(j),0);}
    for(V t:ties){int i=at(who,t.at(0)),j=at(who,t.at(1));if(!broker[i]&&!broker[j])add(count,side.get(i),side.get(j),1);}
    List<Object> z=new ArrayList<>();count.forEach((k,v)->z.add(arr(k.get(0),k.get(1),v[0],v[1])));return z;
  }
  static void add(Map<List<String>,int[]> count,String a,String b,int k){if(!a.equals(b))count.computeIfAbsent(TEXT.compare(a,b)<0?List.of(a,b):List.of(b,a),z->new int[2])[k]++;}
  // Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
  static Object trust(V x){
    Mean[][] c={{new Mean(),new Mean()},{new Mean(),new Mean()}};Double from=null;for(V r:keyed(x.arity(1).at(0),4)){double y=number(r.at(3));if(from==null)from=y;c[(int)r.at(2).count(1)][(int)r.at(1).count(1)].add(y-from);}
    Double close=minus(c[1][1].get(),c[1][0].get()),loose=minus(c[0][1].get(),c[0][0].get());return obj("cohesive",close,"loose",loose,"difference",minus(close,loose));
  }
  public static void main(String[] z)throws Exception{on("F15.act",Rules::act);on("F15.depend",Rules::depend);on("F15.sides",Rules::sides);on("F15.trust",Rules::trust);serve();}
}
