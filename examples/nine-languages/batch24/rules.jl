# compiled
# Checks behind eight comparisons of health studies. A request is [operation, parameters].
is_whole(x,lo,hi)=isnum(x)&&isfinite(x)&&lo<=x<=hi&&isinteger(x)
whole_in(x,lo,hi)=(need(is_whole(x,lo,hi)); Int(x))
wholes(v,n,lo,hi)=Int[whole_in(x,lo,hi) for x in arity_(v,n)]
code(x,lo,hi)=maybe(y->whole_in(y,lo,hi),x)
codes(v,n,hi)=[code(x,1,hi) for x in arity_(v,n)]
flip(x,top)=isnothing(x) ? nothing : top+1-x
percent(part,all)=(2000part+all)÷2all      # tenths of a percent, half goes up
hundredths(x)=(number(x,0,100); n=round(Int,100x); need(n/100==x); n)
text(x)=(need(x isa String); x)

function path(p)
    t,a,b=arity_(p,3); overall=hundredths(get_(t,"overall")); all_p=share(get_(t,"global_p"))
    rate=hundredths.(arity_(get_(t,"nonreturn_pct"),6)); test=[maybe(share,x) for x in arity_(get_(t,"p_vs_1"),6)]; watch=[whole_in(x,1,6) for x in list_(get_(t,"watch"))]
    bound=Dict{Set{Char},Any}()
    for (k,v) in dict_(get_(t,"scheffe_upper"))
        need(occursin(r"\A[1-6]-[1-6]\z",k)); w=Set((k[1],k[3])); need(length(w)==2&&!haskey(bound,w)); bound[w]=share(v)
    end
    (is_whole(a,1,6)&&is_whole(b,1,6)&&a!=b) || return nothing
    i,j=Int(a),Int(b); real(x)=isnothing(x) ? nothing : float(x)
    (watch=i in watch,delta_pp=(rate[i]-rate[j])/100,vs_overall_pp=(rate[i]-overall)/100,global_p=float(all_p),vs_1_p=min(i,j)==1 ? real(test[max(i,j)]) : nothing,scheffe_p_below=real(get(bound,Set(('0'+i,'0'+j)),nothing)))
end

function child(p)
    t,partner=arity_(p,2); names=names_(get_(t,"columns"))
    read(k)=[(x=number(arity_(r,2)[1],-1e6,1e6); m=text(r[2]); need(m in ("","‡","*","**","***")&&(x!=0||!startswith(m,'*'))); (x,m)) for r in arity_(get_(t,k),length(names))]
    with,without=read("partner_child"),read("single_child"); partner isa Bool || return nothing
    row=zip(names,partner ? with : without); better(n,x)=n in ("demand","disorder") ? x<0 : x>0
    (reference=partner ? "partner_only" : "alone",gains=[n for (n,(x,m)) in row if startswith(m,'*')&&better(n,x)],losses=[n for (n,(x,m)) in row if startswith(m,'*')&&!better(n,x)],marginal=[n for (n,(x,m)) in row if m=="‡"],hypothesis=nothing)
end

function theory(p)
    x,m,both=arity_(p,3); isnum(x)&&isfinite(x)&&x>0&&m isa String&&m in ("","†","*","**","***")&&both isa Bool || return nothing
    startswith(m,'*') || return "insufficient_at_05"
    x==1 ? nothing : both ? (x<1 ? "ratio_decreases" : "ratio_increases") : x>1 ? "strain_direction" : "support_or_control_direction"
end

const CELL=["source_id","page","table","model","term","contrast_group"]
const SAID=["source_id","page","from_model","to_model","term","contrast_group"]
const PERIODS=["pre_gt7","pre_3_7","pre_1_3","pre_le1","post_le1","post_1_3","post_3_7","post_gt7"]
function only_one(rows,keys,want)
    f=[r for r in rows if all(r[k]==w for (k,w) in zip(keys,want))]; length(f)==1 ? f[1] : nothing
end
milli(x)=x isa String&&occursin(r"\A-?[0-9][.][0-9]{3}\z",x) ? parse(Int,replace(x,"."=>"")) : nothing
function cell(data,model,term,period)
    at=["H20",(model<5 ? ("1027","2") : ("1030","3"))...,string(model)]
    r=only_one(data["values"],CELL,[at;term;period]); e=only_one(data["rmse"],CELL,at); (isnothing(r)||isnothing(e)) && return nothing
    x=[milli(r["estimate"]),milli(r["se"]),milli(e["rmse"])]; any(isnothing,x)||x[2]<=0||x[3]<=0 ? nothing : Int[x...]
