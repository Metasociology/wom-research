import java.util.*;

class Rules extends A {
  static Map<String,Object> with(Compare c,int missing){Map<String,Object> m=new LinkedHashMap<>(c.get());m.put("missing",missing);return m;}
  static Object forward(V x){
    x.arity(3);String view=x.at(1).str(),other=x.at(2).str();need(!view.equals(other));Compare c=new Compare();int missing=0;
    for(V r:keyed(x.at(0),4)){String w=r.at(1).str();long before=r.at(2).count(5);if(r.at(3).isNull()){missing++;continue;}long after=r.at(3).count(5);if(w.equals(view)||w.equals(other))c.add(before,w.equals(view)?0:1,after);}return with(c,missing);
  }
  static Object reverse(V x){
    x.arity(2);String view=x.at(1).str();Compare c=new Compare();int missing=0;
    for(V r:keyed(x.at(0),4)){String w=r.at(1).str();long friends=r.at(2).count(5);if(r.at(3).isNull())missing++;else c.add(w,friends>0?0:1,r.at(3).str().equals(view)?1:0);}return with(c,missing);
  }
  // Table 1, printed page 1606, in thousandths. The community response is the reference.
  static final List<String> VIEWS=List.of("community","expressive","utilitarian","theistic");
  static final Map<String,int[]> RATE=Map.of("substances",new int[]{0,129,80,-211},"trouble",new int[]{0,203,77,-226},"volunteering",new int[]{0,-305,-303,27});
  static final Map<String,boolean[]> MARK=Map.of("substances",new boolean[]{false,true,false,true},"trouble",new boolean[]{false,true,false,true},"volunteering",new boolean[]{false,true,true,false});
  static Object published(V x){
    x.arity(3);String o=x.at(0).str();int a=VIEWS.indexOf(x.at(1).str()),b=VIEWS.indexOf(x.at(2).str());need(RATE.containsKey(o)&&a>=0&&b>=0&&a!=b);
    return obj("ratio",Math.exp((RATE.get(o)[a]-RATE.get(o)[b])/1000.0),"differs",a*b==0?(Boolean)MARK.get(o)[a+b]:null);
  }
  // Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
  static final String[] WAVE2={"expressivist|1106|***|876|***|25||***","utilitarian|534|**|848|***|205||**","theistic|553|**|733|**|1242|***|***","moral relativist|225||-120||-391|**|***","friends using substances|-9||-81||15||",
    "friends in trouble|-6||-172||-67||","friends volunteering|49||-20||82||","friends of the same religion|18||-40||58||","adult network closure|-162|**|-168|*|61||**","dating|35||34||-150||","number of friends|177||270|*|-28||"};
  static Object second(V x){
    String p=x.arity(1).at(0).str();for(String row:WAVE2){String[] c=row.split("\\|",-1);if(!c[0].equals(p))continue;Object[] z=new Object[3];for(int i=0;i<3;i++)z[i]=arr(Integer.parseInt(c[2*i+1])/1000.0,c[2*i+2]);return obj("expressive",z[0],"utilitarian",z[1],"theistic",z[2],"joint",c[7]);}
    need(false);return null;
  }
  public static void main(String[] z)throws Exception{on("R13.forward",Rules::forward);on("R13.reverse",Rules::reverse);on("R13.published",Rules::published);on("R13.second",Rules::second);serve();}
}
