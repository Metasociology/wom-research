// Checks behind eight comparisons of health studies. A request is [operation, parameters].
import java.util.*;
import java.util.function.*;
import java.util.stream.*;

class Rules extends A {
  static final Map<String,Map<String,Function<V,Object>>> OPS=new HashMap<>();
  static Map<String,Function<V,Object>> group;
  static void op(String name,int n,Function<V,Object> f){group.put(name,p->f.apply(p.arity(n)));}
  static boolean isWhole(V v,double lo,double hi){if(!v.isNum())return false;double d=((V.Num)v.o).d();return d>=lo&&d<=hi&&d==Math.rint(d);}
  static long whole(V v,long lo,long hi){need(isWhole(v,lo,hi));return (long)v.real();}
  static long[] wholes(V v,int n,long lo,long hi){return v.arity(n).list().stream().mapToLong(x->whole(x,lo,hi)).toArray();}
  static Long code(V v,long lo,long hi){return v.isNull()?null:Long.valueOf(whole(v,lo,hi));}
  static Long[] codes(V v,int n,long hi){return v.arity(n).list().stream().map(x->code(x,1,hi)).toArray(Long[]::new);}
  static Boolean known(V v){return v.isNull()?null:Boolean.valueOf(v.flag());}
  static Long flip(Long x,long top){return x==null?null:Long.valueOf(top+1-x);}
  static Boolean equal(Long x,long y){return x==null?null:Boolean.valueOf(x==y);}
  static List<Object> out(long... x){return Arrays.stream(x).boxed().collect(Collectors.toList());}
  static long percent(long part,long all){return (2000*part+all)/(2*all);}      // tenths of a percent, half goes up
  static long hundredths(V v){double x=number(v,0,100);long n=Math.round(x*100);need(n/100.0==x);return n;}

  static void path(){op("path",3,p->{
    V t=p.at(0),a=p.at(1),b=p.at(2);long overall=hundredths(t.get("overall"));double all=share(t.get("global_p"));
    List<V> rates=t.get("nonreturn_pct").arity(6).list();long[] rate=rates.stream().mapToLong(Rules::hundredths).toArray();
    List<V> tests=t.get("p_vs_1").arity(6).list();for(V x:tests)if(!x.isNull())share(x);
    Set<Long> watch=new HashSet<>();for(V x:t.get("watch").list())watch.add(whole(x,1,6));
    Double[][] bound=new Double[7][7];
    t.get("scheffe_upper").map().forEach((k,v)->{
      need(k.length()==3&&k.charAt(1)=='-');int i=k.charAt(0)-'0',j=k.charAt(2)-'0';need(i>=1&&i<=6&&j>=1&&j<=6&&i!=j&&bound[i][j]==null);bound[i][j]=bound[j][i]=share(v);});
    if(!isWhole(a,1,6)||!isWhole(b,1,6)||a.real()==b.real())return null;
    int i=(int)a.real(),j=(int)b.real();V one=Math.min(i,j)==1?tests.get(Math.max(i,j)-1):null;
    return obj("watch",watch.contains((long)i),"delta_pp",(rate[i-1]-rate[j-1])/100.0,"vs_overall_pp",(rate[i-1]-overall)/100.0,"global_p",all,"vs_1_p",one==null||one.isNull()?null:(Object)one.real(),"scheffe_p_below",bound[i][j]);
  });}

  static final List<String> MARKS=List.of("","\u2021","*","**","***");
  static void child(){op("child",2,p->{
    V t=p.at(0);List<String> names=names(t.get("columns"));V with=t.get("partner_child"),without=t.get("single_child");
    for(V rows:List.of(with,without)){rows.arity(names.size());for(V r:rows.list()){r.arity(2);double x=number(r.at(0),-1e6,1e6);int m=MARKS.indexOf(r.at(1).text());need(m>=0&&(m<2||x!=0));}}
    if(!p.at(1).isBool())return null;
    boolean partner=p.at(1).flag();List<Object> gains=arr(),losses=arr(),marginal=arr();
    for(int i=0;i<names.size();i++){V r=(partner?with:without).at(i);String n=names.get(i);int m=MARKS.indexOf(r.at(1).text());
      boolean good=r.at(0).real()>0!=(n.equals("demand")||n.equals("disorder"));if(m==1)marginal.add(n);else if(m>1)(good?gains:losses).add(n);}
    return obj("reference",partner?"partner_only":"alone","gains",gains,"losses",losses,"marginal",marginal,"hypothesis",null);
  });}

