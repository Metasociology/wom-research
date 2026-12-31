function act(x)
    w,o,l,u,b,f,i=arity_(x,7); who=sort(names_(w)); m=at_(who,b); old,now,hidden,met=(graph(who,rows(t,2)) for t in (o,l,u,i)); n=length(who)
    need(!any((hidden.|met).&old)&&!any(hidden[m,:].|met[m,:])); need(all(p->!any(met[p,:])||old[m,p],1:n)); passed=falses(n,n)
    for (p,q,v) in rows(f,3); p=at_(who,p); q=at_(who,q); need(at_(who,v)==m&&p!=q&&old[m,p]&&old[m,q]); passed[p,q]=passed[q,p]=true; end
    kind(p,q)=hidden[p,q] ? "undetermined" : now[p,q]&&met[p,q] ? "catalyst" : now[p,q] ? "closed without record" : met[p,q] ? "introduced, no tie yet" : passed[p,q] ? "middleman" : "position only"
    e=[(p,q) for p in 1:n for q in p+1:n if old[m,p]&&old[m,q]&&!old[p,q]]
    (pairs=[[who[p],who[q],kind(p,q)] for (p,q) in e],before=count(t->!hidden[t...],e),after=count(now[m,p]&&now[m,q]&&!now[p,q] for p in 1:n for q in p+1:n))
end
function depend(x)
    w,t,b=arity_(x,3); who=names_(w); g=graph(who,rows(t,2)); m=at_(who,b); n=length(who); rest=[i!=m for i in 1:n]
    # The number of walks as long as the distance is the number of shortest paths.
    walks=[Int.(g)^k for k in 0:n]; d=[steps(g,i) for i in 1:n]; ways(i,j)=walks[d[i][j]+1][i,j]; through=Float64[]; lost=0
    for p in findall(rest), q in findall(rest)
        (q<p&&haskey(d[p],q))||continue
        haskey(d[p],m)&&d[p][m]+d[m][q]==d[p][q]&&push!(through,ways(p,m)*ways(m,q)/ways(p,q)); lost+=!haskey(steps(g,p,rest),q)
    end
    (through=summed(through),lost=lost)
end
function sides(x)
    r,t,f=arity_(x,3); keyed(r,2); who=heads(r); side=String[str_(v[2]) for v in r]; g=graph(who,rows(t,2)); flows=[at_.(Ref(who),v) for v in rows(f,3)]; need(all(((p,q,m),)->p!=q&&g[m,p]&&g[m,q],flows)); brokers=Set(v[3] for v in flows)
    n=Dict{Tuple{String,String},Vector{Int}}(); add(p,q,k)=side[p]==side[q]||(get!(()->[0,0],n,minmax(side[p],side[q]))[k]+=1)
    for (p,q,_) in flows; add(p,q,1); end; for (a,b) in t; p=at_(who,a); q=at_(who,b); isdisjoint((p,q),brokers)&&add(p,q,2); end
    [Any[a,b,n[(a,b)]...] for (a,b) in sort(collect(keys(n)))]
end
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
function trust(x)
    r=[(bit_(g),bit_(c),float(number(t))) for (_,g,c,t) in keyed(arity_(x,1)[1],4)]; at(g,c)=mean_(Float64[v[3]-r[1][3] for v in r if v[1:2]==(g,c)]); close_,loose=(minus(at(1,c),at(0,c)) for c in (1,0))
    (cohesive=close_,loose=loose,difference=minus(close_,loose))
end
serve(Dict("F15.act"=>act,"F15.depend"=>depend,"F15.sides"=>sides,"F15.trust"=>trust))
