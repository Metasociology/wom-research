change(p)=isempty(p) ? nothing : summed(reduce(vcat,[Float64[v[2],-v[1]] for v in p]))/length(p)
function network(x)
    r=rows(arity_(x,1)[1],4); need(allunique([(str_(t[1]),str_(t[3])) for t in r])); sure=String[]; possible=String[]
    for (role,k,_,n) in r
        need(str_(k) in ("tie","club")); n=maybe(v->number(v,0,366),n); often=!isnothing(n)&&n>=(k=="tie" ? 24 : 12)
        often&&push!(sure,role); (often||isnothing(n))&&push!(possible,role)
    end
    (size=[length(sure),length(possible)],diversity=[length(unique(sure)),length(unique(possible))])
end
function added(x)
    g=[Vector{Float64}[] for _ in 1:4]
    for t in keyed(arity_(x,1)[1],7)
        d0,d1,s0,s1=whole.(t[2:5]); need(d0<=s0&&d1<=s1); push!(g[d1>d0 ? 1 : d1<d0||s1<s0 ? 4 : s1>s0 ? 2 : 3],Float64[number(t[6]),number(t[7])])
    end
    a,b,c=change.(g[1:3]); (newRole=minus(a,c),sameRoles=minus(b,c),other=length(g[4]))
end
trajectory(x)=(arity_(x,2); d=number(x[1],0,8); b=509+61*number(x[2],0,6); (turn=b/152,againstNone=d*(b-76*d)/1000,yearly=(61*d-491)/1000))
# Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
about(d,unit)=(u=d./unit; u.-mean_(u))
most(d)=maximum(abs,d;init=0.0)
dot(a,b)=summed(a.*b)
function correlation(x,y)
    p=most(x); q=most(y); (p==0||q==0) && return nothing
    u=about(x,p); v=about(y,q); dot(u,v)/(sqrt(dot(u,u))*sqrt(dot(v,v)))
end
function items(x)
    r=[Float64[number(a),number(b)] for (a,b) in rows(arity_(x,1)[1],2)]; a=Float64[v[1]-r[1][1] for v in r]; b=Float64[v[2]-r[1][2] for v in r]
    (included=all(v->exact(v[1],1,v[2],1,r[1][1],-1,r[1][2],-1)==0,r) ? nothing : correlation(a,a.+b),excluded=correlation(a,b))
end
function apart(x)
    r=keyed(arity_(x,1)[1],8); g=String[str_(t[2]) for t in r]; v=[Float64.(number.(t[3:8])) for t in r]
    [(w=v[g.==k]; Any[k,(change([t[j:j+1] for t in w]) for j in (1,3,5))...,count(t->t[2]<t[1]&&t[4]<t[3],w)/length(w)]) for k in sort(unique(g))]
end
function slope(groups)
    xs=[Float64[v[1]-g[1][1] for v in g] for g in groups]; ys=[Float64[v[2]-g[1][2] for v in g] for g in groups]
    p=maximum(most,xs;init=0.0); q=maximum(most,ys;init=0.0); p==0 && return nothing; q==0 && return 0.0
    u=about.(xs,p); summed([dot(a,b./q) for (a,b) in zip(u,ys)])/summed([dot(a,a) for a in u])*(q/p)
end
function fixed(x)
    r=rows(arity_(x,1)[1],3); who=String[str_(t[1]) for t in r]; v=[Float64[number(t[2]),number(t[3])] for t in r]; g=[v[who.==p] for p in unique(who)]
    (within=slope(g),pooled=isempty(v) ? nothing : slope([v]),repeated=count(t->length(t)>1,g))
end
const TABLE=Dict("45-64"=>[42,46,-88,68,4092,396,7054,1000],"65-74"=>[107,60,-37,61,6332,503,6074,882],"75+"=>[37,70,-2,67,8651,480,7774,692])
periods(x)=(k=str_(arity_(x,1)[1]); need(haskey(TABLE,k)); v=TABLE[k]; p(i)=v[i:i+1]./1e4; (socializing=[p(1),p(3)],loneliness=[p(5),p(7)],change=(v[7]-v[5])/1e4))
serve(Dict("C15.network"=>network,"C15.added"=>added,"C15.trajectory"=>trajectory,"C16.items"=>items,"C16.apart"=>apart,"C16.fixed"=>fixed,"C16.periods"=>periods))
