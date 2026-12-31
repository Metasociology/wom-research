// Fourteen comparisons of health studies. A request is [operation, parameters].
using System;using System.Collections.Generic;using System.Linq;
class Rules:A{
 static Dictionary<string,Func<V,object>> group;
 static void Op(string name,int n,Func<V,object> f){group[name]=p=>{p.Arity(n);return f(p);};}
 static void One(string name,Func<V,object> f){Op(name,1,p=>f(p[0]));}
 static object[] Arr(params object[] x){return x;}
 static object[] Out(IEnumerable<long> x){return x.Select(v=>(object)v).ToArray();}
 // A value that f refuses gives null.
 static object Loose(Func<object> f){try{return f();}catch(Reject){return null;}}
 static double Wide(V v){return Number(v,-1e300,1e300);}
 static long Code(V v,long lo,long hi){double d=Number(v,lo,hi);Need(d==Math.Floor(d));return (long)d;}
 static long? Some(V v,long lo,long hi){return v.IsNull?(long?)null:Code(v,lo,hi);}
 static bool? Known(V v){return v.IsNull?(bool?)null:v.Flag;}
 static string Of(V v,params string[] words){var s=v.Text;Need(words.Contains(s));return s;}
 static readonly string[] stars={"","*","**","***"},plus={"","+","*","**","***"};
 static double Printed(V v,int k){double x=Number(v,-1e6,1e6),t=Math.Pow(10,k);Need(Math.Round(x*t)/t==x);return x;}
 static double[] Printed(V v,int n,int k){return v.Arity(n).L.Select(x=>Printed(x,k)).ToArray();}
 static double Less(double a,double b){return Exact(a,1,b,-1);}
 static List<KeyValuePair<string,T>> Table<T>(V v,Func<V,T> f){var m=new List<KeyValuePair<string,T>>();foreach(var e in v.M){Need(e.Key!="");m.Add(new KeyValuePair<string,T>(e.Key,f(e.Value)));}return m;}
 static Obj Record(IEnumerable<KeyValuePair<string,object>> m){return new Obj(m.SelectMany(e=>new object[]{e.Key,e.Value}).ToArray());}
 class Mark{public double X;public string M;public bool Star{get{return M.StartsWith("*",StringComparison.Ordinal);}}}
 static Mark Marked(V v,string[] marks){v.Arity(2);return new Mark{X=Wide(v[0]),M=Of(v[1],marks)};}

 static void H01(){One("marks",v=>{
  var r=v.Arity(4).L.Select(x=>Marked(x,stars)).ToArray();var up=r.Skip(1).Select(m=>m.Star&&m.X>0).ToArray();bool both=up[0]&&up[1];
  return Arr(r[0].Star,up[0],up[1],up[2],null,new Obj("1a",both?(object)true:null,"1b",both?(object)false:null));
 });}
 static void H03(){
  One("deficit",v=>{var x=Printed(v,6,5);return Arr(x[0]<0&&x[1]<0&&x[2]>0,Exact(x[2],1,x[3],1),x[4]<0,x[5]>0);});
  One("family",v=>{v.Arity(2);return Whole(v[1])-Whole(v[0]);});
 }
 static void H07(){
  One("means",v=>{var x=Printed(v,4,6);double a=Less(x[1],x[0]),b=Less(x[3],x[2]);return Arr(a,b,Math.Abs(b)>Math.Abs(a));});
  One("lost",v=>{v.Arity(3);return Arr(Code(v[0],0,10000000),Number(v[1],0,100),Number(v[2],0,100),null);});
 }
 static void H10(){One("dimensions",v=>{
  v.Arity(5);var n=v.L.Take(3).Select(Whole).ToArray();double p=Number(v[3]),q=Number(v[4]);
  return Arr(n.Sum(),p>0&&q<0,Math.Abs(p)<1&&Math.Abs(q)<1,null,n.SequenceEqual(new long[]{5,3,5})?Arr("PRQ","NRQ","shared_activities"):null);});}
 static void H13(){
  Op("single",2,p=>Loose(()=>{var r=Marked(p[0],stars);var u=Of(p[1],"IRR","B");double line=u=="IRR"?1:0;Need(line==0||r.X>0);return Arr(u,r.X,r.M,r.X==line?"equal":r.X>line?"above":"below",null);}));
  One("pairs",v=>{var t=Table(v,x=>Marked(x,stars));
   foreach(var e in t){var u=e.Key.Split('/').Last();Need((e.Key.StartsWith("M/",StringComparison.Ordinal)||e.Key.StartsWith("F/",StringComparison.Ordinal))&&(u=="B"||u=="IRR"&&e.Value.X>0));}
   var women=t.Where(e=>e.Key[0]=='F').ToDictionary(e=>e.Key.Substring(2),e=>e.Value.M,StringComparer.Ordinal);var men=t.Where(e=>e.Key[0]=='M').ToList();Need(men.All(e=>women.ContainsKey(e.Key.Substring(2))));
   return Record(men.Select(e=>new KeyValuePair<string,object>(e.Key.Substring(2),Arr(e.Value.M,women[e.Key.Substring(2)],null))));});
 }

