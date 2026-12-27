"""Independent, tiny graphs. Connected undirected unweighted conventions only."""
from itertools import combinations,permutations
from fractions import Fraction as Q
from math import comb
from collections import Counter

def graphs(flat):
    papers={'H':('AB','uv'),'L':('ACD','ux'),'R':('BE','vx' if flat else 'vy'),
            'S':('EF','vx' if flat else 'vz'),'T':('FG','vx' if flat else 'vw')}
    ca={k:set() for k in 'ABCDEFG'}
    bc={k:set() for k in papers}
    for authors,_ in papers.values():
        for a,b in combinations(authors,2):ca[a].add(b);ca[b].add(a)
    for a,b in combinations(papers,2):
        if set(papers[a][1]) & set(papers[b][1]):bc[a].add(b);bc[b].add(a)
    return ca,bc

def distances(g,s):
    # layer-by-layer shortest distances and path multiplicities
    d={s:0}; paths={s:1}
    for depth in range(len(g)):
        for v in [u for u in d if d[u]==depth]:
            for w in g[v]:
                if w not in d:d[w]=depth+1; paths[w]=0
                if d[w]==depth+1:paths[w]+=paths[v]
    if set(d)!=set(g):raise ValueError('disconnected')
    return d,paths

def literal(g,a,b):
    middle=[k for k in g if k not in (a,b)]
    for j in range(len(middle)+1):
        walks=[(a,*q,b) for q in permutations(middle,j)]
        valid=[w for w in walks if all(y in g[x] for x,y in zip(w,w[1:]))]
        if valid:return valid
    raise ValueError

def measure(g,v):
    stats={k:distances(g,k) for k in g}
    rest=[k for k in g if k!=v]
    d=sum(stats[v][0][k] for k in rest)
    assert d==sum(len(literal(g,v,k)[0])-1 for k in rest)
    middle=Q(0)
    for a,b in combinations(rest,2):
        sa,ca=stats[a];sv,cv=stats[v]
        share=Q(ca[v]*cv[b],ca[b]) if sa[b]==sa[v]+sv[b] else Q(0)
        routes=literal(g,a,b)
        assert share==Q(sum(v in p[1:-1] for p in routes),len(routes))
        middle+=share
    pairs=comb(len(g[v]),2)
    n=sum(a in g[b]for a,b in combinations(g[v],2))
    return dict(degree=len(g[v]),sum_distance=d,closeness=str(Q(len(rest),d)),
        raw_between=str(middle),normalized_between=str(middle/comb(len(rest),2)),
        clustering=str(Q(n,pairs)) if pairs else None)

def graph_tests():
    ca,bc=graphs(False);ca2,bc2=graphs(True)
    assert ca2==ca and bc['H']==bc2['H']
    assert [len(g)for g in (ca,bc)]==[7,5]
    full=[measure(ca,n) for n in 'AB']
    assert [[r[k]for k in ('degree','closeness','raw_between')]for r in full]==[[3,'1/2','8'],[2,'6/11','9']]
    combined=(max(t['degree']for t in full),max(Q(t['closeness'])for t in full),max(Q(t['raw_between']) for t in full))
    assert combined==(3,Q(6,11),9)
    assert not any((t['degree'],Q(t['closeness']),Q(t['raw_between']))==combined for t in full)
    pair=[measure(g,'H') for g in (bc,bc2)]
    assert [Q(x['degree'],2)for x in pair]==[2,2]
    assert [(x['normalized_between'],x['clustering']) for x in pair]==[('1/2','1/2'),('0','1')]
    # Falsification check: in a diamond there are tied shortest paths.
    diamond={'A':set('BC'),'B':set('AD'),'C':set('AD'),'D':set('BC')}
    assert measure(diamond,'B')['raw_between']=='1/2'
    prior={v:set(w) for v,w in ca.items()};prior['A'].remove('B');prior['B'].remove('A')
    try:measure(prior,'A')
    except ValueError:pass
    else:raise AssertionError('must not fill disconnected closeness')
    # Every paper's author list fixed. Pure reference pattern for the three right neighbors.
    hist=Counter()
    for k in range(4):
        for hit in combinations('RST',k):
            b={v:set(w) for v,w in bc.items()}
            for v in hit:b[v].add('L');b['L'].add(v)
            z=measure(b,'H')
            assert z['degree']==4
            hist[z['normalized_between']+' | '+z['clustering']]+=1
    assert sum(hist.values())==8
    return dict(CA_A_B=full,coordinatewise_max=[str(t) for t in combined],
        BC_H=pair,degree_per_reference=2,balanced_path='1/2',bridge_deleted='disconnected',
        eight_variants=dict(hist))

def time_tests():
    # Two possible publication histories: identical through the end of Y+2.
    # A 2008 output H, a different 2010 output K. 2011-2012 coverage changes a
    # retrospective top-one label. No field category or empirical rank claimed.
    first={'H':[0,3,5],'K':[0,0,1],'U':[3,3,4]}
    worlds=[]
    for added in (11,0):
        counts={k:sum(v) for k,v in first.items()}
        counts['K']+=added
        winner=max(counts,key=counts.get)
        assert len(set(counts.values()))==3
        worlds.append(dict(citations_H_next_two=sum(first['H'][1:]),at_2012=counts,
            top=winner,marker_for_H=int(winner=='K')))
    assert [z['marker_for_H']for z in worlds]==[1,0]
    return worlds
