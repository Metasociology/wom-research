# Raw JSON reader and typed JSON writer. One request per line: ["id",[arguments]].
struct Reject <: Exception end
need(ok::Bool)=ok || throw(Reject())
const MAXC=9007199254740991
mutable struct Src; s::Vector{UInt8}; p::Int; end
ws!(r)=(while r.p<=length(r.s) && r.s[r.p] in b" \t\r\n"; r.p+=1; end)
function value!(r)
    ws!(r); c=Char(r.s[r.p])
    if c=='['
        r.p+=1; out=Any[]; ws!(r)
        if r.s[r.p]==UInt8(']'); r.p+=1; return out; end
        while true
            push!(out,value!(r)); ws!(r); e=Char(r.s[r.p]); r.p+=1
            e==']' && return out
            e==',' || error("json")
        end
    elseif c=='{'
        r.p+=1; out=Dict{String,Any}(); ws!(r)
        if r.s[r.p]==UInt8('}'); r.p+=1; return out; end
        while true
            ws!(r); k=string!(r); ws!(r); r.s[r.p]==UInt8(':') || error("json"); r.p+=1
            out[k]=value!(r); ws!(r); e=Char(r.s[r.p]); r.p+=1
            e=='}' && return out
            e==',' || error("json")
        end
    elseif c=='"'; return string!(r)
    elseif c=='n'; r.p+=4; return nothing
    elseif c=='t'; r.p+=4; return true
    elseif c=='f'; r.p+=5; return false
    end
    q=r.p
    while r.p<=length(r.s) && r.s[r.p] in b"+-0123456789.eE"; r.p+=1; end
    t=String(r.s[q:r.p-1])
    n=occursin(r"^-?[0-9]+$",t) ? tryparse(Int64,t) : nothing
    isnothing(n) ? parse(Float64,t) : n
end
function hex!(r)
    u=parse(UInt32,String(r.s[r.p:r.p+3]);base=16); r.p+=4; u
end
function string!(r)
    r.p+=1; out=UInt8[]
    while true
        c=r.s[r.p]; r.p+=1
        c==UInt8('"') && return String(out)
        if c==UInt8('\\')
            e=Char(r.s[r.p]); r.p+=1
            if e=='u'
                u=hex!(r)
                if 0xd800<=u<0xdc00; r.p+=2; u=0x10000+((u-0xd800)<<10)+(hex!(r)-0xdc00); end
                append!(out,codeunits(string(Char(u))))
            else
                push!(out,UInt8(get(Dict('n'=>'\n','t'=>'\t','r'=>'\r','b'=>'\b','f'=>'\f'),e,e)))
            end
        else push!(out,c) end
    end
end
isnum(x)=x isa Real && !(x isa Bool)
# Bool is a Real in Julia and 1==true, so the type is tested before the value.
real_(x)=(need(isnum(x)&&isfinite(x)); x)
iscount(x,m=MAXC)=isnum(x)&&isfinite(x)&&0<=x<=m&&isinteger(x)
count_(x,m=MAXC)=(need(iscount(x,m)); Int(x))
isbit(x)=iscount(x,1)
bit_(x)=count_(x,1)
flag_(x)=(need(x isa Bool); x)
isname(x)=x isa String && !isempty(x)
str_(x)=(need(isname(x)); x)
list_(x)=(need(x isa Vector); x)
arity_(x,n)=(need(x isa Vector&&length(x)==n); x)
dict_(x)=(need(x isa Dict); x)
get_(x,k)=(need(x isa Dict&&haskey(x,k)); x[k])
ratio(a,b)=iszero(b) ? nothing : a/b
quote_(s)="\""*replace(s,"\\"=>"\\\\","\""=>"\\\"",r"[\x00-\x1f]"=>c->"\\u"*string(Int(c[1]),base=16,pad=4))*"\""
show_(x::Nothing)="null"
show_(x::Bool)=x ? "true" : "false"
show_(x::Integer)=string(x)
show_(x::AbstractFloat)=(isfinite(x)||error("nonfinite"); string(Float64(x)))
show_(x::AbstractString)=quote_(x)
show_(x::NamedTuple)="{"*join([quote_(string(k))*":"*show_(v) for (k,v) in pairs(x)],",")*"}"
show_(x::Dict)="{"*join([quote_(k)*":"*show_(x[k]) for k in sort!(collect(keys(x)))],",")*"}"
show_(x::Union{AbstractVector,Tuple})="["*join([show_(v) for v in x],",")*"]"
function serve(f)
    out=IOBuffer()
    for line in eachline(stdin)
        text=try
            q=value!(Src(Vector{UInt8}(codeunits(line)),1))
            "{\"s\":\"ok\",\"v\":"*show_(f(q[1],q[2]))*"}"
        catch e
            e isa Reject ? "{\"s\":\"reject\"}" : "{\"s\":\"error\",\"e\":"*quote_(string(nameof(typeof(e))))*"}"
        end
        println(out,text)
    end
    write(stdout,take!(out))
end
