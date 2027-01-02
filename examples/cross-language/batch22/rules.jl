# compiled
# The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
cnt(v,lo,hi)=(n=count_(v,hi); need(n>=lo); n)
sized(v,lo,hi)=(list_(v); need(lo<=length(v)<=hi); v)
reals(v,lo=-1e9,hi=1e9)=Float64[number(x,lo,hi) for x in list_(v)]
counts(v,lo,hi)=Int[cnt(x,lo,hi) for x in list_(v)]
words(v)=String[str_(x) for x in list_(v)]
word(v,ok)=(need(str_(v) in ok); v)
less(a,b)=exact(a,1,b,-1)
plus(x)=isempty(x) ? 0.0 : exact(Iterators.flatten((v,1) for v in x)...)
risk(x)=1/(1+exp(-x))
pct(a,b)=ratio(100a,b)
sorted(x)=sort!(unique(x))
near(k,n,printed,unit)=(2unit*k+n)÷2n==printed   # half goes up
matching(n,printed,unit)=[k for k in 0:n if near(k,n,printed,unit)]
permute(x,n)=n==0 ? [Int[]] : [[a;p] for a in x for p in permute(filter(!=(a),x),n-1)]

function profile(p)
    cut,slope,at,target,h,n=arity_(p,6); number(cut,-10,10); number(slope,-3,3); number(at,0,5); number(target,.001,.999); number(h,0,4); cnt(n,1,6)
    # The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
    b=(1-2target)*cosh(h); root=sqrt(b^2+4*(1-target)*target); x=log(b>0 ? 2target/(root+b) : (root-b)/(2*(1-target)))
    (center=float(x-slope*at-cut),rates=[(m=x+slope*(t-at); 50*(risk(m-h)+risk(m+h))) for t in 0:Int(n)-1],middle=100*risk(x-slope*at))
end
changes(p)=(t=counts(arity_(p,1)[1],0,10^6); need(!isempty(t)); diff(t)./10)
function recover(p)
    n,t=arity_(p,2); n=cnt(n,1,1000); t=counts(sized(t,1,6),0,1000); pick(ok)=[[k for k in 0:n if ok(abs(2000k-2s*n))] for s in t]
    fits=pick(<(n)); (fits=fits,boundary=pick(==(n)),total=all(f->length(f)==1,fits) ? sum(only.(fits)) : nothing)
end
function splits(p)
    f,l=arity_(p,2); f=counts(arity_(f,3),0,40); l=count_(l,120); need(f[3]>0&&f[1]+f[2]>0); r=[[a,b,l-a-b] for a in 0:f[1] for b in 0:f[2] if 0<=l-a-b<=f[3]]
    (count=length(r),total=sum(f),splits=r,gaps=[c/f[3]-(l-c)/(f[1]+f[2]) for c in sorted([x[3] for x in r])])
end
function bounds(p)
    t,c,h,s=arity_(p,4); number(c,0,1000); number(h,0,10); number(s,0,1); need(c>h); sized(t,1,6)
    b=[begin n=cnt(r[1],2,10^6); y=number(r[2],0,100); need(y>s); [log(less(c,h)/plus((y,s)))/log(n),log(plus((c,h))/less(y,s))/log(n)] end for r in rows(t,2)]
    (bounds=b,low=maximum(first.(b)),high=minimum(last.(b)))
end
curve(p)=begin c,b,n=arity_(p,3); number(c,.01,1000); number(b,.2,3); (at=[c*float(k)^-b for k in counts(sized(n,1,6),1,10^6)],cutoff=float(c)^(1/b)) end
function deviations(p)
    c,b,seen=arity_(p,3); number(c,.01,1000); b=reals(sized(b,1,4),.2,3); [begin n=cnt(r[1],1,10^6); v=number(r[2],0,1000); [abs(c*float(n)^-x-v) for x in b] end for r in rows(sized(seen,1,6),2)]
end
function reports(p)
    known,nested=arity_(p,2); known=[maybe(flag_,v) for v in arity_(known,4)]; flag_(nested)
    r=[[m>>k&1==1 for k in 3:-1:0] for m in 0:15]; filter!(x->all(i->isnothing(known[i])||known[i]==x[i],1:4)&&(!nested||x[1]>=x[2]&&x[3]>=x[4]),r)
    o=[[all(x),x[1]&&x[3]||x[2]&&x[4],(x[1]||x[2])&&(x[3]||x[4])] for x in r]
    (rows=r,outcomes=o,counts=[count(x->x[i],o) for i in 1:3],differ=[x for (x,y) in zip(r,o) if y[2]!=y[3]],distinct=sorted(o))
