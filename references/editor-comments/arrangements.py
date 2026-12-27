from collections import Counter
if not __debug__:raise RuntimeError("require assertions")
from itertools import product
# t = (article type, final decision, #reports, #reports with comments)
def feature(z):
    t,d,n,r=z
    f=[int(n==i) for i in range(1,6)]
    for k,N in [(t,3),(d,4)]:
        for j in range(N): f.extend([int(k==j),n*(k==j),r*(k==j)])
    return f
F=[25,106,28,8,1, 109,226,106,50,114,64,9,18,6, 56,121,57,88,193,99,23,42,18,1,2,2]
T=[(t,d,n,r) for t,d,n in product(range(3),range(4),range(1,6)) for r in range(n+1) if d!=3 or (n==r==2)]
proposals=[
'0010:9,0020:5,0022:1,0033:14,0044:1,0110:2,0120:42,0122:12,0133:3,0144:2,0210:11,0220:2,0222:1,0233:1,0244:3,1020:20,1022:1,1033:1,1044:1,1110:2,1120:3,1122:11,1133:8,1144:1,1155:1,1220:1,2010:1,2020:2,2133:1,2220:3,2221:1,2322:1',
'0021:41,0031:2,0111:16,0121:12,0131:21,0141:2,0211:5,0220:3,0221:6,0241:1,1021:6,1022:2,1031:1,1041:3,1111:1,1121:22,1122:7,1131:2,1132:1,1144:1,1151:1,1221:2,1322:1,2020:1,2111:1,2141:1,2210:1,2211:1,2221:3,2230:1'
]

def roster(y):
    # 29 people write in both modes. Everyone starts with one report per mode.
    only=range(29,136) if y else range(136,233)
    extras=([8]+[2]*13+[1]*6) if y else ([3]*4+[2]*22)
    # Interleave the extras; move the concentrated run into the first block.
    extra=[v for k in range(8) for v,z in zip(only,extras) if z>k]
    first=[*range(29),*only]
    for j,v in enumerate(extra):first.insert(2*j+1,v)
    return first

def extend(groups):
    # Only anonymous reviewer labels and paper indices are needed for feasibility.
    with_c=[i for i,(t,d,n,r) in enumerate(groups) for _ in range(r)]
    without=[i for i,(t,d,n,r) in enumerate(groups) for _ in range(n-r)]
    assert [len(with_c),len(without)]==[176,182]
    def match(ids,papers,used):
        for shift in range(len(ids)):
            pairs=list(zip(ids[shift:]+ids[:shift],papers))
            if len(set(pairs))==len(pairs) and not (set(pairs)&used):return shift,pairs
        raise ValueError('no cyclic fit')
    s,u=match(roster(True),with_c,set())
    t,v=match(roster(False),without,set(u))
    freq=Counter(i for i,j in u+v)
    assert len(set(u+v))==358
    assert (len(freq),sum(x>=2 for x in freq.values()),min(freq.values()),max(freq.values()))==(233,75,1,9)
    assert len(set(i for i,j in u)&set(i for i,j in v))==29
    assert len(set(i for i,j in u))==136
    return [s,t]

def verify(bins):
    assert bins and all(type(n)==int and n>0 and type(z)==tuple and all(type(i)==int for i in z) and z in T for z,n in bins.items())
    groups=[t for t,n in bins.items() for _ in range(n)]
    assert [sum(z) for z in zip(*(feature(t) for t in groups))]==F
    return dict(n_with=sum(t[-1]>0 for t in groups),roster_shifts=extend(groups),
                groups=[[*t,n] for t,n in bins.items()])

def arrangements():
    n_sizes=sorted([k for k,n in enumerate(F[:5],1) for _ in range(n)],reverse=True)
    assert len(n_sizes)==168 and sum(n_sizes)==358 and sum(n_sizes[:64])==175
    upper=sum(min(n,m) for n,m in ((109,106),(50,64),(9,6)))
    assert upper==162
    result=[]
    for w in proposals:
        bins={tuple(map(int,v[:4])):int(v[5:]) for v in w.split(',')}
        assert len(bins)==len(w.split(','))
        result.append(verify(bins))
    assert [q['n_with'] for q in result]==[65,162]
    return result
