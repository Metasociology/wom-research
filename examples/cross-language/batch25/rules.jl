# compiled
# Fourteen comparisons of health studies. A request is [operation, parameters].
const STARS=("","*","**","***"); const PLUS=(STARS...,"+")
wide(x)=number(x,-1e300,1e300)
code(x,lo,hi)=(number(x,lo,hi); need(isinteger(x)); Int(x))
some(x,lo,hi)=maybe(y->code(y,lo,hi),x)
word(x,of)=(need(x isa String&&x in of); x)
printed(x,k)=(number(x,-1e6,1e6); need(round(x*10.0^k)/10.0^k==x); x)
less(a,b)=exact(a,1,b,-1)
star(m)=startswith(m,'*')
marked(v,of)=(x=arity_(v,2); (float(wide(x[1])),word(x[2],of)))
table(f,v)=Dict{String,Any}(str_(k)=>f(x) for (k,x) in dict_(v))
half_up(a,b)=fld(2a+b,2b)
# One parameter, or null for a value that the rule refuses.
one(f)=p->f(arity_(p,1)[1])
many(n,f)=p->f(arity_(p,n)...)
loose(f)=function(p) try f(p) catch e; e isa Reject ? nothing : rethrow() end end

function marks(v)
    r=[marked(x,STARS) for x in arity_(v,4)]; up=[x>0&&star(m) for (x,m) in r[2:4]]; both=up[1]&&up[2]
    Any[star(r[1][2]),up...,nothing,Dict("1a"=>both ? true : nothing,"1b"=>both ? false : nothing)]
end
deficit(v)=(x=[printed(y,5) for y in arity_(v,6)]; Any[x[1]<0&&x[2]<0<x[3],exact(x[3],1,x[4],1),x[5]<0,x[6]>0])
family(v)=(x=whole.(arity_(v,2)); x[2]-x[1])
means(v)=(x=[printed(y,6) for y in arity_(v,4)]; a=less(x[2],x[1]); b=less(x[4],x[3]); Any[a,b,abs(b)>abs(a)])
lost(v)=(arity_(v,3); Any[code(v[1],0,10^7),float(number(v[2],0,100)),float(number(v[3],0,100)),nothing])
dimensions(v)=begin arity_(v,5); n=whole.(v[1:3]); p,q=number(v[4]),number(v[5]); Any[sum(n),q<0<p,-1<p<1&&-1<q<1,nothing,n==[5,3,5] ? ["PRQ","NRQ","shared_activities"] : nothing] end
function single(r,u)
    x,m=marked(r,STARS); word(u,("IRR","B")); line=u=="IRR" ? 1 : 0; need(line==0||x>0)
    Any[u,x,m,x==line ? "equal" : x>line ? "above" : "below",nothing]
end
function pairs_(v)
    t=table(x->marked(x,STARS),v)
    for (k,(x,_)) in t; u=split(k,'/')[end]; need(startswith(k,"M/")||startswith(k,"F/")); need(u=="B"||u=="IRR"&&x>0); end
    Dict(k[3:end]=>(f="F"*k[2:end]; need(haskey(t,f)); Any[m,t[f][2],nothing]) for (k,(_,m)) in t if k[1]=='M')
end

struct Site; id::Int; place::String; people::Union{Nothing,Int}; sum::Int; end
site(v,lo,hi)=(arity_(v,4); Site(code(v[1],lo,hi),word(v[2],("street","park","high","center")),some(v[3],1,50),code(v[4],0,6)))
# Every place with its sites, the people that are printed, the blanks and all people if known.
function places(rows,join,total)
    s=[site(r,1,26) for r in list_(rows)]; need(!isempty(s)&&allunique(x.id for x in s)); total=some(total,1,50); out=Dict{String,Any}()
    name(x)=join&&x.place=="center" ? "high" : x.place
    for p in unique(name.(s))
        mine=[x for x in s if name(x)==p]; known=sum(something(x.people,0) for x in mine); blank=count(x->isnothing(x.people),mine)
        out[p]=(sites=mine,known=known,blank=blank,marks=sum(x.sum for x in mine),people=blank>0 ? nothing : known)
    end
    if !isnothing(total)
        need(haskey(out,"park")); g=out["park"]; need(g.blank>0 ? total>=g.known+g.blank : total==g.known); out["park"]=(;g...,people=total)
    end
    out
end
each_place(f,g)=Dict(k=>f(x) for (k,x) in g)
sites(r,j,t)=each_place(places(r,flag_(j),t)) do g; n=length(g.sites); Any[n,g.marks,g.marks/n,count(x->x.sum>2,g.sites),g.known,g.blank,maybe(p->p/n,g.people)] end
figure(r,j,t)=each_place(places(r,flag_(j),t)) do g; n=length(g.sites); Any[half_up(100g.marks,n)/100,maybe(p->half_up(10p,n)/10,g.people)] end
function people(r,t)
    g=places(r,true,t); need(isnothing(t)||g["park"].blank==1)
    each_place(x->isnothing(x.people) ? [nothing,nothing] : [sum(s.sum*something(s.people,x.people-x.known) for s in x.sites),x.people],g)
