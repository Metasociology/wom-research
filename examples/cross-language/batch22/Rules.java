// The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
import java.math.BigDecimal;import java.util.*;
import java.util.function.*;
import java.util.stream.*;

class Rules extends A {
  static final Map<String,String> HOME=new HashMap<>();
  static final Map<String,Function<V,Object>> OPS=new HashMap<>();
  static void op(String name,int n,Function<V,Object> f){OPS.put(name,p->f.apply(p.arity(n)));}
  static double real(V v,double lo,double hi){return number(v,lo,hi);}
  static int count(V v,int lo,int hi){long n=v.count(hi);need(n>=lo);return (int)n;}
  static List<V> list(V v,int lo,int hi){need(v.len()>=lo&&v.len()<=hi);return v.list();}
  static double[] reals(V v,double lo,double hi){return v.list().stream().mapToDouble(x->number(x,lo,hi)).toArray();}
  static int[] counts(V v,int lo,int hi){return v.list().stream().mapToInt(x->count(x,lo,hi)).toArray();}
  static List<String> words(V v){return v.list().stream().map(V::str).collect(Collectors.toList());}
  static String word(V v,String... ok){String s=v.str();need(Arrays.asList(ok).contains(s));return s;}
  static List<List<String>> pairs(V v){return rows(v,2).stream().map(Rules::words).collect(Collectors.toList());}
  static boolean apart(Collection<?> x){return new HashSet<>(x).size()==x.size();}
  static List<Object> out(double... x){return Arrays.stream(x).boxed().collect(Collectors.toList());}
  static List<Object> out(int... x){return Arrays.stream(x).boxed().collect(Collectors.toList());}
  static double less(double a,double b){return exact(a,1,b,-1);}
  static double plus(double... x){double[] v=new double[2*x.length];for(int i=0;i<x.length;i++){v[2*i]=x[i];v[2*i+1]=1;}return exact(v);}
  static double risk(double x){return 1/(1+Math.exp(-x));}
  static Double pct(double a,double b){return V.ratio(100*a,b);}
  static int total(int[] x){return Arrays.stream(x).sum();}
  // Rows of whole numbers in order, each once.
  static final Comparator<List<Integer>> ROW=(a,b)->{for(int i=0;i<a.size();i++){int c=a.get(i).compareTo(b.get(i));if(c!=0)return c;}return 0;};
  static TreeSet<List<Integer>> rowSet(){return new TreeSet<>(ROW);}
  static List<List<Integer>> permute(List<Integer> x,int n){
    if(n==0)return List.of(List.of());
    List<List<Integer>> r=new ArrayList<>();
    for(Integer a:x){List<Integer> rest=new ArrayList<>(x);rest.remove(a);for(List<Integer> p:permute(rest,n-1)){List<Integer> q=new ArrayList<>(List.of(a));q.addAll(p);r.add(q);}}
    return r;
  }
  static List<Integer> range(int a,int b){return IntStream.range(a,b).boxed().collect(Collectors.toList());}
  static boolean near(long k,long n,long printed,long unit){return (2*unit*k+n)/(2*n)==printed;}   // half goes up
  static List<Integer> matching(int n,int printed,int unit){return IntStream.rangeClosed(0,n).filter(k->near(k,n,printed,unit)).boxed().collect(Collectors.toList());}

