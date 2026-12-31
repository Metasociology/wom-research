# Three comparison programs as functions of their inputs. A request is [operation, parameters].
const TOP=2^53-1
group(x)=maybe(str_,x)
function role(a,b,c)
    any(isnothing,(a,b,c)) && return "unknown"
    a==b ? (b==c ? "coordinator" : "representative") : a==c ? "itinerant" : b==c ? "gatekeeper" : "liaison"
end
function tally(x)
    g=group.(list_(x)); need(length(g)<=8&&allunique(g)); r=[role(a,b,c) for a in g for b in g for c in g]; n(k)=count(==(k),r)
    (coordinator=n("coordinator"),representative=n("representative"),itinerant=n("itinerant"),gatekeeper=n("gatekeeper"),liaison=n("liaison"),unknown=n("unknown"))
end
function pairs_(x)
    for r in rows(x,2), p in r, s in arity_(p,2); str_(s); end
    near=[a[1]==b[1] for (a,b) in x]; apart=[a[2]!=b[2] for (a,b) in x]; part(v)=ratio(count(==(true),v),length(x))
    (same_area=part(near),different_job=part(apart),both=part(near.&apart))
end
function matrix(m,who)
    n=length(list_(m)); need(1<=n<=30); k=Int(count_(who,n-1))+1; rows(m,n); g=[bit_(m[i][j])==1 for i in 1:n, j in 1:n]; need(!any(g[i,i] for i in 1:n))
    Dict("in"=>sum(g[:,k]),"out"=>sum(g[k,:]))
end
choices(names,ties,who)=(v=names_(names); g=graph(v,rows(ties,2),true); k=at_(v,who); Dict("in"=>sum(g[:,k]),"out"=>sum(g[k,:])))
function claims(x)
    by=Dict{String,Vector{Int}}(); for (p,c,n) in rows(x,3); str_(p); push!(get!(by,str_(c),Int[]),count_(n,TOP)); end
    need(allunique([(p,c) for (p,c,_) in x])); [Any[c,maximum(by[c])-minimum(by[c])] for c in sort!(collect(keys(by))) if !allequal(by[c])]
end
# The person whose friends are counted belongs to the group but not to the friends.
function scene(v...)
    m,h,f,g=Int.(count_.(v,TOP)); need(g<=h&&g<=f&&f-g<=m-h-1); p=ratio(g,f); e=h/m
    (p=p,e=e,twice_p=maybe(x->2x,p),bias=h==0 ? nothing : maybe(x->1-x/e,p))
end
table(x)=[(scenario=r[1],scene(r[2:5]...)...) for r in sort(collect(keyed(x,5)),by=first)]
# y(u,a) is attendance on the second day for the invitation u and attendance a on the first.
function world(y)
    no,yes=((y(0,a)+y(1,a))/2 for a in 0:1)
    (observed_AB=[Any[u,float(y(u,u))] for u in 0:1],B_rate_if_A_0=no,B_rate_if_A_1=yes,difference=yes-no)
end
rates(x)=(for r in rows(arity_(x,2),2), v in r; share(v); end; world((u,a)->float(x[u+1][a+1])))
story(x)=(need(str_(x) in ("common_cause","influence")); world(x=="influence" ? (u,a)->a : (u,a)->u))

const OPS=Dict("compare"=>Dict("role"=>(1,x->role(group.(arity_(x,3))...)),"tally"=>(1,tally),"pairs"=>(1,pairs_),"matrix"=>(2,matrix),"choices"=>(3,choices),"claims"=>(1,claims)),
 "exposure"=>Dict("measures"=>(4,scene),"table"=>(1,table)),"twins"=>Dict("story"=>(1,story),"world"=>(1,rates)))
serve(Dict(g=>(x->begin k,p=arity_(x,2); need(haskey(d,str_(k))); n,f=d[k]; f(arity_(p,n)...) end) for (g,d) in OPS))
