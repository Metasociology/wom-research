"""CV02. All proper joint margins fixed by true class."""
from collections import Counter
from itertools import product,combinations
from math import comb
from fractions import Fraction as Q
import vote
if not __debug__:raise RuntimeError('no -O')
keys=[''.join(p)for p in product('01',repeat=6)]
def project(t,js):
    return Counter({bits:sum(t.get(k,0)for k in keys if all(k[i]==b for i,b in zip(js,bits)))for bits in product('01',repeat=len(js))})
def inspect(t):
    assert set(t)<=set(keys)and all(type(q)==int and q>=0 for q in t.values())
    h=[sum(t.get(k,0) for k in keys if k.count('1')==j)for j in range(7)]
    s=[sum(v*comb(r,j)for r,v in enumerate(h))for j in range(7)]
    assert s[4]-4*s[5]+10*s[6]==sum(h[4:])
    assert s[3]-3*s[4]+6*s[5]-10*s[6]==sum(h[3:])
    a,b=[min(t.get(k,0)for k in keys if k.count('1')%2==r)for r in (0,1)]
    return {'hist':h,'S':s,'u_range':[s[6]-a,s[6]+b]}
def solve(last):
    n,m=last['N'],last['m']
    a,b=last['tp'],last['fp']
    h=Q(last['H_loss'])
    neg=vote.realize(n-m,b,4,0)
    residual=vote.realize(m-32,[z-16 for z in a],4,21851)
    def block(r):
        t=Counter(residual)
        for mask in keys:
            if mask.count('1')%2==r:t[mask]+=1
        return dict(sorted(t.items()))
    tables=[block(i)for i in [0,1]]
    for p in tables:
        assert sum(p.values())==m
        assert all(project(p,[i])[('1',)]==a[i]for i in range(6))
    assert sum(neg.values())==n-m and all(project(neg,[i])[('1',)]==b[i]for i in range(6))
    for size in range(6):
        for js in combinations(range(6),size):
            assert project(tables[0],js)==project(tables[1],js)
    z=inspect(neg)
    assert z['u_range']==[0,0] and not sum(z['hist'][2:])
    out={}
    for label,t in zip(['even','odd'],tables):
        d=inspect(t)
        assert d['u_range']==[21851,21852]
        tp=sum(d['hist'][4:])
        loss=Q(m-tp,2)
        out[label]=dict(positive=t,info=d,tp=tp,loss=str(loss),loss_minus_H=str(loss-h))
    assert out['even']['info']['S'][:6]==out['odd']['info']['S'][:6]
    return dict(version='CV02.1',N=n,m=m,H_loss=str(h),negative=neg,neg_info=z,examples=out)