  static void foundations(){
    op("F06.profile",6,p->{
      double cut=real(p.at(0),-10,10),slope=real(p.at(1),-3,3),at=real(p.at(2),0,5),target=real(p.at(3),.001,.999),h=real(p.at(4),0,4);int n=count(p.at(5),1,6);
      // The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
      double b=(1-2*target)*Math.cosh(h),root=Math.sqrt(b*b+4*(1-target)*target),x=Math.log(b>0?2*target/(root+b):(root-b)/(2*(1-target)));
      double[] rates=new double[n];for(int t=0;t<n;t++){double m=x+slope*(t-at);rates[t]=50*(risk(m-h)+risk(m+h));}
      return obj("center",x-slope*at-cut,"rates",out(rates),"middle",100*risk(x-slope*at));});
    op("F06.steps",1,p->{int[] x=counts(p.at(0),0,1000000);need(x.length>0);return out(IntStream.range(1,x.length).mapToDouble(i->(x[i]-x[i-1])/10.).toArray());});
    op("F02.recover",2,p->{
      int n=count(p.at(0),1,1000);list(p.at(1),1,6);int[] tenths=counts(p.at(1),0,1000);List<Object> fits=new ArrayList<>(),edge=new ArrayList<>();Integer sum=0;
      for(int t:tenths){List<Integer> a=new ArrayList<>(),b=new ArrayList<>();for(int k=0;k<=n;k++){int d=Math.abs(2000*k-2*t*n);if(d<n)a.add(k);if(d==n)b.add(k);}
        fits.add(a);edge.add(b);sum=a.size()==1&&sum!=null?(Integer)(sum+a.get(0)):null;}
      return obj("fits",fits,"boundary",edge,"total",sum);});
    op("F02.splits",2,p->{
      int[] f=counts(p.at(0).arity(3),0,40);int l=count(p.at(1),0,120);need(f[2]>0&&f[0]+f[1]>0);List<Object> rows=new ArrayList<>();TreeSet<Integer> rare=new TreeSet<>();
      for(int a=0;a<=f[0];a++)for(int b=0;b<=f[1];b++){int c=l-a-b;if(c>=0&&c<=f[2]){rows.add(out(a,b,c));rare.add(c);}}
      return obj("count",rows.size(),"total",total(f),"splits",rows,"gaps",out(rare.stream().mapToDouble(c->(double)c/f[2]-(double)(l-c)/(f[0]+f[1])).toArray()));});
    op("F08.bounds",4,p->{
      double c=real(p.at(1),0,1000),h=real(p.at(2),0,10),s=real(p.at(3),0,1),low=-1e300,high=1e300;need(c>h);List<Object> b=new ArrayList<>();list(p.at(0),1,6);
      for(V r:rows(p.at(0),2)){double n=count(r.at(0),2,1000000),y=real(r.at(1),0,100);need(y>s);double lo=Math.log(less(c,h)/plus(y,s))/Math.log(n),hi=Math.log(plus(c,h)/less(y,s))/Math.log(n);b.add(out(lo,hi));low=Math.max(low,lo);high=Math.min(high,hi);}
      return obj("bounds",b,"low",low,"high",high);});
    op("F08.curve",3,p->{double c=real(p.at(0),.01,1000),b=real(p.at(1),.2,3);list(p.at(2),1,6);return obj("at",out(Arrays.stream(counts(p.at(2),1,1000000)).mapToDouble(n->c*Math.pow(n,-b)).toArray()),"cutoff",Math.pow(c,1/b));});
    op("F08.deviations",3,p->{double c=real(p.at(0),.01,1000);list(p.at(1),1,4);list(p.at(2),1,6);double[] b=reals(p.at(1),.2,3);
      return rows(p.at(2),2).stream().map(r->{double n=count(r.at(0),1,1000000),v=real(r.at(1),0,1000);return out(Arrays.stream(b).map(x->Math.abs(c*Math.pow(n,-x)-v)).toArray());}).collect(Collectors.toList());});
    op("F20.reports",2,p->{
      p.at(0).arity(4);Boolean[] known=p.at(0).list().stream().map(v->v.isNull()?null:(Boolean)v.flag()).toArray(Boolean[]::new);boolean nested=p.at(1).flag();
      List<Object> rows=new ArrayList<>(),outs=new ArrayList<>(),differ=new ArrayList<>();int[] n=new int[3];TreeSet<Integer> seen=new TreeSet<>();
      for(int m=0;m<16;m++){
        boolean[] r={(m&8)>0,(m&4)>0,(m&2)>0,(m&1)>0};boolean ok=!nested||(r[0]||!r[1])&&(r[2]||!r[3]);for(int i=0;i<4;i++)if(known[i]!=null&&known[i]!=r[i])ok=false;
        if(!ok)continue;
        boolean same=r[0]&&r[2]||r[1]&&r[3],any=(r[0]||r[1])&&(r[2]||r[3]);List<Object> row=arr(r[0],r[1],r[2],r[3]);rows.add(row);outs.add(arr(m==15,same,any));
        if(m==15)n[0]++;if(same)n[1]++;if(any)n[2]++;if(same!=any)differ.add(row);seen.add((m==15?4:0)+(same?2:0)+(any?1:0));}
      return obj("rows",rows,"outcomes",outs,"counts",out(n),"differ",differ,"distinct",seen.stream().map(c->arr((c&4)>0,(c&2)>0,(c&1)>0)).collect(Collectors.toList()));});
    op("F20.openings",1,p->new HashSet<>(words(p.at(0))).size());
    op("F17.contacts",3,p->{Integer[] jobs=jobs(p.at(1)),areas=jobs(p.at(2));need(jobs.length==areas.length&&!Arrays.asList(jobs).contains(null)&&!Arrays.asList(areas).contains(null));return across(people(p.at(0),jobs.length),jobs,areas);});
    op("F17.assignments",4,p->{
      int k=count(p.at(0),1,5);list(p.at(2),0,12);Integer[] jobs=jobs(p.at(2)),areas=jobs(p.at(3));need(jobs.length==areas.length&&!Arrays.asList(areas).contains(null));List<int[]> e=people(p.at(1),jobs.length);
      List<Integer> blank=range(0,jobs.length).stream().filter(i->jobs[i]==null).collect(Collectors.toList());need(blank.size()<=4);List<Integer> c=new ArrayList<>();
      for(int m=0;m<Math.round(Math.pow(k,blank.size()));m++){int rest=m;for(int i=blank.size()-1;i>=0;i--){jobs[blank.get(i)]=rest%k;rest/=k;}c.add(across(e,jobs,areas));}
      return obj("counts",c,"distinct",new ArrayList<>(new TreeSet<>(c)));});
    op("F10.rates",2,p->{
      double[][] r=rates(p.at(0)),w=rates(p.at(1));need(r.length==w.length);double a=0,m=0,b=0,n=0;Sum s=new Sum();
      for(int i=0;i<r.length;i++){a+=r[i][0];m+=r[i][1];b+=w[i][0];n+=w[i][1];s.add(r[i][0]*w[i][1]/r[i][1]);}
      return obj("overall",a/m,"standardized",s.get()/n,"change",s.get()/n-b/n,"each",out(Arrays.stream(r).mapToDouble(x->x[0]/x[1]).toArray()));});
    op("F11.joint",1,p->{int both=0,strict=0,wide=0;
      for(V r:rows(p.at(0),2)){int[] v=r.list().stream().mapToInt(x->x.isNull()?-1:List.of("no","yes*","yes").indexOf(word(x,"yes","yes*","no"))).toArray();int low=Math.min(v[0],v[1]);if(low>=0)both++;if(low>=1)wide++;if(low>=2)strict++;}
      return obj("both",both,"strict",strict,"inclusive",wide);});
    op("F11.block",4,p->{
      int n=count(p.at(0),0,30),k=count(p.at(3),0,8);int[] l=counts(p.at(1).arity(3),0,8),r=counts(p.at(2).arity(3),0,8);need(k<=total(l)&&k<=total(r)&&total(l)+total(r)-k<=n);TreeSet<List<Integer>> found=rowSet();
      // The four cells without a "no". The other reported pairs need a "no" on at least one side.
      for(int a=0;a<=Math.min(l[0],r[0]);a++)for(int b=0;b<=Math.min(l[0]-a,r[1]);b++)for(int c=0;c<=Math.min(l[1],r[0]-a);c++)for(int d=0;d<=Math.min(l[1]-c,r[1]-b);d++){
        int q=a+b+c+d,right=Math.min(l[0]+l[1]-q,r[2]),below=Math.min(r[0]+r[1]-q,l[2]);if(q<=k&&k<=q+right+below+Math.min(r[2]-right,l[2]-below))found.add(List.of(a,q));}
      return new ArrayList<>(found);});
    op("F11.totals",1,p->{
      TreeSet<List<Integer>> t=rowSet();t.add(List.of(0,0));list(p.at(0),0,6);
      for(V b:p.at(0).list()){list(b,1,12);TreeSet<List<Integer>> next=rowSet();for(V r:rows(b,2)){int[] x=counts(r,0,20);for(List<Integer> s:t)next.add(List.of(s.get(0)+x[0],s.get(1)+x[1]));}t=next;}
      List<List<Integer>> f=new ArrayList<>(t);
      return obj("totals",f,"strict",new ArrayList<>(f.stream().map(x->x.get(0)).collect(Collectors.toCollection(TreeSet::new))),"inclusive",new ArrayList<>(f.stream().map(x->x.get(1)).collect(Collectors.toCollection(TreeSet::new))));});
  }
  static Integer[] jobs(V v){return v.list().stream().map(x->x.isNull()?null:(Integer)count(x,0,20)).toArray(Integer[]::new);}
  static List<int[]> people(V v,int n){
    List<int[]> e=new ArrayList<>();Set<Integer> seen=new HashSet<>();
    for(V r:rows(v,2)){int[] x=counts(r,0,20);need(x[0]<n&&x[1]<n&&x[0]!=x[1]&&seen.add(100*Math.min(x[0],x[1])+Math.max(x[0],x[1])));e.add(x);}
    return e;
  }
  static int across(List<int[]> e,Integer[] jobs,Integer[] areas){return (int)e.stream().filter(x->areas[x[0]].equals(areas[x[1]])&&!jobs[x[0]].equals(jobs[x[1]])).count();}
  static double[][] rates(V v){list(v,1,20);return rows(v,2).stream().map(r->{double a=whole(r.at(0)),n=count(r.at(1),1,1000000);need(a<=n);return new double[]{a,n};}).toArray(double[][]::new);}

