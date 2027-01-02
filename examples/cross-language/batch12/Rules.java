import java.util.*;

class Rules extends A {
  static Object structure(V x){
    x.arity(2);List<String> who=names(x.at(0));int n=who.size();List<V> ties=rows(x.at(1),3),hard=new ArrayList<>();for(V t:ties){long s=t.at(2).count(2);need(s>0);if(s==2)hard.add(t);}
    boolean[][] all=graph(who,ties,false),strong=graph(who,hard,false);boolean[] every=new boolean[n];Arrays.fill(every,true);long open=0,openStrong=0;int[] deg=new int[n];
    for(int a=0;a<n;a++)for(int b=0;b<n;b++)if(strong[a][b]){deg[a]++;for(int c=0;c<b;c++)if(strong[a][c]){if(!all[b][c])open++;if(!strong[b][c])openStrong++;}}
    List<List<String>> odd=new ArrayList<>();
    for(V t:hard){int a=at(who,t.at(0)),b=at(who,t.at(1));boolean shared=false;for(int c=0;c<n;c++)shared|=all[a][c]&&all[b][c];if(!shared&&deg[a]+deg[b]>2){List<String> p=new ArrayList<>(List.of(who.get(a),who.get(b)));p.sort(TEXT);odd.add(p);}}
    odd.sort(Comparator.comparing((List<String> p)->p.get(0),TEXT).thenComparing(p->p.get(1),TEXT));boolean cliques=true;List<List<Integer>> groups=components(every,strong);for(List<Integer> g:groups)for(int i:g)cliques&=deg[i]==g.size()-1;
    return obj("forbidden",open,"strongForbidden",openStrong,"exceptions",odd,"groups",sizes(components(every,all)),"strongGroups",sizes(groups),"cliques",cliques);
  }
  static List<Integer> sizes(List<List<Integer>> g){List<Integer> z=new ArrayList<>();for(List<Integer> c:g)z.add(c.size());Collections.sort(z);return z;}
  static Object transmission(V x){
    x.arity(4);List<String> who=names(x.at(0));List<V> ties=rows(x.at(1),3);int m=ties.size();need(m<=12);double p=number(x.at(2),0,1);need(p>0&&p<1);long steps=x.at(3).isNull()?m:whole(x.at(3));
    int[] a=new int[m],b=new int[m],s=new int[m];for(int i=0;i<m;i++){a[i]=at(who,ties.get(i).at(0));b[i]=at(who,ties.get(i).at(1));s[i]=(int)ties.get(i).at(2).count(2);need(s[i]>0);}graph(who,ties,false);
    // Pairs in reach for every set of working ties. Then what each tie adds, without subtracting two totals.
    int[] reach=new int[1<<m];Set<Integer> starts=new TreeSet<>();for(int i=0;i<m;i++){starts.add(a[i]);starts.add(b[i]);}
    for(int set=0;set<1<<m;set++)for(int start:starts){int[] d=new int[who.size()];Arrays.fill(d,-1);d[start]=0;boolean more=true;
      for(int k=1;more&&k<=steps;k++){more=false;for(int i=0;i<m;i++)if((set>>i&1)==1){if(d[a[i]]==k-1&&d[b[i]]<0){d[b[i]]=k;reach[set]++;more=true;}if(d[b[i]]==k-1&&d[a[i]]<0){d[a[i]]=k;reach[set]++;more=true;}}}}
    Sum total=new Sum();Mean[] loss={null,new Mean(),new Mean()};for(int set=0;set<1<<m;set++)total.add(reach[set]/2.0*chance(p,Integer.bitCount(set),m));
    for(int i=0;i<m;i++){Sum l=new Sum();for(int set=0;set<1<<m;set++)if((set>>i&1)==0)l.add((reach[set|1<<i]-reach[set])/2.0*chance(p,Integer.bitCount(set),m-1));loss[s[i]].add(l.get()*p);}
    return obj("pairs",total.get(),"weakLoss",loss[1].get(),"strongLoss",loss[2].get());
  }
  static double chance(double p,int k,int n){return Math.pow(p,k)*Math.pow(1-p,n-k);}
  public static void main(String[] z)throws Exception{on("F02.structure",Rules::structure);on("F02.transmission",Rules::transmission);serve();}
}
