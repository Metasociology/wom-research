function control(x)
    r=[(bit_(t),bit_(c)*bit_(e),number(y,0)) for (_,t,c,e,y) in keyed(arity_(x,1)[1],5)]
    (efficacy=compare([(t,1-e,y) for (t,e,y) in r]),ties=compare([(e,1-t,y) for (t,e,y) in r]))
end
function tasks(x)
    r=[(str_(p),str_(t),maybe(bit_,v)) for (p,t,v) in rows(arity_(x,1)[1],3)]; need(allunique([v[1:2] for v in r]))
    [(g=[v[3] for v in r if v[2]==t&&!isnothing(v[3])]; Any[t,mean_(g),length(g)]) for t in sort(unique(String[v[2] for v in r]))]
end
function places(x)
    e,t=arity_(x,2); names=heads(keyed(t,2)); size_=[whole(v[2]) for v in t]; need(all(>(0),size_)); p=[(at_(names,a),at_(names,b)) for (a,b) in rows(e,2)]
    [Any[names[i],count(v->v[2]==i,p)/size_[i],count(v->v[1]==i,p)/size_[i]] for i in eachindex(names)]
end
function feedback(x)
    arity_(x,6); d,c,t,f,b=float.(number.(x[1:5],-10,10)); n=count_(x[6],50); need(n>0)
    # Two paths that cancel must leave nothing, since later periods multiply what is left.
    whole_=exact(c,1,t,f); first_=whole_*d; g=0.0; e=Float64[]; y=Float64[]
    for _ in 1:n; push!(e,t*d+b*(first_*g)); g=1+f*b*g; push!(y,first_*g); end
    (efficacy=e,violence=y,mediated=first_==0 ? nothing : exact(t,f)/whole_)
end
serve(Dict("C23.control"=>control,"C23.tasks"=>tasks,"C23.places"=>places,"C23.feedback"=>feedback))
