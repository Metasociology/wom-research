-- Nineteen claims about citations and journals. Each part has the domain, THEN and the query. The query runs only inside the domain. All parameters are whole numbers.
--! is(t,v,m,n) = ($t IN ('integer','real') AND $v BETWEEN $m AND $n AND $v=CAST($v AS INTEGER))
--! code(x,m,n) = @is(json_type($x),($x->>'$'),$m,$n)
--! size(x,a,b) = (@list($x) AND json_array_length($x) BETWEEN $a AND $b)
--! ints(x,a,b,m,n) = (@size($x,$a,$b) AND NOT EXISTS(SELECT 1 FROM json_each($x) WHERE NOT @is(type,value,$m,$n)))
-- Rows r of an array, of which every one must fit c.
--! each(x,a,b,c) = (@size($x,$a,$b) AND NOT EXISTS(SELECT 1 FROM json_each($x) r WHERE NOT coalesce(CASE WHEN r.type='array' THEN $c END,0)))
--! grid(x,a,b,k,m,n) = @each($x,$a,$b,@ints(r.value,$k,$k,$m,$n))
-- Item k of a row of json_each, also when a row is no array.
--! at(k) = CAST(CASE type WHEN 'array' THEN value ELSE '[]' END->>$k AS INTEGER)
--! w(x,k) = CAST($x->>$k AS INTEGER)
--! v(x) = (SELECT key i,CAST(value AS INTEGER) v FROM json_each($x))
--! sum(x) = (SELECT sum(value) FROM json_each($x))
--! weighted(x) = (SELECT sum((key+1)*value) FROM json_each($x))
--! of(x,l) = (json_type($x) IS 'text' AND ($x->>'$') IN $l)
--! ceil(a,b) = ((($a)+($b)-1)/($b))
--! half_up(a,b) = ((2*($a)+($b))/(2*($b)))
--! to(n) = (WITH RECURSIVE ton(k) AS (SELECT 0 UNION ALL SELECT k+1 FROM ton WHERE k<$n) SELECT k FROM ton)
--! gcd(a,b) = (WITH RECURSIVE g_(gx,gy) AS (SELECT abs($a),$b UNION ALL SELECT gy,gx%gy FROM g_ WHERE gy!=0) SELECT gx FROM g_ WHERE gy=0)
--! frac(a,b) = (SELECT CASE WHEN fb=fg THEN CAST(fa/fg AS TEXT) ELSE (fa/fg)||'/'||(fb/fg) END FROM (SELECT $a fa,$b fb,@gcd($a,$b) fg))
-- a/b prints as p thousandths, and so does its root. Both half units are allowed.
--! rounded(a,b,p) = ((2*$p-1)*($b)<=2000*($a) AND 2000*($a)<=(2*$p+1)*($b))
--! root(a,b,p) = (max(0,2*$p-1)*max(0,2*$p-1)*($b)<=4000000*($a) AND 4000000*($a)<=(2*$p+1)*(2*$p+1)*($b))
--! corr(t,a,b) = @real(CASE WHEN ($a)!=0 AND ($b)!=0 THEN ($t)/sqrt(1.0*($a)*($b)) END)
-- rule 3/FC-Q
--! first(n,m) = max(0,@ceil((2*$m-1)*$n,2000))
--! last(n,m) = min($n,(2*$m+1)*$n/2000)
--! shares() = '[20160,6720,1680,336,56,8,1]'
-- part cells
@arr(:a,4) AND @code(:a->0,1,30000) AND @code(:a->1,0,1000) AND @code(:a->2,0,1000) AND @code(:a->3,0,1) AND (:a->>0)>(:a->>3)
THEN
WITH RECURSIVE p AS (SELECT @w(:a,0) n,@w(:a,1) m,@w(:a,2) s,@w(:a,3) d),c(k) AS (SELECT @first(n,m) FROM p UNION ALL SELECT k+1 FROM c,p WHERE k<@last(n,m)) SELECT json_group_array(k ORDER BY k) FROM c,p WHERE k<=@last(n,m) AND @root(k*(n-k),n*(n-d),s)
-- part ordered
@arr(:a,1) AND @ints(:a->0,1,7,0,1000000) AND @sum(:a->0)>0
THEN
SELECT json_quote(@frac(q,n)) FROM (SELECT sum(v*(@shares()->>i)) q,40320*sum(v) n FROM @v(:a->0))
-- part tables
@arr(:a,5) AND @code(:a->0,2,30000) AND @ints(:a->1,2,7,0,1000) AND @ints(:a->2,2,7,0,1000) AND json_array_length(:a->1)=json_array_length(:a->2) AND @code(:a->3,0,7000) AND @code(:a->4,0,3000)
THEN
WITH RECURSIVE p AS MATERIALIZED (SELECT @w(:a,0) n,@w(:a,3) mean,@w(:a,4) sd,json_array_length(:a->1) j),
c0(d,i,s,k,hi) AS (SELECT d.k,x.i,y.v,@first(n,x.v),@last(n,x.v) FROM p,@to(1) d,@v(:a->1) x JOIN @v(:a->2) y ON y.i=x.i UNION ALL SELECT d,i,s,k+1,hi FROM c0 WHERE k<hi),
c AS MATERIALIZED (SELECT d,i,k FROM c0,p WHERE k<=hi AND @root(k*(n-k),n*(n-d),s)),
size(d,i,z) AS (SELECT k,1,1 FROM @to(1) UNION ALL SELECT d,i+1,z*(SELECT count(*) FROM c WHERE c.d=size.d AND c.i=size.i) FROM size,p WHERE i<j),
fine AS MATERIALIZED (SELECT max(z)<=50000 ok FROM size,p WHERE i=j),
-- People left for the first size, the sum, the squares and the shares of the others.
r(d,i,k,s,ss,q) AS (SELECT t.k,1,n,0,0,0 FROM fine,p,@to(1) t WHERE ok UNION ALL SELECT r.d,r.i+1,r.k-c.k,s+(r.i+1)*c.k,ss+(r.i+1)*(r.i+1)*c.k,q+(@shares()->>r.i)*c.k FROM r CROSS JOIN c ON c.d=r.d AND c.i=r.i),
e AS MATERIALIZED (SELECT r.d,r.s+r.k s,r.ss+r.k ss,r.q+20160*r.k q FROM p,r JOIN c ON c.d=r.d AND c.i=0 AND c.k=r.k WHERE r.i=j),
f AS MATERIALIZED (SELECT d,q FROM e,p WHERE @rounded(s,n,mean) AND @root(ss*n-s*s,n*(n-d),sd))
SELECT CASE WHEN ok THEN json_array(json_array((SELECT count(*) FROM f WHERE d=0),(SELECT count(*) FROM f WHERE d=1)),@frac((SELECT min(q) FROM f),40320*n),@frac((SELECT max(q) FROM f),40320*n)) ELSE 'reject' END FROM fine,p
-- rule 3/FC-P
--! parts(x) = (@arr($x,4) AND @ints($x->0,1,8,1,1000) AND @ints($x->1,1,8,-1000,1000) AND @ints($x->2,1,8,-1000,1000) AND @code($x->3,-1000,1000) AND json_array_length($x->0)=json_array_length($x->1) AND json_array_length($x->0)=json_array_length($x->2) AND 2*abs(@sum($x->0)-1000)<=json_array_length($x->0))
--! columns(x) = (SELECT p.i,p.v p,a.v a,c.v c FROM @v($x->0) p JOIN @v($x->1) a ON a.i=p.i JOIN @v($x->2) c ON c.i=p.i)
-- part residual
@parts(:a)
THEN
SELECT CASE WHEN va>0 AND vc>0 THEN @real((r*1000000-x)/sqrt(1.0*va*vc)) ELSE 'reject' END FROM (SELECT @w(:a,3) r,sum((1000-p)*a*c) x,1000000000-sum((1000-p)*a*a) va,1000000000-sum((1000-p)*c*c) vc FROM @columns(:a))
-- part interval
-- Every printed number may be off by half a unit. Bounds in units of 1/8,000,000,000. The pairs f are a and c, a and a, c and c.
@parts(:a)
THEN
WITH e(e) AS (VALUES(-1),(1)),t AS (SELECT * FROM @columns(:a)),z AS (SELECT 0 f,i,p,a x,c y FROM t UNION ALL SELECT 1,i,p,a,a FROM t UNION ALL SELECT 2,i,p,c,c FROM t),
b AS MATERIALIZED (SELECT f,sum(lo) lo,sum(hi) hi FROM (SELECT f,min(g) lo,max(g) hi FROM (SELECT f,i,(2000-2*p+q.e)*(2*x+r.e)*(2*y+s.e) g FROM z,e q,e r,e s) GROUP BY f,i) GROUP BY f),
u AS MATERIALIZED (SELECT x.lo x0,x.hi x1,(2*r-1)*4000000-x.hi r0,(2*r+1)*4000000-x.lo r1,8000000000-a.hi a0,8000000000-a.lo a1,8000000000-c.hi c0,8000000000-c.lo c1 FROM (SELECT @w(:a,3) r),b x,b a,b c WHERE x.f=0 AND a.f=1 AND c.f=2),
v AS MATERIALIZED (SELECT *,r0/CASE WHEN r0<0 THEN small ELSE large END lo,r1/CASE WHEN r1>0 THEN small ELSE large END hi FROM (SELECT *,sqrt(1.0*a0*c0) small,sqrt(1.0*a1*c1) large FROM u WHERE a0>0 AND c0>0))
SELECT coalesce((SELECT json_object('cross',json_array(x0,x1),'rest',json_array(r0,r1),'va',json_array(a0,a1),'vc',json_array(c0,c1),'ends',json_array(@real(lo),@real(hi)),'outward',json_array(CAST(floor(lo*1000) AS INTEGER),CAST(ceil(hi*1000) AS INTEGER))) FROM v),'reject')
-- rule 3/FC-W
-- Fields f with rows g and sizes j.
--! field(x) = (SELECT f.key f,g.key g,c.key+1 j,CAST(c.value AS INTEGER) v FROM json_each($x) f,json_each(CASE f.type WHEN 'array' THEN f.value ELSE '[]' END) g,json_each(CASE g.type WHEN 'array' THEN g.value ELSE '[]' END) c)
--! fields(x) = (@each($x,1,8,json_array_length(r.value)=2 AND @ints(r.value->0,1,7,0,1000000) AND @ints(r.value->1,1,7,0,1000000) AND json_array_length(r.value->0)=json_array_length($x->0->0) AND json_array_length(r.value->1)=json_array_length($x->0->0)) AND (SELECT min(m)>0 AND sum(m)<=1000000 FROM (SELECT sum(v) m FROM @field($x) GROUP BY f)))
--! moments(x) = (SELECT f,sum(v) m,sum(v) FILTER(WHERE g=0) u,sum(j*v) v,sum(j*j*v) ss,sum(j*v) FILTER(WHERE g=0) sa FROM @field($x) GROUP BY f)
-- part rows
--! tail(x) = (SELECT sum((key+2)*value) FROM json_each($x))
--! row(a,b,x) = json('['||$a||','||$b||','||substr((SELECT json_group_array(v ORDER BY i) FROM @v($x)),2))
@arr(:a,6) AND @code(:a->0,0,1000000) AND @code(:a->1,0,1000000) AND @code(:a->2,0,1000000) AND @code(:a->5,0,1000000) AND @ints(:a->3,1,5,0,1000000) AND @ints(:a->4,1,5,0,1000000) AND json_array_length(:a->3)=json_array_length(:a->4)
THEN
SELECT CASE WHEN min(p,q,s,t)>=0 THEN json_array(@row(p,q,:a->3),@row(s,t,:a->4)) ELSE 'reject' END FROM (SELECT a-q-CAST(@sum(:a->3) AS INTEGER) p,q,n-a-t-CAST(@sum(:a->4) AS INTEGER) s,t FROM (SELECT n,a,d-CAST(@tail(:a->3) AS INTEGER) q,c-n-d-CAST(@tail(:a->4) AS INTEGER) t FROM (SELECT @w(:a,0) n,@w(:a,1) a,@w(:a,2) c,@w(:a,5) d)))
-- part within
-- Whole parts and remainders are added apart, so that opposite fields cancel.
@arr(:a,1) AND @fields(:a->0)
THEN
WITH q AS MATERIALIZED (SELECT f,m,u*(m-u) a,m*ss-v*v c,m*sa-u*v z FROM @moments(:a->0)),s AS (SELECT sum(a/m)+sum(1.0*(a%m)/m) a,sum(c/m)+sum(1.0*(c%m)/m) c,sum(z/m)+sum(1.0*(z%m)/m) z FROM q)
SELECT json_object('within',(SELECT json_group_array(@corr(z,a,c) ORDER BY f) FROM q),'pooled',@corr(z,a,c),'scatter',json_array(@real(a),@real(c),@real(z))) FROM s
-- part margins
@arr(:a,1) AND @fields(:a->0)
THEN
WITH q AS MATERIALIZED (SELECT * FROM @moments(:a->0)),t AS MATERIALIZED (SELECT *,a*(n-a) va,n*ss-s*s vs FROM (SELECT sum(m) n,sum(u) a,sum(v) s,sum(ss) ss,sum(sa) sa FROM q)),o AS MATERIALIZED (SELECT q.*,m*(n-m) own FROM q,t)
SELECT json_object('n',n,'sizes',(SELECT json_group_array(v ORDER BY j) FROM (SELECT j,sum(v) v FROM @field(:a->0) GROUP BY j)),'first',a,'total',s,'both',@corr(n*sa-a*s,va,vs),
 'fields',(SELECT json_group_array(json_array(@real(1.0*m/n),@corr(n*u-a*m,va,own),@corr(n*v-s*m,vs,own)) ORDER BY f) FROM o),'pairs',(SELECT json_group_array(@corr(-x.m*y.m,x.own,y.own) ORDER BY x.f,y.f) FROM o x JOIN o y ON y.f<x.f)) FROM t
