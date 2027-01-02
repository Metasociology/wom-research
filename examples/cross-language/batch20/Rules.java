import java.util.*;

class Rules extends A {
  static Object kin(V x){
    List<String> words=List.of("none","not asked","refused","helped");int[] n=new int[5];for(V r:keyed(x.arity(1).at(0),2)){int k=r.at(1).isNull()?4:words.indexOf(r.at(1).str());need(k>=0);n[k]++;}
    return obj("none",n[0],"notAsked",n[1],"refused",n[2],"helped",n[3],"unknown",n[4],"helpedIfAsked",V.ratio(n[3],n[2]+n[3]));
  }
  static Object disposable(V x){
    x.arity(8);int[] ones=new int[2],lost=new int[2],noughts=new int[2];for(int i=0;i<5;i++){int v=x.at(i).isNull()?2:(int)x.at(i).count(1);for(int k=0;k<2;k++)if(k==0?i<4:i>0)(v==2?lost:v==1?ones:noughts)[k]++;}
    double start=number(x.at(5)),seen=number(x.at(7));Double end=x.at(6).isNull()?null:number(x.at(6));need(start<=seen&&(end==null||start<=end&&end<=seen));
    return obj("candidate",noughts[0]>0?(Boolean)false:lost[0]>0?null:(Boolean)true,"days",(end==null?seen:end)-start,"ended",end!=null,"apart",ones[1]>0&&noughts[1]>0?(Boolean)true:lost[1]>0?null:(Boolean)false);
  }
  static Object baselines(V x){
    x.arity(2);List<V> r=keyed(x.at(0),3);for(V v:r){v.at(1).str();v.at(2).str();}boolean[][] g=graph(heads(r),rows(x.at(1),2),false);long[][] n=new long[2][4];long crossing=0;
    for(int i=0;i<r.size();i++)for(int j=0;j<i;j++){boolean same=r.get(i).at(1).str().equals(r.get(j).at(1).str()),unit=r.get(i).at(2).str().equals(r.get(j).at(2).str());if(g[i][j]&&!unit)crossing++;for(int k=0;k<(unit?2:1);k++){n[k][0]++;if(same)n[k][1]++;if(g[i][j]){n[k][2]++;if(same)n[k][3]++;}}}
    Object[] out=new Object[2];for(int k=0;k<2;k++){Double seen=V.ratio(n[k][3],n[k][2]),chance=V.ratio(n[k][1],n[k][0]);out[k]=obj("observed",seen,"expected",chance,"excess",minus(seen,chance));}return obj("whole",out[0],"within",out[1],"crossing",crossing);
  }
  static Object consolidation(V x){Compare c=new Compare();for(V r:rows(x.arity(1).at(0),3))c.add(r.at(1).count(1),1-(int)r.at(0).count(1),r.at(2).count(1));return c.get();}
  static Object turnover(V x){
    int[][] n=new int[2][2];for(V r:rows(x.arity(1).at(0),2))n[(int)r.at(0).count(1)][(int)r.at(1).count(1)]++;int same=n[1][0]+n[1][1],other=n[0][0]+n[0][1];
    return obj("formed",V.ratio(same,same+other),"remaining",V.ratio(n[1][0],n[1][0]+n[0][0]),"endedSame",V.ratio(n[1][1],same),"endedDifferent",V.ratio(n[0][1],other));
  }
  static Object formation(V x){
    x.arity(3);List<V> r=keyed(x.at(0),2);List<String> who=heads(r);boolean[][] a=graph(who,rows(x.at(1),2),true),b=graph(who,rows(x.at(2),2),true);int[][][] n=new int[2][2][2];
    for(int i=0;i<who.size();i++){int h=(int)r.get(i).at(1).count(1);for(int j=0;j<who.size();j++)if(i!=j)n[h][a[i][j]?1:0][b[i][j]?1:0]++;}
    Object[] out=new Object[2];for(int h=0;h<2;h++)out[h]=obj("formed",V.ratio(n[h][0][1],n[h][0][0]+n[h][0][1]),"kept",V.ratio(n[h][1][1],n[h][1][0]+n[h][1][1]));return obj("high",out[1],"low",out[0]);
  }
  static Object synthesis(V x){
    x.arity(3);String trait=x.at(1).str(),measure=x.at(2).str();Set<List<String>> seen=new HashSet<>();Set<String> studies=new HashSet<>();int[] n=new int[3];
    for(V r:rows(x.at(0),5)){List<String> k=new ArrayList<>();for(int i=0;i<4;i++)k.add(r.at(i).str());int z=List.of("+","-","ns").indexOf(r.at(4).str());need(z>=0&&seen.add(k));if(k.get(2).equals(trait)&&k.get(3).equals(measure)){n[z]++;studies.add(k.get(0));}}
    return obj("studies",studies.size(),"positive",n[0],"negative",n[1],"ns",n[2],"reading",n[0]>0&&n[1]>0?"conflicting":n[0]+n[1]==0?n[2]>0?"not significant":"not assessed":n[2]>0?"mixed":n[0]>0?"positive":"negative");
  }
  public static void main(String[] z)throws Exception{on("R07.kin",Rules::kin);on("R07.disposable",Rules::disposable);on("R08.baselines",Rules::baselines);on("R08.consolidation",Rules::consolidation);on("R08.turnover",Rules::turnover);on("R22.formation",Rules::formation);on("R22.synthesis",Rules::synthesis);serve();}
}
