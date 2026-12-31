using System;
using System.Collections.Generic;
using System.Linq;
class Rules:A{
 // Table 5, thousandths of log odds and standard errors.
 static readonly List<string> Forms=new List<string>{"bonding","bridging"},Models=new List<string>{"alone","together","own ties","race"},Groups=new List<string>{"Black","Asian","Native","Other"};
 static readonly int[,,] Main1={{{-127,32},{-151,35},{-101,36},{-196,39}},{{21,41},{-53,39},{-43,39},{-70,43}}},More={{{296,107},{-190,224},{-20,216},{248,101}},{{153,96},{-179,226},{-44,241},{-35,110}}};
 static object Association(V x){
  x.Arity(2);int f=At(Forms,x[0]),m=At(Models,x[1]),e=Main1[f,m,0],s=Main1[f,m,1],lo=100*e-196*s,hi=100*e+196*s;double b=e/1e3,l=lo/1e5,h=hi/1e5;
  return new Obj("logOdds",b,"interval",V.Arr(l,h),"oddsRatio",Math.Exp(b),"oddsInterval",V.Arr(Math.Exp(l),Math.Exp(h)),"differs",lo>0||hi<0);
 }
 static object Race(V x){
  x.Arity(2);int f=At(Forms,x[0]),g=At(Groups,x[1]);double b=(Main1[f,3,0]+More[f,g,0])/1e3;
  return new Obj("logOdds",b,"oddsRatio",Math.Exp(b),"interaction",V.Arr(More[f,g,0]/1e3,More[f,g,1]/1e3));
 }
 static object Levels(V x){
  x.Arity(1);var r=Keyed(x[0],4);return Jointly(r.Select(p=>new[]{(int)p[1].Count(1),(int)p[2].Count(1)}).ToList(),r.Select(p=>(double)p[3].Count(1)).ToList(),"community","own");
 }
 static void Main(){On("C10.association",Association);On("C10.race",Race);On("C10.levels",Levels);Serve();}
}
