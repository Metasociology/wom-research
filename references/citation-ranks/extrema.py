"""Ascending rank scores, integer tests and constrained matching."""
from collections import Counter
from bisect import bisect_left
from itertools import permutations
modes=('mid','min','max','dense')
def values(c,mode):
 # Twice the average score only for midranks. Select the first or last sorted slot otherwise.
 n=sum(c.values());p=1;out={}
 for k,x in enumerate(sorted(c),1):
  end=p+c[x]-1;out[x]={'mid':end+p,'min':p,'max':end,'dense':k}[mode];p=end+1
 mu=sum(c[x]*out[x]for x in c)
 v={x:n*out[x]-mu for x in c}
 return v,sum(c[x]*v[x]**2 for x in c)
def assign(x,y,high):
 # Consume final counts from low to high. Minimum uses the largest still feasible past count.
 avail=list(sorted(x));rem=x.copy();pairs=[]
 for f in sorted(y):
  n=y[f]
  while n:
   k=0 if high else bisect_left(avail,f+1)-1
   assert 0<=k<len(avail) and avail[k]<=f
   v=avail[k];m=min(n,rem[v])
   pairs.append((v,f,m));rem[v]-=m;n-=m
   if not rem[v]:avail.pop(k)
 assert not avail
 return pairs
def status(d,V,p):
 if d<=0 or (2000*d)**2<(2*p-1)**2*V:return -1
 return int((2000*d)**2>=(2*p+1)**2*V)
def check_tiny():
 from itertools import combinations_with_replacement
 total=0
 for a in combinations_with_replacement(range(3),4):
  for b in combinations_with_replacement(range(3),4):
   if any(x>y for x,y in zip(a,b))or len(set(a))<2 or len(set(b))<2:continue
   x,y=Counter(a),Counter(b)
   for m in modes:
    u,A=values(x,m);v,B=values(y,m)
    q=[sum(u[r]*v[s]for r,s in zip(a,z))for z in set(permutations(b))if all(r<=s for r,s in zip(a,z))]
    assert [sum(n*u[r]*v[s]for r,s,n in assign(x,y,h))for h in (False,True)]==[min(q),max(q)]
    total+=1
 return total
def necessary(v,y,p):
 a=sorted([v[z]for z,n in y.items()for _ in range(n)])
 n=len(a);B=sum(i*i for i in a);s=0;ss=0
 for z,x in enumerate(a[:-1],1):
  s+=x;ss+=x*x
  if 2000**2*((B-ss)*z+s*s)<(2*p-1)**2*z*B:return n-z+1
 raise AssertionError
