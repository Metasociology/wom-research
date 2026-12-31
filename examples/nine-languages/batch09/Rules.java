import java.util.*;

class Rules extends A {
  static int[][] marks(List<V> r,int k){int[][] m=new int[r.size()][k];for(int i=0;i<m.length;i++)for(int j=0;j<k;j++)m[i][j]=(int)r.get(i).at(j+1).count(1);return m;}
  static Object clustering(V x){
    x.arity(3);List<V> r=keyed(x.at(0),2);int n=r.size();need(n>=1&&n<=12);int[][] s=marks(r,1);long d=whole(x.at(2));need(d>=1);boolean[][] g=graph(heads(r),rows(x.at(1),2),false);
    int[] near=new int[n];int now=0;for(int i=0;i<n;i++){int[] far=steps(g,i);for(int j=0;j<n;j++)if(far[j]==d)near[i]|=1<<j;now|=s[i][0]<<i;}
    // Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
    long h=0,all=0;Mean m=new Mean();long[][] c=new long[1<<n][2];
    for(int set=0;set<1<<n;set++)for(int i=0;i<n;i++)if((set>>i&1)==1){c[set][0]+=Integer.bitCount(near[i]&set);c[set][1]+=Integer.bitCount(near[i]);}
    h=c[now][0];all=c[now][1];if(all==0)return obj("observed",null,"expected",null,"excess",null,"asClustered",null);
    long as=0;for(int set=0;set<1<<n;set++)if(Integer.bitCount(set)==Integer.bitCount(now)&&c[set][1]>0){m.add((double)c[set][0]/c[set][1]);if(c[set][0]*all>=h*c[set][1])as++;}
    double o=(double)h/all,e=m.get();return obj("observed",o,"expected",e,"excess",e==0?null:o/e-1,"asClustered",(double)as/m.n);
  }
  static Object direction(V x){
    x.arity(2);List<V> r=keyed(x.at(0),4);int[][] s=marks(r,3);boolean[][] g=graph(heads(r),rows(x.at(1),2),true);int[][][] t=new int[3][2][4];
    for(int i=0;i<s.length;i++)for(int j=0;j<s.length;j++)if(g[i][j]){if(g[j][i])add(t[2],s[i],s[j]);else{add(t[0],s[i],s[j]);add(t[1],s[j],s[i]);}}
    List<Object> z=new ArrayList<>();for(int[][] q:t)z.add(obj("same",lag(q[0]),"prior",lag(q[1])));return obj("named",z.get(0),"namedBy",z.get(1),"mutual",z.get(2));
  }
  // Cells are both quit, ego only, alter only, neither.
  static void add(int[][] t,int[] ego,int[] alter){for(int lag=0;lag<2;lag++)if(ego[1]==1&&alter[1-lag]==1)t[lag][2*ego[2]+alter[2-lag]]++;}
  static Object lag(int[] t){return obj("table",arr(t[0],t[1],t[2],t[3]),"difference",minus(V.ratio(t[0],t[0]+t[2]),V.ratio(t[1],t[1]+t[3])));}
  static Object collective(V x){
    x.arity(3);List<V> r=keyed(x.at(0),3);int n=r.size();need(n>0);int[][] s=marks(r,2);List<Object> prev=new ArrayList<>(),sizes=new ArrayList<>(),mean=new ArrayList<>();int whole=0,part=0;
    for(int k=0;k<2;k++){
      boolean[] on=new boolean[n];int m=0;for(int i=0;i<n;i++)if(on[i]=s[i][k]==1)m++;List<Integer> z=new ArrayList<>();
      for(List<Integer> c:components(on,graph(heads(r),rows(x.at(k+1),2),false))){z.add(c.size());long kept=c.stream().filter(i->s[i][1]==1).count();if(k==0&&kept==0)whole++;if(k==0&&kept>0&&kept<c.size())part++;}
      Collections.sort(z);prev.add((double)m/n);sizes.add(z);mean.add(mean(z));}
    return obj("prevalence",prev,"sizes",sizes,"meanSize",mean,"whole",whole,"partial",part);
  }
  static Object position(V x){
    x.arity(2);List<V> r=keyed(x.at(0),2);int n=r.size();need(n>=2&&n<=12);int[][] s=marks(r,1);boolean[][] g=graph(heads(r),rows(x.at(1),2),false);for(int d:steps(g,0))need(d>=0);
    // Square A+I again and again. A power of a million separates nearly equal roots.
    double[][] m=new double[n][n];for(int i=0;i<n;i++)for(int j=0;j<n;j++)m[i][j]=g[i][j]||i==j?1:0;
    for(int t=0;t<20;t++){double[][] q=new double[n][n];double top=0;for(int i=0;i<n;i++)for(int j=0;j<n;j++){for(int k=0;k<n;k++)q[i][j]+=m[i][k]*m[k][j];top=Math.max(top,q[i][j]);}
      for(double[] row:q)for(int j=0;j<n;j++)row[j]/=top;m=q;}
    double top=0;for(double[] row:m)top=Math.max(top,row[0]);Mean[] z={new Mean(),new Mean()};for(int i=0;i<n;i++)z[s[i][0]].add(m[i][0]/top);
    return obj("smokers",z[1].get(),"others",z[0].get(),"difference",minus(z[1].get(),z[0].get()));
  }
  static Object explanations(V x){
    x.arity(2);int k=List.of("selection","shared","influence").indexOf(x.at(0).str());need(k>=0);double e=number(x.at(1),0,.5);
    return obj("observed",1-e,"assignedTies",k==0?.5:1-e,"separateSettings",k==1?.5:1-e,"contactEffect",k==2?1-2*e:0.0);
  }
  public static void main(String[] z)throws Exception{on("C12.clustering",Rules::clustering);on("C12.direction",Rules::direction);on("C12.collective",Rules::collective);on("C12.position",Rules::position);on("C12.explanations",Rules::explanations);serve();}
}