  static void applications(){
    op("F15.open",2,p->{Set<Set<String>> tied=pairs(p.at(1)).stream().map(HashSet::new).collect(Collectors.toSet());List<String> x=words(p.at(0)).stream().distinct().collect(Collectors.toList());int n=0;
      for(String a:x)for(String b:x)if(a.compareTo(b)<0&&!tied.contains(Set.of(a,b)))n++;return n;});
    op("F15.followups",3,p->{
      List<V> asked=list(p.at(0),0,5),sent=list(p.at(1),0,5),met=rows(p.at(2),3);keyed(p.at(0),2);asked.forEach(r->whole(r.at(1)));rows(p.at(1),2);need(apart(sent.stream().map(r->{whole(r.at(0));return r.at(1).str();}).collect(Collectors.toList()))&&sent.size()<=asked.size());
      met.forEach(r->{whole(r.at(0));r.at(1).str();r.at(2).str();});List<Integer> found=new ArrayList<>();
      for(List<Integer> m:permute(range(0,asked.size()),sent.size())){
        int n=0;boolean ok=true;
        for(int i=0;i<sent.size();i++){V r=asked.get(m.get(i)),s=sent.get(i);long t=whole(s.at(0));ok&=whole(r.at(1))<t;if(met.stream().anyMatch(d->whole(d.at(0))>t&&d.at(1).str().equals(s.at(1).str())&&d.at(2).str().equals(r.at(0).str())))n++;}
        if(ok)found.add(n);}
      Collections.sort(found);return found;});
    op("C01.ratio",3,p->{double[] x=reals(p,0,1e6);need(Math.min(x[0],x[1])>x[2]);return obj("ratio",x[0]/x[1],"range",out(less(x[0],x[2])/plus(x[1],x[2]),plus(x[0],x[2])/less(x[1],x[2])));});
    op("C02.scores",4,p->{
      list(p.at(0),1,20);list(p.at(3),1,8);double alpha=share(p.at(1));List<List<String>> e=pairs(p.at(0));if(!p.at(2).flag())e=new ArrayList<>(new LinkedHashSet<>(e));
      Map<String,Double> known=new HashMap<>();for(List<String> x:e)for(String a:x)walk(a,e,alpha,known,new HashSet<>());
      return words(p.at(3)).stream().map(a->{need(known.containsKey(a));return known.get(a);}).collect(Collectors.toList());});
    op("C02.odds",2,p->{list(p.at(0),0,10);double s=plus(reals(p.at(0),-20,20)),b=share(p.at(1));need(b>0&&b<1);return obj("log_odds_change",s,"odds_ratio",Math.exp(s),"new_pct",100*risk(Math.log(b/(1-b))+s));});
    op("C04.retention",3,p->{double a=whole(p.at(0)),n=count(p.at(1),1,1000000);need(a<=n);return obj("calculated_pct",100*a/n,"hazard_ratio",Math.exp(real(p.at(2),-20,20)));});
    op("C04.histories",2,p->{
      int people=count(p.at(0),0,40);list(p.at(1),1,7);int[] seen=counts(p.at(1),0,40);TreeSet<List<Integer>> now=rowSet(),end=rowSet();now.add(List.of(people,0));
      for(int w=0;w<seen.length;w++){TreeSet<List<Integer>> next=rowSet();
        for(List<Integer> s:now){int never=s.get(0),once=s.get(1),often=people-never-once;
          for(int fresh=0;fresh<=Math.min(never,seen[w]);fresh++)for(int second=0;second<=Math.min(once,seen[w]-fresh);second++)if(seen[w]-fresh-second<=often){next.add(List.of(never-fresh,once+fresh-second));if(w==seen.length-1&&fresh==never)end.add(List.of(often+second,fresh));}}
        now=next;}
      return new ArrayList<>(end);});
    op("C05.top",5,p->{
      list(p.at(0),1,12);List<String> who=names(p.at(0)),other=names(p.at(2));need(who.size()==other.size()&&who.containsAll(other));boolean[][] g=graph(who,rows(p.at(1),2),true);int k=count(p.at(3),0,12);boolean dense=p.at(4).flag();
      int[] n=new int[who.size()];for(boolean[] r:g)for(int j=0;j<n.length;j++)if(r[j])n[j]++;List<String> a=new ArrayList<>(),b=new ArrayList<>();
      for(int i=0;i<n.length;i++){int v=n[i];IntStream higher=Arrays.stream(n).filter(x->x>v);if(v>0&&(dense?higher.distinct():higher).count()<k){a.add(who.get(i));b.add(other.get(i));}}
      a.sort(TEXT);b.sort(TEXT);return obj("incoming",Arrays.stream(n).filter(x->x>0).boxed().sorted(Comparator.reverseOrder()).collect(Collectors.toList()),"first",a,"second",b,"both",a.stream().filter(b::contains).collect(Collectors.toList()));});
    op("C05.between",2,p->{
      list(p.at(0),0,7);List<String> who=names(p.at(0));boolean[][] g=graph(who,rows(p.at(1),2),true);int m=who.size();int[][] d=new int[m][];double[][] ways=new double[m][m];double[] score=new double[m];
      for(int s=0;s<m;s++){d[s]=steps(g,s);ways[s][s]=1;for(int k=1;k<m;k++)for(int v=0;v<m;v++)if(d[s][v]==k)for(int u=0;u<m;u++)if(d[s][u]==k-1&&g[u][v])ways[s][v]+=ways[s][u];}
      for(int s=0;s<m;s++)for(int t=0;t<m;t++)for(int v=0;v<m;v++)if(s!=t&&s!=v&&t!=v&&d[s][t]>0&&d[s][v]>0&&d[v][t]>0&&d[s][v]+d[v][t]==d[s][t])score[v]+=ways[s][v]*ways[v][t]/ways[s][t];
      return out(score);});
    op("C06.inflow",3,p->{long h=whole(p.at(1)),c=count(p.at(2),1,1000000),s=0;for(V v:p.at(0).list()){need(whole(v)>=c);s+=whole(v);}int n=p.at(0).len();return obj("origins_at_threshold",n,"origins_with_arrivals",arr(n,n+(c>1?h:0)),"students",arr(s,s+h*(c-1)));});
    op("C06.minimum",2,p->{long n=count(p.at(0),1,20000);list(p.at(1),1,5);return Arrays.stream(counts(p.at(1),1,1000)).mapToObj(s->n*(s-1)/(100L*s)+1).collect(Collectors.toList());});
    op("C06.scores",5,p->{
      long cut=whole(p.at(1));double beta=real(p.at(2),-1,1);boolean in=p.at(4).flag();Map<String,List<String>> near=new HashMap<>();Set<List<String>> seen=new HashSet<>();list(p.at(3),0,8);
      for(V r:rows(p.at(0),3)){String a=r.at(0).str(),b=r.at(1).str();need(!a.equals(b)&&seen.add(List.of(a,b)));if(whole(r.at(2))>=cut)near.computeIfAbsent(in?b:a,k->new ArrayList<>()).add(in?a:b);}
      Function<String,List<String>> at=v->near.getOrDefault(v,List.of());return words(p.at(3)).stream().map(v->at.apply(v).size()+beta*at.apply(v).stream().mapToInt(u->at.apply(u).size()).sum()).collect(Collectors.toList());});
    op("C06.qualify",2,p->{long c=whole(p.at(1));return p.at(0).list().stream().mapToLong(A::whole).filter(x->x>=c).count();});
    op("C07.net",2,p->p.at(0).count()-p.at(1).count());
  }
  // One for the person and alpha for each step further down. A circle has no end.
  static double walk(String a,List<List<String>> e,double alpha,Map<String,Double> known,Set<String> above){
    need(!above.contains(a));if(known.containsKey(a))return known.get(a);
    above.add(a);Sum s=new Sum();for(List<String> x:e)if(x.get(0).equals(a))s.add(walk(x.get(1),e,alpha,known,above));above.remove(a);known.put(a,1+alpha*s.get());return known.get(a);
  }

