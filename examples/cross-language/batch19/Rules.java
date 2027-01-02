import java.util.*;

class Rules extends A {
  static Object available(V x){
    x.arity(3);Map<String,Long> left=new HashMap<>();long all=0;for(V r:keyed(x.at(0),2)){long n=whole(r.at(1));left.put(r.at(0).str(),n);all+=n;}String own=x.at(1).str();long mine=left.getOrDefault(own,0L);need(mine>=1&&all>1);left.put(own,mine-1);
    List<V> met=x.at(2).list();long other=0;for(V c:met){String g=c.str();need(left.getOrDefault(g,0L)>0);left.merge(g,-1L,Long::sum);if(!g.equals(own))other++;}
    Double seen=V.ratio(other,met.size());double expected=(double)(all-mine)/(all-1);return obj("observed",seen,"expected",expected,"excess",minus(seen,expected));
  }
  static Object density(V x){
    List<String> words=List.of("friends","family","acquaintances","strangers","dislike");double[] close={1,.75,.5,0,0};double total=0;int missing=0;List<V> p=x.arity(1).at(0).list();
    for(V v:p)if(v.isNull())missing++;else{int k=words.indexOf(v.str());need(k>=0);total+=close[k];}return obj("density",V.ratio(total,p.size()-missing),"missing",missing,"ifZero",V.ratio(total,p.size()));
  }
  // Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
  static Object order(V x){
    Mean[][] c={{new Mean(),new Mean()},{new Mean(),new Mean()}};Double from=null;for(V r:keyed(x.arity(1).at(0),4)){double y=number(r.at(3));if(from==null)from=y;c[(int)r.at(2).count(1)][(int)r.at(1).count(1)].add(y-from);}
    Double before=minus(c[1][1].get(),c[1][0].get()),after=minus(c[0][1].get(),c[0][0].get());return obj("before",before,"after",after,"interaction",minus(after,before));
  }
  // Table 2, printed page 370. Opportunity, preference and ability, then coefficients printed without an asterisk.
  static final Map<String,String> TABLE=Map.of("known","black-,hispanic-|extroversion+||","discuss","black-,female-,hispanic-|extroversion+||","density","asian-|extroversion+|quality+|openness-","sex","age squared+,female-|||",
    "race","asian+,black+,hispanic+,native-,other+|openness+|accuracy+|","age","asian-|extroversion-||");
  static Object related(V x){
    String row=TABLE.get(x.arity(1).at(0).str());need(row!=null);List<Object> out=new ArrayList<>();
    for(String g:row.split("\\|",-1)){List<Object> l=new ArrayList<>();for(String s:g.split(","))if(!s.isEmpty())l.add(arr(s.substring(0,s.length()-1),s.endsWith("+")?1:-1));out.add(l);}return obj("opportunity",out.get(0),"preference",out.get(1),"ability",out.get(2),"unmarked",out.get(3));
  }
  static Object joint(V x,boolean bits,String... names){
    List<int[]> f=new ArrayList<>();List<Double> y=new ArrayList<>();double from=0;for(V r:keyed(x.arity(1).at(0),5)){int[] k=new int[3];for(int i=0;i<3;i++)k[i]=(int)r.at(i+1).count(1);double v=bits?r.at(4).count(1):number(r.at(4));if(y.isEmpty())from=v;f.add(k);y.add(v-from);}return jointly(f,y,names);
  }
  static Object supply(V x){
    List<V> r=keyed(x.arity(1).at(0),3);need(!r.isEmpty());List<Object> amounts=new ArrayList<>();List<String> likeliest=new ArrayList<>(),largest=new ArrayList<>();Sum total=new Sum();
    for(V a:r){double n=whole(a.at(1)),p=share(a.at(2));boolean top=true,most=true;for(V b:r){double m=whole(b.at(1)),q=share(b.at(2));top&=p>=q;most&=exact(n,p,-m,q)>=0;}
      String k=a.at(0).str();amounts.add(arr(k,n*p));total.add(n*p);if(top)likeliest.add(k);if(most)largest.add(k);}
    likeliest.sort(TEXT);largest.sort(TEXT);return obj("supply",amounts,"total",total.get(),"likeliest",likeliest,"largest",largest);
  }
  public static void main(String[] z)throws Exception{on("R03.available",Rules::available);on("R03.density",Rules::density);on("R03.order",Rules::order);on("R03.related",Rules::related);on("R03.together",x->joint(x,false,"opportunity","preference","ability"));on("R05.explain",x->joint(x,true,"strength","parentChild","woman"));on("R05.supply",Rules::supply);serve();}
}
