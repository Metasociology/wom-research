function forward(x)
    r,view,other=arity_(x,3); need(str_(view)!=str_(other)); for (_,w,a,b) in keyed(r,4); str_(w); count_(a,5); maybe(v->count_(v,5),b); end
    (; compare([(Int(a),w==view ? 0 : 1,float(b)) for (_,w,a,b) in r if !isnothing(b)&&w in (view,other)])...,missing=count(v->isnothing(v[4]),r))
end
function reverse_(x)
    r,view=arity_(x,2); str_(view); for (_,w,a,z) in keyed(r,4); str_(w); count_(a,5); maybe(str_,z); end
    (; compare([(w,a>0 ? 0 : 1,float(z==view)) for (_,w,a,z) in r if !isnothing(z)])...,missing=count(v->isnothing(v[4]),r))
end
# Table 1, printed page 1606, in thousandths. true stands for p < .05 against the community response.
const TABLE1=Dict("substances"=>Dict("community"=>(0,false),"expressive"=>(129,true),"utilitarian"=>(80,false),"theistic"=>(-211,true)),"trouble"=>Dict("community"=>(0,false),"expressive"=>(203,true),"utilitarian"=>(77,false),"theistic"=>(-226,true)),
 "volunteering"=>Dict("community"=>(0,false),"expressive"=>(-305,true),"utilitarian"=>(-303,true),"theistic"=>(27,false)))
function published(x)
    o,v,w=str_.(arity_(x,3)); need(haskey(TABLE1,o)&&v!=w); row=TABLE1[o]; need(haskey(row,v)&&haskey(row,w)); (ratio=exp((row[v][1]-row[w][1])/1000),differs=w=="community" ? row[v][2] : v=="community" ? row[w][2] : nothing)
end
# Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
const TABLE2=Dict("expressivist"=>(1106=>"***",876=>"***",25=>"","***"),"utilitarian"=>(534=>"**",848=>"***",205=>"","**"),"theistic"=>(553=>"**",733=>"**",1242=>"***","***"),"moral relativist"=>(225=>"",-120=>"",-391=>"**","***"),
 "friends using substances"=>(-9=>"",-81=>"",15=>"",""),"friends in trouble"=>(-6=>"",-172=>"",-67=>"",""),"friends volunteering"=>(49=>"",-20=>"",82=>"",""),"friends of the same religion"=>(18=>"",-40=>"",58=>"",""),
 "adult network closure"=>(-162=>"**",-168=>"*",61=>"","**"),"dating"=>(35=>"",34=>"",-150=>"",""),"number of friends"=>(177=>"",270=>"*",-28=>"",""))
function second(x)
    p=str_(arity_(x,1)[1]); need(haskey(TABLE2,p)); e,u,t,joint=TABLE2[p]; pair(q)=Any[q[1]/1000,q[2]]; (expressive=pair(e),utilitarian=pair(u),theistic=pair(t),joint=joint)
end
serve(Dict("R13.forward"=>forward,"R13.reverse"=>reverse_,"R13.published"=>published,"R13.second"=>second))