  static void health(){
    op("C09.gaps",2,p->{list(p.at(0),1,20);double h=real(p.at(1),0,100);double[][] x=rows(p.at(0),2).stream().map(r->reals(r,-1e9,1e9)).toArray(double[][]::new);return obj("differences",out(Arrays.stream(x).mapToDouble(r->less(r[0],r[1])).toArray()),"minimum_first",exact(x[0][0],1,x[0][1],-1,h,-2));});
    op("C09.partial",3,p->{double b=real(p.at(0),-1e6,1e6),s=real(p.at(1),1e-3,1e6);int n=count(p.at(2),3,1000000);return b/Math.hypot(b,Math.sqrt(n-2)*s);});
    op("C23.sizes",2,p->{int[] f=counts(p.at(0).arity(2),1,1000000);int l=(int)whole(p.at(1));return obj("printed_gap",Math.abs(f[0]-f[1]),"size_ratios",out((double)l/f[0],(double)l/f[1]),"possible_overlap",arr(0,Math.min(l,Math.min(f[0],f[1]))));});
    op("C23.rate",2,p->{long a=whole(p.at(0)),n=whole(p.at(1));need(a<=n);return V.ratio(a,n);});
    op("C10.contrast",6,p->{
      double a=number(p.at(0)),s=real(p.at(1),.001,100),b=number(p.at(2)),t=real(p.at(3),.001,100),z=real(p.at(4),.01,100),d=less(a,b),q=less(s,t);list(p.at(5),0,10);List<Object> o=new ArrayList<>();
      for(double r:reals(p.at(5),-1,1)){double v=q*q+2*less(1,r)*s*t;o.add(V.ratio(Math.abs(d),Math.sqrt(v)));}
      return obj("difference",d,"absolute_z",o,"critical_rho",(s*s+t*t-d/z*(d/z))/(2*s*t));});
    op("C12.reverse",1,p->{list(p.at(0),1,20);double[] x=reals(p.at(0),-1e6,100);need(Arrays.stream(x).allMatch(v->v<100));return obj("remaining",out(Arrays.stream(x).map(v->less(100,v)).toArray()),"reversed",out(Arrays.stream(x).map(v->100*v/less(100,v)).toArray()));});
    op("C16.bounds",4,p->{list(p.at(0),1,10);double[] t=reals(p.at(0),-1e9,1e9);double r=number(p.at(1)),a=real(p.at(2),0,1e6),b=real(p.at(3),0,1e6),c=plus(t),lo=Math.abs(less(a,b));double[] all=Arrays.copyOf(t,t.length+1);all[t.length]=r;return obj("change",c,"reference_contrast",plus(all),"se",out(lo,plus(a,b)),"cap",V.ratio(Math.abs(c),lo));});
    op("C16.overlap",3,p->{int n=(int)whole(p.at(0)),b=(int)whole(p.at(2)),a=count(p.at(1),0,3000000)-2*n;need(a>=0&&a<=n&&b<=n);return Stream.of(Math.min(a,b),Math.max(0,a+b-n)).map(x->out(x,a-x,b-x)).collect(Collectors.toList());});
    op("C15.roles",1,p->{Set<String> r=new HashSet<>();for(V v:rows(p.at(0),2)){String k=word(v.at(0),"child","association"),d=word(v.at(1),"monthly","fortnightly");if(k.equals("association")||d.equals("fortnightly"))r.add(k);}return r.size();});
    op("C15.curves",5,p->{
      int a=count(p.at(0),0,100),step=count(p.at(1),0,10),last=count(p.at(2),1,30),at=count(p.at(3),0,30);need(at<last);list(p.at(4),0,8);List<Object> o=new ArrayList<>();
      for(int t:counts(p.at(4),0,50)){IntUnaryOperator y=d->a*d-d*d+step*t*d;int top=IntStream.rangeClosed(0,last).map(y).max().getAsInt();o.add(arr(out(IntStream.rangeClosed(0,last).filter(d->y.applyAsInt(d)==top).toArray()),y.applyAsInt(at+1)-y.applyAsInt(at)));}
      return o;});
    op("C11.means",2,p->{int least=count(p.at(1),0,30);list(p.at(0),1,20);Mean own=new Mean(),all=new Mean();for(V r:p.at(0).list()){list(r,Math.max(1,least),30);int[] x=counts(r,0,100);own.add((double)total(x)/x.length);for(int v:x)all.add(v);}return arr(own.get(),all.get());});
    op("C11.values",2,p->{list(p.at(0),0,10);double s=real(p.at(1),-20,20);return out(Arrays.stream(reals(p.at(0),-20,20)).map(c->Math.exp(less(s,c))).toArray());});
    op("C11.interval",4,p->{double v=real(p.at(0),0,1000),h=real(p.at(1),0,100),b=real(p.at(2),-20,20),k=real(p.at(3),0,10);need(v>h);return out(Math.log(less(v,h))-b-k,Math.log(plus(v,h))-b+k);});
  }