end
openings(p)=length(unique(words(arity_(p,1)[1])))
jobs(v)=Union{Nothing,Int}[maybe(x->count_(x,20),x) for x in list_(v)]
function people(v,n)
    e=[(count_(r[1],20)+1,count_(r[2],20)+1) for r in rows(v,2)]; need(all(x->x[1]<=n&&x[2]<=n&&x[1]!=x[2],e)&&allunique(minmax(x...) for x in e)); e
end
across(e,a,b)=count(x->b[x[1]]==b[x[2]]&&a[x[1]]!=a[x[2]],e)
contacts(p)=begin e,a,b=arity_(p,3); a=jobs(a); b=jobs(b); need(length(a)==length(b)&&!any(isnothing,a)&&!any(isnothing,b)); across(people(e,length(a)),a,b) end
function assignments(p)
    k,e,a,b=arity_(p,4); k=cnt(k,1,5); a=jobs(sized(a,0,12)); b=jobs(b); need(length(a)==length(b)&&!any(isnothing,b)); e=people(e,length(a)); blank=reverse(findall(isnothing,a)); need(length(blank)<=4)
    c=[begin for i in blank; a[i]=m%k; m÷=k; end; across(e,a,b) end for m in 0:k^length(blank)-1]; (counts=c,distinct=sorted(c))
end
ratesof(v)=[(a=whole(r[1]); n=cnt(r[2],1,10^6); need(a<=n); (a,n)) for r in rows(sized(v,1,20),2)]
function rates(p)
    r,w=ratesof.(arity_(p,2)); need(length(r)==length(w)); own(x)=sum(first.(x))/sum(last.(x)); s=summed([x[1]*y[2]/x[2] for (x,y) in zip(r,w)])/sum(last.(w)); (overall=own(r),standardized=s,change=s-own(w),each=[x[1]/x[2] for x in r])
end
function joint(p)
    level(v)=isnothing(v) ? -1 : findfirst(==(word(v,("no","yes*","yes"))),("no","yes*","yes"))-1
    low=[min(level(r[1]),level(r[2])) for r in rows(arity_(p,1)[1],2)]; (both=count(>=(0),low),strict=count(==(2),low),inclusive=count(>=(1),low))
end
function block(p)
    n,l,r,k=arity_(p,4); n=count_(n,30); k=count_(k,8); l=counts(arity_(l,3),0,8); r=counts(arity_(r,3),0,8); need(k<=sum(l)&&k<=sum(r)&&sum(l)+sum(r)-k<=n); o=Vector{Int}[]
    # The four cells without a "no". The other reported pairs need a "no" on at least one side.
    for a in 0:min(l[1],r[1]), b in 0:min(l[1]-a,r[2]), c in 0:min(l[2],r[1]-a), d in 0:min(l[2]-c,r[2]-b)
        q=a+b+c+d; right=min(l[1]+l[2]-q,r[3]); below=min(r[1]+r[2]-q,l[3]); q<=k<=q+right+below+min(r[3]-right,l[3]-below)&&push!(o,[a,q])
    end
    sorted(o)
end
function totals(p)
    t=[[0,0]]; for b in sized(arity_(p,1)[1],0,6); x=[counts(r,0,20) for r in rows(sized(b,1,12),2)]; t=sorted([s+r for s in t for r in x]); end; (totals=t,strict=sorted(first.(t)),inclusive=sorted(last.(t)))
end

open_(p)=begin x,d=arity_(p,2); x=unique(words(x)); t=Set(minmax(str_(r[1]),str_(r[2])) for r in rows(d,2)); count(((i,j),)->i<j&&!(minmax(x[i],x[j]) in t),Iterators.product(eachindex(x),eachindex(x))) end
function followups(p)
    a,s,d=arity_(p,3); a=[(str_(r[1]),whole(r[2])) for r in keyed(sized(a,0,5),2)]; s=[(whole(r[1]),str_(r[2])) for r in rows(sized(s,0,5),2)]; d=[(whole(r[1]),str_(r[2]),str_(r[3])) for r in rows(d,3)]; need(allunique(last.(s))&&length(s)<=length(a))
    sort!([count(((i,x),)->any(y->y[1]>x[1]&&y[2]==x[2]&&y[3]==a[m[i]][1],d),collect(enumerate(s))) for m in permute(collect(eachindex(a)),length(s)) if all(i->a[m[i]][2]<s[i][1],eachindex(s))])
