amount(v)=float(number(v,0))
function membership(x)
    s,l,j=arity_(x,3); path=[amount(s)]; share(l); for v in list_(j); push!(path,path[end]*(1-l)+amount(v)); end
    (path=path,peak=findfirst(>=(maximum(path)-1e-9),path)-1)
end
function reciprocity(x)
    e,me=arity_(x,2); str_(me); for (a,b,k) in rows(e,3); need(str_(a)!=str_(b)); need(isnothing(k)||str_(k) in ("receiver","anyone")); end
    function row(kind)
        n=[0,0,0]; for (i,(a,b,k)) in enumerate(e)
            (a==me&&isequal(k,kind))||continue
            later=[v[1] for v in e[i+1:end] if v[2]==me]; n[isempty(later) ? 3 : b in later ? 1 : 2]+=1
        end; n
    end
    (specific=row("receiver"),generalized=row("anyone"),unknown=row(nothing))
end
function spillover(x)
    r,own,shared=arity_(x,3); r=[(p,maybe(str_,a),Int(whole(n))) for (p,a,n) in keyed(r,3)]; amount(own); number(shared); lost=shared!=0&&any(isnothing(a)&&n>0 for (_,a,n) in r)
    [Any[p,lost||shared!=0&&isnothing(a) ? nothing : exact(own,n,shared,sum(m for (q,b,m) in r if b==a&&q!=p;init=0))] for (p,a,n) in r]
end
function accumulate_(x)
    r,keep,rate,kind,periods=arity_(x,5); keyed(r,3); need(length(r)==2); share(keep); number(rate,0,10); need(str_(kind) in ("proportional","equal")); count_(periods,50)
    paths=map(r) do (_,k,n)
        p=[amount(k)]; number(n,0,10); need(k>0); for _ in 1:periods; push!(p,keep*p[end]+rate*n*(kind=="equal" ? 1 : p[end])); end; p
    end
    ends=[(first(paths[1]),first(paths[2])),(last(paths[1]),last(paths[2]))]; (paths=paths,gap=[a-b for (a,b) in ends],ratio=Any[b==0 ? nothing : a/b for (a,b) in ends])
end
function network(x)
    r,now,lasts=arity_(x,3); number(now); amount(lasts); ready=Tuple{String,Float64}[]; unknown=String[]
    for (p,a,b,t,m) in keyed(r,5)
        isnothing(t)||need(number(t)<=now)
        # As written, 10.3 less 10 is .3. In floats it is a little more.
        c=(maybe(v->bit_(v)==1,a),maybe(v->bit_(v)==1,b),maybe(v->exact(now,1,v,-1,lasts,-1)<=0,t)); amount(m)
        any(==(false),c)&&continue; any(isnothing,c) ? push!(unknown,p) : push!(ready,(p,amount(m)))
    end
    (ready=sort(first.(ready)),unknown=sort(unknown),amounts=sort(last.(ready)))
end
serve(Dict("F17.membership"=>membership,"F17.reciprocity"=>reciprocity,"F17.spillover"=>spillover,"F20.accumulate"=>accumulate_,"F20.network"=>network))