  static void relations(){
    op("F12.gaps",2,p->{
      boolean mixed=p.at(1).flag();Mean base=new Mean(),low=new Mean(),high=new Mean(),all=new Mean();
      for(V r:rows(p.at(0),3)){int v=count(r.at(0),0,1000);boolean f=r.at(1).flag();String h=r.at(2).isNull()?null:word(r.at(2),"low","high");if(h==null){if(f)base.add(v);}else if(mixed||!f){all.add(v);(h.equals("low")?low:high).add(v);}}
      return obj("route",minus(all.get(),base.get()),"helper",minus(high.get(),low.get()));});
    op("R05.tables",6,p->{
      int n=count(p.at(0),2,400);int[] r=counts(new V(p.list().subList(1,5)),0,100);int asked=count(p.at(5),0,400),same=0;List<List<Integer>> o=new ArrayList<>();
      for(int s=1;s<n;s++)for(int a:matching(s,r[2],100))for(int b:matching(n-s,r[3],100))if(a+b>0&&near(a+b,n,r[0],100)&&near(a,a+b,r[1],100)){o.add(List.of(s,a,b));if(s==asked)same++;}
      return obj("candidates",o,"count",o.size(),"low",o.isEmpty()?null:o.get(0).get(0),"high",o.isEmpty()?null:o.get(o.size()-1).get(0),"asked",same);});
    op("R05.sum",1,p->p.at(0).list().stream().mapToLong(A::whole).sum());
    op("R07.status",4,p->{long[] x=p.list().stream().mapToLong(A::whole).toArray();need(x[0]<x[2]&&x[2]<=x[3]);return x[2]>x[1]?"compatible":x[3]<=x[1]?"conflict":"unknown";});
    op("R07.flows",4,p->{List<List<String>> e=rows(p.at(0),4).stream().map(Rules::words).collect(Collectors.toList());List<String> k=words(p.at(1));String a=p.at(2).str(),b=p.at(3).str();return e.stream().filter(x->x.get(0).equals("transfer")&&k.contains(x.get(1))&&x.get(2).equals(a)&&x.get(3).equals(b)).count();});
    op("R08.losses",3,p->{
      int g=count(p.at(0),2,4);int[][] old={counts(p.at(1),0,7),counts(p.at(2),0,7)};long[][] n=new long[2][2*g+1];Map<String,Object> o=new LinkedHashMap<>();
      for(int k=0;k<2;k++){int[] x=old[k];need(x.length==2*g&&Arrays.stream(x).distinct().count()==2*g);for(int i=0;i<2*g;i++)need(x[i]<2*g&&allowed(i,x[i],g,k==0));lost(0,0,0,g,k==0,x,n[k]);}
      for(int i=0;i<=2*g;i++)for(int j=0;j<=2*g;j++)if(n[0][i]*n[1][j]>0)o.put(i+","+j,n[0][i]*n[1][j]);
      return o;});
    op("R08.counts",4,p->{int n=count(p.at(0),1,3000);List<List<Integer>> c=IntStream.range(1,4).mapToObj(i->matching(n,count(p.at(i),0,1000),1000)).collect(Collectors.toList()),o=new ArrayList<>();for(int a:c.get(0))for(int b:c.get(1))if(c.get(2).contains(n-a-b))o.add(List.of(a,b,n-a-b));return o;});
    op("R13.adjusted",2,p->{double o=share(p.at(0)),c=share(p.at(1));need(c<1);
      // Six places, and a value in the middle goes up. Decided on the numbers as written, since a float moves the middle.
      BigDecimal rest=BigDecimal.ONE.subtract(written(c)),top=written(o).subtract(written(c)).movePointRight(8).multiply(new BigDecimal(2)).add(rest);
      return obj("pct",100*less(o,c)/less(1,c),"rounded",top.divide(rest.multiply(new BigDecimal(2)),0,java.math.RoundingMode.FLOOR).movePointLeft(6).doubleValue());});
    op("R13.mass",4,p->{
      double q=share(p.at(0)),c=share(p.at(1)),o=share(p.at(2)),k=real(p.at(3),-1,1);need(q!=.5);double[] a=cells(q,c,o),b=cells(q,c,exact(c,1,k,1,k,-c));Sum s=new Sum();for(int i=0;i<4;i++)s.add(Math.abs(a[i]-b[i]));
      return obj("p2",exact(c,1,q,1,1,-1)/exact(q,2,1,-1),"tables",arr(out(a),out(b)),"shifted",s.get()/2);});
    op("R13.marks",1,p->{List<Integer> r=p.at(0).list().stream().map(x->x.list().stream().mapToInt(V::bit).sum()).collect(Collectors.toList());return obj("rows",r,"total",r.stream().mapToInt(x->x).sum());});
    op("R13.change",1,p->100*Math.expm1(real(p.at(0),-20,20)));
    op("R22.compare",2,p->{
      String[][][] x=new String[2][][];for(int k=0;k<2;k++)x[k]=rows(p.at(k),2).stream().map(r->r.list().stream().map(v->word(v,"+","-","ns","?")).toArray(String[]::new)).toArray(String[][]::new);need(x[0].length==x[1].length);List<Object> o=new ArrayList<>();
      for(int m=0;m<4;m++){int[] n=new int[3];for(int i=0;i<x[0].length;i++)for(int j=0;j<2;j++){String a=x[0][i][m>1?1-j:j],b=x[1][i][j];if(m%2==1)a=a.equals("+")?"-":a.equals("-")?"+":a;if(!b.equals("?"))n[a.equals("?")?2:a.equals(b)?0:1]++;}o.add(out(n));}
      return o;});
    op("R03.weights",4,p->{
      list(p.at(0),1,6);list(p.at(3),1,10);double[] l=reals(p.at(0),0,1),k=reals(p.at(1),0,1),b=reals(p.at(3),0,1);int miss=count(p.at(2),0,3),n=k.length+miss;need(n>0);int[] c=new int[3];double lo=2,hi=-1;
      for(int m=0;m<Math.round(Math.pow(l.length,miss));m++){double[] x=Arrays.copyOf(k,n),v=new double[2*(n+b.length)];for(int i=0,r=m;i<miss;i++,r/=l.length)x[k.length+i]=l[r%l.length];
        for(int i=0;i<n;i++){v[2*i]=x[i];v[2*i+1]=b.length;}for(int i=0;i<b.length;i++){v[2*(n+i)]=b[i];v[2*(n+i)+1]=-n;}c[1+(int)Math.signum(exact(v))]++;lo=Math.min(lo,plus(x)/n);hi=Math.max(hi,plus(x)/n);}
      return obj("range",out(lo,hi),"counts",out(c),"other",plus(b)/b.length);});
    op("R03.variance",1,p->{list(p.at(0),2,50);long s=0,q=0,n=p.at(0).len();for(int x:counts(p.at(0),0,1000)){s+=x;q+=x*x;}double a=(double)(n*q-s*s)/(n*n),b=(double)(n*q-s*s)/(n*(n-1));return obj("variances",out(a,b),"sd",out(Math.round(Math.sqrt(a)*1000)/1000.,Math.round(Math.sqrt(b)*1000)/1000.));});
  }
  static boolean allowed(int i,int j,int g,boolean within){return i!=j&&(i/g==j/g)==within;}
  static void lost(int i,int taken,int gone,int g,boolean within,int[] old,long[] n){
    if(i==2*g){n[gone]++;return;}
    for(int j=0;j<2*g;j++)if((taken&1<<j)==0&&allowed(i,j,g,within))lost(i+1,taken|1<<j,gone+(old[i]==j?0:1),g,within,old,n);
  }
  // Four cells times 2(2q-1), so that nothing is divided before the signs are known.
  static double[] cells(double q,double c,double a){
    double[] both={a,q,a,q,q,q,q,q,a,-1,c,1,q,-2};double[][] base={{},{q,q,q,q,q,q,q,q,q,-2},{c,2,q,2,1,-2},{a,q,a,q,a,q,a,q,a,-2}};double[] o=new double[4];
    for(int k=0;k<4;k++){double[] v=Arrays.copyOf(base[k],base[k].length+both.length);for(int i=0;i<both.length;i++)v[base[k].length+i]=i%2==0&&k>0?-both[i]:both[i];o[k]=100000*(exact(v)/(2*exact(q,2,1,-1)));need(o[k]>=0);}
    return o;
  }