-- rule 3/CR-U
--! four(x) = (@code($x->0,0,1000000) AND @code($x->1,1,1000000) AND @code($x->2,0,1000000) AND @code($x->3,1,1000000) AND ($x->>0)<=($x->>1) AND ($x->>2)<=($x->>3))
--! p4(x) = (SELECT @w($x,0) s,@w($x,1) ns,@w($x,2) i,@w($x,3) ni)
-- part contrast
@arr(:a,4) AND @four(:a)
THEN
SELECT CAST(s*ni-i*ns AS TEXT) FROM @p4(:a)
-- part shares
@arr(:a,5) AND @four(:a) AND @code(:a->4,1,2000000) AND (:a->>4)>=max(:a->>1,:a->>3)
THEN
SELECT json_array(s*ni-i*ns,s||'/'||ns,i||'/'||ni,(s-i)||'/'||@w(:a,4),@real(100.0*(s*ni-i*ns)/(ns*ni))) FROM @p4(:a)
-- rule 3/CR-S
--! rule_(x) = @of($x,('any','one','kept'))
-- The smallest contrast g after exactly k changes of records of the second group. At least l of the changed records are a yes. Of these x move and the others turn, q records move.
--! worst(x,rule,m) = (SELECT k,CASE WHEN $rule='kept' THEN (s+l)*(ni-k)-(i-l)*(ns+k) ELSE min(s*(ni-q)-(i-l+k-q-(l-min(q,l)))*(ns+q)) END g FROM (SELECT k,max($rule!='any',k-(ni-i)) l,s,ns,i,ni FROM @p4($x),@to($m)) CROSS JOIN (SELECT k q FROM @to(30)) WHERE q<=k AND q<ni AND l<=min(k,i) AND ($rule!='kept' OR k<ni) GROUP BY k)
-- part floor
@arr(:a,6) AND @four(:a) AND @code(:a->4,0,30) AND @rule_(:a->5)
THEN
SELECT coalesce((SELECT CAST(g AS TEXT) FROM @worst(:a,(:a->>5),30) WHERE k=@w(:a,4)),'null')
-- part turning
@arr(:a,5) AND @four(:a) AND @rule_(:a->4)
THEN
SELECT coalesce(CAST(min(k) AS TEXT),'null') FROM @worst(:a,(:a->>4),30) WHERE g<0
-- rule 3/CR-M
-- part move
@arr(:a,5) AND @four(:a) AND @code(:a->4,0,1000000) AND (:a->>4)<=(:a->>3)-(:a->>2) AND (:a->>4)<(:a->>3)
THEN
SELECT json_array(s||'/'||(ns+m),i||'/'||(ni-m),s*(ni-m)-i*(ns+m)) FROM (SELECT *,@w(:a,4) m FROM @p4(:a))
-- part least
@arr(:a,4) AND @four(:a)
THEN
SELECT coalesce(CASE WHEN m<=ni-i AND m<ni THEN CAST(m AS TEXT) END,'null') FROM (SELECT *,CASE WHEN s+i>0 THEN CASE WHEN s*ni<i*ns THEN 0 ELSE (s*ni-i*ns)/(s+i)+1 END END m FROM @p4(:a))
-- rule 3/PV-B
-- part without
@arr(:a,1) AND @ints(:a->0,2,100,-4,4)
THEN
WITH r AS MATERIALIZED (SELECT i,sum(v) OVER () s,count(*) OVER () n,sum(v) OVER ()-v z FROM @v(:a->0)) SELECT json_object('mean',(SELECT @frac(s,n) FROM r WHERE i=0),'without',json_group_array(@frac(z,n-1) ORDER BY i),'signs',json_array(sum(z<0),sum(z=0),sum(z>0))) FROM r
-- rule 3/PV-C
-- part compare
@arr(:a,2) AND @grid(:a->0,2,50,2,1,5) AND @arr(:a->1,json_array_length(:a->0)) AND (SELECT min(type IN ('true','false')) AND 2*sum(value)=count(*) FROM json_each(:a->1))
THEN
SELECT json_quote(@frac(d,n/2)) FROM (SELECT sum((2*f.value-1)*(@w(p.value,0)-@w(p.value,1))) d,count(*) n FROM json_each(:a->0) p JOIN json_each(:a->1) f ON f.key=p.key)
-- part splits
-- The state holds the ways by 1000 times the number of people chosen so far plus the sum of their values from 4 below. Equal values go in together, b.c ways to choose k of them.
@arr(:a,1) AND @ints(:a->0,2,50,-4,4) AND json_array_length(:a->0)%2=0
THEN
WITH RECURSIVE g AS MATERIALIZED (SELECT row_number() OVER(ORDER BY v)-1 e,v+4 v,count(*) n FROM @v(:a->0) GROUP BY v),p AS MATERIALIZED (SELECT count(*)/2 n,sum(v) s,count(DISTINCT v) z FROM @v(:a->0)),
b0(e,v,n,k,c) AS (SELECT e,v,n,0,1 FROM g UNION ALL SELECT e,v,n,k+1,c*(n-k)/(k+1) FROM b0 WHERE k<min(n,25)),b AS MATERIALIZED (SELECT * FROM b0),
d(e,h) AS (SELECT 0,'{"0":1}' UNION ALL SELECT e+1,(SELECT json_group_object(t,c) FROM (SELECT o.key+b.k*(1000+b.v) t,sum(o.value*b.c) c FROM json_each(d.h) o CROSS JOIN b WHERE b.e=d.e AND o.key/1000+b.k<=p.n GROUP BY 1)) FROM d,p WHERE e<z),
w AS MATERIALIZED (SELECT o.key%1000-4*n s,o.value c FROM p,d,json_each(d.h) o WHERE d.e=z AND CAST(o.key AS INTEGER)/1000=n)
SELECT json_object('values',(SELECT json_group_array(json_array(@frac(2*w.s-p.s,n),c) ORDER BY w.s) FROM w,p),'all',(SELECT sum(c) FROM w))
-- rule 3/EC-U
-- part units
@arr(:a,4) AND @code(:a->0,0,1000000) AND @code(:a->1,0,1000000) AND @code(:a->2,1,1000000) AND @ints(:a->3,1,9,0,1000000) AND @sum(:a->3)>0 AND (:a->>0)<=@weighted(:a->3) AND (:a->>1)<=(:a->>2)
THEN
SELECT json_array(@w(:a,0)||'/'||r,@w(:a,1)||'/'||@w(:a,2),@real(@half_up(1000*x,n)/10.0)) FROM (SELECT sum((i+1)*v) r,sum(v) n,sum(v) FILTER(WHERE i=0) x FROM @v(:a->3))
-- rule 3/EC-C
-- part kept
@arr(:a,3) AND @code(:a->0,1,1000000) AND @code(:a->1,0,1000000) AND @code(:a->2,0,1000000) AND (:a->>2)<=(:a->>0)
THEN
SELECT json_array((n-c)||'/'||n,(a-c)||'/'||a,@real(@half_up(10000*(n-c),n)/100.0),@real(@half_up(10000*(a-c),a)/100.0)) FROM (SELECT @w(:a,0) a,@w(:a,0)+@w(:a,1) n,@w(:a,2) c)
-- rule 3/EC-M
-- Rows of article type, last decision, reports, reports with comments and the number of such papers.
--! groups(x) = (@grid($x,1,60,5,0,1000) AND NOT EXISTS(SELECT 1 FROM @group($x) WHERE NOT(t<=2 AND d<=3 AND n BETWEEN 1 AND 5 AND r<=n AND m>=1 AND (d<3 OR n=2 AND r=2))) AND (SELECT count(*)=count(DISTINCT t*1000+d*100+n*10+r) FROM @group($x)))
--! group(x) = (SELECT key i,@at(0) t,@at(1) d,@at(2) n,@at(3) r,@at(4) m FROM json_each($x))
--! some(x) = (SELECT coalesce(sum(m),0) FROM @group($x) WHERE r>0)
-- b people of both rounds, c people from number s on, and one more seat for every unit in x. These seats go between the first ones.
--! seats(b,s,c,x) = (SELECT row_number() OVER(ORDER BY sj,sk)-1 p,sv who FROM (SELECT k sj,0 sk,CASE WHEN k<$b THEN k ELSE $s+k-$b END sv FROM @to(2000) WHERE k<$b+$c UNION ALL SELECT row_number() OVER(ORDER BY h.k,e.key)-1,1,$s+e.key FROM json_each($x) e JOIN @to(19) h ON e.value>h.k))
-- The least turn s of the seats w against the papers x, both by place p, that gives no pair twice and none in u.
--! clean(s,n,w,x,u) = (SELECT count(DISTINCT z)=$n AND NOT max(z IN (SELECT z FROM $u)) FROM (SELECT a.who*2000+b.what z FROM $x b CROSS JOIN $w a ON a.p=(b.p+$s)%$n))
--! turn(n,w,x,u) = (WITH RECURSIVE ts(ti,ok) AS (SELECT 0,@clean(0,$n,$w,$x,$u) UNION ALL SELECT ti+1,@clean((ti+1),$n,$w,$x,$u) FROM ts WHERE NOT ok AND ti+1<$n) SELECT ti FROM ts WHERE ok)
-- part fewest
--! take(x,i,rest) = min(@w($x,($i-1)),@ceil($rest,$i))
@arr(:a,2) AND @ints(:a->0,1,9,0,100000) AND @code(:a->1,0,1000000) AND (:a->>1)<=@weighted(:a->0)
THEN
WITH RECURSIVE f(i,rest,papers) AS (SELECT json_array_length(:a->0),@w(:a,1),0 UNION ALL SELECT i-1,max(0,rest-i*@take(:a->0,i,rest)),papers+@take(:a->0,i,rest) FROM f WHERE i>0) SELECT CAST(papers AS TEXT) FROM f WHERE i=0
-- part most
@arr(:a,1) AND @grid(:a->0,1,20,2,0,1000000)
THEN
SELECT CAST(sum(min(@w(value,0),@w(value,1))) AS TEXT) FROM json_each(:a->0)
-- part features
@arr(:a,1) AND @groups(:a->0)
THEN
WITH g AS MATERIALIZED (SELECT * FROM @group(:a->0)),h AS (SELECT n-1 k,m x FROM g UNION ALL SELECT 5+3*t+k,m*CASE k WHEN 0 THEN 1 WHEN 1 THEN n ELSE r END FROM g,@to(2) UNION ALL SELECT 14+3*d+k,m*CASE k WHEN 0 THEN 1 WHEN 1 THEN n ELSE r END FROM g,@to(2))
SELECT json_object('with',@some(:a->0),'vector',(SELECT json_group_array(x ORDER BY k) FROM (SELECT c.k,coalesce(sum(x),0) x FROM @to(25) c LEFT JOIN h ON h.k=c.k GROUP BY c.k)))
-- part roster
@arr(:a,4) AND @code(:a->0,0,1000) AND @code(:a->1,(:a->>0),1000) AND @code(:a->2,0,1000) AND @ints(:a->3,0,200,0,20) AND json_array_length(:a->3)<=(:a->>2) AND coalesce(@sum(:a->3),0)<=(:a->>0)+(:a->>2)
THEN
SELECT json_group_array(who ORDER BY p) FROM @seats(@w(:a,0),@w(:a,1),@w(:a,2),:a->3)
-- part rotate
@arr(:a,3) AND @ints(:a->0,1,400,0,1000) AND @ints(:a->1,1,400,0,1000) AND json_array_length(:a->0)=json_array_length(:a->1) AND @grid(:a->2,0,1000,2,0,1000)
THEN
WITH o AS MATERIALIZED (SELECT i p,v who FROM @v(:a->0)),x AS MATERIALIZED (SELECT i p,v what FROM @v(:a->1)),u AS MATERIALIZED (SELECT @w(value,0)*2000+@w(value,1) z FROM json_each(:a->2)),n AS MATERIALIZED (SELECT count(*) n FROM o) SELECT coalesce(CAST(@turn((SELECT n FROM n),o,x,u) AS TEXT),'null')
-- part arrange
@arr(:a,1) AND @groups(:a->0) AND (SELECT sum(m*r)=176 AND sum(m*(n-r))=182 FROM @group(:a->0))
THEN
WITH q AS MATERIALIZED (SELECT n,r,a+k paper FROM (SELECT *,sum(m) OVER(ORDER BY i)-m a FROM @group(:a->0)) JOIN @to(357) ON k<m),
have AS MATERIALIZED (SELECT row_number() OVER(ORDER BY paper)-1 p,paper what FROM q JOIN @to(4) ON k<r),lack AS MATERIALIZED (SELECT row_number() OVER(ORDER BY paper)-1 p,paper what FROM q JOIN @to(4) ON k<n-r),
one AS MATERIALIZED (SELECT * FROM @seats(29,29,107,'[8,2,2,2,2,2,2,2,2,2,2,2,2,2,1,1,1,1,1,1]')),two AS MATERIALIZED (SELECT * FROM @seats(29,136,97,'[3,3,3,3,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2]')),
none AS (SELECT 0 z WHERE 0),s AS MATERIALIZED (SELECT @turn(176,one,have,none) s),u AS MATERIALIZED (SELECT who*2000+what z FROM s,have JOIN one ON one.p=(have.p+s)%176),t AS MATERIALIZED (SELECT CASE WHEN s IS NOT NULL THEN @turn(182,two,lack,u) END t FROM s)
SELECT CASE WHEN t IS NULL THEN 'null' ELSE json_object('with',@some(:a->0),'shifts',json_array(s,t)) END FROM s,t
-- rule 3/AM-N
-- part sample
@arr(:a,2) AND @grid(:a->0,1,50,2,0,1000000) AND NOT EXISTS(SELECT 1 FROM json_each(:a->0) WHERE @at(1)>@at(0)) AND @code(:a->1,0,100000000)
THEN
SELECT json_array(n,k,k-n,m) FROM (SELECT sum(@w(value,0)) n,sum(@w(value,1)) m,@w(:a,1) k FROM json_each(:a->0))
-- rule 3/AM-R
-- part higher
@arr(:a,1) AND @grid(:a->0,1,50,2,-1000000,1000000)
THEN
SELECT json_array(sum((value->>0)>0)||'/'||count(*),sum((value->>1)>0)||'/'||count(*)) FROM json_each(:a->0)
-- rule 3/AM-K
--! agree(a,b,c,d) = (SELECT CASE WHEN ay!=an*an THEN @frac(an*(aa+ad)-ay,an*an-ay) END FROM (SELECT aa,ad,aa+ab+ac+ad an,(aa+ab)*(aa+ac)+(ac+ad)*(ab+ad) ay FROM (SELECT $a aa,$b ab,$c ac,$d ad)))
--! two(x) = (SELECT @w($x->0,0) a,@w($x->0,1) b,@w($x->1,0) c,@w($x->1,1) d)
-- part kappa
@arr(:a,1) AND @grid(:a->0,2,2,2,0,1000000)
THEN
SELECT json_quote(@agree(a,b,c,d)) FROM @two(:a->0)
-- part filled
@arr(:a,2) AND @grid(:a->0,2,2,2,0,1000000) AND @code(:a->1,0,20)
THEN
SELECT json_group_array(@agree(a,b,c+x,d+y) ORDER BY k) FROM @two(:a->0),(SELECT -1 k,0 x,0 y UNION ALL SELECT k,k,m-k FROM (SELECT @w(:a,1) m),@to(20) WHERE k<=m)
-- part grades
@arr(:a,1) AND @grid(:a->0,0,100,2,1,9)
THEN
WITH r AS MATERIALIZED (SELECT value->>0 x,value->>1 y FROM json_each(:a->0)) SELECT @div(n*same-e,n*n-e) FROM (SELECT count(*) n,count(*) FILTER(WHERE x=y) same,(SELECT count(*) FROM r a JOIN r b ON a.x=b.y) e FROM r)
-- rule 3/R-F
--! tally(x) = (@each($x,1,2000,json_array_length(r.value)=2 AND @code(r.value->0,0,1000000000) AND @code(r.value->1,1,10000)) AND (SELECT count(*)=count(DISTINCT v) AND sum(k)<=10000 FROM @counts($x)))
--! counts(x) = (SELECT @at(0) v,@at(1) k FROM json_each($x))
--! joined(x) = (@each($x,1,2000,json_array_length(r.value)=3 AND @code(r.value->1,0,1000000000) AND @code(r.value->0,0,(r.value->>1)) AND @code(r.value->2,1,10000)) AND (SELECT sum(m)<=10000 FROM @cell($x)))
--! cell(x) = (SELECT @at(0) i,@at(1) j,@at(2) m FROM json_each($x))
-- Twice the distance z of each average rank from the middle rank.
--! middle(t) = (SELECT v,k,2*sum(k) OVER(ORDER BY v)-k-(SELECT sum(k) FROM $t) z FROM $t)
-- A product as digits to the base 100,000,000. Both numbers are below 1e15.
--! low(x,y) = (($x%100000000)*($y%100000000))
--! mid(x,y) = (($x/100000000)*($y%100000000)+($x%100000000)*($y/100000000)+@low($x,$y)/100000000)
--! product(x,y) = (($x/100000000)*($y/100000000)+@mid($x,$y)/100000000,@mid($x,$y)%100000000,@low($x,$y)%100000000)
-- The status is -1 below, 0 inside and 1 above the numbers that print as p thousandths. a and b are the sums of squares.
--! link(d,a,b,p) = json_array($d,CASE WHEN $d<=0 OR @product((2000*$d),(2000*$d))<@product(((2*$p-1)*$a),((2*$p-1)*$b)) THEN -1 WHEN @product((2000*$d),(2000*$d))>=@product(((2*$p+1)*$a),((2*$p+1)*$b)) THEN 1 ELSE 0 END,@real($d/sqrt(1.0*$a*$b)))
-- c holds i, j, m and u and v hold the middle ranks of past and final counts.
--! linked(c,u,v,p) = (SELECT CASE WHEN qa>0 AND qb>0 THEN @link(qd,qa,qb,$p) END FROM (SELECT (SELECT sum(k*z*z) FROM $u) qa,(SELECT sum(k*z*z) FROM $v) qb,(SELECT sum(c.m*s.z*t.z) FROM $c c CROSS JOIN $u s ON s.v=c.i CROSS JOIN $v t ON t.v=c.j) qd))
-- part scores
@arr(:a,2) AND @tally(:a->0) AND @of(:a->1,('mid','min','max','dense'))
THEN
WITH t AS MATERIALIZED (SELECT v,k,CASE :a->>1 WHEN 'mid' THEN 2*at-k+1 WHEN 'min' THEN at-k+1 WHEN 'max' THEN at ELSE i END s FROM (SELECT v,k,sum(k) OVER(ORDER BY v) at,row_number() OVER(ORDER BY v) i FROM @counts(:a->0))) SELECT json_group_array(json_array(v,n*s-q) ORDER BY v) FROM t,(SELECT sum(k) n,sum(k*s) q FROM t)
-- part fixed
@arr(:a,2) AND @joined(:a->0) AND @code(:a->1,1,1000)
THEN
WITH c AS MATERIALIZED (SELECT * FROM @cell(:a->0)),x AS MATERIALIZED (SELECT i v,sum(m) k FROM c GROUP BY i),y AS MATERIALIZED (SELECT j v,sum(m) k FROM c GROUP BY j),u AS MATERIALIZED (SELECT * FROM @middle(x)),w AS MATERIALIZED (SELECT * FROM @middle(y)) SELECT coalesce(@linked(c,u,w,@w(:a,1)),'null')
-- rule 3/R-P
-- part extremes
-- Both sides in order give the high pairing. For the low one every past count opens a bracket and every final count closes one. h is the number of open brackets. On each level l the brackets open and close in turn, so the row before a closing one is its partner.
@arr(:a,3) AND @tally(:a->0) AND @tally(:a->1) AND @code(:a->2,1,1000) AND (SELECT sum(k) FROM @counts(:a->0))=(SELECT sum(k) FROM @counts(:a->1))
THEN
WITH x AS MATERIALIZED (SELECT *,sum(k) OVER(ORDER BY v)-k at FROM @counts(:a->0)),y AS MATERIALIZED (SELECT *,sum(k) OVER(ORDER BY v)-k at FROM @counts(:a->1)),u AS MATERIALIZED (SELECT * FROM @middle(x)),w AS MATERIALIZED (SELECT * FROM @middle(y)),
high AS MATERIALIZED (SELECT x.v i,y.v j,min(x.at+x.k,y.at+y.k)-max(x.at,y.at) m FROM x JOIN y ON x.at<y.at+y.k AND y.at<x.at+x.k),
e AS MATERIALIZED (SELECT *,sum(CASE close WHEN 0 THEN k ELSE -k END) OVER(ORDER BY v,close) h FROM (SELECT v,k,0 close FROM x UNION ALL SELECT v,k,1 FROM y)),
r AS MATERIALIZED (SELECT v,close,CASE close WHEN 0 THEN h-k ELSE h END a,CASE close WHEN 0 THEN h ELSE h+k END b FROM e),fine AS MATERIALIZED (SELECT min(h)>=0 ok FROM e),
l AS MATERIALIZED (SELECT a,lead(a) OVER(ORDER BY a)-a m FROM (SELECT a FROM r UNION SELECT b FROM r)),
low AS MATERIALIZED (SELECT i,j,m FROM (SELECT lag(r.v) OVER(PARTITION BY l.a ORDER BY r.v,r.close) i,r.v j,l.m,r.close FROM fine,l JOIN r ON l.a>=r.a AND l.a<r.b WHERE ok) WHERE close),
o AS MATERIALIZED (SELECT @linked(low,u,w,@w(:a,2)) a,@linked(high,u,w,@w(:a,2)) b FROM fine WHERE ok)
SELECT coalesce((SELECT CASE WHEN a IS NULL THEN 'null' ELSE json_object('low',json(a),'high',json(b),'open',@bool((a->>1)<=0 AND (b->>1)>=0)) END FROM o),'reject')
-- part witness
--! sorted(t) = (SELECT json_group_array(json_array(v,k) ORDER BY v) FROM $t)
@arr(:a,4) AND @joined(:a->0) AND @tally(:a->1) AND @tally(:a->2) AND @code(:a->3,1,1000)
THEN
WITH c AS MATERIALIZED (SELECT * FROM @cell(:a->0)),x AS MATERIALIZED (SELECT i v,sum(m) k FROM c GROUP BY i),y AS MATERIALIZED (SELECT j v,sum(m) k FROM c GROUP BY j),u AS MATERIALIZED (SELECT * FROM @middle(x)),w AS MATERIALIZED (SELECT * FROM @middle(y))
SELECT CASE WHEN @sorted(x)=@sorted(@counts(:a->1)) AND @sorted(y)=@sorted(@counts(:a->2)) THEN coalesce(@linked(c,u,w,@w(:a,3)),'null') ELSE 'reject' END
-- rule 3/V-L
--! score(x) = @ints($x,4,4,1,1000)
-- The macro score is 2000*m*t/x + 2000*(n-m)*(n-m-b)/y in units of n/1000. The quotients and remainders stay within 64 bits.
--! whole_part(n,m,t,b,x,y) = (4000*$m*$t/$x+4000*($n-$m)*($n-$m-$b)/$y)
--! rest(n,m,t,b,x,y) = (4000*$m*$t%$x*$y+4000*($n-$m)*($n-$m-$b)%$y*$x)
--! macro(n,m,t,b,x,y,w) = ((2*$w-1)*$n<=@whole_part($n,$m,$t,$b,$x,$y)+@rest($n,$m,$t,$b,$x,$y)/($x*$y) AND @whole_part($n,$m,$t,$b,$x,$y)+@ceil(@rest($n,$m,$t,$b,$x,$y),($x*$y))<=(2*$w+1)*$n)
--! fits(n,m,t,b,p,r,f,w) = ($t>0 AND $t<=$m AND $m<$n AND $b>=0 AND $b<=$n-$m AND @rounded($t,$t+$b,$p) AND @rounded($t,$m,$r) AND @rounded(2*$t,$m+$t+$b,$f) AND @macro($n,$m,$t,$b,($m+$t+$b),(2*$n-$m-$t-$b),$w))
--! scores(x) = (SELECT key g,@w(value,0) p,@w(value,1) r,@w(value,2) f,@w(value,3) w FROM json_each($x))
-- For every line g of scores the numbers t, the first b, the last b and their number.
--! found(nn,mm,x) = (WITH RECURSIVE q AS MATERIALIZED (SELECT * FROM (SELECT $nn n,$mm m),@scores($x)),ft(g,t,hi) AS (SELECT g,max(1,@ceil((2*r-1)*m,2000)),min(m,(2*r+1)*m/2000) FROM q UNION ALL SELECT g,t+1,hi FROM ft WHERE t<hi),fb(g,t,b,hi) AS (SELECT q.g,t,max(0,@ceil(2000*t,(2*p+1))-t),min(n-m,2000*t/(2*p-1)-t) FROM ft JOIN q ON q.g=ft.g WHERE t<=hi UNION ALL SELECT g,t,b+1,hi FROM fb WHERE b<hi) SELECT fb.g,t,min(b) lo,max(b) hi,count(*) c FROM fb CROSS JOIN q ON q.g=fb.g WHERE b<=hi AND @fits(n,m,t,b,p,r,f,w) GROUP BY fb.g,t)
-- part matches
@arr(:a,5) AND @code(:a->0,2,600000) AND @code(:a->1,-1000000,1000000) AND @code(:a->2,-1000000,1000000) AND @code(:a->3,-1000000,1000000) AND @score(:a->4)
THEN
SELECT @bool(coalesce(@fits(n,m,t,b,p,r,f,w),0)) FROM (SELECT @w(:a,0) n,@w(:a,1) m,@w(:a,2) t,@w(:a,3) b),@scores(json_array(:a->4))
-- part band
@arr(:a,3) AND @code(:a->0,2,600000) AND @code(:a->1,1,(:a->>0)-1) AND @score(:a->2)
THEN
SELECT json_group_array(json_array(t,lo,hi,c) ORDER BY t) FROM @found(@w(:a,0),@w(:a,1),json_array(:a->2))
-- part points
-- Quotients of whole numbers below 600,000. Different ones differ as doubles. x and y come from the row of the least or greatest q.
@arr(:a,3) AND @code(:a->0,2,600000) AND @code(:a->1,1,(:a->>0)-1) AND @each(:a->2,2,6,@score(r.value))
THEN
WITH f AS MATERIALIZED (SELECT * FROM @found(@w(:a,0),@w(:a,1),:a->2)),n AS MATERIALIZED (SELECT json_array_length(:a->2) n),h AS MATERIALIZED (SELECT f.* FROM f,n WHERE g=n-1),o AS MATERIALIZED (SELECT f.* FROM f,n WHERE g<n-1),
state AS MATERIALIZED (SELECT CASE WHEN (SELECT count(DISTINCT g) FROM f)<n THEN 'null' WHEN (SELECT min(t) FROM h)<=(SELECT max(t) FROM o) THEN 'reject' END s FROM n),
d AS MATERIALIZED (SELECT h.t,o.g,h.lo-o.hi a,h.hi-o.lo b,h.t-o.t c FROM state CROSS JOIN h CROSS JOIN o WHERE s IS NULL),
low AS (SELECT min(q),x,y FROM (SELECT max(q) q,x,y FROM (SELECT t,min(1.0*a/c) q,a x,c y FROM d GROUP BY t,g) GROUP BY t)),high AS (SELECT max(1.0*b/c),b x,c y FROM d)
SELECT coalesce(s,(SELECT json_array(@frac(low.x,low.y),@frac(high.x,high.y),(SELECT json_group_array(c ORDER BY g) FROM (SELECT g,sum(c) c FROM f GROUP BY g))) FROM low,high)) FROM state
-- part gaps
@arr(:a,2) AND @grid(:a->0,2,10,2,0,1000000) AND @arr(:a->1,2) AND @code(:a->1->0,0,10000) AND @code(:a->1->1,1,10000)
THEN
WITH c AS MATERIALIZED (SELECT key i,v,v*@w(value,1)-u*@w(value,0) z FROM (SELECT @w(:a->1,0) u,@w(:a->1,1) v),json_each(:a->0)) SELECT json_group_array(@frac(c.z-e.z,c.v) ORDER BY c.i) FROM c,(SELECT max(i) i,z FROM c) e WHERE c.i<e.i
-- rule 3/V-K
-- n voters for each of the models with c yes each, of which k are needed.
--! ballot(n,c,k) = (@ints($c,1,8,0,$n) AND @code($k,1,json_array_length($c)))
--! ranked(c) = (SELECT rv,sum(rv) OVER(ORDER BY rv DESC,ri) rs,row_number() OVER(ORDER BY rv DESC,ri) rn,sum(rv) OVER () rt FROM (SELECT key ri,CAST(value AS INTEGER) rv FROM json_each($c)))
--! least(n,c,k) = (SELECT max(0,max(@ceil(rs-($k-1)*$n,(rn-$k+1)))) FROM @ranked($c) WHERE rn>=$k)
--! greatest(n,c,k) = (SELECT min($n,min((rt-rs+rv)/($k-rn+1))) FROM @ranked($c) WHERE rn<=$k)
-- part bounds
@arr(:a,3) AND @code(:a->0,1,1000000) AND @ballot((:a->>0),:a->1,:a->2)
THEN
SELECT json_array(@least(@w(:a,0),:a->1,@w(:a,2)),@greatest(@w(:a,0),:a->1,@w(:a,2)))
-- part realize
-- Every model takes the seats after those of the model before it, in a circle.
@arr(:a,4) AND @code(:a->0,1,1000000) AND @ballot((:a->>0),:a->1,:a->2) AND @code(:a->3,0,1000000) AND (:a->>3) BETWEEN @least(@w(:a,0),:a->1,@w(:a,2)) AND @greatest(@w(:a,0),:a->1,@w(:a,2))
THEN
WITH p AS (SELECT @w(:a,0) n,@w(:a,3) y),e AS MATERIALIZED (SELECT * FROM (SELECT 0 e,y size,y FROM p UNION ALL SELECT 1,n-y,y FROM p) WHERE size>0),
arc AS MATERIALIZED (SELECT e,size,i,v,(sum(v) OVER(PARTITION BY e ORDER BY i)-v)%size s,sum(v) OVER(PARTITION BY e ORDER BY i)%size t FROM (SELECT e,size,i,CASE e WHEN 0 THEN min(v,y) ELSE max(v-y,0) END v FROM e,@v(:a->1))),
cut AS MATERIALIZED (SELECT e,a,lead(a) OVER(PARTITION BY e ORDER BY a) b FROM (SELECT e,0 a FROM e UNION SELECT e,size FROM e UNION SELECT e,s FROM arc UNION SELECT e,t FROM arc))
SELECT json_group_object(w,m) FROM (SELECT w,sum(m) m FROM (SELECT group_concat((a-s+size)%size<v,'' ORDER BY i) w,b-a m FROM cut JOIN arc ON arc.e=cut.e WHERE b IS NOT NULL GROUP BY cut.e,a) GROUP BY w)
-- part losses
--! loss(m,x,y) = json_array($x,$y,@frac($m-$x+2*$y,2))
@arr(:a,5) AND @code(:a->0,1,1000000) AND @code(:a->1,1,1000000) AND (:a->>1)<(:a->>0) AND @ballot((:a->>1),:a->2,:a->4) AND @ballot(((:a->>0)-(:a->>1)),:a->3,:a->4) AND json_array_length(:a->2)=json_array_length(:a->3)
THEN
SELECT json_array(@loss(m,b,c),@loss(m,a,d)) FROM (SELECT m,@least(m,:a->2,k) a,@greatest(m,:a->2,k) b,@least((n-m),:a->3,k) c,@greatest((n-m),:a->3,k) d FROM (SELECT @w(:a,0) n,@w(:a,1) m,@w(:a,4) k))
-- part switch
@arr(:a,4) AND @code(:a->0,1,6) AND @votes(:a->0,:a->1) AND @votes(:a->0,:a->2) AND @code(:a->3,1,(:a->>0))
THEN
SELECT json_quote(@frac(2*q-p,2)) FROM (SELECT @won(:a->1,ones=k-1) p,@won(:a->2,ones=k-1) q FROM (SELECT @w(:a,3) k))
-- rule 3/V-J
-- Words of the digits 0 and 1 with their numbers.
--! votes(j,t) = (json_type($t) IS 'object' AND NOT EXISTS(SELECT 1 FROM json_each($t) WHERE NOT(length(key)=($j->>'$') AND key NOT GLOB '*[^01]*' AND @is(type,value,0,1000000))))
--! word(t) = (SELECT key w,CAST(value AS INTEGER) c,length(replace(key,'0','')) ones FROM json_each($t))
--! won(t,c) = (SELECT coalesce(sum(c),0) FROM @word($t) WHERE $c)
--! words(j) = (WITH RECURSIVE wd(w,l) AS (SELECT '',0 UNION ALL SELECT w||k,l+1 FROM wd,(SELECT 0 k UNION ALL SELECT 1) WHERE l<$j) SELECT w,(l-length(replace(w,'0','')))%2 odd FROM wd WHERE l=$j)
-- part project
@arr(:a,3) AND @code(:a->0,1,6) AND @votes(:a->0,:a->1) AND @ints(:a->2,0,6,0,(:a->>0)-1) AND (SELECT count(*)=count(DISTINCT v) FROM @v(:a->2))
THEN
WITH t AS MATERIALIZED (SELECT coalesce((SELECT group_concat(substr(w,v+1,1),'' ORDER BY i) FROM @v(:a->2)),'') w,c FROM @word(:a->1)) SELECT json_group_object(w,c) FROM (SELECT a.w,coalesce(sum(c),0) c FROM @words(json_array_length(:a->2)) a LEFT JOIN t ON t.w=a.w GROUP BY a.w)
-- part inspect
@arr(:a,2) AND @code(:a->0,1,6) AND @votes(:a->0,:a->1)
THEN
WITH RECURSIVE n AS (SELECT @w(:a,0) j),b(r,i,c) AS (SELECT k,0,1 FROM @to(6) UNION ALL SELECT r,i+1,c*(r-i)/(i+1) FROM b WHERE i<r),h AS MATERIALIZED (SELECT k r,@won(:a->1,ones=k) c FROM n,@to(6) WHERE k<=j),s AS MATERIALIZED (SELECT i,sum(h.c*b.c) s FROM h JOIN b ON b.r=h.r GROUP BY i),
z AS MATERIALIZED (SELECT odd,min(coalesce(c,0)) c FROM @words(@w(:a,0)) a LEFT JOIN @word(:a->1) t ON t.w=a.w GROUP BY odd)
SELECT json_object('hist',(SELECT json_group_array(c ORDER BY r) FROM h),'S',(SELECT json_group_array(s ORDER BY i) FROM s),'u_range',json_array(s-(SELECT c FROM z WHERE odd=0),s+(SELECT c FROM z WHERE odd=1))) FROM s,n WHERE i=j
-- part proper
-- Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
@arr(:a,3) AND @code(:a->0,1,6) AND @votes(:a->0,:a->1) AND @votes(:a->0,:a->2)
THEN
WITH d AS MATERIALIZED (SELECT a.w,odd,coalesce(y.c,0)-coalesce(x.c,0) d FROM @words(@w(:a,0)) a LEFT JOIN @word(:a->1) x ON x.w=a.w LEFT JOIN @word(:a->2) y ON y.w=a.w) SELECT json_array(@bool(min(d=u*(1-2*odd))),u) FROM d,(SELECT d u FROM d WHERE w NOT GLOB '*0*')
-- part decision
@arr(:a,6) AND @code(:a->0,1,6) AND @votes(:a->0,:a->1) AND @votes(:a->0,:a->2) AND @code(:a->3,1,(:a->>0)) AND @code(:a->4,0,1000000) AND @code(:a->5,0,1000000) AND (:a->>4)<=@won(:a->1,1) AND (:a->>5)<=@won(:a->2,1)
THEN
SELECT json_quote(@frac(@w(:a,4)-@won(:a->1,ones>=k)+2*(@won(:a->2,ones>=k)-@w(:a,5)),2)) FROM (SELECT @w(:a,3) k)
