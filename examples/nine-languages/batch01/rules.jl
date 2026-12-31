const M=10^6
rows(x,n)=(list_(x); for r in x; arity_(r,n); end; x)
sample(x,n)=(rows(x,n); need(1<=length(x)<=1000); x)
names_(x)=(str_.(list_(x)); need(allunique(x)); x)
ids(x)=names_(Any[r[1] for r in x])
mean_(x)=isempty(x) ? nothing : sum(x)/length(x)
gap(a,b)=isempty(a)||isempty(b) ? nothing : mean_(a)-mean_(b)
function moves(x)
    city,z,r,wide=arity_(x,4)
    names_(city); need(str_(z) in city); flag_(wide); into=out=0
    for (a,b,head,n) in rows(r,4)
        str_(a); str_(b); flag_(head); n=count_(n)
        (!head || a==b || !(wide || (a in city && b in city))) && continue
        b==z && (into+=n)
        a==z && (out+=n)
        need(max(into,out)<=MAXC)
    end
    (inbound=into,outbound=out,net=into-out)
end
function nonmembers(x)
    n,m,h=count_.(arity_(x,3),M); need(n>0&&m<=n&&h<=n); rest=n-m
    [ratio(max(0,h-m),rest),ratio(min(rest,h),rest)]
end
arcs(x,directed)=Set(begin a,b=str_.(r); need(a!=b); directed||a<b ? (a,b) : (b,a) end for r in rows(x,2))
function closure(x)
    a,b=arity_(x,2); p=arcs(a,false)
    (eligible=length(p),closed=isnothing(b) ? nothing : length(intersect(p,arcs(b,false))))
end
function support(x)
    s=p=j=0
    for (a,b,n,h) in rows(arity_(x,1)[1],4)
        k=Int(bit_(a)+bit_(b)+(count_(n,9)>=3)>=2); h=bit_(h); s+=k; p+=h; j+=k*h
    end
    (strong=s,providers=p,joint=j,helpGivenStrong=ratio(j,s),strongGivenHelp=ratio(j,p))
end
function loan(x)
    a,g=arity_(x,2); got=bit_(g)==1; ids(rows(a,3)); v=[(bit_(r[2]),bit_(r[3])) for r in a]; can=(1,1) in v
    (willing=count(t->t[1]==1,v),feasible=can,received=got,unlisted=got&&!can)
end
function resources(x)
    a,u=arity_(x,2); ids(rows(a,2)); s=Dict(r[1]=>count_(r[2],100) for r in a); need(isnothing(u)||haskey(s,str_(u)))
    (reachable=isempty(s) ? nothing : maximum(values(s)),mobilized=isnothing(u) ? nothing : s[u])
end
function attainment(x)
    r=rows(arity_(x,1)[1],2); need(all(t->t[1] in ("formal","low","high")&&iscount(t[2],100),r)); g(k...)=[count_(t[2]) for t in r if t[1] in k]
    (between=gap(g("low","high"),g("formal")),within=gap(g("high"),g("low")))
end
function dimensions(x)
    r=[(bit_(a),bit_(b)) for (a,b) in rows(arity_(x,1)[1],2)]
    (n=length(r),var"local"=count(t->t[1]==1,r),across=count(t->t[2]==1,r),joint=count(==((1,1)),r))
end
function change(x)
    w=map(arity_(x,2)) do v
        ids(rows(v,3)); need(length(v)<=5); Dict(r[1]=>(bit_(r[2]),bit_(r[3])) for r in v)
    end
    p,q=w; both=intersect(keys(p),keys(q))
    (reports=[sum(last,values(v);init=0) for v in w],exits=length(p)-length(both),entries=length(q)-length(both),
     behavior=count(k->p[k][1]!=q[k][1],both),reportsOnly=count(k->p[k][1]==q[k][1]&&p[k][2]!=q[k][2],both))
