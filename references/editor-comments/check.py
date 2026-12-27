"""Verify the published margins and two synthetic arrangements."""
from pathlib import Path
from fractions import Fraction as Q
import json
from arrangements import arrangements, verify

if not __debug__:
    raise RuntimeError("Run without -O")

D=Path(__file__).resolve().parent
data=json.loads((D/'claims.json').read_text(encoding='utf8'))
examples=json.loads((D/'examples.json').read_text(encoding='utf8'))
assert examples == arrangements()
counts=[25,106,28,8,1]
n=sum(counts)
reports=sum(i*m for i,m in enumerate(counts,1))
assert (n,reports)==(168,358)
assert (136-29,233-136)==(107,97)
assert Q(1485,100) <= Q(2500,n) < Q(1495,100)
assert (48+38,48-17,86-17)==(86,31,69)
assert round(100*Q(69,86),2)==Q(8023,100) and round(100*Q(31,48),2)==Q(6458,100)
for ex in examples:
    for pos,val in [(3,6),(4,0),(2,0),(0,3),(1,4)]:
        bad=[list(row) for row in ex["groups"]]
        bad[0][pos]=val
        try:
            verify({tuple(row[:4]):row[4] for row in bad})
        except AssertionError:
            continue
        raise AssertionError("invalid example accepted")
table={
    "EC-U":[f"176/{reports}", "136/233", f"{2500/n:.1f}"],
    "EC-C":[f"{86-17}/86", f"{48-17}/48"],
    "EC-M":[str(v["n_with"]) for v in examples],
}
assert len(data["claims"])==3 and {r['id']:r['expected'] for r in data['claims']}==table
for k,row in table.items():
    print(k,*row)
