using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Membership(V x){
  x.Arity(3);var path=new List<double>{Number(x[0],0)};double stay=1-Share(x[1]);foreach(var v in x[2].L)path.Add(path.Last()*stay+Number(v,0));double top=path.Max();return new Obj("path",path,"peak",path.FindIndex(y=>y>=top-1e-9));
 }
 static object Reciprocity(V x){
  x.Arity(2);string me=x[1].Str;var e=Rows(x[0],3).Select(r=>new{a=r[0].Str,b=r[1].Str,k=r[2].IsNull?"":r[2].Str}).ToList();for(int i=0;i<e.Count;i++)Need(e[i].a!=e[i].b&&(Rows(x[0],3)[i][2].IsNull||e[i].k=="receiver"||e[i].k=="anyone"));
  Func<string,object> count=k=>{var n=new int[3];for(int i=0;i<e.Count;i++)if(e[i].a==me&&e[i].k==k){var later=e.Skip(i+1).Where(t=>t.b==me).Select(t=>t.a).ToList();n[later.Contains(e[i].b)?0:later.Count>0?1:2]++;}return n.ToList();};
  return new Obj("specific",count("receiver"),"generalized",count("anyone"),"unknown",count(""));
 }
 static object Spillover(V x){
  x.Arity(3);var r=Keyed(x[0],3).Select(v=>new{p=v[0].Str,a=v[1].IsNull?null:v[1].Str,n=Whole(v[2])}).ToList();double own=Number(x[1],0),shared=Number(x[2]);bool lost=shared!=0&&r.Any(v=>v.a==null&&v.n>0);
  return r.Select(v=>V.Arr(v.p,lost||shared!=0&&v.a==null?(double?)null:Exact(own,v.n,shared,r.Where(w=>w.a==v.a&&w.p!=v.p).Sum(w=>w.n)))).ToList();
 }
 static object Accumulate(V x){
  x.Arity(5);var r=Keyed(x[0],3);Need(r.Count==2);double keep=Share(x[1]),rate=Number(x[2],0,10);string kind=x[3].Str;Need(kind=="proportional"||kind=="equal");long periods=x[4].Count(50);
  var paths=r.Select(v=>{double k=Number(v[1],0),n=Number(v[2],0,10);Need(k>0);var p=new List<double>{k};for(int t=0;t<periods;t++)p.Add(keep*p[t]+rate*n*(kind=="equal"?1:p[t]));return p;}).ToList();
  var ends=new[]{0,(int)periods}.Select(t=>new{a=paths[0][t],b=paths[1][t]}).ToList();return new Obj("paths",paths,"gap",ends.Select(e=>e.a-e.b).ToList(),"ratio",ends.Select(e=>e.b==0?(object)null:e.a/e.b).ToList());
 }
 static object Network(V x){
  x.Arity(3);double now=Number(x[1]),lasts=Number(x[2],0);
  // As written, 10.3 less 10 is .3. In floats it is a little more.
  var r=Keyed(x[0],5).Select(v=>{double? last=v[3].IsNull?(double?)null:Number(v[3]);Need(last==null||last<=now);var c=new[]{v[1],v[2]}.Select(b=>b.IsNull?(bool?)null:b.Count(1)==1).Concat(new[]{last==null?(bool?)null:Exact(now,1,last.Value,-1,lasts,-1)<=0}).ToList();
   return new{p=v[0].Str,m=Number(v[4],0),s=c.Contains(false)?0:c.Contains(null)?1:2};}).ToList();
  Func<int,List<string>> pick=s=>r.Where(v=>v.s==s).Select(v=>v.p).OrderBy(p=>p,TEXT).ToList();return new Obj("ready",pick(2),"unknown",pick(1),"amounts",r.Where(v=>v.s==2).Select(v=>v.m).OrderBy(m=>m).ToList());
 }
 static void Main(){On("F17.membership",Membership);On("F17.reciprocity",Reciprocity);On("F17.spillover",Spillover);On("F20.accumulate",Accumulate);On("F20.network",Network);Serve();}
}
