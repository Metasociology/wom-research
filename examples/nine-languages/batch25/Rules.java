// Fourteen comparisons of health studies. A request is [operation, parameters].
import java.util.*;
import java.util.function.*;
import java.util.stream.*;

class Rules extends A {
  static final List<String> STARS=List.of("","*","**","***"),PLUS=List.of("","+","*","**","***");
  static Map<String,Function<V,Object>> group;
  static void op(String name,int n,Function<V,Object> f){group.put(name,p->f.apply(p.arity(n)));}
  static void one(String name,Function<V,Object> f){op(name,1,p->f.apply(p.at(0)));}
  // Runs f and gives null where f refuses.
  static Object loose(Supplier<Object> f){try{return f.get();}catch(Reject e){return null;}}
  static double real(V v){return number(v,-1e300,1e300);}
  static long code(V v,long lo,long hi){double d=number(v,lo,hi);need(d==Math.rint(d));return (long)d;}
  static Long some(V v,long lo,long hi){return v.isNull()?null:Long.valueOf(code(v,lo,hi));}
  static String one(V v,List<String> of){String s=v.text();need(of.contains(s));return s;}
  static double decimal(V v,int k){double x=number(v,-1e6,1e6),t=Math.pow(10,k);need(Math.rint(x*t)/t==x);return x;}
  static double[] decimals(V v,int n,int k){return v.arity(n).list().stream().mapToDouble(x->decimal(x,k)).toArray();}
  static double less(double a,double b){return exact(a,1,b,-1);}
  static <T> Map<String,T> table(V v,Function<V,T> f){Map<String,T> m=new LinkedHashMap<>();v.map().forEach((k,x)->{need(!k.isEmpty());m.put(k,f.apply(x));});return m;}
  record Marked(double x,String m){static Marked of(V v,List<String> marks){v.arity(2);return new Marked(real(v.at(0)),one(v.at(1),marks));}boolean star(){return m.startsWith("*");}}

  static void h01(){one("marks",v->{
    List<Marked> r=v.arity(4).list().stream().map(x->Marked.of(x,STARS)).toList();boolean[] up=new boolean[4];for(int i=1;i<4;i++)up[i]=r.get(i).star()&&r.get(i).x>0;
    boolean both=up[1]&&up[2];return arr(r.get(0).star(),up[1],up[2],up[3],null,obj("1a",both?true:null,"1b",both?false:null));
  });}
  static void h03(){
    one("deficit",v->{double[] x=decimals(v,6,5);return arr(x[0]<0&&x[1]<0&&x[2]>0,exact(x[2],1,x[3],1),x[4]<0,x[5]>0);});
    one("family",v->{v.arity(2);return whole(v.at(1))-whole(v.at(0));});
  }
  static void h07(){
    one("means",v->{double[] x=decimals(v,4,6);double a=less(x[1],x[0]),b=less(x[3],x[2]);return arr(a,b,Math.abs(b)>Math.abs(a));});
    one("lost",v->{v.arity(3);return arr(code(v.at(0),0,10000000),number(v.at(1),0,100),number(v.at(2),0,100),null);});
  }
  static void h10(){one("dimensions",v->{v.arity(5);long a=whole(v.at(0)),b=whole(v.at(1)),c=whole(v.at(2));double p=number(v.at(3)),q=number(v.at(4));
    return arr(a+b+c,p>0&&q<0,Math.max(Math.abs(p),Math.abs(q))<1,null,a==5&&b==3&&c==5?arr("PRQ","NRQ","shared_activities"):null);});}
  static final Set<String> UNITS=Set.of("IRR","B");
  static void h13(){
    op("single",2,p->loose(()->{Marked r=Marked.of(p.at(0),STARS);String u=p.at(1).text();boolean ratio=u.equals("IRR");need(UNITS.contains(u)&&(!ratio||r.x>0));double s=Math.signum(r.x-(ratio?1:0));
      return arr(u,r.x,r.m,s==0?"equal":s>0?"above":"below",null);}));
    one("pairs",v->{Map<String,Marked> t=table(v,x->Marked.of(x,STARS));Map<String,Object> out=new LinkedHashMap<>();
      for(String k:t.keySet()){String u=k.substring(k.lastIndexOf('/')+1);need((k.startsWith("M/")||k.startsWith("F/"))&&UNITS.contains(u)&&(u.equals("B")||t.get(k).x>0));}
      for(String k:t.keySet())if(k.charAt(0)=='M'){Marked f=t.get("F"+k.substring(1));need(f!=null);out.put(k.substring(2),arr(t.get(k).m,f.m,null));}
      return out;});
  }

