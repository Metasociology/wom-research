function curve(x)
    b,c,r=arity_(x,3); number(b); number(c); need(!isempty(rows(r,3))); need(allunique([(str_(p),whole(y)) for (p,y,_) in r])); v=[share(t[3]) for t in r]; lo,hi=extrema(v)
    turn=iszero(c) ? nothing : -b/(2*c); past=isnothing(turn) ? [] : [t[1] for t in r if t[3]>turn]
    (turn=turn,inside=!isnothing(turn)&&lo<turn<hi,beyond=[length(unique(past)),length(past)],slopes=[b+2*c*lo,b+2*c*hi])
end
function stages(x)
    k=get(Dict("2007-2011"=>(2.58,1.96,-1.64,1.11),"2012-2017"=>(2.15,1.22,-2.54,1.38)),arity_(x,1)[1],nothing); need(!isnothing(k))
    (linear=k[1:2],squared=k[3:4],turn=-k[1]/(2*k[3]))
end
job(r)=(need(r[2] in ("actor","writer","director")); (str_(r[1]),r[2]))
function record(x)
    ego,t,h,year=arity_(x,4); str_(ego); number(year); team=job.(rows(t,2)); need(allunique(team)&&(ego,"actor") in team)
    early=[(job(r),number(r[3])) for r in rows(h,3)]; hit=[k[2] for k in team if k[1]!=ego&&any(e->e[1]==k&&e[2]<year,early)]
    (actors=count(==("actor"),hit),writers=count(==("writer"),hit),director="director" in hit)
end
mediated(x)=compare([(bit_(s),1-bit_(e),bit_(y)) for (_,e,s,y) in keyed(arity_(x,1)[1],4)])
within(x)=compare([(str_(p),1-bit_(t),bit_(y)) for (p,t,y) in rows(arity_(x,1)[1],3)])
function chances(x)
    p,a,b=arity_(x,3); number(p,1e-9,1-1e-9); number(a,-20,20); number(b,-20,20); f(t)=1/(1+(1-p)/p*exp(-t)); u,v,w=f(a),f(b),f(a+b)
    (own=u,team=v,both=w,excess=w-u-v+p)
end
serve(Dict("C01.curve"=>curve,"C01.stages"=>stages,"C02.record"=>record,"C02.mediated"=>mediated,"C02.within"=>within,"C02.chances"=>chances))