end
ratio_(p)=begin b,s,h=reals(arity_(p,3),0,1e6); need(min(b,s)>h); (ratio=b/s,range=[less(b,h)/plus((s,h)),plus((b,h))/less(s,h)]) end
# One for the person and alpha for each step further down. A circle has no end.
function walk!(known,a,e,alpha,above=())
    need(!(a in above)); haskey(known,a)&&return known[a]
    known[a]=1+alpha*summed([walk!(known,x[2],e,alpha,(above...,a)) for x in e if x[1]==a])
end
function scores(p)
    c,alpha,repeat,ask=arity_(p,4); e=[(str_(r[1]),str_(r[2])) for r in rows(sized(c,1,20),2)]; share(alpha); flag_(repeat)||unique!(e); known=Dict{String,Float64}(); for x in e; walk!(known,x[1],e,alpha); end
    [(need(haskey(known,a)); known[a]) for a in words(sized(ask,1,8))]
end
odds(p)=begin x,b=arity_(p,2); s=plus(reals(sized(x,0,10),-20,20)); share(b); need(0<b<1); (log_odds_change=s,odds_ratio=exp(s),new_pct=100*risk(log(b/(1-b))+s)) end
retention(p)=begin a,n,c=arity_(p,3); a=whole(a); n=cnt(n,1,10^6); need(a<=n); (calculated_pct=100a/n,hazard_ratio=exp(number(c,-20,20))) end
function histories(p)
    n,seen=arity_(p,2); n=count_(n,40); seen=counts(sized(seen,1,7),0,40); now=Set([(n,0)]); out=Vector{Int}[]
    for (w,k) in enumerate(seen)
        next=empty(now)
        for (never,once) in now
            often=n-never-once
            for fresh in 0:min(never,k), second in 0:min(once,k-fresh)
                k-fresh-second<=often||continue; push!(next,(never-fresh,once+fresh-second)); w==length(seen)&&fresh==never&&push!(out,[often+second,fresh])
            end
        end
        now=next
    end
    sorted(out)
end
function top(p)
    who,ties,other,k,dense=arity_(p,5); who=names_(sized(who,1,12)); other=names_(other); need(length(who)==length(other)&&issubset(who,other)); g=graph(who,rows(ties,2),true); k=count_(k,12); flag_(dense)
    n=vec(sum(g;dims=1)); high(v)=(h=filter(>(v),n); length(dense ? unique(h) : h)); t=[i for i in eachindex(n) if n[i]>0&&high(n[i])<k]; a=sort(who[t]); b=sort(other[t]); (incoming=sort(filter(>(0),n);rev=true),first=a,second=b,both=[x for x in a if x in b])
end
function between(p)
    who,ties=arity_(p,2); who=names_(sized(who,0,7)); g=graph(who,rows(ties,2),true); m=length(who); d=[steps(g,s) for s in 1:m]; ways=zeros(m,m)
    for s in 1:m; ways[s,s]=1; for v in sort!(filter(!=(s),collect(keys(d[s])));by=v->d[s][v]); ways[s,v]=sum(ways[s,u] for u in keys(d[s]) if d[s][u]==d[s][v]-1&&g[u,v]); end; end
    [summed([ways[s,v]*ways[v,t]/ways[s,t] for s in 1:m for t in 1:m if s!=t&&s!=v&&t!=v&&haskey(d[s],v)&&haskey(d[v],t)&&d[s][v]+d[v][t]==d[s][t]]) for v in 1:m]
end
inflow(p)=begin x,h,c=arity_(p,3); x=Int[whole(v) for v in list_(x)]; h=whole(h); c=cnt(c,1,10^6); need(all(>=(c),x)); n=length(x); s=sum(x;init=0); (origins_at_threshold=n,origins_with_arrivals=[n,n+(c>1 ? h : 0)],students=[s,s+h*(c-1)]) end
least(p)=begin n,s=arity_(p,2); n=cnt(n,1,20000); [n*(k-1)÷100k+1 for k in counts(sized(s,1,5),1,1000)] end
function flowscores(p)
    f,cut,beta,ask,into=arity_(p,5); x=[(str_(r[1]),str_(r[2]),whole(r[3])) for r in rows(f,3)]; whole(cut); number(beta,-1,1); flag_(into); need(all(r->r[1]!=r[2],x)&&allunique(r[1:2] for r in x))
    e=[into ? (r[2],r[1]) : (r[1],r[2]) for r in x if r[3]>=cut]; near_(v)=[b for (a,b) in e if a==v]; [float(length(near_(v))+beta*sum(length.(near_.(near_(v)));init=0)) for v in words(sized(ask,0,8))]
