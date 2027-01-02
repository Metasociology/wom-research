# SPDX-License-Identifier: Apache-2.0
"""Derived statements for published contrasts. A mark is not a test of a difference."""
from statistics import NormalDist
from math import isfinite
from fractions import Fraction

STARS=('','*','**','***')

def need(ok):
    if not ok:raise ValueError('invalid')

def number(x,low=-1e300,high=1e300):
    need(type(x) in (int,float) and low<=x<=high)
    return x

def decimal(x,places):
    need((Fraction(repr(number(x,-1e6,1e6)))*10**places).denominator==1)
    return Fraction(repr(x))

def whole(x,high=10**6,low=0):
    need(number(x,low,high)==int(x))
    return int(x)

def row(v,n):
    need(type(v) is list and len(v)==n)
    return v

def marked(v,marks=STARS):
    x,m=row(v,2)
    need(type(m) is str and m in marks)
    return number(x),m

def named(d,f):
    need(type(d) is dict and '' not in d)
    return {k:f(v) for k,v in d.items()}

def flag(x):
    need(type(x) is bool)
    return x

def quiet(f):
    """A value outside the domain has no answer, so the result is null."""
    def run(*a):
        try:return f(*a)
        except ValueError:return None
    return run

def normal(z,levels=(.05,.01,.001)):
    if type(z) not in (float,int) or not isfinite(z) or z<0:return None
    return sum(z>NormalDist().inv_cdf(1-p/2) for p in levels)

def markers(z,lower,upper,printed):
    if type(printed)!=int or not 0<=printed<=3:return None
    if any(normal(x) is None for x in (z,lower,upper)) or not lower<=z<=upper:return None
    return [normal(z),normal(z,(.10,.05,.01)),normal(lower)<=printed<=normal(upper)]

@quiet
def h13(pair,unit):
    # Single contrast within its model. No inference from M vs F stars.
    b,mark=marked(pair)
    need(unit in ('IRR','B') and (unit=='B' or b>0))
    base=1 if unit=='IRR' else 0
    return [unit,b,mark,'above' if b>base else 'below' if b<base else 'equal',None]

def five(rows):return [marked(v,(*STARS,'+')) for v in row(rows,5)]

def direction(rows,marginal):
    used=[v for v,s in rows if '*' in s or (s=='+' and marginal)]
    return [any(x<0 for x in used),any(x>0 for x in used)]

@quiet
def h22(opposite,marginal):
    # Descriptive check of the direction in five domains, not an inferential test.
    return direction(five(opposite),flag(marginal))

@quiet
def effect(v):
    # [class mean size, log-odds coefficient, mark, reference class, model, N]
    size,b,mark,reference,model,n=row(v,6)
    marked([b,mark])
    need(all(type(x) is str and x for x in (reference,model)))
    return [number(size,1,5),b,mark,reference,model,whole(n,2**53-1,1)]

def h30(a,b):
    a,b=effect(a),effect(b)
    if a is None or b is None or a[3:]!=b[3:]:return None
    return [a[0]<b[0] and a[1]<b[1],bool(a[2]),bool(b[2]),float(decimal(a[1],8)-decimal(b[1],8)),None]

def h01(rows):
    size,*rest=[marked(v) for v in row(rows,4)]
    up=[v>0 and bool(m) for v,m in rest]
    positive=up[0] and up[1]
    return [bool(size[1]),*up,None,{'1a':True if positive else None,'1b':False if positive else None}]

def h03(v):
    a,b,c,d,e,f=[decimal(x,5) for x in row(v,6)]
    return [a<0 and b<0 and c>0,float(c+d),e<0,f>0]

def h03_family(v):
    men,women=map(whole,row(v,2))
    return women-men

def h07(v):
    # Exact decimals. Two equal changes stay equal.
    a,b,c,d=[decimal(x,6) for x in row(v,4)]
    return [float(b-a),float(d-c),abs(d-c)>abs(b-a)]

def h07_lost(v):
    n,a,b=row(v,3)
    return [whole(n,10**7),number(a,0,100),number(b,0,100),None]

def h10(v):
    *n,rpos,rneg=row(v,5)
    n=[whole(x) for x in n]
    number(rpos,-1e9,1e9),number(rneg,-1e9,1e9)
    return [sum(n),rpos>0>rneg,abs(rpos)<1 and abs(rneg)<1,None,['PRQ','NRQ','shared_activities'] if n==[5,3,5] else None]

def h13_pairs(t):
    rows=named(t,marked)
    for k,(b,_) in rows.items():
        unit=k.split('/')[-1]
        need(k[:2] in ('M/','F/') and unit in ('IRR','B') and (unit=='B' or b>0))
    men=[k for k in rows if k[0]=='M']
    need(all('F'+k[1:] in rows for k in men))
    return {k[2:]:[rows[k][1],rows['F'+k[1:]][1],None] for k in men}

def h16(v):
    b,mark,months=row(v,3)
    marked([b,mark])
    need(months in ('2weeks','12months'))
    return [b<0,bool(mark),months]

def h22_printed(t):
    decisions=named(t,flag)
    return [sum(decisions.values()),len(decisions)-sum(decisions.values())]

def h22_groups(data,printed):
    printed=named(printed,flag)
    return {k:[direction(v,False),direction(v,True),printed.get(k)] for k,v in named(data,five).items()}

def h24(predicted,observed):
    need(all(type(x) is str and x in ('lower','higher') for x in (predicted,observed)))
    return [predicted!=observed,None]

def h24_facets(t):
    def names(rows):
        need(type(rows) is list)
        for name,x,mark in (row(v,3) for v in rows):
            marked([x,mark])
            need(type(name) is str and name)
        need(len({v[0] for v in rows})==len(rows))
        return [name for name,x,mark in rows if mark]
    return named(t,names)

def contrasts(t):
    return {'H01':h01(t['H01']),'H03':[*map(h03,t['H03']['groups']),h03_family(t['H03']['family'])],
            'H07':[*map(h07,t['H07']['means']),h07_lost(t['H07']['lost'])],'H10':h10(t['H10']),
            'H13':{k:h13(v,k.split('/')[-1]) for k,v in t['H13'].items()},'H13_pairs':h13_pairs(t['H13']),
            'H16':{k:h16(v) for k,v in t['H16'].items()},'H22':[*h22_printed(t['H22']['printed']),h22_groups(t['H22']['data'],t['H22']['printed'])],
            'H24':[*h24(t['H24']['predicted'],t['H24']['observed']),h24_facets(t['H24']['facets'])],'H30':[h30(a,b) for a,b in t['H30']]}
