# compiled: every set of up to twelve working ties is followed
sizes(g)=sort!(length.(g))
kind(v)=(s=count_(v,2); need(s>0); Int(s))
function structure(x)
    w,t=arity_(x,2); who=names_(w); rows(t,3); hard=[v for v in t if kind(v[3])==2]; every=graph(who,t); strong=graph(who,hard); deg=vec(sum(strong;dims=2)); n=length(who)
    open_(g)=count(!g[b,c] for a in 1:n for b in 1:n for c in 1:b-1 if strong[a,b]&&strong[a,c])
    odd=[sort([a,b]) for (a,b,_) in hard if (i=at_(who,a);j=at_(who,b);deg[i]+deg[j]>2&&!any(every[i,:].&every[j,:]))]; g=components(strong)
    (forbidden=open_(every),strongForbidden=open_(strong),exceptions=sort(odd),groups=sizes(components(every)),strongGroups=sizes(g),cliques=all(c->all(i->deg[i]==length(c)-1,c),g))
end
# Pairs in reach for every set of working ties.
function reached(e::Vector{Tuple{Int,Int}},n::Int,steps::Int)
    out=zeros(Int,1<<length(e))
    for set in 0:length(out)-1
        seen=[1<<(i-1) for i in 1:n]
        for _ in 1:steps
            now=copy(seen); for (i,(a,b)) in enumerate(e); if set>>(i-1)&1==1; now[a]|=seen[b]; now[b]|=seen[a]; end; end
            now==seen && break; seen=now
        end
        out[set+1]=sum(count_ones,seen;init=0)-n
    end
    out
end
function transmission(x)
    w,t,p,s=arity_(x,4); who=names_(w); m=length(rows(t,3)); need(m<=12); k=Int[kind(v[3]) for v in t]; p=float(number(p,0,1)); need(0<p<1); steps=isnothing(s) ? m : whole(s); graph(who,t)
    e=[(at_(who,v[1]),at_(who,v[2])) for v in t]; used=unique(Int[i for v in e for i in v]); r=reached(Tuple{Int,Int}[(findfirst(==(a),used),findfirst(==(b),used)) for (a,b) in e],length(used),Int(min(steps,99)))
    chance(set,n)=p^count_ones(set)*(1-p)^(n-count_ones(set))
    # What each tie adds, without subtracting two totals.
    loss=Float64[p*summed([(r[(set|1<<(i-1))+1]-r[set+1])/2*chance(set,m-1) for set in 0:length(r)-1 if set>>(i-1)&1==0]) for i in 1:m]
    (pairs=summed([r[set+1]/2*chance(set,m) for set in 0:length(r)-1]),weakLoss=mean_(loss[k.==1]),strongLoss=mean_(loss[k.==2]))
end
serve(Dict("F02.structure"=>structure,"F02.transmission"=>transmission))
