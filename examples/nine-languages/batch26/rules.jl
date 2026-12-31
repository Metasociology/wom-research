# compiled
# Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
code(x,lo=0,hi=10^6)=(number(x,lo,hi); need(isinteger(x)); Int(x))
sized(v,a,b)=(list_(v); need(a<=length(v)<=b); v)
ints(v,a,b,lo=0,hi=10^6)=Int[code(x,lo,hi) for x in sized(v,a,b)]
table(v,a,b,n,lo=0,hi=10^6)=Vector{Int}[ints(x,n,n,lo,hi) for x in sized(v,a,b)]
frac(a,b)=(q=a//b; isone(denominator(q)) ? string(numerator(q)) : "$(numerator(q))/$(denominator(q))")
weighted(v)=sum(eachindex(v).*v)
# a/b prints as p thousandths. Both half units are allowed.
rounded(a,b,p)=abs(2000a-2p*b)<=b
root(a,b,p)=max(0,2p-1)^2*b<=4_000_000a<=(2p+1)^2*b

const SHARE=[factorial(8)÷factorial(k+1) for k in 1:7]
cells(n,m,s,d)=[i for i in 0:n if rounded(i,n,m)&&root(i*(n-i),n*(n-d),s)]
cells_(n,m,s,d)=(n=code(n,1,30000); d=bit_(d); need(n>d); cells(n,code(m,0,1000),code(s,0,1000),d))
ordered(x)=(x=ints(x,1,7); need(sum(x)>0); frac(sum(x.*SHARE[eachindex(x)]),40320sum(x)))
function tables(n,m,s,mean,sd)
    n=code(n,2,30000); m=ints(m,2,7,0,1000); s=ints(s,2,7,0,1000); need(length(m)==length(s)); mean=code(mean,0,7000); sd=code(sd,0,3000)
    all_=[[cells(n,a,b,d) for (a,b) in zip(m,s)] for d in 0:1]; for c in all_; need(prod(float.(length.(c[2:end])))<=50000); end
    counts=[0,0]; low=high=nothing
    for (d,c) in enumerate(all_), rest in Iterators.product(c[2:end]...)
        first_=n-sum(rest); first_ in c[1] || continue
        s=first_; ss=first_; q=first_*SHARE[1]; for (j,k) in enumerate(rest); s+=k*(j+1); ss+=k*(j+1)^2; q+=k*SHARE[j+1]; end
        rounded(s,n,mean)&&root(ss*n-s^2,n*(n-d+1),sd) || continue
        counts[d]+=1; low=isnothing(low) ? q : min(low,q); high=isnothing(high) ? q : max(high,q)
    end
    Any[counts,maybe(q->frac(q,40320n),low),maybe(q->frac(q,40320n),high)]
end

function parts(p,a,c,r)
    p=ints(p,1,8,1,1000); a=ints(a,1,8,-1000,1000); c=ints(c,1,8,-1000,1000); need(length(p)==length(a)==length(c)&&2abs(sum(p)-1000)<=length(p)); p,a,c,code(r,-1000,1000)
end
function residual(v...)
    p,a,c,r=parts(v...); across(x,y)=sum((1000 .-p).*x.*y); va=10^9-across(a,a); vc=10^9-across(c,c); need(va>0&&vc>0); (r*10^6-across(a,c))/sqrt(float(va)*vc)
end
# Every printed number may be off by half a unit. Bounds in units of 1/8,000,000,000.
function interval(v...)
    p,a,c,r=parts(v...); unit=8*10^9; s=(-1,1)
    across(x,y)=(z=[extrema((2000-2p[i]+e)*(2x[i]+f)*(2y[i]+g) for e in s,f in s,g in s) for i in eachindex(p)]; [sum(first.(z)),sum(last.(z))])
    cross=across(a,c); rest=(2r .+[-1,1]).*4_000_000 .-reverse(cross); va=unit.-reverse(across(a,a)); vc=unit.-reverse(across(c,c)); need(va[1]>0&&vc[1]>0)
    size_=sqrt.(float.(va).*vc); ends=[rest[1]/size_[rest[1]<0 ? 1 : 2],rest[2]/size_[rest[2]>0 ? 1 : 2]]
    (;cross,rest,va,vc,ends,outward=[floor(Int,ends[1]*1000),ceil(Int,ends[2]*1000)])
end

function rows_(n,a,c,hi,lo,d)
    n,a,c,d=whole.((n,a,c,d)); hi=ints(hi,1,5); lo=ints(lo,1,5); need(length(hi)==length(lo))
    fill_(people,more,tail)=(second=more-weighted([0;tail]); r=[people-second-sum(tail);second;tail]; need(minimum(r)>=0); r)
    [fill_(a,d,hi),fill_(n-a,c-n-d,lo)]
end
function fields(t)
    f=map(sized(t,1,8)) do g
        arity_(g,2); a=ints(g[1],1,7); b=ints(g[2],1,7); need(length(a)==length(b)); z=a+b; need(sum(z)>0); (z=z,m=sum(z),u=sum(a),v=weighted(z),ss=sum(eachindex(z).^2 .*z),sa=weighted(a))
    end
    need(allequal(length(x.z) for x in f)&&sum(x.m for x in f)<=10^6); f
end
corr(top,a,b)=iszero(a)||iszero(b) ? nothing : top/sqrt(float(a)*float(b))
function within(t)
    q=[(x.u*(x.m-x.u),x.m*x.ss-x.v^2,x.m*x.sa-x.u*x.v,x.m) for x in fields(t)]; s=[Float64(sum(big(x[i])//x[4] for x in q)) for i in 1:3]
    (within=Any[corr(x[3],x[1],x[2]) for x in q],pooled=corr(s[3],s[1],s[2]),scatter=s)
end
function margins(t)
    f=fields(t); n,a,s,ss,sa=[sum(getfield(x,k) for x in f) for k in (:m,:u,:v,:ss,:sa)]; va=a*(n-a); vs=n*ss-s^2; own(x)=x.m*(n-x.m)
    (n=n,sizes=sum(x.z for x in f),first=a,total=s,both=corr(n*sa-a*s,va,vs),fields=[Any[x.m/n,corr(n*x.u-a*x.m,va,own(x)),corr(n*x.v-s*x.m,vs,own(x))] for x in f],pairs=Any[corr(-f[i].m*f[j].m,own(f[i]),own(f[j])) for i in eachindex(f) for j in 1:i-1])
end

four(s,ns,i,ni)=(v=(whole(s),code(ns,1),whole(i),code(ni,1)); need(v[1]<=v[2]&&v[3]<=v[4]); v)
gap(s,ns,i,ni)=s*ni-i*ns
# The smallest contrast after exactly k changes of records of the second group, or nothing.
function worst(s,ns,i,ni,k,rule)
    least=max(rule=="any" ? 0 : 1,k-(ni-i)); least>min(k,i) && return nothing
    rule=="kept" && return k>=ni ? nothing : gap(s+least,ns+k,i-least,ni-k)
    # x of the q records that move and z of the others are a yes before the change.
    minimum(q->(x=min(q,least); z=least-x; gap(s,ns+q,i-x-z+(k-q-z),ni-q)),0:min(k,ni-1))
end
rule_(x)=(need(x isa String&&x in ("any","one","kept")); x)
shares(s,ns,i,ni,n)=begin v=four(s,ns,i,ni); n=code(n,1,2*10^6); (s,ns,i,ni)=v; need(n>=max(ns,ni)); Any[gap(v...),"$s/$ns","$i/$ni","$(s-i)/$n",100gap(v...)/(ns*ni)] end
floor_(s,ns,i,ni,k,r)=worst(four(s,ns,i,ni)...,code(k,0,30),rule_(r))
function turning(s,ns,i,ni,r)
    v=four(s,ns,i,ni); rule_(r); for k in 0:30; w=worst(v...,k,r); isnothing(w)||w>=0||return k; end
    nothing
end
move(s,ns,i,ni,m)=begin v=four(s,ns,i,ni); m=whole(m); (s,ns,i,ni)=v; need(m<=ni-i&&m<ni); Any["$s/$(ns+m)","$i/$(ni-m)",gap(s,ns+m,i,ni-m)] end
least(v...)=begin (s,ns,i,ni)=four(v...); s+i==0 && return nothing; m=max(0,fld(gap(s,ns,i,ni),s+i)+1); m<=min(ni-i,ni-1) ? m : nothing end

function without(g)
    g=ints(g,2,100,-4,4); n=length(g); rest=sum(g).-g; (mean=frac(sum(g),n),without=frac.(rest,n-1),signs=[count(==(s),sign.(rest)) for s in -1:1])
end
function compare_(g,f)
    g=table(g,2,50,2,1,5); f=Bool[flag_(x) for x in arity_(f,length(g))]; need(2count(f)==length(f)); d=[a-b for (a,b) in g]; frac(sum(d[f])-sum(d[.!f]),count(f))
end
function splits(g)
    g=ints(g,2,50,-4,4); need(iseven(length(g))); n=length(g)÷2; mid=4n+1; ways=zeros(Int,8n+1,n+1); ways[mid,1]=1     # by sum and size
    for v in g, k in n:-1:1, s in axes(ways,1); s-v in axes(ways,1)&&(ways[s,k+1]+=ways[s-v,k]); end
    (values=[Any[frac(2(s-mid)-sum(g),n),ways[s,n+1]] for s in axes(ways,1) if ways[s,n+1]>0],all=sum(ways[:,n+1]))
end

half_up(a,b)=fld(2a+b,2b)
units(a,b,c,x)=begin a,b,c=whole.((a,b,c)); x=ints(x,1,9); r=weighted(x); need(r>0&&a<=r&&b<=c&&c>0); Any["$a/$r","$b/$c",half_up(1000x[1],sum(x))/10] end
kept(a,b,c)=begin a=code(a,1); b,c=whole.((b,c)); need(c<=a); Any["$(a+b-c)/$(a+b)","$(a-c)/$a",half_up(10000(a+b-c),a+b)/100,half_up(10000(a-c),a)/100] end
function fewest(x,left)
    x=ints(x,1,9,0,10^5); left=whole(left); need(left<=weighted(x)); papers=0
    for i in reverse(eachindex(x)); take=min(x[i],cld(left,i)); papers+=take; left=max(0,left-take*i); end
    papers
end
most(r)=sum(minimum,table(r,1,20,2))
function groups(g)
    g=table(g,1,60,5,0,1000); for (t,d,n,r,m) in g; need(t<=2&&d<=3&&1<=n<=5&&r<=n&&m>=1&&(d<3||n==r==2)); end
    need(allunique(x[1:4] for x in g)); g
end
some_(g)=sum(x[5] for x in g if x[4]>0;init=0)
function features(g)
    g=groups(g); v=zeros(Int,26); for (t,d,n,r,m) in g; v[n]+=m; for at in (6+3t,15+3d); v[at:at+2]+=m*[1,n,r]; end; end
    Dict("with"=>some_(g),"vector"=>v)
end
function seats(both,start,count,extras)
    more=[start+i-1 for k in 0:19 for i in eachindex(extras) if extras[i]>k]; one=[0:both-1;start:start+count-1]; need(length(more)<=length(one)); Int[x for i in eachindex(one) for x in (i<=length(more) ? (one[i],more[i]) : (one[i],))]
end
roster(both,start,count,e)=(both=code(both,0,1000); start=code(start,both,1000); count=code(count,0,1000); e=ints(e,0,200,0,20); need(length(e)<=count); seats(both,start,count,e))
# The least turn of the seats that gives nobody the same paper twice and no pair in use.
function turn(who,what,used)
    for s in 0:length(who)-1; z=Set(zip(circshift(who,-s),what)); length(z)==length(who)&&isdisjoint(z,used)&&return s; end
    nothing
end
rotate(who,what,used)=(who=ints(who,1,400,0,1000); what=ints(what,1,400,0,1000); need(length(who)==length(what)); turn(who,what,Set((a,b) for (a,b) in table(used,0,1000,2,0,1000))))
function arrange(g)
    g=groups(g); have=Int[]; lack=Int[]; paper=0; for (_,_,n,r,m) in g, _ in 1:m; append!(have,fill(paper,r)); append!(lack,fill(paper,n-r)); paper+=1; end
    need(length(have)==176&&length(lack)==182); a=seats(29,29,107,[8;fill(2,13);fill(1,6)]); b=seats(29,136,97,[fill(3,4);fill(2,22)]); s=turn(a,have,Set()); isnothing(s) && return nothing
    t=turn(b,lack,Set(zip(circshift(a,-s),have))); isnothing(t) ? nothing : Dict("with"=>some_(g),"shifts"=>[s,t])
end

agree(a,b,c,d)=(n=a+b+c+d; by=(a+b)*(a+c)+(c+d)*(b+d); by==n^2 ? nothing : frac(n*(a+d)-by,n^2-by))
two(t)=reduce(vcat,table(t,2,2,2))
sample(r,all_)=begin r=table(r,1,50,2); all_=code(all_,0,10^8); need(all(m<=n for (n,m) in r)); (n,m)=sum(r); [n,all_,all_-n,m] end
higher(r)=(r=table(r,1,50,2,-10^6,10^6); ["$(count(x->x[i]>0,r))/$(length(r))" for i in 1:2])
filled(t,m)=begin (a,b,c,d)=two(t); m=code(m,0,20); Any[agree(a,b,c,d);[agree(a,b,c+j,d+m-j) for j in 0:m]] end
function grades(r)
    r=table(r,0,100,2,1,9); n=length(r); by=sum(count(x->x[1]==g,r)*count(x->x[2]==g,r) for g in 1:9); ratio(n*count(x->x[1]==x[2],r)-by,n^2-by)
end

function tally(c)
    c=map(x->(arity_(x,2); (code(x[1],0,10^9),code(x[2],1,10^4))),sized(c,1,2000)); need(allunique(first.(c))&&sum(last.(c))<=10^4); sort(c)
end
function scores(c,way)
    c=tally(c); need(way isa String&&way in ("mid","min","max","dense")); k=last.(c); after=cumsum(k); before=after-k; n=after[end]
    s=way=="mid" ? before+after.+1 : way=="min" ? before.+1 : way=="max" ? after : collect(eachindex(c)); [[c[i][1],n*s[i]-sum(k.*s)] for i in eachindex(c)]
end
# Twice the distance of each average rank from the middle rank, and the sum of squares.
middle(c)=(k=last.(c); after=cumsum(k); z=2after-k.-after[end]; (Dict(zip(first.(c),z)),sum(k.*z.^2)))
# The status is -1 below, 0 inside and 1 above the numbers that print as p thousandths. The products need 100 bits.
function linked(c,x,y,p)
    u,a=middle(x); v,b=middle(y); (a==0||b==0) && return nothing
    d=sum(m*u[i]*v[j] for (i,j,m) in c); z=4_000_000*Int128(d)^2; w=Int128(a)*b; Any[d,d<=0||z<(2p-1)^2*w ? -1 : z>=(2p+1)^2*w ? 1 : 0,d/sqrt(float(a)*float(b))]
end
function joined(c)
    c=map(x->(arity_(x,3); j=code(x[2],0,10^9); (code(x[1],0,j),j,code(x[3],1,10^4))),sized(c,1,2000)); need(sum(last.(c))<=10^4)
    side(i)=(m=Dict{Int,Int}(); for x in c; m[x[i]]=get(m,x[i],0)+x[3]; end; sort!([(k,v) for (k,v) in m])); c,side(1),side(2)
end
part(p)=code(p,1,1000)
# The final counts from low to high take the first or the last of the past counts that are open to them.
function extreme(x,y,high)
    x=[[i,k] for (i,k) in x]; pile=Vector{Int}[]; out=NTuple{3,Int}[]
    for (j,n) in y
        while !isempty(x)&&x[1][1]<=j; push!(pile,popfirst!(x)); end
        while n>0; need(!isempty(pile)); top=high ? pile[1] : pile[end]; m=min(n,top[2]); push!(out,(top[1],j,m)); n-=m; top[2]-=m; top[2]==0&&(high ? popfirst!(pile) : pop!(pile)); end
    end
    out
end
function extremes(x,y,p)
    x=tally(x); y=tally(y); part(p); need(sum(last.(x))==sum(last.(y))); low,high=[linked(extreme(x,y,h),x,y,Int(p)) for h in (false,true)]; isnothing(low) ? nothing : (low=low,high=high,open=low[2]<=0<=high[2])
end
witness(c,x,y,p)=begin (c,a,b)=joined(c); need(a==tally(x)&&b==tally(y)); linked(c,a,b,part(p)) end

score(r)=ints(r,4,4,1,1000)
function fits(n,m,t,b,r)
    0<t<=m<n&&0<=b<=n-m || return false
    x=m+t+b; y=2n-x; rounded(t,t+b,r[1])&&rounded(t,m,r[2])&&rounded(2t,x,r[3])&&rounded(2(Int128(m*t)*y+Int128((n-m)*(n-m-b))*x),Int128(n)*x*y,r[4])
end
function found(n,m,r)
    out=Vector{Int}[]
    for t in max(1,cld((2r[2]-1)*m,2000)):min(m,fld((2r[2]+1)*m,2000))
        b=[b for b in max(0,cld(2000t,2r[1]+1)-t):min(n-m,fld(2000t,2r[1]-1)-t) if fits(n,m,t,b,r)]; isempty(b)||push!(out,[t,b[1],b[end],length(b)])
    end
    out
end
people(n,m)=(n=code(n,2,600000); (n,code(m,1,n-1)))
matches(n,m,t,b,r)=begin n=code(n,2,600000); (m,t,b)=code.((m,t,b),-10^6,10^6); fits(n,m,t,b,score(r)) end
function points(n,m,r)
    n,m=people(n,m); z=[found(n,m,x) for x in score.(sized(r,2,6))]; any(isempty,z) && return nothing
    last_=z[end]; others=z[1:end-1]; need(all(last_[1][1]>g[end][1] for g in others))
    low=minimum(maximum(minimum((h[2]-o[3])//(h[1]-o[1]) for o in g) for g in others) for h in last_); high=maximum(maximum((h[3]-o[2])//(h[1]-o[1]) for g in others for o in g) for h in last_)
    Any[frac(low,1),frac(high,1),[sum(x[4] for x in g) for g in z]]
end
gaps(c,x)=(c=table(c,2,10,2); arity_(x,2); u=code(x[1],0,10^4); v=code(x[2],1,10^4); cost=[v*b-u*t for (t,b) in c]; [frac(z-cost[end],v) for z in cost[1:end-1]])

function ballot(n,c,k)
    need(n>=1); c=ints(c,1,8,0,n); q=length(c); k=code(k,1,q); d=sort(c;rev=true)
    c,max(0,maximum(cld(sum(d[1:s])-(k-1)*n,s-k+1) for s in k:q)),min(n,minimum(fld(sum(d[j+1:q]),k-j) for j in 0:k-1))
end
function realize(n,c,k,y)
    n=code(n,1); c,low,high=ballot(n,c,k); y=whole(y); need(low<=y<=high); out=Dict{String,Int}()
    # Every model takes the seats after those of the model before it, in a circle.
    for (size_,votes) in ((y,min.(c,y)),(n-y,max.(c.-y,0)))
        size_==0 && continue
        from=[mod(sum(votes[1:i-1]),size_) for i in eachindex(votes)]; cuts=sort!(unique([0;from;mod(sum(votes),size_);size_]))
        for (a,b) in zip(cuts,cuts[2:end]); w=join(Int.(mod.(a.-from,size_).<votes)); out[w]=get(out,w,0)+b-a; end
    end
    out
end
function losses(n,m,t,f,k)
    n=code(n,1); m=code(m,1); t,a,b=ballot(m,t,k); f,c,d=ballot(n-m,f,k); need(length(t)==length(f)); [Any[x,y,frac(m-x+2y,2)] for (x,y) in ((b,c),(a,d))]
end
models(j)=code(j,1,6)
word(i,j)=j==0 ? "" : string(i;base=2,pad=j)
# Counts in the order of the words of j digits.
votes(j,t)=(dict_(t); for (k,v) in t; need(length(k)==j&&all(in("01"),k)); whole(v); end; Int[get(t,word(i,j),0) for i in 0:2^j-1])
by_votes(j,v)=[sum(v[i+1] for i in 0:2^j-1 if count_ones(i)==r) for r in 0:j]
switch_(j,p,q,k)=begin j=models(j); p,q=[by_votes(j,votes(j,t)) for t in (p,q)]; k=code(k,1,j); frac(2q[k]-p[k],2) end
function project(j,t,at)
    j=models(j); v=votes(j,t); at=ints(at,0,6,0,j-1); need(allunique(at)); out=Dict(word(i,length(at))=>0 for i in 0:2^length(at)-1); for i in 0:2^j-1; out[word(i,j)[at.+1]]+=v[i+1]; end
    out
end
function inspect(j,t)
    j=models(j); v=votes(j,t); hist=by_votes(j,v); S=[sum(hist[r+1]*binomial(r,i) for r in 0:j) for i in 0:j]; low=[minimum(v[i+1] for i in 0:2^j-1 if isodd(j-count_ones(i))==odd) for odd in (false,true)]
    (hist=hist,S=S,u_range=[S[end]-low[1],S[end]+low[2]])
end
# Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
proper(j,a,b)=(j=models(j); d=votes(j,b)-votes(j,a); Any[all(d[i+1]==(-1)^(j-count_ones(i))*d[end] for i in 0:2^j-1),d[end]])
decision(j,p,q,k,t,f)=begin j=models(j); p,q=[by_votes(j,votes(j,x)) for x in (p,q)]; k=code(k,1,j); t=whole(t); f=whole(f); need(t<=sum(p)&&f<=sum(q)); frac(t-sum(p[k+1:end])+2(sum(q[k+1:end])-f),2) end

const OPS=Dict("FC-Q"=>Dict("cells"=>(4,cells_),"ordered"=>(1,ordered),"tables"=>(5,tables)),"FC-P"=>Dict("residual"=>(4,residual),"interval"=>(4,interval)),"FC-W"=>Dict("rows"=>(6,rows_),"within"=>(1,within),"margins"=>(1,margins)),
 "CR-U"=>Dict("contrast"=>(4,(v...)->gap(four(v...)...)),"shares"=>(5,shares)),"CR-S"=>Dict("floor"=>(6,floor_),"turning"=>(5,turning)),"CR-M"=>Dict("move"=>(5,move),"least"=>(4,least)),
 "PV-B"=>Dict("without"=>(1,without)),"PV-C"=>Dict("compare"=>(2,compare_),"splits"=>(1,splits)),"EC-U"=>Dict("units"=>(4,units)),"EC-C"=>Dict("kept"=>(3,kept)),
 "EC-M"=>Dict("fewest"=>(2,fewest),"most"=>(1,most),"features"=>(1,features),"roster"=>(4,roster),"rotate"=>(3,rotate),"arrange"=>(1,arrange)),"AM-N"=>Dict("sample"=>(2,sample)),"AM-R"=>Dict("higher"=>(1,higher)),
 "AM-K"=>Dict("kappa"=>(1,t->agree(two(t)...)),"filled"=>(2,filled),"grades"=>(1,grades)),"R-F"=>Dict("scores"=>(2,scores),"fixed"=>(2,(c,p)->linked(joined(c)...,part(p)))),"R-P"=>Dict("extremes"=>(3,extremes),"witness"=>(4,witness)),
 "V-L"=>Dict("matches"=>(5,matches),"band"=>(3,(n,m,r)->found(people(n,m)...,score(r))),"points"=>(3,points),"gaps"=>(2,gaps)),"V-K"=>Dict("bounds"=>(3,(n,c,k)->collect(ballot(code(n,1),c,k)[2:3])),"realize"=>(4,realize),"losses"=>(5,losses),"switch"=>(4,switch_)),
 "V-J"=>Dict("project"=>(3,project),"inspect"=>(2,inspect),"proper"=>(3,proper),"decision"=>(6,decision)))
serve(Dict(g=>(x->begin k,p=arity_(x,2); need(haskey(d,str_(k))); n,f=d[k]; f(arity_(p,n)...) end) for (g,d) in OPS))