end
# Squared points as [numerator, denominator]. Every printed number may be off by half of its last digit.
function edge(full,less,n,d,s)
    m=2d+s; x,y=(2full+s)*m,(2less-s)*(2n-s); top=(x-y)*(x+y); need(abs(top)<=MAXC); [top,(2000m)^2]
end
edges(z...)=(lower=edge(z...,-1),printed=edge(z...,0),upper=edge(z...,1))
function nested(p)
    data,a,b,term,period=arity_(p,5)
    for (part,keys,free) in (("values",CELL,["estimate","se"]),("rmse",CELL[1:4],["rmse"]),("reports",[SAID;"printed_p";"prose"],String[])), r in list_(get_(data,part))
        for k in keys; text(get_(r,k)); end
        for k in free; get_(r,k); end
    end
    is_whole(a,1,8)&&is_whole(b,1,8)&&term isa String&&period isa String || return nothing
    i,j=Int(a),Int(b); (i,j,term) in ((1,2,"main"),(2,3,"main"),(2,3,"interaction"),(5,6,"men"),(7,8,"women"))&&period in PERIODS || return nothing
    page=i<5 ? "1028" : "1029"; r=only_one(data["reports"],SAID,["H20",page,string(i),string(j),term,period]); q=x->isempty(x) ? nothing : x
    author=isnothing(r) ? nothing : (page=page,prose=r["prose"],p=q(r["printed_p"])); x,y=cell(data,i,term,period),cell(data,j,term,period)
    (isnothing(x)||isnothing(y)) && return (author_report=author,arithmetic=nothing,difference_test=nothing)
    full,f,g=i==2 ? (i,x,y) : (j,y,x); change=y[1]-x[1]; direct=edges(f[2],g[2],f[3],g[3]); n,d=direct.printed
    (author_report=author,arithmetic=(full_model=full,change=change/1000,direct=direct,reciprocal=edges(f[2],g[2],g[3],f[3])),difference_test=n>0 ? (approx_abs_ratio=round(abs(change)*1000*sqrt(d/n))/1e6,) : nothing)
end

function rounding(p)
    n,d,r=arity_(p,3); all(x->is_whole(x,0,10^6),p)&&d!=0 || return nothing
    n,d,r=2Int(n),2Int(d),2Int(r); (n-1)*20000<=(r+1)*(d+1)&&(n+1)*20000>=(r-1)*(d-1)
end
function orientation(p)
    x,poorer=arity_(p,2); poorer===true&&x isa Vector&&length(x)==3&&all(isnum,x) || return nothing
    [v==0 ? "same" : (v>0)==(i==1) ? "favourable" : "unfavourable" for (i,v) in enumerate(x)]
end
function risk(p)
    x,n=arity_(p,2); is_whole(n,1,MAXC)&&x isa Vector&&length(x)==2&&all(r->r isa Vector&&length(r)==3&&all(v->is_whole(v,0,n),r),x) || return nothing
    sum(sum,x)==n ? Int[x[1][3]+x[2][3],x[2][3],x[1][3]] : nothing
end

ranking(v,top)=(x=Int[whole_in(k,1,top) for k in list_(v)]; need(!isempty(x)&&allunique(x)); x)
function rates(v)
    x=wholes(v,6,0,10^7); extra=sum(x[4:6]); n=x[3]+extra; need(0<n<=x[2]<=x[1]); [extra,n,percent(n,x[1]),percent(n,x[2])]
end
age(v)=(n=whole_in(v,0,130); [19<=n<80,18<=n<80,20<=n<65,19<=n<65])
screening(v)=((_,s,o)=[maybe(flag_,x) for x in arity_(v,3)]; isnothing(s)||isnothing(o) ? nothing : 1+2*!s+!o)
a02(v)=((a,k,r)=codes(v,3,5); Any[flip(a,5),flip(k,5),flip(r,5),isnothing(a)||isnothing(r) ? nothing : a>=4&&r>=4])
companions(v)=(x=replace(ranking(v,12),8=>2); Any[x[1],sort(unique(x))])
function concordance(v)
    o=Any[]
    for (i,(r,top)) in enumerate(zip(arity_(v,3),(12,20,25)))
        x=ranking(arity_(r,2)[1],top); last=top+(i==1); w=whole_in(r[2],1,last)
        if w==last||(i==1&&w==6); push!(o,nothing); continue; end
        at=findfirst(==(w-(i==1&&w>6)),x); push!(o,isnothing(at) ? 0 : at==1 ? 2 : 1)
    end
    push!(o,any(isnothing,o) ? nothing : sum(o))
