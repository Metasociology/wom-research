class Rules extends A {
  static Object composition(V x){Compare c=new Compare();for(V r:keyed(x.arity(1).at(0),4))c.add(r.at(2).str(),1-(int)r.at(1).count(1),r.at(3).count(1));return c.get();}
  public static void main(String[] z)throws Exception{on("C11.composition",Rules::composition);serve();}
}