  static final List<String> PLACE=List.of("street","park","high","center");
  record Site(long id,String place,Long people,long sum){
    static Site of(V v,long lo,long hi){v.arity(4);return new Site(code(v.at(0),lo,hi),one(v.at(1),PLACE),some(v.at(2),1,50),code(v.at(3),0,6));}}
  static Map<String,List<Site>> places(V rows,boolean join,Long total){
    need(rows.len()>0);Set<Long> ids=new HashSet<>();Map<String,List<Site>> m=new LinkedHashMap<>();
    for(V v:rows.list()){Site s=Site.of(v,1,26);need(ids.add(s.id));m.computeIfAbsent(join&&s.place.equals("center")?"high":s.place,k->new ArrayList<>()).add(s);}
    if(total!=null){List<Site> park=m.get("park");need(park!=null);long blank=blanks(park),least=known(park)+blank;need(total>=least&&(blank>0||total==least));}
    return m;
  }
  static long blanks(List<Site> s){return s.stream().filter(x->x.people==null).count();}
  static long known(List<Site> s){return s.stream().filter(x->x.people!=null).mapToLong(Site::people).sum();}
  static long marks(List<Site> s){return s.stream().mapToLong(Site::sum).sum();}
  static Long people(String place,List<Site> s,Long total){return total!=null&&place.equals("park")?total:blanks(s)>0?null:Long.valueOf(known(s));}
  static long halfUp(long a,long b){return Math.floorDiv(2*a+b,2*b);}
  static void each(String name,Function<Map.Entry<String,List<Site>>,Function<Long,Object>> f){
    op(name,3,p->{Long total=some(p.at(2),1,50);Map<String,Object> out=new LinkedHashMap<>();for(var e:places(p.at(0),p.at(1).flag(),total).entrySet())out.put(e.getKey(),f.apply(e).apply(people(e.getKey(),e.getValue(),total)));return out;});}
  static void h15(){
    each("sites",e->all->{List<Site> s=e.getValue();double n=s.size();return arr(s.size(),marks(s),marks(s)/n,s.stream().filter(x->x.sum>2).count(),known(s),blanks(s),all==null?null:(Object)(all/n));});
    each("figure",e->all->{List<Site> s=e.getValue();int n=s.size();return arr(halfUp(100*marks(s),n)/100.,all==null?null:(Object)(halfUp(10*all,n)/10.));});
    op("people",2,p->{Long total=some(p.at(1),1,50);Map<String,List<Site>> m=places(p.at(0),true,total);need(total==null||blanks(m.get("park"))==1);Map<String,Object> out=new LinkedHashMap<>();
      m.forEach((k,s)->{Long all=people(k,s,total);long rest=all==null?0:all-known(s),sum=0;for(Site x:s)sum+=x.sum*(x.people==null?rest:x.people);out.put(k,all==null?arr(null,null):arr(sum,all));});return out;});
    one("layout",v->{v.arity(2);return layout(v.at(0),v.at(1));});
    op("agree",2,p->agree(read(p.at(0)),read(p.at(1))));
  }
  record Word(double x,double y,String t){}
  static List<Word> words(V page){need(page.len()>0);return page.list().stream().map(w->{w.arity(3);return new Word(number(w.at(0),-1e6,1e6),number(w.at(1),-1e6,1e6),w.at(2).text());}).toList();}
  // The number that ASCII digits write, or -1.
  static long digits(String t){if(!t.matches("[0-9]+")||t.endsWith("\n"))return -1;t=t.replaceFirst("^0+(?=.)","");return t.length()>15?Long.MAX_VALUE:Long.parseLong(t);}
  static final Map<String,String> NAMES=Map.of("Public park","park","Park (in high-rise)","high","Senior center","center","Neighborhood street","street");
  static boolean near(double a,double b,double d){return Math.abs(a-b)<d;}
  // -1 for an empty cell.
  static long cell(List<Word> row,double at){List<Word> w=row.stream().filter(z->near(z.x,at,.2)).toList();if(w.isEmpty())return -1;need(w.size()==1);long n=digits(w.get(0).t);need(n>=0);return n;}
  static Object layout(V one,V two){
    List<List<Word>> raw=List.of(words(one),words(two));Map<String,Word> head=new HashMap<>();String[] columns={"A","B","C","D","E","F","SUM","Participants","Gathering/interview"};
    for(String t:columns){List<Word> hit=raw.get(0).stream().filter(w->w.t.equals(t)).toList();need(hit.size()==1);head.put(t,hit.get(0));}
    Word a=head.get("A"),z=head.get("SUM");double ux=(z.x-a.x)/6,uy=(z.y-a.y)/6,size=ux*ux+uy*uy;need(size>0);
    // Moves A to zero and turns the page so that one step to the right is the distance of two columns.
    UnaryOperator<Word> turn=w->{double p=w.x-a.x,q=w.y-a.y;return new Word((p*ux+q*uy)/size,(q*ux-p*uy)/size,w.t);};
    head.replaceAll((k,w)->turn.apply(w));List<List<Word>> pages=raw.stream().map(p->p.stream().map(turn).toList()).toList();
    for(int i=0;i<7;i++){Word w=head.get(columns[i]);need(near(w.x,i,.2)&&near(w.y,0,.15));}
    double count=head.get("Participants").x,place=head.get("Gathering/interview").x;double[] left=pages.get(0).stream().filter(w->w.t.equals("location")&&w.x<count).mapToDouble(Word::x).toArray();
    need(left.length==1&&left[0]<count-1&&count<-1&&head.get("SUM").x+2<place);List<Object[]> out=new ArrayList<>();
    for(int page=0;page<2;page++){int before=out.size();
      for(Word at:pages.get(page)){long site=digits(at.t);if(site<0||!near(at.x,left[0],.2)||page==0&&at.y<=.2)continue;
        need(site<1000000000);List<Word> row=pages.get(page).stream().filter(w->near(w.y,at.y,.16)).toList();long n=cell(row,count),found=0;
        for(int i=0;i<6;i++){long m=cell(row,head.get(columns[i]).x);need(m==-1||m==1);if(m==1)found++;}
        need((n==-1||n>=1&&n<=50)&&cell(row,head.get("SUM").x)==found);
        String name=NAMES.get(row.stream().filter(w->near(w.x,place,1.28)).sorted(Comparator.comparingDouble(Word::x)).map(Word::t).collect(Collectors.joining(" ")));need(name!=null);out.add(new Object[]{site,name,n<0?null:n,found});}
      need(out.size()>before);}
    out.sort(Comparator.comparingLong(r->(long)r[0]));return out.stream().map(Arrays::asList).toList();
  }
  static List<Site> read(V v){return v.list().stream().map(x->Site.of(x,0,999999999)).toList();}
  static Object agree(List<Site> a,List<Site> b){
    List<Long> i=a.stream().map(Site::id).toList(),j=b.stream().map(Site::id).sorted().toList();need(new HashSet<>(j).size()==j.size()&&i.equals(i.stream().sorted().toList()));
    if(!i.equals(j))return arr("sites",i.size(),j.size(),j.stream().filter(k->!i.contains(k)).toList(),i.stream().filter(k->!j.contains(k)).distinct().toList(),i.stream().filter(k->Collections.frequency(i,k)>1).distinct().toList());
    for(Site x:a){Site y=b.stream().filter(s->s.id==x.id).findFirst().get();
      if(!x.place.equals(y.place))return arr("cell",x.id,"place",x.place,y.place);if(!Objects.equals(x.people,y.people))return arr("cell",x.id,"participants",x.people,y.people);if(x.sum!=y.sum)return arr("cell",x.id,"SUM",x.sum,y.sum);}
    return null;
  }

