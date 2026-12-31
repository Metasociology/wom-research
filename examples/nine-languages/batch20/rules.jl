part(a,b)=b==0 ? nothing : a/b
function kin(x)
    s=[maybe(str_,v[2]) for v in keyed(arity_(x,1)[1],2)]; need(all(v->isnothing(v)||v in ("none","not asked","refused","helped"),s)); n(k)=count(v->isequal(v,k),s)
    (none=n("none"),notAsked=n("not asked"),refused=n("refused"),helped=n("helped"),unknown=n(nothing),helpedIfAsked=part(n("helped"),n("helped")+n("refused")))
end
function disposable(x)
    v=arity_(x,8); b=[maybe(bit_,w) for w in v[1:5]]; start=float(number(v[6])); seen=float(number(v[8])); last_=maybe(w->float(number(w)),v[7]); need(start<=seen&&(isnothing(last_)||start<=last_<=seen)); has(r,k)=any(w->isequal(w,k),r)
    candidate=has(b[1:4],0) ? false : has(b[1:4],nothing) ? nothing : true; apart=has(b[2:5],0)&&has(b[2:5],1) ? true : has(b[2:5],nothing) ? nothing : false
    (candidate=candidate,days=something(last_,seen)-start,ended=!isnothing(last_),apart=apart)
end
function baselines(x)
    p,t=arity_(x,2); keyed(p,3); for (_,c,u) in p; str_(c); str_(u); end; g=graph(heads(p),rows(t,2)); n=length(p); pairs=[(p[i][2]==p[j][2],p[i][3]==p[j][3],g[i,j]) for i in 1:n for j in 1:i-1]
    function report(within)
        q=[v for v in pairs if v[2]||!within]; tied=[v for v in q if v[3]]; seen=part(count(first,tied),length(tied)); chance=part(count(first,q),length(q)); (observed=seen,expected=chance,excess=minus(seen,chance))
    end
    (whole=report(false),within=report(true),crossing=count(v->v[3]&&!v[2],pairs))
end
consolidation(x)=compare([(bit_(b),1-bit_(a),bit_(t)) for (a,b,t) in rows(arity_(x,1)[1],3)])
function turnover(x)
    n=zeros(Int,2,2); for (s,e) in rows(arity_(x,1)[1],2); n[bit_(s)+1,bit_(e)+1]+=1; end
    (formed=part(sum(n[2,:]),sum(n)),remaining=part(n[2,1],sum(n[:,1])),endedSame=part(n[2,2],sum(n[2,:])),endedDifferent=part(n[1,2],sum(n[1,:])))
end
function formation(x)
    p,f,l=arity_(x,3); keyed(p,2); high=Int[bit_(v[2]) for v in p]; who=heads(p); a=graph(who,rows(f,2),true); b=graph(who,rows(l,2),true); n=length(who)
    function level(h)
        q=[(a[i,j],b[i,j]) for i in 1:n for j in 1:n if i!=j&&high[i]==h]; rate(k)=part(count(==((k,true)),q),count(v->v[1]==k,q)); (formed=rate(false),kept=rate(true))
    end
    (high=level(1),low=level(0))
end
function synthesis(x)
    f,trait,measure=arity_(x,3); str_(trait); str_(measure); for v in rows(f,5); foreach(str_,v); need(v[5] in ("+","-","ns")); end; need(allunique([Tuple(v[1:4]) for v in f]))
    r=[v for v in f if v[3]==trait&&v[4]==measure]; plus,less_,ns=(count(v->v[5]==k,r) for k in ("+","-","ns"))
    (studies=length(unique(v[1] for v in r)),positive=plus,negative=less_,ns=ns,reading=isempty(r) ? "not assessed" : plus>0&&less_>0 ? "conflicting" : ns==length(r) ? "not significant" : ns>0 ? "mixed" : plus>0 ? "positive" : "negative")
end
serve(Dict("R07.kin"=>kin,"R07.disposable"=>disposable,"R08.baselines"=>baselines,"R08.consolidation"=>consolidation,"R08.turnover"=>turnover,"R22.formation"=>formation,"R22.synthesis"=>synthesis))
