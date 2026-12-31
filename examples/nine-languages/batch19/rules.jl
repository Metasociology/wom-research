function available(x)
    p,own,met=arity_(x,3); who=heads(keyed(p,2)); size_=Int[whole(v[2]) for v in p]; o=at_(who,own); all_=sum(size_;init=0); need(size_[o]>=1&&all_>1); c=Int[at_(who,v) for v in list_(met)]
    need(all(g->count(==(g),c)<=size_[g]-(g==o),eachindex(who))); seen=mean_(Float64[g!=o for g in c]); expected=(all_-size_[o])/(all_-1); (observed=seen,expected=expected,excess=minus(seen,expected))
end
const CLOSE=Dict("friends"=>1.0,"family"=>0.75,"acquaintances"=>0.5,"strangers"=>0.0,"dislike"=>0.0)
function density(x)
    p=[maybe(w->(need(haskey(CLOSE,str_(w))); CLOSE[w]),v) for v in list_(arity_(x,1)[1])]; known=Float64[v for v in p if !isnothing(v)]; (density=mean_(known),missing=length(p)-length(known),ifZero=isempty(p) ? nothing : summed(known)/length(p))
end
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
function order(x)
    r=[(bit_(t),bit_(f),float(number(y))) for (_,t,f,y) in keyed(arity_(x,1)[1],4)]; gap(f)=minus((mean_(Float64[v[3]-r[1][3] for v in r if v[1:2]==(t,f)]) for t in (1,0))...)
    (before=gap(1),after=gap(0),interaction=minus(gap(0),gap(1)))
end
# Table 2, printed page 370. Opportunity, preference, ability, and coefficients printed without an asterisk.
const TABLE=Dict("known"=>(["black"=>-1,"hispanic"=>-1],["extroversion"=>1],[],[]),"discuss"=>(["black"=>-1,"female"=>-1,"hispanic"=>-1],["extroversion"=>1],[],[]),"density"=>(["asian"=>-1],["extroversion"=>1],["quality"=>1],["openness"=>-1]),
 "sex"=>(["age squared"=>1,"female"=>-1],[],[],[]),"race"=>(["asian"=>1,"black"=>1,"hispanic"=>1,"native"=>-1,"other"=>1],["openness"=>1],["accuracy"=>1],[]),"age"=>(["asian"=>-1],["extroversion"=>-1],[],[]))
function related(x)
    o=str_(arity_(x,1)[1]); need(haskey(TABLE,o)); g=[Any[Any[k,s] for (k,s) in l] for l in TABLE[o]]; (opportunity=g[1],preference=g[2],ability=g[3],unmarked=g[4])
end
function joint(x,names,f)
    r=keyed(arity_(x,1)[1],5); y=Float64[f(v[5]) for v in r]; jointly([(bit_.(v[2:4])...,z-y[1]) for (v,z) in zip(r,y)],names)
end
function supply(x)
    r=[(k,whole(n),share(p)) for (k,n,p) in keyed(arity_(x,1)[1],3)]; need(!isempty(r)); s=Float64[n*p for (_,n,p) in r]
    (supply=[Any[v[1],z] for (v,z) in zip(r,s)],total=summed(s),likeliest=sort(String[k for (k,_,p) in r if all(w->w[3]<=p,r)]),largest=sort(String[k for (k,n,p) in r if all(w->exact(n,p,-w[2],w[3])>=0,r)]))
end
serve(Dict("R03.available"=>available,"R03.density"=>density,"R03.order"=>order,"R03.related"=>related,"R03.together"=>x->joint(x,(:opportunity,:preference,:ability),number),"R05.explain"=>x->joint(x,(:strength,:parentChild,:woman),bit_),"R05.supply"=>supply))