  static void theory(){op("theory",3,p->{
    V r=p.at(0),m=p.at(1),both=p.at(2);
    if(!r.isNum()||r.real()<=0||!m.isStr()||!List.of("","\u2020","*","**","***").contains(m.text())||!both.isBool())return null;
    if(m.text().isEmpty()||m.text().equals("\u2020"))return "insufficient_at_05";
    double x=r.real();if(x==1)return null;
    return both.flag()?x<1?"ratio_decreases":"ratio_increases":x>1?"strain_direction":"support_or_control_direction";
  });}

  static final Set<String> PERIODS=Set.of("pre_gt7","pre_3_7","pre_1_3","pre_le1","post_le1","post_1_3","post_3_7","post_gt7");
  static final Set<String> PAIRS=Set.of("1 2 main","2 3 main","2 3 interaction","5 6 men","7 8 women");
  static V only(V rows,String[] keys,String... want){V found=null;
    for(V r:rows.list()){boolean fits=true;for(int i=0;i<want.length;i++)fits&=r.get(keys[i]).text().equals(want[i]);if(fits){if(found!=null)return null;found=r;}}return found;}
  static void texts(V rows,String... keys){for(V r:rows.list())for(String k:keys)r.get(k).text();}
  static Integer milli(V v){return v.isStr()&&v.text().matches("-?[0-9][.][0-9]{3}")?Integer.valueOf(v.text().replace(".","")):null;}
  static int[] cell(V data,int model,String term,String period){
    String page=model<5?"1027":"1030",table=model<5?"2":"3",m=""+model;String[] keys={"source_id","page","table","model","term","contrast_group"};
    V row=only(data.get("values"),keys,"H20",page,table,m,term,period),err=only(data.get("rmse"),keys,"H20",page,table,m);if(row==null||err==null)return null;
    Integer b=milli(row.get("estimate")),s=milli(row.get("se")),e=milli(err.get("rmse"));return b==null||s==null||e==null||s<=0||e<=0?null:new int[]{b,s,e};
  }
  // Squared points as [numerator, denominator]. Every printed number may be off by half of its last digit.
  static List<Object> edge(long full,long less,long n,long d,int s){
    long m=2*d+s,x=(2*full+s)*m,y=(2*less-s)*(2*n-s),top=(x-y)*(x+y),low=2000*m;need(Math.abs(top)<=V.MAX);return out(top,low*low);
  }
  static Map<String,Object> edges(long full,long less,long n,long d){return obj("lower",edge(full,less,n,d,-1),"printed",edge(full,less,n,d,0),"upper",edge(full,less,n,d,1));}
  static void nested(){op("nested",5,p->{
    V data=p.at(0),a=p.at(1),b=p.at(2),t=p.at(3),q=p.at(4);
    texts(data.get("values"),"source_id","page","table","model","term","contrast_group");texts(data.get("rmse"),"source_id","page","table","model");texts(data.get("reports"),"source_id","page","from_model","to_model","term","contrast_group","printed_p","prose");
    for(V r:data.get("values").list()){r.get("estimate");r.get("se");}for(V r:data.get("rmse").list())r.get("rmse");
    if(!isWhole(a,1,8)||!isWhole(b,1,8)||!t.isStr()||!q.isStr()||!PERIODS.contains(q.text()))return null;
    int i=(int)a.real(),j=(int)b.real();String term=t.text(),period=q.text(),page=i<5?"1028":"1029";if(!PAIRS.contains(i+" "+j+" "+term))return null;
    V r=only(data.get("reports"),new String[]{"source_id","page","from_model","to_model","term","contrast_group"},"H20",page,""+i,""+j,term,period);
    Object author=r==null?null:obj("page",page,"prose",r.get("prose").text(),"p",r.get("printed_p").text().isEmpty()?null:r.get("printed_p").text()),sums=null,test=null;
    int[] x=cell(data,i,term,period),y=cell(data,j,term,period);
    if(x!=null&&y!=null){int[] f=i==2?x:y,g=i==2?y:x;double change=(y[0]-x[0])/1000.0;var direct=edges(f[1],g[1],f[2],g[2]);
      sums=obj("full_model",i==2?i:j,"change",change,"direct",direct,"reciprocal",edges(f[1],g[1],g[2],f[2]));
      List<?> z=(List<?>)direct.get("printed");long n=(Long)z.get(0),d=(Long)z.get(1);if(n>0)test=obj("approx_abs_ratio",Math.rint(Math.abs(y[0]-x[0])*1000*Math.sqrt((double)d/n))/1e6);}
    return obj("author_report",author,"arithmetic",sums,"difference_test",test);
  });}

