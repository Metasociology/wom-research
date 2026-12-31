# Domain checks, graphs and comparisons that the argument rules share.
number(x,lo=-1e9,hi=1e9)=(real_(x); need(lo<=x<=hi); x)
whole(x)=count_(x,10^6)
share(x)=number(x,0,1)
maybe(f,x)=isnothing(x) ? nothing : f(x)
rows(x,n)=(list_(x); for r in x; arity_(r,n); end; x)
names_(x)=(str_.(list_(x)); need(allunique(x)); String[x...])
heads(r)=String[str_(t[1]) for t in r]
keyed(x,n)=(need(allunique(heads(rows(x,n)))); x)
at_(names,v)=(i=findfirst(==(str_(v)),names); need(!isnothing(i)); i)
function graph(names,ties,directed=false)
    n=length(names); g=falses(n,n)
    for t in ties
        i=at_(names,t[1]); j=at_(names,t[2]); need(i!=j&&!g[i,j]); g[i,j]=true; directed||(g[j,i]=true)
    end
    g
end
function steps(g,s,inside=trues(size(g,1)))
    d=Dict(s=>0); q=[s]
    while !isempty(q)
        i=popfirst!(q)
        for j in axes(g,2); g[i,j]&&inside[j]&&!haskey(d,j)&&(d[j]=d[i]+1; push!(q,j)); end
    end
    d
end
function components(g,inside=trues(size(g,1)))
    out=Vector{Int}[]
    for i in axes(g,1); inside[i]&&!any(c->i in c,out)&&push!(out,sort!(collect(keys(steps(g,i,inside))))); end
    out
end
# Neumaier's sum. It keeps the digits that a small number loses beside a large one.
function summed(x)
    s=c=0.0
    for v in x; t=s+v; c+=abs(s)>=abs(v) ? s-t+v : v-t+s; s=t; end
    s+c
end
# The shortest decimal that stands for a number, as an exact ratio. string gives it as 0.1 or 1.0e-7.
function written(x)
    p=split(string(float(x)),'e'); a,b=split(p[1],'.'); k=(length(p)>1 ? parse(Int,p[2]) : 0)-length(b)
    k<0 ? parse(BigInt,a*b)//big(10)^-k : parse(BigInt,a*b)*big(10)^k//1
end
# Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
function exact(v...)
    Float64(sum(written(v[i])*written(v[i+1]) for i in 1:2:length(v)))
end
mean_(x)=isempty(x) ? nothing : summed(x)/length(x)
minus(a,b)=isnothing(a)||isnothing(b) ? nothing : a-b
# Rows of (stratum, first or second group, outcome). The gap within strata is weighted by their size.
function compare(r)
    s=Float64[]; n=k=0
    for z in unique(t[1] for t in r)
        a,b=([t[3] for t in r if t[1]==z&&t[2]==g] for g in 0:1)
        (isempty(a)||isempty(b)) && continue
        w=length(a)+length(b); push!(s,(mean_(a)-mean_(b))*w); n+=w; k+=1
    end
    (raw=minus((mean_([t[3] for t in r if t[2]==g]) for g in 0:1)...),adjusted=ratio(summed(s),n),strata=k)
end
# Rows of [factors..., outcome].
jointly(r,names)=NamedTuple{names}(Tuple(compare([(t[setdiff(1:length(names),k)],1-t[k],t[end]) for t in r]) for k in 1:length(names)))
serve(d::Dict)=serve((id,x)->d[id[3:end]](x))
