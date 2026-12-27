"""Conditional vote ranges with fixed marginal predictions, no fitted model."""
from fractions import Fraction as F
from itertools import product
from collections import Counter

if not __debug__:raise RuntimeError('Run without -O')
def valid(n,cs,k):
    if type(n)!=int or n<1 or type(k)!=int or not 1<=k<=len(cs):raise ValueError("size")
    if any(type(c)!=int or not 0<=c<=n for c in cs):raise ValueError("margin")

def bounds(n,cs,k):
    valid(n,cs,k)
    desc=sorted(cs,reverse=True)
    # Every subset of s voters contributes <=(k-1) votes outside winning positions.
    lower=max([0]+[-(- (sum(desc[:s])-(k-1)*n)//(s-k+1)) for s in range(k,len(cs)+1)])
    # At least k-j votes come from the remaining voters on every win.
    upper=min([n]+[sum(desc[j:])//(k-j) for j in range(k)])
    assert lower<=upper
    return lower,upper

def realize(n,cs,k,y):
    valid(n,cs,k)
    if type(y)!=int or not 0<=y<=n:raise ValueError("target")
    win=[min(c,y)for c in cs]
    fail=[c-v for c,v in zip(cs,win)]
    if sum(win)<k*y or sum(fail)>(k-1)*(n-y):raise ValueError("infeasible")
    result=Counter()
    for size,row in [(y,win),(n-y,fail)]:
        if not size:
            assert not any(row)
            continue
        # Encode consecutive arcs by endpoints instead of saving a sentence file.
        cursor=0
        arcs=[]
        cuts={0,size}
        for length in row:
            end=(cursor+length)%size
            arcs.append((cursor,length))
            cuts.update((cursor,end))
            cursor=end
        for l,r in zip(sorted(cuts),sorted(cuts)[1:]):
            mask=''.join(str(int((l-a)%size<b))for a,b in arcs)
            result[mask]+=r-l
    assert sum(result.values())==n
    assert [sum(v for mask,v in result.items() if mask[i]=='1') for i in range(len(cs))]==list(cs)
    assert sum(v for mask,v in result.items() if mask.count('1')>=k)==y
    return dict(sorted(result.items()))

def tiny():
    total=0
    for n in [1,2,3]:
        for k in [1,2,3]:
            observed={}
            for z in product(range(2),repeat=3*n):
                m=tuple(sum(z[j::3])for j in range(3))
                y=sum(sum(z[j:j+3])>=k for j in range(0,len(z),3))
                observed.setdefault(m,set()).add(y)
            for m,values in observed.items():
                l,u=bounds(n,m,k)
                assert values==set(range(l,u+1))
                for t in range(n+1):
                    try:realize(n,m,k,t)
                    except ValueError:assert t not in values
                    else:assert t in values
                    total+=1
    return total

def solve(loss_result):
    p=loss_result['fixed_m']
    N=542081
    m=p['possible']['m']
    assert p['x']=='1/2' and m==60945
    a,b=map(list,zip(*p['possible']['tp_fp']))
    def loss(t,f):return str(F(m-t+2*f,2))
    result=dict(version='CV01.1',N=N,m=m,tp=a,fp=b,H_loss=loss(a[-1],b[-1]),rules={})
    for k in [4,3]:
        t=bounds(m,a,k)
        f=bounds(N-m,b,k)
        records=[]
        for ta,fa in [(t[1],f[0]),(t[0],f[1])]:
            one=realize(m,a,k,ta)
            zero=realize(N-m,b,k,fa)
            ties=lambda r:sum(v for s,v in r.items()if s.count('1')==3)
            d=ties(zero)*2-ties(one)
            records.append(dict(tp=ta,fp=fa,loss=loss(ta,fa),positive=one,negative=zero,
                                tie_positive=ties(one),tie_negative=ties(zero),loss3_minus_loss4=str(F(d,2))))
        result['rules'][str(k)]=records
    return result
