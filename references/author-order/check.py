"""Reproduce the three checks with public summaries and synthetic counts."""
if not __debug__:
    raise RuntimeError("Run without optimization")
from pathlib import Path
import json
from math import factorial as fac,sqrt
from itertools import product
from fractions import Fraction as F

N=21362
MEAN=(480,378,108,25,7,2,1)
SD=(500,485,310,155,85,46,24)
C=tuple(range(1,8))
D=fac(8)
W=tuple(D//fac(c+1) for c in C)

def matches(top,bottom,target,square=False):
    # Closed half-unit allowance, both endpoints retained. All here are positive.
    if square:
        return (2*target-1)**2*bottom<=4_000_000*top<=(2*target+1)**2*bottom
    return (2*target-1)*bottom<=2000*top<=(2*target+1)*bottom

def choices(dd):
    return [[i for i in range(N+1) if matches(i,N,m)
             and matches(i*(N-i),N*(N-dd),sd,True)] for m,sd in zip(MEAN,SD)]

def moments(x):
    return sum(c*n for c,n in zip(C,x)),sum(c*c*n for c,n in zip(C,x))

def tables(dd,options):
    for y in product(*options[1:7]):
        x=(N-sum(y),)+y
        if x[0] not in options[0]:continue
        s,t=moments(x)
        if matches(s,N,1711) and matches(t*N-s*s,N*(N-dd),847,True):
            yield x,s,t


def baseline():
    values=[]
    for dd in (0,1):
        q=[sum(n*w for n,w in zip(x,W)) for x,_,_ in tables(dd,choices(dd))]
        assert len(q)==[1094,1068][dd]
        values.extend(q)
    return [100*F(v,N*D) for v in [min(values),max(values)]]

# The four fields are accounting, organizational behavior, business technology, marketing.
# All counts in the construction are synthetic. Rows within field are A=1, then A=0.

nn=[6067,4016,5725,5554]
na=[5568,1714,2501,2180]
cc=[9835,7268,9916,9527]
H=[[75,25,6,2,1],[55,20,6,2,0],[90,30,10,2,0],[80,25,8,2,1]]
J=[[30,10,2,0,0],[500,110,36,10,2],[760,152,45,14,4],[714,155,43,14,4]]
def build(ex):
 out=[]
 for n,a,c,hi,lo,d in zip(nn,na,cc,H,J,ex):
  def row(n,z,r):
   second=z-sum((j+2)*b for j,b in enumerate(r))
   return [n-second-sum(r),second]+r
  out.append([row(a,d,hi),row(n-a,c-n-d,lo)])
 return out

prop=[284,188,268,260]
ra=[454,-129,-150,-200]
rc=[-67,56,15,3]
rf=[-303,-381,-291,-373,-285,-359]
def interval():
 # Outward inclusion of independent half-digit rounding errors.
 def band(x):return F(2*x-1,2000),F(2*x+1,2000)
 def between(X,Y):
  bounds=[]
  for p,x,y in zip(prop,X,Y):
   corners=[(1-P)*A*C for P,A,C in product(band(p),band(x),band(y))]
   bounds.append((min(corners),max(corners)))
  return tuple(sum(col) for col in zip(*bounds))
 cross=between(ra,rc);ba=between(ra,ra);bc=between(rc,rc)
 lo,hi=band(-307)
 diff=(lo-cross[1],hi-cross[0])
 den2=((1-ba[1])*(1-bc[1]),(1-ba[0])*(1-bc[0]))
 assert diff[1]<0 and max(ba[1],bc[1])<1 and den2[0]>0
 assert diff[0]**2 < F('0.314')**2*den2[0]
 assert diff[1]**2 > F('0.311')**2*den2[1]
 def show(x):return [str(v) for v in x]
 return dict(between=show(cross),residual=show(diff),denominator_squared=show(den2),
   endpoints_est=[float(diff[j])/sqrt(den2[j]) for j in range(2)])
def fmt(a,x):
 assert abs(1000*a-x)<F(1,2),(a,x)
def corr_ok(u,v,target):
 assert u*target>0 and v>0
 # Compare squared rationals, excluding endpoints, so no tie rule is needed.
 assert (2*abs(target)-1)**2*v<4000000*u*u<(2*abs(target)+1)**2*v,(u/sqrt(v),target)
def analyse(ex):
 w=build(ex);k=range(4)
 assert all(type(y)==int and y>=0 for b in w for a in b for y in a)
 aa=[sum(col) for col in zip(*[b[0] for b in w])]
 totals=[[x+y for x,y in zip(*b)] for b in w]
 ct=[sum(col) for col in zip(*totals)]
 assert ct==[10248,8069,2304,527,156,46,12] and aa==[6848,4675,300,100,30,8,2]
 def moment(v,q=1):return sum((j**q)*x for j,x in enumerate(v,1))
 n=sum(ct);a=sum(aa);s=moment(ct);ss=moment(ct,2);sa=moment(aa)
 assert (n,a,s,ss,sa)==(21362,11963,36546,77836,17710)
 for i in k:
  assert (sum(totals[i]),sum(w[i][0]),moment(totals[i]))==(nn[i],na[i],cc[i])
 for z,f in zip(ct,[480,378,108,25,7,2,1]):fmt(F(z,n),f)
 fmt(F(a,n),560);fmt(F(s,n),1711)
 for u,x in [(a*(n-a),496),(n*ss-s*s,847)]:
  assert (2*x-1)**2*n*(n-1)<4000000*u<(2*x+1)**2*n*(n-1)
 corr_ok(n*sa-a*s,a*(n-a)*(n*ss-s*s),-307)
 for i in k:
  m=nn[i];fmt(F(m,n),prop[i])
  corr_ok(n*na[i]-a*m,a*(n-a)*m*(n-m),ra[i])
  corr_ok(n*cc[i]-s*m,(n*ss-s*s)*m*(n-m),rc[i])
 for (i,j),r in zip([(i,j) for i in k for j in range(i)],rf):
  x=nn[i];y=nn[j];corr_ok(-x*y,x*y*(n-x)*(n-y),r)
 # Within-group means removed. Compute from centered scatter and check directly from cells.
 ga=gc=gac=F(0);rs=[]
 for i in k:
  m=nn[i];u=na[i];v=cc[i]
  qa=u*(m-u);qc=m*moment(totals[i],2)-v*v;qac=m*moment(w[i][0])-u*v
  rs.append(qac/sqrt(qa*qc))
  ga+=F(qa,m);gc+=F(qc,m);gac+=F(qac,m)
 direct=[F(0)]*3
 for i in k:
  for g,zz in enumerate(w[i]):
   for j,y in enumerate(zz,1):
    x=1-g-F(na[i],nn[i]);z=j-F(cc[i],nn[i])
    for h,r in enumerate((x*x,z*z,x*z)):direct[h]+=y*r
 assert direct==[ga,gc,gac]
 rho=float(gac)/sqrt(ga*gc);assert -.314<rho<-.311
 return dict(within_field=rs,pooled_residual=rho,scatter=[str(y) for y in direct],
   counts=w,field_by_count=totals)
def evaluate():
 r=analyse([3500,600,850,797]);s=analyse([3300,800,850,797])
 assert r['field_by_count']==s['field_by_count'] and r['scatter']==s['scatter']
 assert r['within_field'][0]>0>s['within_field'][0]
 return {'rounding':interval(),'I':r,'II':s}

def residual(p,a,c,r):
    def b(x,y):return sum((1-v)*u*w for v,u,w in zip(p,x,y))
    va,vc=1-b(a,a),1-b(c,c)
    if min(va,vc)<=0:raise ValueError("No residual variation")
    return (r-b(a,c))/sqrt(va*vc)

if __name__=="__main__":
    data=json.loads(Path(__file__).with_name("claims.json").read_text(encoding="utf8"))
    v=evaluate()
    q=baseline()
    p=residual(*[[z/1000 for z in col] for col in (prop,ra,rc)],-.307)
    try:residual([.5,.5],[1,-1],[0,0],0)
    except ValueError:pass
    else:raise AssertionError("Undefined residual correlation")
    try:analyse([3100,1000,850,797])
    except AssertionError:pass
    else:raise AssertionError("Negative cell")
    values={
      'FC-Q':[f'{float(x):.4f}' for x in q],
      'FC-P':[f'{p:.6f}','-0.314','-0.311'],
      'FC-W':[f"{v[t]['within_field'][0]:+.5f}" for t in ('I','II')]+[f"{v['I']['pooled_residual']:.8f}"]}
    assert [(row['id'],row['expected'])for row in data['claims']]==list(values.items())
    for key,out in values.items():print(key,*out)
