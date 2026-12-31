function moves(x)
    flows,age=arity_(x,2); maybe(str_,age); r=[(str_(a),str_(b),str_(g),whole(n)) for (a,b,g,n) in rows(flows,4)]; need(isnothing(age)||any(t->t[3]==age,r))
    total(p,k)=sum(Int[t[4] for t in r if t[1]!=t[2]&&t[k]==p&&(isnothing(age)||t[3]==age)])
    [Any[p,total(p,2),total(p,1),total(p,2)-total(p,1)] for p in sort!(unique([t[k] for k in 1:2 for t in r]))]
end
function position(x)
    r=keyed(arity_(x,1)[1],4); need(!isempty(r)); who=heads(r); n=[whole(t[k]) for t in r,k in 2:4]
    lead(k)=sort(who[n[:,k].==maximum(n[:,k])])
    (residents=lead(1),arrivals=lead(2),departures=lead(3),net=[Any[p,n[i,2]-n[i,3]] for (i,p) in enumerate(who)])
end
composition(x)=compare([(str_(g),1-bit_(a),bit_(y)) for (_,a,g,y) in keyed(arity_(x,1)[1],4)])
function pathway(x)
    a,c,b=arity_(x,3); foreach(v->number(v,-1,1),(a,b,c)); need(abs(a)<1)
    # Near one the differences lose their digits in floats. They are taken from the numbers as written and rounded once.
    a,b,c=written.((a,b,c)); need(1+2a*b*c-a*a-b*b-c*c>=-1//big(10)^12)
    second=(b-a*c)/(1-a*a); (direct=Float64((c-a*b)/(1-a*a)),second=Float64(second),through=Float64(a*second))
end
serve(Dict("C07.moves"=>moves,"C07.position"=>position,"C09.composition"=>composition,"C09.pathway"=>pathway))
