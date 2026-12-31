# compiled: big whole numbers are too slow in the interpreter
const UNIT=big(10)^120
# The coefficients of det(tI-M) and of adj(tI-M)1 are whole numbers. Newton steps on t start above every root.
function leading(w)
    n=size(w,1); n==0 && return Float64[]
    eye=[big(i==j) for i in 1:n,j in 1:n]; b=eye; c=zeros(BigInt,n+1); c[n+1]=1; v=zeros(BigInt,n,n)
    for k in 1:n
        v[:,n-k+1]=[sum(b[i,:]) for i in 1:n]; a=[sum(w[i,h]*b[h,j] for h in 1:n) for i in 1:n,j in 1:n]
        c[n-k+1]=-sum(a[i,i] for i in 1:n)÷k; b=a+c[n-k+1]*eye
    end
    t=maximum(sum(w[i,:]) for i in 1:n)*UNIT; stride=2
    while true
        p=UNIT; q=big(0)
        for e in n:-1:1; q=q*t÷UNIT+p; p=p*t÷UNIT+c[e]*UNIT; end
        p<0 && (stride=1)                                   # a double step went past the leading root
        d=p*UNIT*stride÷q; t-=d; abs(d)<=big(10)^50 && break
    end
    y=[foldl((s,e)->s*t÷UNIT+v[i,e]*UNIT,n:-1:1;init=big(0)) for i in 1:n]
    [Float64(s//maximum(y)) for s in y]
end
function project(x)
    r,year=arity_(x,2); year=whole(year); all_=[(str_(c),str_(p),whole(y)) for (c,p,y) in rows(r,3)]; need(allunique(all_)); now=[t for t in all_ if year-2<=t[3]<=year]
    crew=sort!(unique(t[1] for t in now)); n=length(crew); need(1<=n<=12); team=[Set(t[2] for t in now if t[1]==c) for c in crew]
    w=[i==j ? 0 : length(intersect(team[i],team[j])) for i in 1:n,j in 1:n]; shared=[Any[crew[i],crew[j],w[i,j]] for i in 1:n for j in i+1:n if w[i,j]>0]
    on=[any(>(0),w[i,:]) for i in 1:n]; length(components(w.>0,on))>1 && return (shared=shared,centrality=nothing)
    k=findall(on); v=zeros(n); v[k]=leading(w[k,k]); (shared=shared,centrality=[Any[crew[i],v[i]] for i in 1:n])
end
function status(x)
    casts,w=arity_(x,2); number(w,0); below=Dict{String,Set{String}}()
    for c in list_(casts); s=names_(c); for i in eachindex(s); union!(get!(below,s[i],Set{String}()),s[i+1:end]); end; end
    who=sort!(collect(keys(below))); n=length(who); need(1<=n<=12); m=[j>n ? 1.0 : (i==j)-w*(who[j] in below[who[i]]) for i in 1:n,j in 1:n+1]
    for k in 1:n
        need(m[k,k]>1e-12)
        for i in 1:n; f=m[i,k]/m[k,k]; i!=k&&f!=0&&(m[i,:]-=f*m[k,:]); end
    end
    [Any[who[i],m[i,n+1]/m[i,i],length(below[who[i]])] for i in 1:n]
end
serve(Dict("C01.project"=>project,"C02.status"=>status))
