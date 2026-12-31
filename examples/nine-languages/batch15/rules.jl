said(v)=maybe(x->bit_(x)==1,v)
function claim(x)
    d,o,t,r,g=arity_(x,5); foreach(v->need(!isempty(str_.(list_(v)))),(d,o)); ordered=maybe(v->(arity_(v,2); foreach(number,v); v[1]<v[2]),t); c=(isdisjoint(d,o),ordered,said(r),said(g))
    (separate=c[1],ordered=c[2],rivals=c[3],origin=c[4],ready=any(==(false),c) ? false : any(isnothing,c) ? nothing : true)
end
function hiring(x)
    m,o,j,c=arity_(x,4); foreach(whole,(m,o,j)); closed=bit_(c)==1; n=closed ? m : m+o; chance=n==0 ? 0.0 : min(j,n)/n
    (members=m==0 ? nothing : chance,outsiders=o==0 ? nothing : closed ? 0.0 : chance)
end
function loan(x)
    r,c,g=arity_(x,3); v=[(bit_(w),bit_(m)) for (_,w,m) in keyed(r,3)]; complete=bit_(c)==1; received=bit_(g)==1; able=any(==((1,1)),v); need(able||!received||!complete)
    (willing=count(t->t[1]==1,v),feasible=able||received ? true : complete ? false : nothing,received=received)
end
function motives(x)
    arity_(x,4); who=maybe(str_,x[1]); need(isnothing(who)||who in ("nobody","recipient","community")); g,b,s=said.(x[2:4]); is(w)=isnothing(who)||who==w; plain=is("recipient")&&g!==true
    String[k for (k,v) in ("bounded solidarity"=>is("nobody")&&b!==false,"enforceable trust"=>is("community")||is("recipient")&&g!==false,"market exchange"=>plain&&s!==false,"reciprocity"=>plain&&s!==true,"value introjection"=>is("nobody")&&b!==true) if v]
end
serve(Dict("F10.claim"=>claim,"F10.hiring"=>hiring,"F10.loan"=>loan,"F10.motives"=>motives))