end
words(p)=(need(!isempty(list_(p))); [(arity_(w,3); need(w[3] isa String); (complex(float(number(w[1],-1e6,1e6)),float(number(w[2],-1e6,1e6))),w[3])) for w in p])
digits_(t)=occursin(r"\A[0-9]+\z",t) ? parse(BigInt,t) : nothing
function cell(row,x)
    w=[t for (z,t) in row if abs(real(z)-x)<.2]; isempty(w) && return nothing
    need(length(w)==1); n=digits_(w[1]); need(!isnothing(n)); n
end
const KIND=Dict("Public park"=>"park","Park (in high-rise)"=>"high","Senior center"=>"center","Neighborhood street"=>"street")
function layout(v)
    raw=words.(arity_(v,2)); only_(t)=(h=[z for (z,u) in raw[1] if u==t]; need(length(h)==1); h[1]); zero_=only_("A"); unit=(only_("SUM")-zero_)/6; need(!iszero(unit))
    # Complex division moves A to zero and turns the page so that one step to the right is the distance of two columns.
    turn(z)=(z-zero_)/unit; column=[turn(only_(t)) for t in ("A","B","C","D","E","F","SUM")]; need(all(abs(real(c)-i+1)<.2&&abs(imag(c))<.15 for (i,c) in enumerate(column)))
    count_at,place=(real(turn(only_(t))) for t in ("Participants","Gathering/interview")); pages=[[(turn(z),t) for (z,t) in p] for p in raw]
    left=[real(z) for (z,t) in pages[1] if t=="location"&&real(z)<count_at]; need(length(left)==1&&left[1]<count_at-1&&count_at< -1&&real(column[7])+2<place); out=[]
    for (page,w) in enumerate(pages)
        at=[(z,digits_(t)) for (z,t) in w if !isnothing(digits_(t))&&abs(real(z)-left[1])<.2&&(page==2||imag(z)>.2)]; need(!isempty(at))
        for (y,id) in at
            need(id<10^9); row=[(z,t) for (z,t) in w if abs(imag(z)-imag(y))<.16]; n=cell(row,count_at); need(isnothing(n)||1<=n<=50)
            m=[cell(row,real(c)) for c in column[1:6]]; need(all(x->isnothing(x)||x==1,m)); k=count(!isnothing,m); need(cell(row,real(column[7]))==k)
            name=join([t for (z,t) in sort([q for q in row if abs(real(q[1])-place)<1.28];by=q->real(q[1]))]," "); need(haskey(KIND,name)); push!(out,Any[id,KIND[name],n,k])
        end
    end
    sort!(out;by=first,alg=MergeSort)
end
function agree(a,b)
    a,b=([site(r,0,10^9-1) for r in list_(x)] for x in (a,b)); i,j=[x.id for x in a],sort([x.id for x in b]); need(allunique(j)&&issorted(i))
    i==j || return Any["sites",length(i),length(j),setdiff(j,i),setdiff(i,j),[k for k in unique(i) if count(==(k),i)>1]]
    for x in a
        y=b[findfirst(s->s.id==x.id,b)]
        for (name,f) in (("place",:place),("participants",:people),("SUM",:sum)); u,w=getfield(x,f),getfield(y,f); u===w||u==w || return Any["cell",x.id,name,u,w]; end
    end
    nothing
end

visits(v)=(arity_(v,3); Any[wide(v[1])<0,star(word(v[2],STARS)),word(v[3],("2weeks","12months"))])
five(v)=[marked(x,PLUS) for x in arity_(v,5)]
signs(r,more)=(s=[sign(x) for (x,m) in r if star(m)||more&&m=="+"]; [-1 in s,1 in s])
tally(v)=(t=collect(values(table(flag_,v))); [count(==(true),t),count(==(false),t)])
groups(r,said)=(s=table(flag_,said); Dict(k=>Any[signs(x,false),signs(x,true),get(s,k,nothing)] for (k,x) in table(five,r)))
age(a,b)=(way=("lower","higher"); Any[word(a,way)!=word(b,way),nothing])
facets(v)=table(r->[n for (n,_,m) in filter(t->(wide(t[2]); star(word(t[3],STARS))),keyed(r,3))],v)
# Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
const RETIRED=Dict(("main_FE","nonretired")=>[0,0,0],("main_FE","not_retired")=>[0,0,0],("main_FE","retired")=>[1457,4622,1525],("restricted_three","worker")=>[0,0,0],("restricted_three","retired")=>[1515,3513,1418],("restricted_three","seeker")=>[1063,9380,1501])
comparison(m,a,b)=(need(haskey(RETIRED,(m,a))&&haskey(RETIRED,(m,b))); (RETIRED[(m,a)]-RETIRED[(m,b)])/10000)
labels(v)=begin a,b,c=wide.(arity_(v,3)); [a>0 ? "exercise_up" : "exercise_not_up",b>0 ? "depression_up" : "depression_not_up",c>0 ? "health_worse" : c<0 ? "health_better" : "unchanged"] end
direction(b,good,bad)=(number(b); need(number(good)!=number(bad)); iszero(b) ? "unchanged" : sign(b)==sign(bad-good) ? "health_worse" : "health_better")
function care(u,v)
    f,m=(number(x,0,168) for x in arity_(u,2)); g,n=(number(x,0,168) for x in arity_(v,2)); w,h=less(g,f),less(n,m)
    (gap=[less(m,f),less(n,g)],change=[w,h],growth=[ratio(w,f),ratio(h,m)],ratio=[ratio(m,f),ratio(n,g)])