  static void bridges(){
    op("R23.compare",2,p->{
      List<V> r=p.at(0).list(),c=p.at(1).list();need(r.size()==c.size());List<Object> o=new ArrayList<>();
      for(int i=0;i<r.size();i++){String s=word(c.get(i),"higher","lower","unclear");if(r.get(i).isNull()){o.add(null);continue;}V x=r.get(i).arity(2);boolean same=word(x.at(0),"higher","lower").equals(word(x.at(1),"higher","lower"));o.add(s.equals(same?"higher":"lower"));}
      return o;});
    op("R23.tally",2,p->{List<String> in=new ArrayList<>(),to=new ArrayList<>();String who=p.at(1).str();for(V w:p.at(0).list()){List<List<String>> e=pairs(w);need(apart(e));for(List<String> x:e){need(!x.get(0).equals(x.get(1)));if(x.get(1).equals(who))in.add(x.get(0));if(x.get(0).equals(who))to.add(x.get(1));}}
      return out(in.size(),to.size(),new HashSet<>(in).size(),new HashSet<>(to).size());});
    op("R24.friend",1,p->p.at(0).isNull()?null:(Boolean)(count(p.at(0),1,6)>3));
    op("R24.contrast",4,p->{double d=less(number(p.at(0)),number(p.at(1))),a=real(p.at(2),0,1e6),b=real(p.at(3),0,1e6),lo=Math.abs(less(a,b)),hi=plus(a,b);return obj("egoMinusAlter",d,"se",out(lo,hi),"absRatio",arr(V.ratio(Math.abs(d),hi),V.ratio(Math.abs(d),lo)));});
    op("R25.turnover",4,p->{int n=count(p.at(0),1,1000000);long seen=whole(p.at(1)),same=whole(p.at(2)),other=whole(p.at(3));need(other<=same&&same<=seen&&seen<=n);long c=seen-same+other;
      return obj("sameNames",same-other,"differentSize",seen-same,"changed",c,"sameSizePct",pct(other,same),"completePct",pct(c,seen),"missing",n-seen,"allPctIfMissingBinary",arr(pct(c,n),pct(c+n-seen,n)));});
    op("R25.lists",2,p->{int k=count(p.at(0),0,12),m=count(p.at(1),0,12);need(k<=m);int[] n=new int[k+1];for(int s=0;s<1<<m;s++)if(Integer.bitCount(s)==k)n[Integer.bitCount(s&(1<<k)-1)]++;return out(n);});
    op("R26.capped",2,p->{list(p.at(0),2,20);int[] c=counts(p.at(0),0,1000000);double w=real(p.at(1),0,100);int n=total(c);long s=0;for(int i=0;i<c.length;i++)s+=(long)i*c[i];Double x=pct(c[c.length-1],n);return obj("people",n,"nominations",s,"unweightedPct",x,"weightedMinusUnweightedPp",minus(w,x));});
    op("R26.changes",5,p->{
      list(p.at(0),0,7);List<String> all=names(p.at(0));List<List<Integer>> sets=new ArrayList<>();
      for(int k=1;k<3;k++){int shown=0;for(String s:names(p.at(k))){need(all.contains(s));shown|=1<<all.indexOf(s);}V f=p.at(k+2);Boolean more=f.isNull()?null:(Boolean)f.flag();List<Integer> x=new ArrayList<>();for(int m=0;m<1<<all.size();m++)if((m&shown)==shown&&(more==null||more==(m!=shown)))x.add(m);sets.add(x);}
      TreeSet<Integer> o=new TreeSet<>();for(int a:sets.get(0))for(int b:sets.get(1))o.add(Integer.bitCount(a^b));return new ArrayList<>(o);});
  }