end
qualify(p)=begin x,c=arity_(p,2); whole(c); count(>=(c),Int[whole(v) for v in list_(x)]) end
net(p)=begin a,b=arity_(p,2); count_(a)-count_(b) end

gaps(p)=begin x,h=arity_(p,2); x=[reals(r) for r in rows(sized(x,1,20),2)]; number(h,0,100); (differences=[less(r...) for r in x],minimum_first=exact(x[1][1],1,x[1][2],-1,h,-2)) end
partial(p)=begin b,s,n=arity_(p,3); t=number(b,-1e6,1e6)/number(s,1e-3,1e6); t/sqrt(t^2+cnt(n,3,10^6)-2) end
sizes(p)=begin f,l=arity_(p,2); f=counts(arity_(f,2),1,10^6); l=whole(l); (printed_gap=abs(f[1]-f[2]),size_ratios=l./f,possible_overlap=[0,min(l,f...)]) end
rate(p)=begin a,n=arity_(p,2); need(whole(a)<=whole(n)); ratio(a,n) end
function contrast(p)
    a,s,b,t,z,r=arity_(p,6); d=less(number(a),number(b)); number(s,.001,100); number(t,.001,100); number(z,.01,100); q=less(s,t); r=reals(sized(r,0,10),-1,1)
    (difference=d,absolute_z=[ratio(abs(d),sqrt(q^2+2*less(1,x)*s*t)) for x in r],critical_rho=(s^2+t^2-(d/z)^2)/(2s*t))
end
reversal(p)=begin x=reals(sized(arity_(p,1)[1],1,20),-1e6,100); need(all(<(100),x)); (remaining=less.(100,x),reversed=100 .*x./less.(100,x)) end
sums(p)=begin t,r,a,b=arity_(p,4); t=reals(sized(t,1,10)); number(r); number(a,0,1e6); number(b,0,1e6); c=plus(t); lo=abs(less(a,b)); (change=c,reference_contrast=plus([t;r]),se=[lo,plus((a,b))],cap=ratio(abs(c),lo)) end
overlap(p)=begin n,s,b=arity_(p,3); n=whole(n); b=whole(b); a=count_(s,3*10^6)-2n; need(0<=a<=n&&b<=n); [[x,a-x,b-x] for x in (min(a,b),max(0,a+b-n))] end
roles(p)=begin x=[(word(r[1],("child","association")),word(r[2],("monthly","fortnightly"))) for r in rows(arity_(p,1)[1],2)]; length(unique(r[1] for r in x if r[1]=="association"||r[2]=="fortnightly")) end
function curves(p)
    a,step,last_,at,times=arity_(p,5); a=count_(a,100); step=count_(step,10); last_=cnt(last_,1,30); at=count_(at,30); need(at<last_); [begin y=[a*d-d^2+step*t*d for d in 0:last_]; Any[findall(==(maximum(y)),y).-1,y[at+2]-y[at+1]] end for t in counts(sized(times,0,8),0,50)]
end
means(p)=begin x,k=arity_(p,2); k=count_(k,30); r=[counts(sized(v,max(1,k),30),0,100) for v in sized(x,1,20)]; [mean_([sum(v)/length(v) for v in r]),mean_(reduce(vcat,r))] end
values_(p)=begin c,s=arity_(p,2); number(s,-20,20); [exp(less(s,v)) for v in reals(sized(c,0,10),-20,20)] end
interval(p)=begin v,h,b,k=arity_(p,4); number(v,0,1000); number(h,0,100); number(b,-20,20); number(k,0,10); need(v>h); [log(less(v,h))-b-k,log(plus((v,h)))-b+k] end

