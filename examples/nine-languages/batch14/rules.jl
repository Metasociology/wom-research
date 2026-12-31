function brokerage(x)
    w,t,e,u=arity_(x,4); who=names_(w); ego=at_(who,e); g=graph(who,rows(t,2)); near=findall(g[ego,:])
    open_=Set((a,b) for a in near for b in near if a<b&&!g[a,b]); holes=length(open_)
    for (p,q) in rows(u,2); k=minmax(at_(who,p),at_(who,q)); need(k in open_); delete!(open_,k); end
    (opportunities=holes,used=length(u))
end
# Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
function category(x)
    by=Dict{String,Vector{NTuple{2,Float64}}}(); for (_,h,a,b) in keyed(arity_(x,1)[1],4); push!(get!(by,str_(h),[]),(number(a),number(b))); end
    p,q=(maximum(abs(v[k]-g[1][k]) for g in values(by) for v in g;init=0.0) for k in 1:2)
    (p==0||q==0) && return (correlation=nothing,value=nothing,slope=p==0 ? nothing : 0.0)
    u=(2.0^exponent(p),2.0^exponent(q)); over(a,b)=summed([summed([(g[i][a]-g[j][a])/u[a]*((g[i][b]-g[j][b])/u[b]) for i in 1:length(g) for j in 1:i-1])/length(g) for g in values(by)])
    r=over(1,2)/sqrt(over(1,1)*over(2,2)); (correlation=r,value=abs(r),slope=over(1,2)/over(1,1)*(u[2]/u[1]))
end
function contingency(x)
    r,few=arity_(x,2); whole(few); compare([((bit_(f),bit_(l)),Int(whole(n)>few),share(v)) for (_,n,f,l,v) in keyed(r,5)])
end
serve(Dict("F08.brokerage"=>brokerage,"F08.category"=>category,"F08.contingency"=>contingency))
