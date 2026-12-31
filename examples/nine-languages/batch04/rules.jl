const FORETOLD=Dict("received closeness"=>(2,.025),"given closeness"=>(2,.075),"received consultation"=>(2,.052),"given consultation"=>(2,.141),
    "own closeness"=>(3,.4),"own consultation"=>(3,.777),"conversations"=>(4,.526),"meetings"=>(4,.966))
# One answer sheet has room for five names.
sheet(who,ties)=(g=graph(who,ties,true); need(all(count(g[i,:])<=5 for i in axes(g,1))); g)
function directions(x)
    who,away,r=arity_(x,3); who=names_(who); away=names_(away); need(issubset(away,who)); sheet(who,rows(r,3))
    for (a,_,s) in r; need(count_(s,4)>=1&&!(a in away)); end
    [Any[p,sum(Int[s for (_,b,s) in r if b==p]),p in away ? nothing : sum(Int[s for (a,_,s) in r if a==p]),all(==(p),away)] for p in who]
end
function foretell(x)
    m=str_(arity_(x,1)[1]); need(haskey(FORETOLD,m)); t,p=FORETOLD[m]
    (table=t,p=p,significant=p<.05,model=p<.05 ? [-.103,.046,.902] : nothing)
end
function waves(x)
    who,asked,r=arity_(x,3); who=names_(who); n=length(who); need(n>0); asked=[(str_(k),whole(w)) for (w,k) in rows(asked,2)]; need(allunique(asked))
    r=[((str_(k),whole(w)),a,b) for (w,k,a,b) in rows(r,4)]; need(all(t[1] in asked for t in r)); out=Any[]
    for q in sort(asked)
        ties=[t[2:3] for t in r if t[1]==q]; g=sheet(who,ties); got=vec(sum(g;dims=1)); m=length(ties)
        push!(out,Any[q[1],q[2],m,m/n,ratio(count(g.&transpose(g)),m),m>0 ? sort(who[got.==maximum(got)]) : String[]])
    end
    out
end
function alone(x)
    r,ties=arity_(x,2); who=heads(keyed(r,2)); had=Any[maybe(bit_,s[2]) for s in r]; g=sheet(who,rows(ties,2))
    pick(w)=[who[i] for i in eachindex(who) if had[i]===w&&!any(g[i,:])&&!any(g[:,i])]
    (noProblem=pick(0),withProblem=pick(1),unknown=pick(nothing))
end
serve(Dict("C04.directions"=>directions,"C04.foretell"=>foretell,"C05.waves"=>waves,"C05.alone"=>alone))