function routes(p)
    x,mixed=arity_(p,2); flag_(mixed); x=[(count_(r[1],1000),flag_(r[2]),maybe(v->word(v,("low","high")),r[3])) for r in rows(x,3)]; m(f)=mean_([r[1] for r in x if f(r)]); on(r)=!isnothing(r[3])&&(mixed||!r[2])
    (route=minus(m(on),m(r->r[2]&&isnothing(r[3]))),helper=minus(m(r->on(r)&&r[3]=="high"),m(r->on(r)&&r[3]=="low")))
end
function tables(p)
    v=arity_(p,6); n=cnt(v[1],2,400); r=[count_(v[i],100) for i in 2:5]; ask=count_(v[6],400); o=[[s,a,b] for s in 1:n-1 for a in matching(s,r[3],100) for b in matching(n-s,r[4],100) if a+b>0&&near(a+b,n,r[1],100)&&near(a,a+b,r[2],100)]
    (candidates=o,count=length(o),low=isempty(o) ? nothing : o[1][1],high=isempty(o) ? nothing : o[end][1],asked=count(x->x[1]==ask,o))
end
sum_(p)=sum(Int[whole(v) for v in list_(arity_(p,1)[1])];init=0)
status(p)=begin talk,through,first_,last_=whole.(arity_(p,4)); need(talk<first_<=last_); last_<=through ? "conflict" : first_>through ? "compatible" : "unknown" end
flows(p)=begin e,k,a,b=arity_(p,4); k=words(k); str_(a); str_(b); count(r->r[1]=="transfer"&&r[2] in k&&r[3]==a&&r[4]==b,words.(rows(e,4))) end
allowed(i,j,g,within)=i!=j&&(i÷g==j÷g)==within
function lost!(n,i,taken,gone,g,within,old)
    if i==2g; n[gone+1]+=1; return; end
    for j in 0:2g-1; taken>>j&1==0&&allowed(i,j,g,within)&&lost!(n,i+1,taken|1<<j,gone+(old[i+1]!=j),g,within,old); end
end
function losses(p)
    g,w,c=arity_(p,3); g=cnt(g,2,4); n=map(((w,true),(c,false))) do (x,within)
        x=counts(x,0,7); need(length(x)==2g&&allunique(x)&&all(i->x[i]<2g&&allowed(i-1,x[i],g,within),1:2g)); h=zeros(Int,2g+1); lost!(h,0,0,0,g,within,x); h
    end
    Dict("$i,$j"=>n[1][i+1]*n[2][j+1] for i in 0:2g for j in 0:2g if n[1][i+1]*n[2][j+1]>0)
