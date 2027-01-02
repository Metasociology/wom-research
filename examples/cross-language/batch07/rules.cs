class Rules:A{
 static object Composition(V x){x.Arity(1);var c=new Compare();foreach(var r in Keyed(x[0],4))c.Add(r[2].Str,1-(int)r[1].Count(1),r[3].Count(1));return c.Get();}
 static void Main(){On("C11.composition",Composition);Serve();}
}
