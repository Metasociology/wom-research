using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 static object Curve(V x){
  x.Arity(3);double b=Number(x[0]),c=Number(x[1]);var rows=Rows(x[2],3);Need(rows.Count>0);
  var v=rows.Select(r=>Share(r[2])).ToList();Need(rows.Select(r=>Tuple.Create(r[0].Str,Whole(r[1]))).Distinct().Count()==rows.Count);
  double lo=v.Min(),hi=v.Max();double? turn=c==0?(double?)null:-b/(2*c);var past=rows.Where((r,i)=>v[i]>turn).Select(r=>r[0].Str).ToList();
  return new Obj("turn",turn,"inside",lo<turn&&turn<hi,"beyond",V.Arr(past.Distinct(StringComparer.Ordinal).Count(),past.Count),"slopes",V.Arr(b+2*c*lo,b+2*c*hi));
 }
 static object Stages(V x){
  x.Arity(1);var s=x[0].Text;var k=s=="2007-2011"?new[]{2.58,1.96,-1.64,1.11}:s=="2012-2017"?new[]{2.15,1.22,-2.54,1.38}:null;Need(k!=null);
  return new Obj("linear",V.Arr(k[0],k[1]),"squared",V.Arr(k[2],k[3]),"turn",-k[0]/(2*k[2]));
 }
 static readonly string[] Crafts={"actor","writer","director"};
 static Tuple<string,string> Job(V r){var c=r[1].Str;Need(Crafts.Contains(c));return Tuple.Create(r[0].Str,c);}
 static object Record(V x){
  x.Arity(4);var ego=x[0].Str;double year=Number(x[3]);var team=Rows(x[1],2).Select(Job).ToList();Need(team.Distinct().Count()==team.Count&&team.Contains(Tuple.Create(ego,"actor")));
  var early=new HashSet<Tuple<string,string>>();foreach(var r in Rows(x[2],3)){var k=Job(r);if(Number(r[2])<year)early.Add(k);}
  var hit=team.Where(k=>k.Item1!=ego&&early.Contains(k)).ToLookup(k=>k.Item2);
  return new Obj("actors",hit["actor"].Count(),"writers",hit["writer"].Count(),"director",hit["director"].Any());
 }
 static object Mediated(V x){x.Arity(1);var c=new Compare();foreach(var r in Keyed(x[0],4))c.Add(r[2].Bit.ToString(),1-r[1].Bit,r[3].Bit);return c.Get();}
 static object Within(V x){x.Arity(1);var c=new Compare();foreach(var r in Rows(x[0],3))c.Add(r[0].Str,1-r[1].Bit,r[2].Bit);return c.Get();}
 static object Chances(V x){
  x.Arity(3);double p=Number(x[0],1e-9,1-1e-9),a=Number(x[1],-20,20),b=Number(x[2],-20,20);
  Func<double,double> f=t=>1/(1+(1-p)/p*Math.Exp(-t));double u=f(a),v=f(b),w=f(a+b);return new Obj("own",u,"team",v,"both",w,"excess",w-u-v+p);
 }
 static void Main(){On("C01.curve",Curve);On("C01.stages",Stages);On("C02.record",Record);On("C02.mediated",Mediated);On("C02.within",Within);On("C02.chances",Chances);Serve();}
}
