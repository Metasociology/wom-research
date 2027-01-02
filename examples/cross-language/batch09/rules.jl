# compiled: every placement of up to twelve people is counted
marks(r,k)=Int[bit_(p[j+1]) for p in r,j in 1:k]
function clustering(x)
    r,ties,d=arity_(x,3); keyed(r,2); n=length(r); need(1<=n<=12); s=marks(r,1); d=whole(d); need(d>=1); g=graph(heads(r),rows(ties,2))
    near=[sum(Int[1<<(j-1) for (j,f) in steps(g,i) if f==d]) for i in 1:n]; now=sum(s[i,1]<<(i-1) for i in 1:n)
    # Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
    tally(set)=(on=[i for i in 1:n if set>>(i-1)&1==1]; (sum(Int[count_ones(near[i]&set) for i in on]),sum(Int[count_ones(near[i]) for i in on])))
    h,a=tally(now); a==0 && return (observed=nothing,expected=nothing,excess=nothing,asClustered=nothing)
    all_=filter(c->c[2]>0,[tally(set) for set in 0:(1<<n)-1 if count_ones(set)==count_ones(now)]); e=mean_([c[1]/c[2] for c in all_])
    (observed=h/a,expected=e,excess=e==0 ? nothing : h/a/e-1,asClustered=count(c->c[1]*a>=h*c[2],all_)/length(all_))
end
# Cells are both quit, ego only, alter only, neither.
function lag(s,pairs,k)
    t=zeros(Int,4); for (e,a) in pairs; s[e,2]==1&&s[a,k]==1&&(t[1+2s[e,3]+s[a,k+1]]+=1); end
    (table=t,difference=minus(ratio(t[1],t[1]+t[3]),ratio(t[2],t[2]+t[4])))
end
function direction(x)
    r,ties=arity_(x,2); keyed(r,4); s=marks(r,3); g=graph(heads(r),rows(ties,2),true); p=Tuple.(findall(g)); one=[t for t in p if !g[t[2],t[1]]]
    f(q)=(same=lag(s,q,2),prior=lag(s,q,1)); (named=f(one),namedBy=f(reverse.(one)),mutual=f([t for t in p if g[t[2],t[1]]]))
end
function collective(x)
    r,t1,t2=arity_(x,3); keyed(r,3); n=length(r); need(n>0); s=marks(r,2); w=[components(graph(heads(r),rows(t,2)),s[:,k].==1) for (k,t) in enumerate((t1,t2))]
    z=[sort!(length.(c)) for c in w]; kept=[count(i->s[i,2]==1,c)/length(c) for c in w[1]]
    (prevalence=[sum(k;init=0)/n for k in z],sizes=z,meanSize=Any[mean_(k) for k in z],whole=count(==(0),kept),partial=count(k->0<k<1,kept))
end
function position(x)
    r,ties=arity_(x,2); keyed(r,2); n=length(r); need(2<=n<=12); s=marks(r,1); g=graph(heads(r),rows(ties,2)); need(length(steps(g,1))==n)
    # Square A+I again and again. A power of a million separates nearly equal roots.
    m=[g[i,j]||i==j ? 1.0 : 0.0 for i in 1:n,j in 1:n]
    for _ in 1:20; q=[sum(m[i,k]*m[k,j] for k in 1:n) for i in 1:n,j in 1:n]; m=q./maximum(q); end
    v=m[:,1]./maximum(m[:,1]); a,b=(mean_(v[s[:,1].==k]) for k in (1,0)); (smokers=a,others=b,difference=minus(a,b))
end
function explanations(x)
    m,e=arity_(x,2); need(str_(m) in ("selection","shared","influence")); number(e,0,.5); u=float(1-e)
    (observed=u,assignedTies=m=="selection" ? .5 : u,separateSettings=m=="shared" ? .5 : u,contactEffect=m=="influence" ? float(1-2e) : 0.0)
end
serve(Dict("C12.clustering"=>clustering,"C12.direction"=>direction,"C12.collective"=>collective,"C12.position"=>position,"C12.explanations"=>explanations))
