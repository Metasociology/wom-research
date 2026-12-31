function access(x)
    r,u=arity_(x,2); keyed(r,2); v=Float64[number(y,0) for (_,y) in r]; used=isnothing(u) ? nothing : v[at_(heads(r),u)]
    isempty(v) ? (highest=nothing,count=0,range=nothing,used=used) : (highest=maximum(v),count=length(v),range=maximum(v)-minimum(v),used=used)
end
# Figure 1, printed page 473. A minus sign marks an arrow printed as negative.
const ARROWS=Dict("origin"=>["network"],"extensity"=>["network"],"education"=>["network","contact","attained"],"network"=>["-tie","contact","attained"],"tie"=>["-contact"],"contact"=>["attained"],"attained"=>String[])
follow(path,here,stop,sign)=here==stop ? [(path,sign)] : reduce(vcat,(follow(path*">"*lstrip(s,'-'),lstrip(s,'-'),stop,startswith(s,'-') ? -sign : sign) for s in ARROWS[here]);init=Tuple{String,Int}[])
function routes(x)
    a,b=str_.(arity_(x,2)); need(haskey(ARROWS,a)&&haskey(ARROWS,b)&&a!=b); [Any[p,s] for (p,s) in sort(follow(a,a,b,1))]
end
# Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
function propositions(x)
    r=[(bit_(o),maybe(bit_,w),maybe(bit_,c),float(number(y,0))) for (_,o,w,c,y) in keyed(arity_(x,1)[1],5)]; need(all(v->isnothing(v[2])==isnothing(v[3]),r)); from=isempty(r) ? 0.0 : r[1][4]
    users=[(o,w,c,y-from) for (o,w,c,y) in r if !isnothing(c)]; rest=Float64[y-from for (_,_,c,y) in r if isnothing(c)]; of(k)=mean_(Float64[c for (o,_,c,_) in users if o==k])
    (resources=compare([(o,1-c,y) for (o,_,c,y) in users]),tie=compare([(o,1-w,c) for (o,w,c,_) in users]),position=minus(of(1),of(0)),informal=minus(mean_(Float64[u[4] for u in users]),mean_(rest)))
end
function process(x)
    arity_(x,4); r,i,m=bit_.(x[1:3]); g=maybe(bit_,x[4]); need(i<=r&&m<=i&&something(g,0)<=m); (capital=m==1,processed=Int(i+m),returned=isnothing(g) ? nothing : g==1)
end
serve(Dict("F11.access"=>access,"F11.routes"=>routes,"F11.propositions"=>propositions,"F12.process"=>process))