 class Site{public long Id,Sum;public string Place;public long? People;}
 static Site At(V v,long lo,long hi){v.Arity(4);return new Site{Id=Code(v[0],lo,hi),Place=Of(v[1],"street","park","high","center"),People=Some(v[2],1,50),Sum=Code(v[3],0,6)};}
 class Group{public string Place;public List<Site> Sites;public long Known,Blank,Marks;public long? People;}
 static List<Group> Places(V rows,bool join,long? total){
  Need(rows.Len>0);var s=rows.L.Select(r=>At(r,1,26)).ToList();Need(s.Select(x=>x.Id).Distinct().Count()==s.Count);
  var g=s.GroupBy(x=>join&&x.Place=="center"?"high":x.Place).Select(x=>new Group{Place=x.Key,Sites=x.ToList(),Known=x.Sum(y=>y.People??0),Blank=x.Count(y=>y.People==null),Marks=x.Sum(y=>y.Sum)}).ToList();
  foreach(var x in g)x.People=x.Blank>0?(long?)null:x.Known;
  if(total!=null){var park=g.FirstOrDefault(x=>x.Place=="park");Need(park!=null&&(park.Blank>0?total>=park.Known+park.Blank:total==park.Known));park.People=total;}
  return g;
 }
 static long HalfUp(long a,long b){return (2*a+b)/(2*b);}
 static object PerPlace(V p,Func<Group,object> f){return Record(Places(p[0],p[1].Flag,Some(p[2],1,50)).Select(g=>new KeyValuePair<string,object>(g.Place,f(g))));}
 static void H15(){
  Op("sites",3,p=>PerPlace(p,g=>{double n=g.Sites.Count;return Arr(g.Sites.Count,g.Marks,g.Marks/n,g.Sites.Count(x=>x.Sum>2),g.Known,g.Blank,g.People/n);}));
  Op("figure",3,p=>PerPlace(p,g=>{int n=g.Sites.Count;return Arr(HalfUp(100*g.Marks,n)/100.0,g.People==null?null:(object)(HalfUp(10*g.People.Value,n)/10.0));}));
  Op("people",2,p=>{var total=Some(p[1],1,50);var g=Places(p[0],true,total);Need(total==null||g.First(x=>x.Place=="park").Blank==1);
   return Record(g.Select(x=>new KeyValuePair<string,object>(x.Place,x.People==null?Arr(null,null):Arr(x.Sites.Sum(s=>s.Sum*(s.People??x.People.Value-x.Known)),x.People))));});
  One("layout",v=>{v.Arity(2);return Layout(v.L.Select(Words).ToArray());});
  Op("agree",2,p=>Agree(Read(p[0]),Read(p[1])));
 }
 class Word{public double X,Y;public string T;}
 static List<Word> Words(V page){Need(page.Len>0);return page.L.Select(w=>{w.Arity(3);return new Word{X=Number(w[0],-1e6,1e6),Y=Number(w[1],-1e6,1e6),T=w[2].Text};}).ToList();}
 // The number that ASCII digits write. Another text gives null.
 static long? Digits(string t){if(t==""||t.Any(c=>c<'0'||c>'9'))return null;t=t.TrimStart('0');return t==""?0:t.Length>15?long.MaxValue:long.Parse(t);}
 static bool Near(double a,double b,double d){return Math.Abs(a-b)<d;}
 static long? Cell(IEnumerable<Word> row,double x){var w=row.Where(z=>Near(z.X,x,.2)).ToList();if(w.Count==0)return null;Need(w.Count==1&&Digits(w[0].T)!=null);return Digits(w[0].T);}
 static object Layout(List<Word>[] raw){
  Func<string,Word> only=t=>{var hit=raw[0].Where(w=>w.T==t).ToList();Need(hit.Count==1);return hit[0];};
  Word a=only("A"),z=only("SUM");double ux=(z.X-a.X)/6,uy=(z.Y-a.Y)/6,size=ux*ux+uy*uy;Need(size>0);
  // Moves A to zero and turns the page so that one step to the right is the distance of two columns.
  Func<Word,Word> turn=w=>{double p=w.X-a.X,q=w.Y-a.Y;return new Word{X=(p*ux+q*uy)/size,Y=(q*ux-p*uy)/size,T=w.T};};
  var column=new[]{"A","B","C","D","E","F","SUM"}.Select(t=>turn(only(t))).ToArray();for(int i=0;i<7;i++)Need(Near(column[i].X,i,.2)&&Math.Abs(column[i].Y)<.15);
  double count=turn(only("Participants")).X,place=turn(only("Gathering/interview")).X;var pages=raw.Select(p=>p.Select(turn).ToList()).ToArray();
  var left=pages[0].Where(w=>w.T=="location"&&w.X<count).Select(w=>w.X).ToList();Need(left.Count==1&&left[0]<count-1&&count<-1&&column[6].X+2<place);
  var found=new List<Tuple<long,object[]>>();
  for(int page=0;page<2;page++){
   var anchors=pages[page].Where(w=>Digits(w.T)!=null&&Near(w.X,left[0],.2)&&(page==1||w.Y>.2)).ToList();Need(anchors.Count>0);
   foreach(var at in anchors){long site=Digits(at.T).Value;Need(site<1000000000);
    var row=pages[page].Where(w=>Near(w.Y,at.Y,.16)).ToList();var n=Cell(row,count);var marks=column.Take(6).Select(c=>Cell(row,c.X)).ToList();
    Need((n==null||n>=1&&n<=50)&&marks.All(m=>m==null||m==1)&&Cell(row,column[6].X)==marks.Count(m=>m==1));
    var words=string.Join(" ",row.Where(w=>Near(w.X,place,1.28)).OrderBy(w=>w.X).Select(w=>w.T));int k=Array.IndexOf(new[]{"Public park","Park (in high-rise)","Senior center","Neighborhood street"},words);Need(k>=0);
    found.Add(Tuple.Create(site,Arr(site,new[]{"park","high","center","street"}[k],n,marks.Count(m=>m==1))));}
  }
  return found.OrderBy(r=>r.Item1).Select(r=>(object)r.Item2).ToArray();
 }
 static List<Site> Read(V v){return v.L.Select(x=>At(x,0,999999999)).ToList();}
 static object Agree(List<Site> a,List<Site> b){
  var i=a.Select(x=>x.Id).ToList();var j=b.Select(x=>x.Id).OrderBy(x=>x).ToList();Need(j.Distinct().Count()==j.Count&&i.SequenceEqual(i.OrderBy(x=>x)));
  if(!i.SequenceEqual(j))return Arr("sites",i.Count,j.Count,Out(j.Except(i)),Out(i.Except(j)),Out(i.GroupBy(x=>x).Where(g=>g.Count()>1).Select(g=>g.Key)));
  foreach(var x in a){var y=b.First(s=>s.Id==x.Id);if(x.Place!=y.Place)return Arr("cell",x.Id,"place",x.Place,y.Place);if(x.People!=y.People)return Arr("cell",x.Id,"participants",x.People,y.People);if(x.Sum!=y.Sum)return Arr("cell",x.Id,"SUM",x.Sum,y.Sum);}
  return null;
 }