end
threes(p)=begin v=arity_(p,4); n=cnt(v[1],1,3000); a,b,c=(matching(n,count_(v[i],1000),1000) for i in 2:4); [[x,y,n-x-y] for x in a for y in b if n-x-y in c] end
# Six places, and a value in the middle goes up. Decided on the numbers as written, since a float moves the middle.
adjusted(p)=begin o,c=written.(share.(arity_(p,2))); need(c<1); x=100(o-c)/(1-c); (pct=Float64(x),rounded=Float64(floor(BigInt,x*10^6+1//2)//10^6)) end
# Four cells times 2(2q-1), so that nothing is divided before the signs are known.
function cells(q,c,a)
    both=(a,q,a,q,q,q,q,q,a,-1,c,1,q,-2); off=ntuple(i->isodd(i) ? -both[i] : both[i],14); twice=2exact(q,2,1,-1); qs=(q,q); as=(a,q)
    o=[100000*(v/twice) for v in (exact(both...),exact(qs...,qs...,qs...,qs...,q,-2,off...),exact(c,2,q,2,1,-2,off...),exact(as...,as...,as...,as...,a,-2,off...))]; need(all(>=(0),o)); o
end
function mass(p)
    q,c,o,k=arity_(p,4); share(q); share(c); share(o); number(k,-1,1); need(q!=.5); a=cells(q,c,o); b=cells(q,c,exact(c,1,k,1,k,-c)); (p2=exact(c,1,q,1,1,-1)/exact(q,2,1,-1),tables=[a,b],shifted=summed(abs.(a-b))/2)
end
marks(p)=begin r=Int[sum(Int[bit_(v) for v in list_(x)];init=0) for x in list_(arity_(p,1)[1])]; (rows=r,total=sum(r;init=0)) end
change(p)=100*expm1(number(arity_(p,1)[1],-20,20))
function signs(p)
    t,s=([[word(v,("+","-","ns","?")) for v in r] for r in rows(x,2)] for x in arity_(p,2)); need(length(t)==length(s)); turn=Dict("+"=>"-","-"=>"+"); o=Vector{Int}[]
    for swap in (false,true), flip in (false,true)
        n=[0,0,0]; for (x,y) in zip(t,s), j in 1:2; y[j]=="?"&&continue; a=x[swap ? 3-j : j]; flip&&(a=get(turn,a,a)); n[a=="?" ? 3 : a==y[j] ? 1 : 2]+=1; end; push!(o,n)
    end
    o
end
function weights(p)
    l,known,miss,b=arity_(p,4); l=reals(sized(l,1,6),0,1); known=reals(known,0,1); miss=count_(miss,3); b=reals(sized(b,1,10),0,1); n=length(known)+miss; need(n>0)
    x=[[known;f...] for f in Iterators.product(ntuple(_->l,miss)...)]; m=[plus(k)/n for k in x]; z=[sign(exact(Iterators.flatten((v,length(b)) for v in k)...,Iterators.flatten((v,-n) for v in b)...)) for k in x]; (range=[minimum(m),maximum(m)],counts=[count(==(s),z) for s in (-1,0,1)],other=plus(b)/length(b))
end
variance(p)=begin x=counts(sized(arity_(p,1)[1],2,50),0,1000); n=length(x); ss=n*sum(abs2,x)-sum(x)^2; v=[ss/n^2,ss/(n*(n-1))]; (variances=v,sd=[floor(sqrt(a)*1000+.5)/1000 for a in v]) end

function agree(p)
    r,c=arity_(p,2); way(v)=word(v,("higher","lower")); r=[maybe(x->(y=way.(arity_(x,2)); y[1]==y[2] ? "higher" : "lower"),v) for v in list_(r)]; c=[word(v,("higher","lower","unclear")) for v in list_(c)]; need(length(r)==length(c)); [maybe(==(b),a) for (a,b) in zip(r,c)]
end
function tally(p)
    w,who=arity_(p,2); str_(who); e=[(x=words.(rows(v,2)); need(allunique(x)&&all(r->r[1]!=r[2],x)); x) for v in list_(w)]; got=[r[1] for x in e for r in x if r[2]==who]; sent=[r[2] for x in e for r in x if r[1]==who]; [length(got),length(sent),length(unique(got)),length(unique(sent))]
end
friend(p)=maybe(v->cnt(v,1,6)>3,arity_(p,1)[1])
sides(p)=begin e,x,a,b=arity_(p,4); d=less(number(e),number(x)); number(a,0,1e6); number(b,0,1e6); lo=abs(less(a,b)); hi=plus((a,b)); (egoMinusAlter=d,se=[lo,hi],absRatio=[ratio(abs(d),hi),ratio(abs(d),lo)]) end
function turnover(p)
    v=arity_(p,4); n=cnt(v[1],1,10^6); seen,same,other=whole.(v[2:4]); need(other<=same<=seen<=n); c=seen-same+other
    (sameNames=same-other,differentSize=seen-same,changed=c,sameSizePct=pct(other,same),completePct=pct(c,seen),missing=n-seen,allPctIfMissingBinary=[pct(c,n),pct(c+n-seen,n)])
end
lists(p)=begin k,m=count_.(arity_(p,2),12); need(k<=m); [binomial(k,i)*binomial(m-k,k-i) for i in 0:k] end
capped(p)=begin c,w=arity_(p,2); c=Int[whole(v) for v in sized(c,2,20)]; number(w,0,100); n=sum(c); x=pct(c[end],n); (people=n,nominations=sum((i-1)*v for (i,v) in enumerate(c)),unweightedPct=x,weightedMinusUnweightedPp=minus(w,x)) end
function hidden(p)
    v=arity_(p,5); who=names_(sized(v[1],0,7)); sets=[begin shown=sum(Int[1<<(at_(who,s)-1) for s in names_(v[k])];init=0); f=maybe(flag_,v[k+2]); [m for m in 0:(1<<length(who))-1 if m&shown==shown&&(isnothing(f)||f==(m!=shown))] end for k in 2:3]; sorted(Int[count_ones(a⊻b) for a in sets[1] for b in sets[2]])
end

unions(p)=begin a,b=count_.(arity_(p,2),1000); collect(max(a,b):a+b) end
paths(p)=begin n=cnt(arity_(p,1)[1],1,4); [[[Int(e in o[1:k]) for e in 1:n] for k in 0:n] for o in permute(collect(1:n),n)] end
function concentration(p)
    x=reals(sized(arity_(p,1)[1],2,30),0,1e9); all(iszero,x)&&return nothing; part(a,b)=(t=max(a,b); a/t/(a/t+b/t)); mean_([(mean_([part(x[i],x[j]) for j in eachindex(x) if j!=i&&max(x[i],x[j])>0])-.5)^2 for i in eachindex(x)])
end
errors(p)=begin x=reals(sized(arity_(p,1)[1],0,50)); [plus(abs.(x)),isempty(x) ? 0.0 : exact(Iterators.flatten((e,e) for e in x)...)] end

increment(p)=begin a,b,f=arity_(p,3); share(a); share(b); need(all(flag_.(arity_(f,4)))&&a<=b); less(b,a) end
times(p)=[exp(plus(reals(sized(t,1,10),-20,20))) for t in sized(arity_(p,1)[1],0,10)]
months(p)=begin c,s,age,w=arity_(p,4); number(c,-20,20); number(s,-1,1); number(age,0,80); t=[number(r[1],-.05,.05)*float(age)^2/cnt(r[2],1,10^6) for r in rows(sized(w,1,6),2)]; b=exact(c,1,s,age); (ageTerm=t,months=exp.(b.+t)) end
risks(p)=begin r,b=arity_(p,2); number(r,0,100); share(b); need(r>0&&b>0&&exact(r,b,1,-1)<=0); [100exact(r,b),100exact(r,b,1,-b)] end
ranges(p)=[(x=reals(r); need(x[2]<=x[3]); [less(x[2],x[1]),less(x[3],x[1])]) for r in rows(sized(arity_(p,1)[1],1,20),3)]

const OPS=Dict{String,Dict{String,Function}}(
 "foundations"=>Dict("F06.profile"=>profile,"F06.steps"=>changes,"F02.recover"=>recover,"F02.splits"=>splits,"F08.bounds"=>bounds,"F08.curve"=>curve,"F08.deviations"=>deviations,"F20.reports"=>reports,"F20.openings"=>openings,"F17.contacts"=>contacts,"F17.assignments"=>assignments,"F10.rates"=>rates,"F11.joint"=>joint,"F11.block"=>block,"F11.totals"=>totals),
 "applications"=>Dict("F15.open"=>open_,"F15.followups"=>followups,"C01.ratio"=>ratio_,"C02.scores"=>scores,"C02.odds"=>odds,"C04.retention"=>retention,"C04.histories"=>histories,"C05.top"=>top,"C05.between"=>between,"C06.inflow"=>inflow,"C06.minimum"=>least,"C06.scores"=>flowscores,"C06.qualify"=>qualify,"C07.net"=>net),
 "health"=>Dict("C09.gaps"=>gaps,"C09.partial"=>partial,"C23.sizes"=>sizes,"C23.rate"=>rate,"C10.contrast"=>contrast,"C12.reverse"=>reversal,"C16.bounds"=>sums,"C16.overlap"=>overlap,"C15.roles"=>roles,"C15.curves"=>curves,"C11.means"=>means,"C11.values"=>values_,"C11.interval"=>interval),
 "relations"=>Dict("F12.gaps"=>routes,"R05.tables"=>tables,"R05.sum"=>sum_,"R07.status"=>status,"R07.flows"=>flows,"R08.losses"=>losses,"R08.counts"=>threes,"R13.adjusted"=>adjusted,"R13.mass"=>mass,"R13.marks"=>marks,"R13.change"=>change,"R22.compare"=>signs,"R03.weights"=>weights,"R03.variance"=>variance),
 "bridges"=>Dict("R23.compare"=>agree,"R23.tally"=>tally,"R24.friend"=>friend,"R24.contrast"=>sides,"R25.turnover"=>turnover,"R25.lists"=>lists,"R26.capped"=>capped,"R26.changes"=>hidden),
 "comparisons"=>Dict("F04.unions"=>unions,"R28.paths"=>paths,"R29.concentration"=>concentration,"R30.losses"=>errors),
 "corrections"=>Dict("R31_X03.increment"=>increment,"R15.times"=>times,"R15.months"=>months,"R32.risk"=>risks,"R32.range"=>ranges))
serve(Dict("extra.$g"=>(x->begin k,p=arity_(x,2); need(haskey(d,str_(k))); d[k](p) end) for (g,d) in OPS))