end
function exchange(x)
    e=arity_(x,1)[1]; due=0
    for (i,v) in enumerate(list_(e))
        need(v in ("A>B","B>A","close","time","promise","withdraw")||(v=="end"&&i==length(e))); due+=(v=="promise")-(v=="withdraw"); need(due>=0)
    end
    (phases=e,reciprocal="A>B" in e&&"B>A" in e,intensive="close" in e&&"time" in e,endpoint="end" in e ? "observed" : "censored")
end
function perception(x)
    ego,a,b=arity_(x,3); str_(ego); r=arcs(a,true); s=arcs(b,true)
    (outgoing=count(e->e[1]==ego,r),incoming=count(e->e[2]==ego,r),added=length(setdiff(s,r)),omitted=length(setdiff(r,s)))
end
function composition(x)
    ego,a=arity_(x,2); str_(ego); str_.(list_(a)); n=length(a); need(n<=5)
    (egoDifference=ratio(count(!=(ego),a),n),pairDifference=ratio(count(a[i]!=a[j] for i in 1:n for j in 1:i-1),n*(n-1)÷2))
end
function opportunities(x)
    all_,a,b,c=names_.(arity_(x,4)); need(issubset(a,all_)&&issubset(b,all_)&&issubset(c,all_)); z=setdiff(intersect(all_,b),a)
    (openBefore=length(all_)-length(a),openAfter=length(all_)-length(b),closed=length(z),introducedAndClosed=length(intersect(z,c)))
end
function quadratic(x)
    b,c,lo,hi=real_.(arity_(x,5)[1:4]); lag=count_(x[5]); need(0<=lo<hi&&c<=0); lag==1 || return nothing
    l=b+2*c*lo; r=b+2*c*hi
    l>0 ? (r<0 ? "interior peak" : "increasing") : r<0 ? "decreasing" : "flat"
end
function billing(x)
    z,hist,now,p,w,d=arity_(x,6); str_(z); names_(now); p=count_(p); w=count_(w); flag_(d); at=findfirst(==(z),now); need(!isnothing(at)&&p<length(now)); n=0
    for (y,cast) in rows(hist,2)
        y=count_(y); names_(cast); i=findfirst(==(z),cast); 1<=y<=5&&!isnothing(i)&&(n+=length(cast)-i)
    end
    (incoming=n,eligible=at<=10,teamLogOdds=at<=10 ? (163*p+359*w+1224*d)/1000 : nothing)
end
function retention(x)
    a,t=arity_(x,2); ids(rows(a,2)); w=[r[2] for r in a]; need(all(v->isnothing(v)||(iscount(v,4)&&v>=1),w)); flag_.(list_(t))
    s=any(isnothing,w) ? nothing : sum(Int,w;init=0); stop=findfirst(!,t)
    (n=length(a),score=s,relativeHazard=isnothing(s) ? nothing : exp(-0.103*s),time=something(stop,length(t)),event=!isnothing(stop))
end
function top(x,k)
    n=length(x); deg=zeros(Int,n)
    for (i,r) in enumerate(x)
        list_(r); need(length(r)<=5); j=count_.(r,n-1); need(allunique(j)&&!(i-1 in j)); for v in j; deg[v+1]+=1; end
    end
    [j-1 for j in 1:n if deg[j]>0&&length(unique(filter(>(deg[j]),deg)))<k]
end
function nominations(x)
    a,b,k=arity_(x,3); k=count_(k); need(k>0&&length(list_(a))==length(list_(b))); p=top(a,k); q=top(b,k)
    (study=p,friendship=q,overlap=intersect(p,q))
end
function destinations(x)
    a,cut=arity_(x,2); cut=count_(cut); need(cut>0); n=length(list_(a)); m=[count_.(r) for r in rows(a,n)]; need(all(i->m[i][i]==0,1:n)); tot=[sum(Int128(r[j]) for r in m) for j in 1:n]; need(all(<=(MAXC),tot))
    map(1:n) do j
        from=[i for i in 1:n if m[i][j]>=cut]
        (students=tot[j],origins=length(from),paths=count(h!=j&&m[h][i]>=cut for i in from for h in 1:n))
    end
