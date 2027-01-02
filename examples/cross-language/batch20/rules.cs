using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Ratio(double a,double b){return b==0?null:(object)(a/b);}
 static object Kin(V x){
  x.Arity(1);var s=Keyed(x[0],2).Select(r=>r[1].IsNull?"":r[1].Str).ToList();for(int i=0;i<s.Count;i++)Need(s[i]!=""?new[]{"none","not asked","refused","helped"}.Contains(s[i]):x[0].L[i][1].IsNull);Func<string,int> n=k=>s.Count(v=>v==k);
  return new Obj("none",n("none"),"notAsked",n("not asked"),"refused",n("refused"),"helped",n("helped"),"unknown",n(""),"helpedIfAsked",Ratio(n("helped"),n("helped")+n("refused")));
 }
 static object Disposable(V x){
  x.Arity(8);var b=Enumerable.Range(0,5).Select(i=>x[i].IsNull?(long?)null:x[i].Count(1)).ToList();double start=Number(x[5]),seen=Number(x[7]);double? end=x[6].IsNull?(double?)null:Number(x[6]);Need(start<=seen&&(end==null||start<=end&&end<=seen));
  var needed=b.Take(4).ToList();var four=b.Skip(1).ToList();
  return new Obj("candidate",needed.Contains(0)?false:needed.Contains(null)?(bool?)null:true,"days",(end??seen)-start,"ended",end!=null,"apart",four.Contains(0)&&four.Contains(1)?true:four.Contains(null)?(bool?)null:false);
 }
 static object Baselines(V x){
  x.Arity(2);var r=Keyed(x[0],3).Select(v=>new{p=v[0].Str,c=v[1].Str,u=v[2].Str}).ToList();var g=Graph(r.Select(v=>v.p).ToList(),Rows(x[1],2),false);
  var pairs=(from i in Enumerable.Range(0,r.Count) from j in Enumerable.Range(0,i) select new{same=r[i].c==r[j].c?1.0:0,unit=r[i].u==r[j].u,tied=g[i,j]}).ToList();
  Func<bool,object> report=within=>{var p=pairs.Where(v=>!within||v.unit).ToList();double? seen=Avg(p.Where(v=>v.tied).Select(v=>v.same)),chance=Avg(p.Select(v=>v.same));return new Obj("observed",seen,"expected",chance,"excess",seen-chance);};
  return new Obj("whole",report(false),"within",report(true),"crossing",pairs.Count(v=>v.tied&&!v.unit));
 }
 static object Consolidation(V x){x.Arity(1);var c=new Compare();foreach(var r in Rows(x[0],3))c.Add(r[1].Count(1).ToString(),1-(int)r[0].Count(1),r[2].Count(1));return c.Get();}
 static object Turnover(V x){
  x.Arity(1);var t=Rows(x[0],2).Select(r=>new{s=r[0].Count(1),e=r[1].Count(1)}).ToList();
  return new Obj("formed",Avg(t.Select(v=>(double)v.s)),"remaining",Avg(t.Where(v=>v.e==0).Select(v=>(double)v.s)),"endedSame",Avg(t.Where(v=>v.s==1).Select(v=>(double)v.e)),"endedDifferent",Avg(t.Where(v=>v.s==0).Select(v=>(double)v.e)));
 }
 static object Formation(V x){
  x.Arity(3);var r=Keyed(x[0],2);var who=Heads(r);var high=r.Select(v=>v[1].Count(1)).ToList();var a=Graph(who,Rows(x[1],2),true);var b=Graph(who,Rows(x[2],2),true);var all=Enumerable.Range(0,who.Count);
  Func<int,bool,object> rate=(h,before)=>Avg(from i in all where high[i]==h from j in all where i!=j&&a[i,j]==before select b[i,j]?1.0:0);Func<int,object> level=h=>new Obj("formed",rate(h,false),"kept",rate(h,true));return new Obj("high",level(1),"low",level(0));
 }
 static object Synthesis(V x){
  x.Arity(3);string trait=x[1].Str,measure=x[2].Str;var f=Rows(x[0],5).Select(r=>new{k=Tuple.Create(r[0].Str,r[1].Str,r[2].Str,r[3].Str),z=r[4].Str}).ToList();Need(f.All(v=>v.z=="+"||v.z=="-"||v.z=="ns")&&f.Select(v=>v.k).Distinct().Count()==f.Count);
  var m=f.Where(v=>v.k.Item3==trait&&v.k.Item4==measure).ToList();int plus=m.Count(v=>v.z=="+"),minus=m.Count(v=>v.z=="-"),ns=m.Count(v=>v.z=="ns");
  return new Obj("studies",m.Select(v=>v.k.Item1).Distinct().Count(),"positive",plus,"negative",minus,"ns",ns,"reading",m.Count==0?"not assessed":plus>0&&minus>0?"conflicting":ns==m.Count?"not significant":ns>0?"mixed":plus>0?"positive":"negative");
 }
 static void Main(){On("R07.kin",Kin);On("R07.disposable",Disposable);On("R08.baselines",Baselines);On("R08.consolidation",Consolidation);On("R08.turnover",Turnover);On("R22.formation",Formation);On("R22.synthesis",Synthesis);Serve();}
}