 static void H16(){One("visits",v=>{v.Arity(3);var r=new Mark{X=Wide(v[0]),M=Of(v[1],stars)};return Arr(r.X<0,r.Star,Of(v[2],"2weeks","12months"));});}
 static Mark[] Five(V v){return v.Arity(5).L.Select(x=>Marked(x,plus)).ToArray();}
 static object Signs(Mark[] r,bool more){var use=r.Where(m=>m.Star||more&&m.M=="+").ToList();return Arr(use.Any(m=>m.X<0),use.Any(m=>m.X>0));}
 static void H22(){
  Op("domains",2,p=>Loose(()=>Signs(Five(p[0]),p[1].Flag)));
  One("tally",v=>{var m=Table(v,x=>x.Flag);int yes=m.Count(e=>e.Value);return Arr(yes,m.Count-yes);});
  Op("groups",2,p=>{var said=Table(p[1],x=>x.Flag).ToDictionary(e=>e.Key,e=>(object)e.Value,StringComparer.Ordinal);
   return Record(Table(p[0],Five).Select(e=>new KeyValuePair<string,object>(e.Key,Arr(Signs(e.Value,false),Signs(e.Value,true),said.ContainsKey(e.Key)?said[e.Key]:null))));});
 }
 static void H24(){
  Op("age",2,p=>Arr(Of(p[0],"lower","higher")!=Of(p[1],"lower","higher"),null));
  One("facets",v=>Record(Table(v,r=>{foreach(var x in Keyed(r,3)){Wide(x[1]);Of(x[2],stars);}return (object)r.L.Where(x=>x[2].Text!="").Select(x=>(object)x[0].Str).ToArray();})));
 }

 // Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
 static int[] Retired(string model,string group){
  if(model=="main_FE")return group=="nonretired"||group=="not_retired"?new int[3]:group=="retired"?new[]{1457,4622,1525}:null;
  if(model=="restricted_three")return group=="worker"?new int[3]:group=="retired"?new[]{1515,3513,1418}:group=="seeker"?new[]{1063,9380,1501}:null;
  return null;
 }
 static void H26(){
  Op("comparison",3,p=>Loose(()=>{var m=p[0].Text;int[] a=Retired(m,p[1].Text),b=Retired(m,p[2].Text);Need(a!=null&&b!=null);return a.Zip(b,(x,y)=>(object)((x-y)/10000.0)).ToArray();}));
  One("labels",v=>{v.Arity(3);var x=v.L.Select(Wide).ToArray();return Arr(x[0]>0?"exercise_up":"exercise_not_up",x[1]>0?"depression_up":"depression_not_up",new[]{"health_better","unchanged","health_worse"}[Math.Sign(x[2])+1]);});
  Op("direction",3,p=>{double b=Number(p[0]),good=Number(p[1]),bad=Number(p[2]);Need(good!=bad);return b==0?"unchanged":(b>0)==(bad>good)?"health_worse":"health_better";});
 }
 static object Part(double a,double b){return b==0?null:(object)(a/b);}
 static void H27(){Op("care",2,p=>{
  var h=p.L.SelectMany(w=>w.Arity(2).L).Select(x=>Number(x,0,168)).ToArray();double woman=Less(h[2],h[0]),man=Less(h[3],h[1]);
  return new Obj("gap",Arr(Less(h[1],h[0]),Less(h[3],h[2])),"change",Arr(woman,man),"growth",Arr(Part(woman,h[0]),Part(man,h[1])),"ratio",Arr(Part(h[1],h[0]),Part(h[3],h[2])));});}
 static void H28(){Op("margin",1,p=>Loose(()=>{
  var g=p[0].L.Select(r=>r.Arity(4).L.Select(v=>Code(v,-1000,1000)).ToArray()).ToList();Need(g.Count==1||g.Count==2);
  foreach(var x in g){var at=new[]{0,x[0],x[2],x[2]+x[1]};Need(x[1]-x[0]==x[3]-x[2]&&at.Max()-at.Min()<=1000);}
  var m=Enumerable.Range(0,4).Select(i=>g.Sum(x=>x[i])/(double)g.Count).ToArray();var a=m.Select(Math.Abs).ToArray();
  return Arr(m.Select(x=>(object)x).ToArray(),(a[0]+a[1]-a[2]-a[3])/2,Math.Min(a[0],a[1])>Math.Max(a[2],a[3]));}));}
 static void H29(){
  Op("printed",4,p=>Loose(()=>{bool? rested=Known(p[0]),blocked=Known(p[1]);long? x=Some(p[2],1,5),y=Some(p[3],1,5);int? k=x==null||y==null?(int?)null:(x<=3?1:0)+(y<=3?1:0);
   return Arr(k,rested==true?"rested":rested==false&&blocked==true&&k!=null?new[]{"risk","border","insufficient"}[k.Value]:null);}));
  Op("strata",3,p=>Loose(()=>{var x=p.L.Take(2).SelectMany(r=>r.Arity(2).L).Concat(p.L.Skip(2)).Select(v=>Code(v,0,100)).ToArray();return Out(new[]{x[0]-x[4],x[3]-x[4],x[3]-x[0],x[2]-x[0],x[3]-x[1]});}));
  Op("risk_gap",1,p=>Loose(()=>{var x=p[0].Arity(2).L.Select(v=>Code(v,0,1000)).ToArray();return x[0]-x[1];}));
  One("rest",v=>{v.Arity(2);var n=v.L.Select(r=>r.Arity(3).L.Select(Whole).ToArray()).ToArray();var four=new[]{n[0].Sum()}.Concat(n[1]).ToArray();long all=four.Sum();Need(all>0);return Out(four.Concat(four.Select(x=>HalfUp(1000*x,all))));});
 }
 static void H30(){Op("classes",2,p=>{
  Func<V,Mark> read=v=>{v.Arity(6);Number(v[0],1,5);v[3].Str.ToString();v[4].Str.ToString();Code(v[5],1,V.MAX);return new Mark{X=Wide(v[1]),M=Of(v[2],stars)};};
  Mark a,b;try{a=read(p[0]);b=read(p[1]);}catch(Reject){return null;}
  if(p[0][3].Str!=p[1][3].Str||p[0][4].Str!=p[1][4].Str||p[0][5].Real!=p[1][5].Real)return null;
  Printed(p[0][1],8);Printed(p[1][1],8);return Arr(p[0][0].Real<p[1][0].Real&&a.X<b.X,a.Star,b.Star,Less(a.X,b.X),null);});}

 static void Main(){
  Action<string,Action> on=(g,f)=>{var mine=group=new Dictionary<string,Func<V,object>>(StringComparer.Ordinal);f();On("contrast."+g,x=>{x.Arity(2);var k=x[0].Str;Need(mine.ContainsKey(k));return mine[k](x[1]);});};
  on("H01",H01);on("H03",H03);on("H07",H07);on("H10",H10);on("H13",H13);on("H15",H15);on("H16",H16);on("H22",H22);on("H24",H24);on("H26",H26);on("H27",H27);on("H28",H28);on("H29",H29);on("H30",H30);Serve();
 }
}
