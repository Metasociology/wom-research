"""CL01.1. Whole-test cost at fixed published operating points, not retraining."""
from fractions import Fraction as Q
N=542081
names=['SC','SPC','4','8','16','H']
rows=[(782,496,607,921),(820,562,667,932),(821,635,716,940),
      (816,643,719,940),(809,654,723,941),(813,662,730,942)]
if not __debug__:raise RuntimeError('run without -O')

def matches(m,t,b,row):
    # m actual positives, t true positives, b false positives
    if any(type(i)!=int for i in (m,t,b)) or not (0<m<N and 0<t<=m and 0<=b<=N-m):return False
    v=N-m-b
    a=t+b
    x=m+a
    y=2*N-x
    return all(abs(1000*num-score*den)*2<=den for (num,den),score in zip([
       (t,a),(t,m),(2*t,x),(m*2*t*y+(N-m)*2*v*x,N*x*y)],row))

def bands(m,row):
    p,r,f,w=row
    for t in range((m*(2*r-1)+1999)//2000,m*(2*r+1)//2000+1):
        lo=max(0,(2000*t+2*p)//(2*p+1)-t)
        hi=min(N-m,2000*t//(2*p-1)-t)
        opts=[b for b in range(lo,hi+1) if matches(m,t,b,row)]
        if opts:yield (t,opts[0],opts[-1],len(opts))

def point(m,h,opts,easy):
    # For any fixed H, each other model varies independently on these same labels.
    t,lo,hi,_=h
    b=lo if easy else hi
    comp=[]
    for g in opts[:-1]:
        nums=[]
        for u,l,r,_ in g:
            assert t>u
            v=r if easy else l
            nums.append(((b-v)/(t-u),u,v))
        # Ratios have numerators and positive denominators < N, with absolute
        # cross products < N**2. Verify the chosen extrema exactly by products.
        _,u,v=(min if easy else max)(nums)
        assert all(((b-v)*(t-z)-(b-a)*(t-u))*(1 if easy else -1)<=0 for _,z,a in nums)
        comp.append([u,v])
    ratios=[Q(b-v,t-u) for u,v in comp]
    return max(ratios),m,comp+[[t,b]],names[ratios.index(max(ratios))]

def encode(p):
    q,m,c,z=p
    assert all(matches(m,*v,row)for v,row in zip(c,rows))
    return dict(bound=str(q),m=m,tp_fp=c,binding=z)

def solve():
    a,b,c=60932,61041,110
    assert (a,b,c)==(60932,61041,110)
    totals=[0]*6
    lower=[];upper=[]
    for m in range(a,b+1):
        opts=[list(bands(m,row))for row in rows]
        assert all(opts)
        for j,v in enumerate(opts):totals[j]+=sum(y[3]for y in v)
        lower.append(min(point(m,h,opts,True)for h in opts[-1]))
        upper.append(max(point(m,h,opts,False)for h in opts[-1]))
    assert totals==[113763, 297466, 372524, 71520, 336198, 364141]
    lo=min(lower);hi=max(upper)
    # Same-label witnesses for opposite decisions. Compare a miss at half the cost of a false alarm.
    pair=max(zip(lower,upper),key=lambda p:p[1][0]-p[0][0])
    x=Q(1,2)
    assert pair[0][0]<x<pair[1][0]
    assert pair[0][1]==pair[1][1]
    def gaps(c):
        u,v=c[-1]
        return [str(b-v+x*(u-t))for t,b in c[:-1]]
    return dict(version='CL01.1',n=N,models=names,totals=totals,lower=encode(lo),upper=encode(hi),
        fixed_m=dict(x=str(x),possible=encode(pair[0]),fails=encode(pair[1]),gaps=[gaps(j[2])for j in pair]))