end
gap(v)=((m,w,s)=wholes(v,3,0,1000); Any[w-m,abs(w-m)==s])
equal(x,y)=isnothing(x) ? nothing : x==y
function a11(v)
    why,row=arity_(v,2); if whole_in(why,1,9)==9; need(isnothing(row)); return nothing; end
    x=codes(row,9,5); Any[[i in (1,3,4,6) ? flip(x[i],5) : x[i] for i in (1,2,3,4,6,7,8)],equal(x[5],2)]
end
chronic(v)=(x=codes(v,13,2); yes=count(isequal(2),x); min.(4,[yes,yes+count(isnothing,x)]))
function c3(v)
    x=codes(v,11,4); look=equal(popat!(x,6),3); any(isnothing,x) ? Any[nothing,nothing,look] : Any[sum(x),sum(x)+10-2*(x[5]+x[8]),look]
end
loneliness(v)=[flip(x,4) for x in codes(v,3,4)]
support(v)=[(from=i<4 ? [0,1,3,5,10] : [0,1,3,6,11,21]; k=code(x,1,length(from)); isnothing(k) ? nothing : [from[k],k==length(from) ? nothing : from[k+1]-1]) for (i,x) in enumerate(arity_(v,4))]
function indicators(v)
    top=[-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5]       # minus: reversed
    [(x=code(x,t==10 ? 0 : 1,abs(t)); t<0 ? flip(x,-t) : x) for (x,t) in zip(arity_(v,14),top)]
end
external(v)=[flip(x,5) for x in codes(v,3,5)[[3,1,2]]]
function directions(v)
    x=reduce(hcat,[wholes(r,7,-1,1) for r in arity_(v,4)]); sign=[1,-1,1,1,1,-1,-1]; item=[1,2,3,4,6,7,8]; [[i,item[j]] for i in 1:4 for j in 1:7 if x[j,i]!=(i==1 ? sign[j] : -sign[j])]
end
targeted(v)=((s,o,c,m)=wholes(v,4,0,1000); Any[s-m,o-m,c-m,c>200])
paths(v)=((d,a,b,c,e)=wholes(v,5,-10000,10000); [100d,a*b,c*e,a*b+c*e,100d+a*b+c*e])
single(f)=p->f(arity_(p,1)[1])

function classify(p)
    k,d=arity_(p,2); whole_in(k,1,6); for x in arity_(d,3); isnothing(x)||flag_(x); end
    w=[string(i;base=2,pad=3) for i in 0:7]; filter!(s->all(isnothing(x)||x==(c=='1') for (x,c) in zip(d,s)),w); low,high=extrema(count(==('1'),s) for s in w)
    (group=("alone","close","close","organized","organized",nothing)[Int(k)],possible=w,lower=low,upper=high,overlap=[low>=2,high>=2])
end
compare_ticks(v)=(x=wholes(v,3,-10000,10000); (direction=sign.(x),residual=sum(x)))

kind(partner,child,other)=(partner ? 1 : 5)+child+2other
change(a,b)=!(a in (1,5)) ? 3 : a==b ? 0 : (a,b)==(1,5) ? 2 : 1
home(v)=(x=wholes(v,4,0,10^4); need(x[1]<2); (1+sum(x),kind(x[1]==1,x[2]>0,x[3]+x[4]>0),x[3],x[4]))
function between(u,v)
    a,b=u[2],v[2]; s=change(a,b); [v[1]-u[1],a,b,s,a==b ? 0 : (a,b)==(2,1) ? 2 : (a,b) in ((2,4),(6,8))&&v[3]>0&&v[4]==0 ? 1 : s]
end
function panel(p)
    u,v=[[str_(r[1])=>home(r[2]) for r in keyed(x,2)] for x in arity_(p,2)]; a,b=Dict(u),Dict(v)
    Any[[Any[k,between(x,b[k])] for (k,x) in u if haskey(b,k)],[k for (k,_) in u if !haskey(b,k)],[k for (k,_) in v if !haskey(a,k)]]