  static void scale(){
    op("rounding",3,p->{for(V v:p.list())if(!isWhole(v,0,1e6))return null;long n=(long)p.at(0).real(),d=(long)p.at(1).real(),r=(long)p.at(2).real();
      return d==0?null:(Object)((2*n-1)*20000<=(2*r+1)*(2*d+1)&&(2*n+1)*20000>=(2*r-1)*(2*d-1));});
    op("orientation",2,p->{V x=p.at(0);if(!p.at(1).isBool()||!p.at(1).flag()||!x.isList()||x.len()!=3||!x.list().stream().allMatch(V::isNum))return null;
      List<Object> o=arr();for(int i=0;i<3;i++){double v=x.at(i).real();o.add(v==0?"same":v>0==(i==0)?"favourable":"unfavourable");}return o;});
    op("risk",2,p->{V x=p.at(0),n=p.at(1);if(!isWhole(n,1,V.MAX)||!x.isList()||x.len()!=2)return null;double sum=0;
      for(V r:x.list()){if(!r.isList()||r.len()!=3)return null;for(V v:r.list()){if(!isWhole(v,0,n.real()))return null;sum+=v.real();}}
      long a=(long)x.at(0).at(2).real(),b=(long)x.at(1).at(2).real();return sum==n.real()?out(a+b,b,a):null;});
  }

  static long[] ranking(V v,int top){need(v.len()>0);long[] x=wholes(v,v.len(),1,top);need(Arrays.stream(x).distinct().count()==x.length);return x;}
  static void survey(){
    op("rates",1,p->{long[] x=wholes(p.at(0),6,0,10000000);long extra=x[3]+x[4]+x[5],n=x[2]+extra;need(n>0&&n<=x[1]&&x[1]<=x[0]);return out(extra,n,percent(n,x[0]),percent(n,x[1]));});
    op("age",1,p->{long n=whole(p.at(0),0,130);return arr(n>=19&&n<80,n>=18&&n<80,n>=20&&n<65,n>=19&&n<65);});
    op("screening",1,p->{List<V> v=p.at(0).arity(3).list();for(V x:v)known(x);Boolean s=known(v.get(1)),o=known(v.get(2));return s==null||o==null?null:(Object)(1+(s?0:2)+(o?0:1));});
    op("a02",1,p->{Long[] x=codes(p.at(0),3,5);return arr(flip(x[0],5),flip(x[1],5),flip(x[2],5),x[0]==null||x[2]==null?null:(Object)(x[0]>=4&&x[2]>=4));});
    op("companions",1,p->{long[] x=Arrays.stream(ranking(p.at(0),12)).map(k->k==8?2:k).toArray();return arr(x[0],out(Arrays.stream(x).distinct().sorted().toArray()));});
    op("concordance",1,p->{
      int[] top={12,20,25};List<V> v=p.at(0).arity(3).list();List<Object> o=arr();Long sum=0L;
      for(int i=0;i<3;i++){V r=v.get(i).arity(2);long[] x=ranking(r.at(0),top[i]);long last=top[i]+(i==0?1:0),w=whole(r.at(1),1,last);
        if(w==last||i==0&&w==6){o.add(null);sum=null;continue;}
        long k=i==0&&w>6?w-1:w,s=x[0]==k?2:Arrays.stream(x).anyMatch(c->c==k)?1:0;o.add(s);if(sum!=null)sum+=s;}
      o.add(sum);return o;});
    op("gap",1,p->{long[] x=wholes(p.at(0),3,0,1000);return arr(x[1]-x[0],Math.abs(x[1]-x[0])==x[2]);});
    op("a11",1,p->{V v=p.at(0).arity(2);long why=whole(v.at(0),1,9);if(why==9){need(v.at(1).isNull());return null;}
      Long[] x=codes(v.at(1),9,5);return arr(arr(flip(x[0],5),x[1],flip(x[2],5),flip(x[3],5),flip(x[5],5),x[6],x[7]),equal(x[4],2));});
    op("chronic",1,p->{Long[] x=codes(p.at(0),13,2);long yes=0,open=0;for(Long k:x)if(k==null)open++;else if(k==2)yes++;return out(Math.min(4,yes),Math.min(4,yes+open));});
    op("c3",1,p->{Long[] x=codes(p.at(0),11,4);Boolean look=equal(x[5],3);long raw=0,turned=0;
      for(int i=0;i<11;i++)if(i!=5){if(x[i]==null)return arr(null,null,look);raw+=x[i];turned+=i==4||i==8?5-x[i]:x[i];}return arr(raw,turned,look);});
    op("loneliness",1,p->Arrays.stream(codes(p.at(0),3,4)).map(x->flip(x,4)).collect(Collectors.toList()));
    op("support",1,p->{List<V> v=p.at(0).arity(4).list();List<Object> o=arr();
      for(int i=0;i<4;i++){int[] from=i<3?new int[]{0,1,3,5,10}:new int[]{0,1,3,6,11,21};Long k=code(v.get(i),1,from.length);if(k==null){o.add(null);continue;}int c=(int)(long)k;o.add(arr(from[c-1],c==from.length?null:(Object)(from[c]-1)));}
      return o;});
    op("indicators",1,p->{int[] top={-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5};List<V> v=p.at(0).arity(14).list();List<Object> o=arr();       // minus: reversed
      for(int i=0;i<14;i++){int t=Math.abs(top[i]);Long x=code(v.get(i),t==10?0:1,t);o.add(top[i]<0?flip(x,t):x);}return o;});
    op("external",1,p->{Long[] x=codes(p.at(0),3,5);return arr(flip(x[2],5),flip(x[0],5),flip(x[1],5));});
    op("directions",1,p->{int[] sign={1,-1,1,1,1,-1,-1},item={1,2,3,4,6,7,8};List<V> v=p.at(0).arity(4).list();List<Object> o=arr();
      for(int i=0;i<4;i++){long[] x=wholes(v.get(i),7,-1,1);for(int j=0;j<7;j++)if(x[j]!=(i==0?sign[j]:-sign[j]))o.add(out(i+1,item[j]));}return o;});
    op("targeted",1,p->{long[] x=wholes(p.at(0),4,0,1000);return arr(x[0]-x[3],x[1]-x[3],x[2]-x[3],x[2]>200);});
    op("paths",1,p->{long[] x=wholes(p.at(0),5,-10000,10000);long a=x[1]*x[2],b=x[3]*x[4];return out(100*x[0],a,b,a+b,100*x[0]+a+b);});
  }

