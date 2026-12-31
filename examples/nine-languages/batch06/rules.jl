# Table 5, thousandths of log odds and standard errors.
const FORMS=["bonding","bridging"]; const MODELS=["alone","together","own ties","race"]; const GROUPS=["Black","Asian","Native","Other"]
const MAIN=[[(-127,32),(-151,35),(-101,36),(-196,39)],[(21,41),(-53,39),(-43,39),(-70,43)]]
const MORE=[[(296,107),(-190,224),(-20,216),(248,101)],[(153,96),(-179,226),(-44,241),(-35,110)]]
function association(x)
    form,model=arity_(x,2); e,s=MAIN[at_(FORMS,form)][at_(MODELS,model)]; lo,hi=100*e-196*s,100*e+196*s; b,l,h=e/1e3,lo/1e5,hi/1e5
    (logOdds=b,interval=[l,h],oddsRatio=exp(b),oddsInterval=[exp(l),exp(h)],differs=lo>0||hi<0)
end
function race(x)
    form,group=arity_(x,2); f=at_(FORMS,form); e,s=MORE[f][at_(GROUPS,group)]; b=(MAIN[f][4][1]+e)/1e3
    (logOdds=b,oddsRatio=exp(b),interaction=[e/1e3,s/1e3])
end
levels(x)=jointly([bit_.(r[2:4]) for r in keyed(arity_(x,1)[1],4)],(:community,:own))
serve(Dict("C10.association"=>association,"C10.race"=>race,"C10.levels"=>levels))
