# SPDX-License-Identifier: Apache-2.0
"""Arithmetic diagnostics only, with explicit scale and sample requirements."""
import sys,json,math

def whole(x,lo,hi):
    """1.0 is the same quantity as 1. True is not a quantity."""
    return type(x) in (int,float) and lo<=x<=hi and x==int(x)

def evaluate(name,args):
    if name=="orientation":
        delta,poorer=args
        if poorer is not True or not isinstance(delta,list) or len(delta)!=3:
            return None
        if not all(type(x) in (float,int) and math.isfinite(x) for x in delta):
            return None
        return [('same' if x==0 else 'favourable' if (x>0)==(i==0) else 'unfavourable')
                for i,x in enumerate(delta)]
    if name=="rounding":
        # Can a ratio of two numbers printed to 4 decimals reach the reported number?
        numerator,denominator,published=args
        if not all(whole(x,0,1000000) for x in args) or denominator==0:
            return None
        numerator,denominator,published=map(int,args)
        return ((2*numerator-1)*20000 <= (2*published+1)*(2*denominator+1)
            and (2*numerator+1)*20000 >= (2*published-1)*(2*denominator-1))
    if name=="risk":
        rows,n=args
        if not isinstance(rows,list) or len(rows)!=2 or any(not isinstance(r,list) or len(r)!=3 for r in rows):
            return None
        if not whole(n,1,2**53-1) or not all(whole(x,0,n) for row in rows for x in row):
            return None
        if sum(map(sum,rows))!=n:
            return None
        first,second=int(rows[0][2]),int(rows[1][2])
        return [first+second,second,first]
    raise ValueError(name)

if __name__=='__main__':
    print(json.dumps([evaluate(*row) for row in json.load(sys.stdin)]))