  static void comparisons(){
    op("F04.unions",2,p->{int a=count(p.at(0),0,1000),b=count(p.at(1),0,1000);return range(Math.max(a,b),a+b+1);});
    op("R28.paths",1,p->{int n=count(p.at(0),1,4);return permute(range(0,n),n).stream().map(o->range(0,n+1).stream().map(k->range(0,n).stream().map(e->o.indexOf(e)<k?1:0).collect(Collectors.toList())).collect(Collectors.toList())).collect(Collectors.toList());});
    op("R29.concentration",1,p->{
      list(p.at(0),2,30);double[] x=reals(p.at(0),0,1e9);if(Arrays.stream(x).allMatch(v->v==0))return null;Mean m=new Mean();
      for(int i=0;i<x.length;i++){Mean s=new Mean();for(int j=0;j<x.length;j++){double top=Math.max(x[i],x[j]);if(i!=j&&top>0)s.add(x[i]/top/(x[i]/top+x[j]/top));}m.add((s.get()-.5)*(s.get()-.5));}
      return m.get();});
    op("R30.losses",1,p->{list(p.at(0),0,50);double[] x=reals(p.at(0),-1e9,1e9);return out(plus(Arrays.stream(x).map(Math::abs).toArray()),exact(Arrays.stream(x).flatMap(e->DoubleStream.of(e,e)).toArray()));});
  }

