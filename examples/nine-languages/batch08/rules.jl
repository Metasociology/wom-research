chance(z)=1/(1+exp(-z))
function gap(x)
    c,t,e,m,lo,hi=number.(arity_(x,6),-50,50); need(lo<hi); g=[e+m*k for k in (lo,hi)]; z=[c+t*k for k in (lo,hi)]
    (logOdds=float.(g),probability=chance.(z.+g).-chance.(z))
end
function pooled(x)
    r=[(str_(p),str_(q),maybe(number,t)) for (p,q,t) in keyed(arity_(x,1)[1],3)]; of(q,but)=mean_([t[3] for t in r if t[2]==q&&t[1]!=but&&!isnothing(t[3])])
    [Any[p,of(q,""),of(q,p)] for (p,q,_) in r]
end
serve(Dict("C11.gap"=>gap,"C11.pooled"=>pooled))
