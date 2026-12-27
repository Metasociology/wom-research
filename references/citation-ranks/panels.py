"""Construct synthetic cumulative counts with a fixed journal priority."""
def design(n,j,D,K,g,totals):
 # The high journal levels H have exactly Dq-2 positions at each boundary.
 H=[];score=[0]*n;priority=j
 last=0
 def tier(ids):
  nonlocal priority
  assert ids and priority>0
  for i in ids:
   assert not score[i]
   score[i]=priority
  priority-=1
 for q,(d,k) in enumerate(zip(D,K[0])):
  b=d-k-2
  members=list(range(k))+list(range(D[-1],D[-1]+b))
  extra=[v for v in members if score[v]==0]
  assert len(extra)>=3 and extra[-2]>=D[-1]
  if q>0:
   tier(extra[-2:-1]);tier(extra[-1:]);tier(extra[:-2])
  else:tier(extra)
  H+=extra
  assert len(H)==d-2
  last=D[-1]+b
 B=list(range(last,last+g+2));tier(B)
 u=B[-1]+1
 empty=[i for i in range(n)if not score[i]]
 assert len(empty)>=priority
 for i,v in enumerate(empty):score[v]=1+(i%priority)
 assert max(score)==j and min(score)==1 and len(set(score))==j
 return score,B,u
def numbers(pop,mode):
 n,j,D,K,g,totals=pop
 score,B,u=design(*pop)
 arr=[0]*n
 for i in range(1,K[0][0]):arr[i]=1
 for i in {0:B[:2],1:[],2:[u]}[mode]:arr[i]=1
 arr[0]=totals[0]-sum(arr)
 out=[arr]
 for y in range(1,7):
  ks=K[y]if y<=5 else D
  layer=1+5*(y-1)
  a=out[-1].copy()
  for d,k in reversed(list(zip(D,ks))):
   layer+=1
   for i in range(1,k):a[i]=layer
   for i in range(D[-1],D[-1]+d-k):a[i]=layer
  if y==2:
   for v in B[:2]+[u]:a[v]=max(1,a[v])
  a[0]=0
  a[0]=totals[y]-sum(a)
  assert a[0]>=out[-1][0] and min(a[i]-out[-1][i]for i in range(n))>=0,(n,mode,y,a[0],out[-1][0])
  out.append(a)
 return score,out
def measure(pop,world,mode):
 n,j,D,K,g,totals=pop
 score,out=world
 assert len(set(score))==j and len(score)==n and len(out)==7
 cats=[]
 for year,a in enumerate(out):
  assert len(a)==n and all(type(z)is int and z>=0 for z in a)
  if year:assert all(x<=y for x,y in zip(out[year-1],a))
  assert sum(a)==totals[year]
  keys=list(zip(a,score))
  ranks=sorted(keys,reverse=True)
  cats.append([{i for i,key in enumerate(keys)if key>=ranks[d-1]}for d in D])
  assert all(x<y for x,y in zip(cats[-1],cats[-1][1:]))
 assert [len(s)for s in cats[-1]]==D
 for y in range(6):
  for q,d in enumerate(D):
   e=d+([0,g,g+1][mode] if not y and q==4 else 0)
   assert len(cats[y][q])==e and len(cats[y][q]&cats[-1][q])==K[y][q],(y,q,d,e,len(cats[y][q]),len(cats[y][q]&cats[-1][q]))
 E=cats[0][-1];F=cats[-1][-1]
 base=n-len(F)
 hit=n-len(E^F)
 return dict(E=len(E),K=len(E&F),D=len(F),correct=hit,baseline=base,margin=hit-base,anchor=[a[0]for a in out],outside_max=[max(a[1:])for a in out])
def spread(pop,world):
 score,out=world
 k=pop[3][0][0]
 assert all(a[0]>=a[k-1]for a in out)
 for a in out:
  b,e=divmod(sum(a[:k]),k)
  for i in range(k):a[i]=b+(i<e)
 return score,out
