"""CT01.3. Run with Python 3.12 or later, without -O."""
from pathlib import Path
import json

def threshold(n,p,t):
    """Fewest originally correct negative predictions that must become errors."""
    if any(type(v) is not int for v in (n,p,t)) or not (0<=p<=n and max(p,n-p)<t<=n):
        raise ValueError("Require a strict lead over both constant predictions.")
    return (t-p+1)//2

def score(tp,fn,tn,fp,j,h):
    """j negative predictions lose correctness. h positive predictions gain it."""
    counts=tp,fn,tn,fp,j,h
    if any(type(v) is not int or v<0 for v in counts) or j>tn or h>fp or sum(counts[:4])==0:
        raise ValueError("Invalid counts or infeasible corrections.")
    p,t=tp+fn,tp+tn
    return t+h-j,p+j+h,tn+fp-j-h

def derive(data):
    limits=[];examples=[]
    for year,m,t in data["forecast"]:
        for p in (m,100-m):
            lo,hi=(t-p-1)/2,(t-p+1)/2
            limits.append((lo,hi))
            j=threshold(200,2*p,2*t)
            table=2*p,0,2*(t-p),200-2*t
            a,b,c=score(*table,j,0)
            assert a==b and b>=c
            assert score(*table,j-1,0)[0]>max(score(*table,j-1,0)[1:])
            assert score(*table,j+1,0)[0]<max(score(*table,j+1,0)[1:])
            examples.append(j)
    return limits,examples

def main():
    if not __debug__:
        raise RuntimeError("Run without -O")
    data=json.loads(Path(__file__).with_name("claims.json").read_text(encoding="utf8"))
    ranges,examples=derive(data)
    assert ranges==[(6,7),(12,13),(4.5,5.5),(14.5,15.5),(10.5,11.5),(10.5,11.5)]
    assert examples==[13,25,10,30,22,22]
    a=score(112,0,26,62,13,0)
    b=score(112,0,26,62,0,13)
    assert a==(125,125,75) and b==(151,125,75)
    assert threshold(5,3,4)==1 and score(3,0,1,1,1,0)==(3,4,1)
    for f,args in [(threshold,(2,1,1)),(threshold,(3,1,2.5)),(score,(1,0,2,1,3,0)),(score,(1,-1,2,1,0,0))]:
        try:
            f(*args)
        except ValueError:
            continue
        raise AssertionError(args)
    print("CT-W",*(f"{l:g}-{u:g}" for l,u in ranges))
    print("CT-J",*examples)
    print("CT-P",*a,"/",*b)

if __name__=="__main__":
    main()
