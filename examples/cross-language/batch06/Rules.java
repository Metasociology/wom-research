import java.util.*;

class Rules extends A {
  // Table 5, thousandths of log odds and standard errors.
  static final List<String> FORMS=List.of("bonding","bridging"),MODELS=List.of("alone","together","own ties","race"),GROUPS=List.of("Black","Asian","Native","Other");
  static final int[][][] MAIN={{{-127,32},{-151,35},{-101,36},{-196,39}},{{21,41},{-53,39},{-43,39},{-70,43}}},MORE={{{296,107},{-190,224},{-20,216},{248,101}},{{153,96},{-179,226},{-44,241},{-35,110}}};
  static Object association(V x){
    x.arity(2);int[] c=MAIN[at(FORMS,x.at(0))][at(MODELS,x.at(1))];int lo=100*c[0]-196*c[1],hi=100*c[0]+196*c[1];double b=c[0]/1e3,l=lo/1e5,h=hi/1e5;
    return obj("logOdds",b,"interval",arr(l,h),"oddsRatio",Math.exp(b),"oddsInterval",arr(Math.exp(l),Math.exp(h)),"differs",lo>0||hi<0);
  }
  static Object race(V x){
    x.arity(2);int f=at(FORMS,x.at(0));int[] c=MORE[f][at(GROUPS,x.at(1))];double b=(MAIN[f][3][0]+c[0])/1e3;
    return obj("logOdds",b,"oddsRatio",Math.exp(b),"interaction",arr(c[0]/1e3,c[1]/1e3));
  }
  static Object levels(V x){
    x.arity(1);List<int[]> f=new ArrayList<>();List<Double> y=new ArrayList<>();
    for(V r:keyed(x.at(0),4)){f.add(new int[]{(int)r.at(1).count(1),(int)r.at(2).count(1)});y.add((double)r.at(3).count(1));}
    return jointly(f,y,"community","own");
  }
  public static void main(String[] z)throws Exception{on("C10.association",Rules::association);on("C10.race",Rules::race);on("C10.levels",Rules::levels);serve();}
}