end
function margin(v)
    g=[[code(x,-1000,1000) for x in arity_(r,4)] for r in list_(v)]; need(length(g) in 1:2)
    for (a,b,c,d) in g; low,high=extrema((0,a,c,c+b)); need(b-a==d-c&&high-low<=1000); end
    m=sum(g)/length(g); a,b,c,d=abs.(m); Any[m,(a+b-c-d)/2,min(a,b)>max(c,d)]
end
function printed_answers(rested,blocked,x,y)
    maybe(flag_,rested); maybe(flag_,blocked); x,y=some(x,1,5),some(y,1,5); k=isnothing(x)||isnothing(y) ? nothing : (x<=3)+(y<=3)
    Any[k,rested===true ? "rested" : rested===false&&blocked===true&&!isnothing(k) ? ("risk","border","insufficient")[k+1] : nothing]
end
strata(low,high,mean)=begin f(x)=code(x,0,100); (a,b),(c,d),m=f.(arity_(low,2)),f.(arity_(high,2)),f(mean); [a-m,d-m,d-a,c-a,d-b] end
risk_gap(v)=(x=[code(y,0,1000) for y in arity_(v,2)]; x[1]-x[2])
rest(v)=begin a,b=[whole.(arity_(r,3)) for r in arity_(v,2)]; n=[sum(a);b]; all_=sum(n); need(all_>0); [n;half_up.(1000n,all_)] end
class(v)=(arity_(v,6); (size=number(v[1],1,5),b=wide(v[2]),star=star(word(v[3],STARS)),same=(str_(v[4]),str_(v[5]),(number(v[6],1,MAXC); need(isinteger(v[6])); v[6]))))
function classes(a,b)
    x,y=loose(class)(a),loose(class)(b); (isnothing(x)||isnothing(y)||x.same!=y.same) && return nothing
    printed(x.b,8); printed(y.b,8); Any[x.size<y.size&&x.b<y.b,x.star,y.star,less(x.b,y.b),nothing]
end

const OPS=Dict("H01"=>Dict("marks"=>one(marks)),"H03"=>Dict("deficit"=>one(deficit),"family"=>one(family)),"H07"=>Dict("means"=>one(means),"lost"=>one(lost)),"H10"=>Dict("dimensions"=>one(dimensions)),"H13"=>Dict("single"=>many(2,(a,b)->loose(p->single(p...))([a,b])),"pairs"=>one(pairs_)),
 "H15"=>Dict("sites"=>many(3,sites),"figure"=>many(3,figure),"people"=>many(2,people),"layout"=>one(layout),"agree"=>many(2,agree)),"H16"=>Dict("visits"=>one(visits)),
 "H22"=>Dict("domains"=>many(2,(r,m)->loose(p->signs(five(p),flag_(m)))(r)),"tally"=>one(tally),"groups"=>many(2,groups)),"H24"=>Dict("age"=>many(2,age),"facets"=>one(facets)),
 "H26"=>Dict("comparison"=>many(3,(m,a,b)->loose(p->comparison(p...))([m,a,b])),"labels"=>one(labels),"direction"=>many(3,direction)),"H27"=>Dict("care"=>many(2,care)),"H28"=>Dict("margin"=>one(loose(margin))),
 "H29"=>Dict("printed"=>many(4,(p...)->loose(p->printed_answers(p...))(p)),"strata"=>many(3,(p...)->loose(p->strata(p...))(p)),"risk_gap"=>one(loose(risk_gap)),"rest"=>one(rest)),"H30"=>Dict("classes"=>many(2,classes)))
serve(Dict("contrast.$g"=>(x->begin k,p=arity_(x,2); need(haskey(d,str_(k))); d[k](p) end) for (g,d) in OPS))
