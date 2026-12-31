import java.util.*;

class Rules extends A {
  static final String[] MEASURES={"received closeness","given closeness","received consultation","given consultation","own closeness","own consultation","conversations","meetings"};
  static final int[] TABLE={2,2,2,2,3,3,4,4};
  static final double[] P={.025,.075,.052,.141,.4,.777,.526,.966};
  // One answer sheet has room for five names.
  static boolean[][] sheet(List<String> who,List<V> ties){boolean[][] g=graph(who,ties,true);for(boolean[] r:g){int n=0;for(boolean x:r)if(x)n++;need(n<=5);}return g;}
  static Object directions(V x){
    x.arity(3);List<String> who=names(x.at(0)),away=names(x.at(1));need(who.containsAll(away));List<V> r=rows(x.at(2),3);sheet(who,r);
    int n=who.size();long[] in=new long[n],out=new long[n];
    for(V t:r){long s=t.at(2).count(4);need(s>=1&&!away.contains(t.at(0).str()));in[at(who,t.at(1))]+=s;out[at(who,t.at(0))]+=s;}
    List<Object> z=new ArrayList<>();for(int i=0;i<n;i++){boolean gone=away.contains(who.get(i));z.add(arr(who.get(i),in[i],gone?null:out[i],away.size()==(gone?1:0)));}return z;
  }
  static Object foretell(V x){
    x.arity(1);int k=Arrays.asList(MEASURES).indexOf(x.at(0).str());need(k>=0);
    return obj("table",TABLE[k],"p",P[k],"significant",P[k]<.05,"model",k==0?arr(-.103,.046,.902):null);
  }
  static Object waves(V x){
    x.arity(3);List<String> who=names(x.at(0));int n=who.size();need(n>0);TreeMap<String,TreeMap<Long,List<V>>> cells=new TreeMap<>(TEXT);
    for(V q:rows(x.at(1),2))need(cells.computeIfAbsent(q.at(1).str(),k->new TreeMap<>()).put(whole(q.at(0)),new ArrayList<>())==null);
    for(V r:rows(x.at(2),4)){long w=whole(r.at(0));Map<Long,List<V>> c=cells.get(r.at(1).str());need(c!=null&&c.containsKey(w));c.get(w).add(new V(r.list().subList(2,4)));}
    List<Object> z=new ArrayList<>();
    cells.forEach((kind,c)->c.forEach((w,ties)->{
      boolean[][] g=sheet(who,ties);int[] got=new int[n];int both=0,top=1;
      for(int i=0;i<n;i++)for(int j=0;j<n;j++)if(g[i][j]){top=Math.max(top,++got[j]);if(g[j][i])both++;}
      List<String> centre=new ArrayList<>();for(int j=0;j<n;j++)if(got[j]==top)centre.add(who.get(j));centre.sort(TEXT);
      z.add(arr(kind,w,ties.size(),(double)ties.size()/n,V.ratio(both,ties.size()),centre));}));
    return z;
  }
  static Object alone(V x){
    x.arity(2);List<V> r=keyed(x.at(0),2);List<String> who=heads(r);List<Long> had=new ArrayList<>();for(V s:r)had.add(s.at(1).isNull()?null:s.at(1).count(1));
    boolean[][] g=sheet(who,rows(x.at(1),2));Map<Long,List<String>> left=new HashMap<>();
    for(int i=0;i<who.size();i++){boolean free=true;for(int j=0;j<who.size();j++)free&=!g[i][j]&&!g[j][i];if(free)left.computeIfAbsent(had.get(i),k->new ArrayList<>()).add(who.get(i));}
    return obj("noProblem",left.getOrDefault(0L,List.of()),"withProblem",left.getOrDefault(1L,List.of()),"unknown",left.getOrDefault(null,List.of()));
  }
  public static void main(String[] z)throws Exception{on("C04.directions",Rules::directions);on("C04.foretell",Rules::foretell);on("C05.waves",Rules::waves);on("C05.alone",Rules::alone);serve();}
}