end
function efficacy(x)
    a,n,k=arity_(x,3); n=count_(n,M); k=count_(k,M); need(k<=n); r=[bit_.(t) for t in sample(a,2)]
    [mean_(first.(r)),mean_(last.(r)),ratio(k,n)]
end
function groups(x)
    a,cut,d=arity_(x,3); cut=count_(cut,M); u,v=real_.(arity_(d,2)); need(abs(u)<=10&&abs(v)<=10); w=zeros(Int,3)
    for (n,g,k) in sample(a,3)
        n=count_(n,M); k=count_(k,M); need(k>0&&occursin(r"\A[SD]{3}\z",str_(g))); w[n<cut ? 3 : g=="SSS" ? 1 : g=="DDD" ? 2 : 3]+=k
    end
    [w./sum(w),[-0.151*u,-0.053*v]]
end
function cessation(x)
    g,env,k,n=arity_(x,4); env=count_.(arity_(env,2),M); k=count_(k,M); n=count_(n,M); need(g in ("shared","influence")&&sum(env)>0&&n>0&&k<=n); obs=zeros(Int,4); f=zeros(Int,2)
    for u in 0:1,e in 0:1
        w=env[u+1]*(e==0 ? n-k : k); obs[2u+xor(u,e)+1]+=w; for a in 0:1; f[a+1]+=w*xor(g=="shared" ? u : a,e); end
    end
    Any[obs,f./sum(obs)]   # a plain literal would promote the integer table to Float64
end
function ageing(x)
    a,cut=arity_(x,2); cut=count_(cut,M); need(cut>=45); r=[count_.(t,M) for t in sample(a,8)]; need(all(v->45<=v[1]<=v[2]&&1<=v[7]<=4&&1<=v[8]<=4,r)); old=filter(v->v[1]>=cut,r); d(f)=mean_([v[4]-v[3] for v in old if f(v)])
    [gap([v[4] for v in r if v[2]>=cut],[v[3] for v in old]),d(v->true),d(v->v[6]<v[5]),d(v->v[8]>v[7])]
end
function roles(x)
    a,o,wave=arity_(x,3); o=count_(o,9); wave=bit_(wave); r=sample(a,2); need(all(t->t[1] in ("child","club")&&iscount(t[2],2),r))
    d=o+length(Set(t[1] for t in r if t[2]>=(t[1]=="child" ? 2 : 1)))
    Any[d,d<11 ? 6+2wave-2d : nothing]
end
function community(x)
    trust=Float64[]; g=(Int[],Int[])
    for (v,s,y) in sample(arity_(x,1)[1],3)
        a=filter(!isnothing,arity_(v,5)); need(all(k->iscount(k,4)&&k>=1,a)); s=bit_(s); y=bit_(y); length(a)>=3 && (push!(trust,mean_(a)); push!(g[s+1],y))
    end
    [mean_(trust),mean_(vcat(g...)),any(isempty,g) ? nothing : (mean_(g[1])+mean_(g[2]))/2]
end
const RULE=Dict("C07"=>moves,"C09"=>nonmembers,"F06"=>closure,"R05"=>support,"F10"=>loan,"F11"=>resources,"F12"=>attainment,"F17"=>dimensions,"R13"=>change,"R07"=>exchange,"R22"=>perception,"R03"=>composition,
    "F15"=>opportunities,"C01"=>quadratic,"C02"=>billing,"C04"=>retention,"C05"=>nominations,"C06"=>destinations,"C23"=>efficacy,"C10"=>groups,"C12"=>cessation,"C16"=>ageing,"C15"=>roles,"C11"=>community)
serve((id,x)->RULE[id[3:end]](x))