  static void episodes(){
    op("classify",2,p->{int k=(int)whole(p.at(0),1,6);Boolean[] d=p.at(1).arity(3).list().stream().map(Rules::known).toArray(Boolean[]::new);List<Object> words=arr();int low=3,high=0;
      for(int w=0;w<8;w++){boolean fits=true;for(int i=0;i<3;i++)fits&=d[i]==null||d[i]==((w>>(2-i)&1)==1);if(!fits)continue;
        words.add(""+(w>>2)+(w>>1&1)+(w&1));low=Math.min(low,Integer.bitCount(w));high=Math.max(high,Integer.bitCount(w));}
      return obj("group",new String[]{"alone","close","close","organized","organized",null}[k-1],"possible",words,"lower",low,"upper",high,"overlap",arr(low>=2,high>=2));});
    op("compare",1,p->{long[] x=wholes(p.at(0),3,-10000,10000);return obj("direction",out(Arrays.stream(x).map(Long::signum).toArray()),"residual",x[0]+x[1]+x[2]);});
  }

  static int kind(boolean partner,boolean child,boolean other){return (partner?1:5)+(child?1:0)+(other?2:0);}
  static int change(int a,int b){return a!=1&&a!=5?3:a==b?0:a==1&&b==5?2:1;}
  static long[] home(V v){long[] x=wholes(v,4,0,10000);need(x[0]<=1);return new long[]{1+x[0]+x[1]+x[2]+x[3],kind(x[0]==1,x[1]>0,x[2]+x[3]>0),x[2],x[3]};}
  static List<Object> between(long[] u,long[] v){
    int a=(int)u[1],b=(int)v[1],s=change(a,b),more=s;if(a==b)more=0;else if(a==2&&b==1)more=2;else if((a==2||a==6)&&b==a+2&&v[2]>0&&v[3]==0)more=1;return out(v[0]-u[0],a,b,s,more);
  }
  static long gcd(long a,long b){return b==0?Math.abs(a):gcd(b,a%b);}
  static Object fraction(long a,long b){long g=gcd(a,b);return out(a/g,b/g);}
  static final int[][][] PLOTS={{{0,-2,4},{0,-9,22},{0,-8,-29},{0,0,0},{0,0,0}},{{0,1,11},{0,-11,23},{0,0,-19},{0,-16,-12},{0,-23,-42}},{{0,-3,3},{0,-8,22},{0,-8,-29},{0,0,0},{0,0,0}},{{0,0,9},{0,-11,22},{0,1,-18},{0,-15,-17},{0,-24,-36}}};
  static int plot(V axis,V model){int a=List.of("complexity","size").indexOf(axis.text());need(a>=0);return 2*a+(int)whole(model,1,2)-1;}
  static void homes(){
    op("living",3,p->p.list().stream().allMatch(V::isBool)?kind(p.at(0).flag(),p.at(1).flag(),p.at(2).flag()):0);
    op("change",2,p->isWhole(p.at(0),1,8)&&isWhole(p.at(1),1,8)?change((int)p.at(0).real(),(int)p.at(1).real()):4);
    op("roster",1,p->{long[] x=home(p.at(0));return out(x[0],x[1]);});
    op("observed",2,p->between(home(p.at(0)),home(p.at(1))));
    op("panel",2,p->{List<Map<String,long[]>> w=new ArrayList<>();for(V rows:p.list()){Map<String,long[]> m=new LinkedHashMap<>();for(V r:keyed(rows,2))m.put(r.at(0).str(),home(r.at(1)));w.add(m);}
      List<Object> both=arr(),lost=arr(),added=arr();w.get(0).forEach((k,u)->{long[] v=w.get(1).get(k);if(v==null)lost.add(k);else both.add(arr(k,between(u,v)));});
      for(String k:w.get(1).keySet())if(!w.get(0).containsKey(k))added.add(k);return arr(both,lost,added);});
    op("needs",2,p->{long[][] x=new long[2][];for(int i=0;i<2;i++){V w=p.at(i).arity(2);Long a=code(w.at(0),-10000000,10000000),b=code(w.at(1),1,10000000);if(a!=null&&b!=null)x[i]=new long[]{a,b};}
      long[] u=x[0],v=x[1];List<Object> o=arr();for(long[] w:x)o.add(w==null?null:fraction(w[0],w[1]));
      o.add(u==null||v==null?null:fraction(v[0]*u[1]-u[0]*v[1],u[1]*v[1]));for(long[] w:x)o.add(w==null?null:(Object)(w[0]<w[1]));return o;});
    op("trend",1,p->{long[] x=wholes(p.at(0),3,1,10000000);LongUnaryOperator pct=n->Math.floorDiv(2000*(x[2]-n)+n,2*n);return out(pct.applyAsLong(x[0]),pct.applyAsLong(x[1]),100*x[1]-112*x[0]);});
    op("totals",2,p->{long[] n=wholes(p.at(0),3,0,1000000),r=wholes(p.at(1),3,0,1000);long moved=n[1]+n[2],all=n[0]+moved;need(all>0);return out(all,moved,percent(moved,all),r[1]+r[2],r[0]+r[1]+r[2]-1000);});
    op("relative_deltas",1,p->{long[] x=wholes(p.at(0),3,-10000,10000);return out(Long.signum(x[1]),x[1]-x[0],x[2]-x[0]);});
    op("linear",3,p->{int k=plot(p.at(0),p.at(1));int[][] c=PLOTS[k];List<V> v=p.at(2).arity(10).list();long[][] range={{0,2},{0,2},{0,2},{0,130},{0,1},{0,1},{-10000,10000},{-100,100},{0,1},{1,10000}};int[] x=new int[10];
      for(int i=0;i<10;i++)x[i]=(int)whole(v.get(i),range[i][0],range[i][1]);
      int m=x[0],g=x[2],later=k%2;return 100*(674-3*later+c[0][m]+c[1][x[1]]+c[2][g]+(m==1?c[3][g]:m==2?c[4][g]:0)-x[3]-9*x[4]+32*x[5]+9*x[7]-9*x[8]+(2+later)*x[9])+39*x[6];});
    op("comparisons",4,p->{int k=plot(p.at(0),p.at(1));int[][] c=PLOTS[k];int g=(int)whole(p.at(2),0,2),m=(int)whole(p.at(3),1,2),extra=c[2+m][g],in=c[0][m]+extra;return arr(k%2==1&&g>0?extra:null,in,c[2][g]+in,c[2][g]+extra);});
    op("percentage",1,p->(long)Math.floor(1000*Math.expm1(whole(p.at(0),-500,500)/100.0)+.5));
  }

  public static void main(String[] z)throws Exception{
    Map<String,Runnable> groups=new LinkedHashMap<>();groups.put("H08",Rules::path);groups.put("H09",Rules::child);groups.put("H12",Rules::theory);groups.put("nested",Rules::nested);groups.put("scale",Rules::scale);groups.put("H31",Rules::survey);groups.put("H33",Rules::episodes);groups.put("H34",Rules::homes);
    groups.forEach((g,f)->{Map<String,Function<V,Object>> mine=group=new HashMap<>();f.run();on("contrast."+g,x->{x.arity(2);var h=mine.get(x.at(0).str());need(h!=null);return h.apply(x.at(1));});});
    serve();
  }
}
