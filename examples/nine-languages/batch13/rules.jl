amount(v)=number(v,0)
# Amounts are compared as written, so .1 and .7 together reach .8.
over(limit,xs)=exact(limit,-1,(v for x in xs for v in (x,1))...)
function sanction(x)
    r,q,ties=arity_(x,3); keyed(r,3); who=heads(r); hurt=Bool[bit_(v[2])==1 for v in r]
    if q isa Vector
        tasks=names_(q); need(!isempty(tasks)); held=[str_.(list_(v[3])) for v in r]; enough=g->all(t->any(i->t in held[i],g),tasks)
    else
        amount(q); need(q>0); have=[amount(v[3]) for v in r]; enough=g->over(q,have[g])>=0
    end
    harmed=findall(hurt); alone=sort(String[who[i] for i in harmed if enough([i])])
    joint=isnothing(ties) ? (length(harmed)>1&&enough(harmed) ? nothing : false) : any(g->length(g)>1&&enough(g),components(graph(who,rows(ties,2)),hurt))
    (externality=!isempty(harmed),alone=alone,joint=joint,possible=isempty(alone) ? joint : true)
end
credit(x)=(r=[(float(amount(n)),maybe(share,t)) for (_,n,t) in keyed(arity_(x,1)[1],3)]; at(u)=summed([n*something(t,u) for (n,t) in r]); (outstanding=summed([n for (n,_) in r]),callable=[at(0),at(1)]))
function family(x)
    arity_(x,3); a,b=amount.(x[1:2]); r=share(x[3]); need(a<=b); (product=float((b-a)*r),minimum=float(min(b,r)-min(a,r)),additive=float(b-a))
end
function invest(x)
    arity_(x,3); cost,own=amount.(x[1:2]); others=amount.(list_(x[3])); alone=own>cost; both=over(cost,[own;others])>0; (alone=alone,together=both,underinvestment=both&&!alone)
end
serve(Dict("F06.sanction"=>sanction,"F06.credit"=>credit,"F06.family"=>family,"F06.invest"=>invest))
