"""AM01.3. Derived differences of estimates and a separate two-grade example."""
from pathlib import Path
from fractions import Fraction
import json

if not __debug__:
    raise RuntimeError("Run without optimization")

def kappa(counts):
    if len(counts)!=2 or any(len(row)!=2 for row in counts):
        raise ValueError("two grades required")
    if any(type(x)!=int or x<0 for row in counts for x in row):
        raise ValueError("nonnegative integer counts required")
    n=sum(map(sum,counts))
    if n==0:
        return None
    observed=sum(counts[i][i] for i in (0,1))
    expected=sum(sum(row)*sum(col) for row,col in zip(counts,zip(*counts)))
    if expected==n*n:
        return None
    return Fraction(n*observed-expected,n*n-expected)

def run(data):
    margins=data['inputs']['sample_missing']
    assert len(margins)==11 and all(type(x)==int and type(y)==int and 0<=y<=x for x,y in margins)
    base=sum(x for x,_ in margins)
    printed=data['inputs']['printed']
    sample=[base,printed,printed-base,sum(y for _,y in margins)]
    comparisons=[]
    for exp,n in [('EXP1',9),('EXP2',10)]:
        rows=data['inputs'][exp]
        assert len(rows)==n and '13' not in rows
        assert all(len(row)==2 and all(type(x)==int for x in row) for row in rows.values())
        comparisons.extend(f'{sum(r[j]>0 for r in rows.values())}/{n}' for j in range(2))
    assert data['inputs']['EXP2']['2']==[79,-84]
    examples=[[[3,1],[1,3]]]+[[[3,1],[1+j,5-j]] for j in range(3)]
    assert kappa([[1,0],[0,0]]) is None
    assert kappa([[0,0],[0,0]]) is None
    assert kappa([[1,1],[1,1]])==0
    for bad in ([[1.5,0],[0,0]], [[0,-1],[1,1]], [[1],[1,2]]):
        try:kappa(bad)
        except ValueError:pass
        else:raise AssertionError(bad)
    results={'AM-N':list(map(str,sample)), 'AM-R':comparisons, 'AM-K':list(map(str,map(kappa,examples)))}
    assert [(r['id'],r['expected']) for r in data['claims']]==list(results.items())
    return results

if __name__=='__main__':
    for key,out in run(json.loads(Path(__file__).with_name('claims.json').read_text(encoding='utf8'))).items():
        print(key,*out)