  static void corrections(){
    op("R31_X03.increment",3,p->{double a=share(p.at(0)),b=share(p.at(1));for(V f:p.at(2).arity(4).list())need(f.flag());need(a<=b);return less(b,a);});
    op("R15.times",1,p->{list(p.at(0),0,10);return p.at(0).list().stream().map(t->{list(t,1,10);return Math.exp(plus(reals(t,-20,20)));}).collect(Collectors.toList());});
    op("R15.months",4,p->{double c=real(p.at(0),-20,20),s=real(p.at(1),-1,1),age=real(p.at(2),0,80);list(p.at(3),1,6);double[] t=rows(p.at(3),2).stream().mapToDouble(r->real(r.at(0),-.05,.05)*age*age/count(r.at(1),1,1000000)).toArray();double b=exact(c,1,s,age);return obj("ageTerm",out(t),"months",out(Arrays.stream(t).map(x->Math.exp(b+x)).toArray()));});
    op("R32.risk",2,p->{double r=real(p.at(0),0,100),b=share(p.at(1));need(r>0&&b>0&&exact(r,b,1,-1)<=0);return out(100*exact(r,b),100*exact(r,b,1,-b));});
    op("R32.range",1,p->{list(p.at(0),1,20);return rows(p.at(0),3).stream().map(r->{double[] x=reals(r,-1e9,1e9);need(x[1]<=x[2]);return out(less(x[1],x[0]),less(x[2],x[0]));}).collect(Collectors.toList());});
  }

  public static void main(String[] a)throws Exception{
    Map<String,Runnable> groups=new LinkedHashMap<>();groups.put("foundations",Rules::foundations);groups.put("applications",Rules::applications);groups.put("health",Rules::health);groups.put("relations",Rules::relations);groups.put("bridges",Rules::bridges);groups.put("comparisons",Rules::comparisons);groups.put("corrections",Rules::corrections);
    groups.forEach((g,f)->{Set<String> before=new HashSet<>(OPS.keySet());f.run();for(String k:OPS.keySet())if(!before.contains(k))HOME.put(k,g);on("extra."+g,x->{x.arity(2);String k=x.at(0).str();need(g.equals(HOME.get(k)));return OPS.get(k).apply(x.at(1));});});
    serve();
  }
}