  static void h16(){one("visits",v->{v.arity(3);double x=real(v.at(0));String m=one(v.at(1),STARS);return arr(x<0,!m.isEmpty(),one(v.at(2),List.of("2weeks","12months")));});}
  static List<Marked> five(V v){return v.arity(5).list().stream().map(x->Marked.of(x,PLUS)).toList();}
  static List<Object> signs(List<Marked> r,boolean plus){boolean down=false,up=false;for(Marked z:r)if(z.star()||plus&&z.m.equals("+")){down|=z.x<0;up|=z.x>0;}return arr(down,up);}
  static void h22(){
    op("domains",2,p->loose(()->signs(five(p.at(0)),p.at(1).flag())));
    one("tally",v->{var m=table(v,V::flag).values();long yes=m.stream().filter(x->x).count();return arr(yes,m.size()-yes);});
    op("groups",2,p->{var printed=table(p.at(1),V::flag);Map<String,Object> out=new LinkedHashMap<>();table(p.at(0),Rules::five).forEach((k,r)->out.put(k,arr(signs(r,false),signs(r,true),printed.get(k))));return out;});
  }
  static void h24(){
    op("age",2,p->{List<String> way=List.of("lower","higher");return arr(!one(p.at(0),way).equals(one(p.at(1),way)),null);});
    one("facets",v->table(v,r->{Set<String> names=new HashSet<>();List<Object> out=arr();for(V x:rows(r,3)){need(names.add(x.at(0).str()));real(x.at(1));if(!one(x.at(2),STARS).isEmpty())out.add(x.at(0).str());}return out;}));
  }

  // Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
  static final Map<String,int[]> RETIRED=Map.of("main_FE nonretired",new int[3],"main_FE not_retired",new int[3],"main_FE retired",new int[]{1457,4622,1525},"restricted_three worker",new int[3],"restricted_three retired",new int[]{1515,3513,1418},"restricted_three seeker",new int[]{1063,9380,1501});
  static void h26(){
    op("comparison",3,p->loose(()->{String m=p.at(0).text()+" ";int[] a=RETIRED.get(m+p.at(1).text()),b=RETIRED.get(m+p.at(2).text());need(a!=null&&b!=null);List<Object> out=arr();for(int i=0;i<3;i++)out.add((a[i]-b[i])/10000.);return out;}));
    one("labels",v->{v.arity(3);double a=real(v.at(0)),b=real(v.at(1)),c=real(v.at(2));return arr(a>0?"exercise_up":"exercise_not_up",b>0?"depression_up":"depression_not_up",c>0?"health_worse":c<0?"health_better":"unchanged");});
    op("direction",3,p->{double b=number(p.at(0)),good=number(p.at(1)),bad=number(p.at(2));need(good!=bad);return b==0?"unchanged":b>0==bad>good?"health_worse":"health_better";});
  }
  static void h27(){op("care",2,p->{double[] h=new double[4];for(int i=0;i<4;i++)h[i]=number(p.at(i/2).arity(2).at(i%2),0,168);
    double woman=less(h[2],h[0]),man=less(h[3],h[1]);return obj("gap",arr(less(h[1],h[0]),less(h[3],h[2])),"change",arr(woman,man),"growth",arr(V.ratio(woman,h[0]),V.ratio(man,h[1])),"ratio",arr(V.ratio(h[1],h[0]),V.ratio(h[3],h[2])));});}
  static void h28(){op("margin",1,p->loose(()->{
    int k=p.at(0).len();need(k==1||k==2);double[] m=new double[4];
    for(V r:rows(p.at(0),4)){long[] x=r.list().stream().mapToLong(v->code(v,-1000,1000)).toArray();long[] at={0,x[0],x[2],x[2]+x[1]};
      need(x[1]-x[0]==x[3]-x[2]&&Arrays.stream(at).max().getAsLong()-Arrays.stream(at).min().getAsLong()<=1000);for(int i=0;i<4;i++)m[i]+=x[i]/(double)k;}
    double[] a=Arrays.stream(m).map(Math::abs).toArray();return arr(Arrays.stream(m).boxed().toList(),(a[0]+a[1]-a[2]-a[3])/2,Math.min(a[0],a[1])>Math.max(a[2],a[3]));
  }));}
  static Boolean known(V v){return v.isNull()?null:Boolean.valueOf(v.flag());}
  static void h29(){
    op("printed",4,p->loose(()->{Boolean rested=known(p.at(0)),blocked=known(p.at(1));Long x=some(p.at(2),1,5),y=some(p.at(3),1,5);Integer k=x==null||y==null?null:Integer.valueOf((x<=3?1:0)+(y<=3?1:0));
      return arr(k,rested==null?null:rested?"rested":blocked==null||!blocked||k==null?null:List.of("risk","border","insufficient").get(k));}));
    op("strata",3,p->loose(()->{p.at(0).arity(2);p.at(1).arity(2);long a=code(p.at(0).at(0),0,100),b=code(p.at(0).at(1),0,100),c=code(p.at(1).at(0),0,100),d=code(p.at(1).at(1),0,100),m=code(p.at(2),0,100);return arr(a-m,d-m,d-a,c-a,d-b);}));
    op("risk_gap",1,p->loose(()->{V v=p.at(0).arity(2);return code(v.at(0),0,1000)-code(v.at(1),0,1000);}));
    one("rest",v->{v.arity(2);long[] n=new long[4];for(int i=0;i<3;i++){n[0]+=whole(v.at(0).arity(3).at(i));n[i+1]=whole(v.at(1).arity(3).at(i));}long all=Arrays.stream(n).sum();need(all>0);
      return Stream.concat(Arrays.stream(n).boxed(),Arrays.stream(n).mapToObj(x->halfUp(1000*x,all))).toList();});
  }
  record Effect(double size,double b,boolean star,String reference,String model,long n){
    static Effect of(V v){v.arity(6);return new Effect(number(v.at(0),1,5),real(v.at(1)),!one(v.at(2),STARS).isEmpty(),v.at(3).str(),v.at(4).str(),code(v.at(5),1,V.MAX));}
    boolean comparable(Effect o){return reference.equals(o.reference)&&model.equals(o.model)&&n==o.n;}}
  static void h30(){op("classes",2,p->{Effect[] e=new Effect[2];try{for(int i=0;i<2;i++)e[i]=Effect.of(p.at(i));}catch(Reject x){return null;}
    Effect a=e[0],b=e[1];if(!a.comparable(b))return null;decimal(p.at(0).at(1),8);decimal(p.at(1).at(1),8);return arr(a.size<b.size&&a.b<b.b,a.star,b.star,less(a.b,b.b),null);});}

  public static void main(String[] z)throws Exception{
    Map<String,Runnable> groups=new LinkedHashMap<>();groups.put("H01",Rules::h01);groups.put("H03",Rules::h03);groups.put("H07",Rules::h07);groups.put("H10",Rules::h10);groups.put("H13",Rules::h13);groups.put("H15",Rules::h15);groups.put("H16",Rules::h16);
    groups.put("H22",Rules::h22);groups.put("H24",Rules::h24);groups.put("H26",Rules::h26);groups.put("H27",Rules::h27);groups.put("H28",Rules::h28);groups.put("H29",Rules::h29);groups.put("H30",Rules::h30);
    groups.forEach((g,f)->{Map<String,Function<V,Object>> mine=group=new HashMap<>();f.run();on("contrast."+g,x->{x.arity(2);var h=mine.get(x.at(0).str());need(h!=null);return h.apply(x.at(1));});});
    serve();
  }
}