end
function needs(p)
    x=[(arity_(w,2); a=code(w[1],-10^7,10^7); b=code(w[2],1,10^7); isnothing(a)||isnothing(b) ? nothing : a//b) for w in arity_(p,2)]; f(q)=isnothing(q) ? nothing : [numerator(q),denominator(q)]; low(q)=isnothing(q) ? nothing : q<1
    Any[f(x[1]),f(x[2]),f(minus(x[2],x[1])),low(x[1]),low(x[2])]
end
trend(v)=((n,c,late)=wholes(v,3,1,10^7); pct(m)=fld(2000*(late-m)+m,2m); [pct(n),pct(c),100c-112n])
totals(p)=((a,b)=arity_(p,2); n=wholes(a,3,0,10^6); r=wholes(b,3,0,1000); need(sum(n)>0); moved=n[2]+n[3]; [sum(n),moved,percent(moved,sum(n)),r[2]+r[3],sum(r)-1000])
relative(v)=((s,lo,hi)=wholes(v,3,-10^4,10^4); [sign(lo),lo-s,hi-s])
const PLOT=Dict(("complexity",1)=>([0,-2,4],[0,-9,22],[0,-8,-29],zeros(Int,3,2)),("complexity",2)=>([0,1,11],[0,-11,23],[0,0,-19],[0 0;-16 -23;-12 -42]),
    ("size",1)=>([0,-3,3],[0,-8,22],[0,-8,-29],zeros(Int,3,2)),("size",2)=>([0,0,9],[0,-11,22],[0,1,-18],[0 0;-15 -24;-17 -36]))
plot(axis,model)=(k=(text(axis),whole_in(model,1,2)); need(haskey(PLOT,k)); PLOT[k])
function linear(p)
    axis,model,v=arity_(p,3); c,status,own,more=plot(axis,model); limits=((0,2),(0,2),(0,2),(0,130),(0,1),(0,1),(-10^4,10^4),(-100,100),(0,1),(1,10^4))
    m,s,g,age,female,college,base,health,worse,size=[whole_in(x,lo,hi) for (x,(lo,hi)) in zip(arity_(v,10),limits)]; later=Int(model)-1
    100*(674-3later+c[m+1]+status[s+1]+own[g+1]+(m>0 ? more[g+1,m] : 0)-age-9female+32college+9health-9worse+(2+later)*size)+39base
end
function comparisons(p)
    axis,model,g,m=arity_(p,4); c,_,own,more=plot(axis,model); g=whole_in(g,0,2); m=whole_in(m,1,2); extra=more[g+1,m]; within=c[m+1]+extra
    [model==2&&g>0 ? extra : nothing,within,own[g+1]+within,own[g+1]+extra]
end

const OPS=Dict("H08"=>Dict("path"=>path),"H09"=>Dict("child"=>child),"H12"=>Dict("theory"=>theory),"nested"=>Dict("nested"=>nested),"scale"=>Dict("rounding"=>rounding,"orientation"=>orientation,"risk"=>risk),
 "H31"=>Dict(string(f)=>single(f) for f in (rates,age,screening,a02,companions,concordance,gap,a11,chronic,c3,loneliness,support,indicators,external,directions,targeted,paths)),
 "H33"=>Dict("classify"=>classify,"compare"=>single(compare_ticks)),
 "H34"=>Dict("living"=>(p->(arity_(p,3); all(x->x isa Bool,p) ? kind(p...) : 0)),"change"=>(p->(arity_(p,2); all(x->is_whole(x,1,8),p) ? change(p...) : 4)),"roster"=>single(v->[home(v)[1:2]...]),"observed"=>(p->(arity_(p,2); between(home(p[1]),home(p[2])))),
  "panel"=>panel,"needs"=>needs,"trend"=>single(trend),"totals"=>totals,"relative_deltas"=>single(relative),"linear"=>linear,"comparisons"=>comparisons,"percentage"=>single(v->floor(Int,1000*expm1(whole_in(v,-500,500)/100)+.5))))
serve(Dict("contrast.$g"=>(x->begin k,p=arity_(x,2); need(haskey(d,str_(k))); d[k](p) end) for (g,d) in OPS))
