-- The checks of 39 studies as functions of their inputs. Each part has the domain, THEN and the query. The query runs only inside the domain.
--! each(x) = (SELECT key i,$x->fullkey j FROM json_each($x))
--! vals(x) = (SELECT key i,value v FROM json_each($x))
--! all(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @each($x) WHERE NOT coalesce(($c),0)))
-- The same for a list inside a list. Its items are e, because j inside a query that also makes a j is not the outer one.
--! sub(x) = (SELECT key i,$x->fullkey e FROM json_each($x))
--! every(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @sub($x) WHERE NOT coalesce(($c),0)))
--! size(x,m,n) = (@list($x) AND json_array_length($x)>=$m AND json_array_length($x)<=$n)
--! count(x,m,n) = (@upto($x,$n) AND ($x->>'$')>=$m)
--! small(x) = @range($x,-20,20)
--! same(x,y) = (json_array_length($x)=json_array_length($y))
--! people(x,m,n) = (@size($x,$m,$n) AND @all($x,@name(j)) AND (SELECT count(*)=count(DISTINCT v) FROM @vals($x)))
--! pairs(x) = @all($x,@arr(j,2) AND @name(j->0) AND @name(j->1))
--! once(x) = (NOT EXISTS(SELECT 1 FROM @each($x) GROUP BY j->>0,j->>1 HAVING count(*)>1))
--! ties(x,w) = (@pairs($x) AND @all($x,(j->>0)!=(j->>1) AND (j->>0) IN (SELECT v FROM @vals($w)) AND (j->>1) IN (SELECT v FROM @vals($w))) AND @once($x))
--! met(x,n) = (@all($x,@arr(j,2) AND @upto(j->0,20) AND @upto(j->1,20) AND (j->>0)!=(j->>1) AND max(j->>0,j->>1)<$n) AND NOT EXISTS(SELECT 1 FROM @each($x) GROUP BY min(j->>0,j->>1),max(j->>0,j->>1) HAVING count(*)>1))
--! three(x,n) = (@arr($x,3) AND @all($x,@upto(j,$n)))
--! seq(n) = (WITH RECURSIVE z(v) AS (SELECT 0 WHERE $n>=0 UNION ALL SELECT v+1 FROM z WHERE v+1<=$n) SELECT v FROM z)
--! risk(x) = (1/(1+exp(-($x))))
--! near(k,n,p,u) = ((2*$u*$k+$n)/(2*$n)=$p)
-- x is a table made by exact. A group that sums to zero has no row.
--! at(x,k) = coalesce((SELECT s FROM $x WHERE g=$k),0.0)
-- rule 1/extra.foundations
-- part F06.profile
@arr(:a,6) AND @range(:a->0,-10,10) AND @range(:a->1,-3,3) AND @range(:a->2,0,5) AND @range(:a->3,.001,.999) AND @range(:a->4,0,4) AND @count(:a->5,1,6)
THEN
-- The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
WITH p AS (SELECT 1.0*(:a->>0) cut,1.0*(:a->>1) slope,1.0*(:a->>2) at,1.0*(:a->>3) target,1.0*(:a->>4) h),b AS (SELECT *,(1-2*target)*cosh(h) b FROM p),r AS (SELECT *,sqrt(b*b+4*(1-target)*target) r FROM b),
x AS MATERIALIZED (SELECT *,ln(CASE WHEN b>0 THEN 2*target/(r+b) ELSE (r-b)/(2*(1-target)) END) x FROM r),m AS (SELECT v,x+slope*(v-at) m,h FROM x,@seq((:a->>5)-1))
SELECT json_object('center',@real(x-slope*at-cut),'rates',(SELECT json_group_array(@real(50*(@risk(m-h)+@risk(m+h))) ORDER BY v) FROM m),'middle',@real(100*@risk(x-slope*at))) FROM x
-- part F06.steps
@arr(:a,1) AND @size(:a->0,1,1e9) AND @all(:a->0,@whole(j))
THEN
SELECT json_group_array(@real(d/10.0) ORDER BY i) FROM (SELECT i,v-lag(v) OVER (ORDER BY i) d FROM @vals(:a->0)) WHERE d IS NOT NULL
-- part F02.recover
@arr(:a,2) AND @count(:a->0,1,1000) AND @size(:a->1,1,6) AND @all(:a->1,@upto(j,1000))
THEN
WITH t AS MATERIALIZED (SELECT i,v s FROM @vals(:a->1)),d AS MATERIALIZED (SELECT i,k.v k,abs(2000*k.v-2*s*(:a->>0)) d,:a->>0 n FROM t,@seq(:a->>0) k)
SELECT json_object('fits',(SELECT json_group_array(json((SELECT json_group_array(k ORDER BY k) FROM d WHERE d.i=t.i AND d<n)) ORDER BY i) FROM t),'boundary',(SELECT json_group_array(json((SELECT json_group_array(k ORDER BY k) FROM d WHERE d.i=t.i AND d=n)) ORDER BY i) FROM t),
 'total',(SELECT CASE WHEN count(*)=(SELECT count(*) FROM t) AND count(*)=count(DISTINCT i) THEN sum(k) END FROM d WHERE d<n))
-- part F02.splits
@arr(:a,2) AND @three(:a->0,40) AND @upto(:a->1,120) AND (:a->>'$[0][2]')>0 AND (:a->>'$[0][0]')+(:a->>'$[0][1]')>0
THEN
WITH f AS MATERIALIZED (SELECT :a->>'$[0][0]' x,:a->>'$[0][1]' y,:a->>'$[0][2]' z,:a->>1 l),r AS MATERIALIZED (SELECT a.v a,b.v b,@int(l-a.v-b.v) c FROM f,@seq(:a->>'$[0][0]') a,@seq(:a->>'$[0][1]') b WHERE l-a.v-b.v>=0 AND l-a.v-b.v<=z)
SELECT json_object('count',(SELECT count(*) FROM r),'total',@int(x+y+z),'splits',(SELECT json_group_array(json_array(a,b,c) ORDER BY a,b) FROM r),'gaps',(SELECT json_group_array(@real(1.0*c/z-1.0*(l-c)/(x+y)) ORDER BY c) FROM (SELECT DISTINCT c FROM r))) FROM f
-- part F08.bounds
@arr(:a,4) AND @range(:a->1,0,1000) AND @range(:a->2,0,10) AND @range(:a->3,0,1) AND (:a->>1)>(:a->>2) AND @size(:a->0,1,6) AND @all(:a->0,@arr(j,2) AND @count(j->0,2,1000000) AND @range(j->1,0,100) AND (j->>1)>(:a->>3))
THEN
WITH r AS MATERIALIZED (SELECT i,j->>0 n,j->>1 y,:a->>1 c,:a->>2 h,:a->>3 s FROM @each(:a->0)),t(g,v,u) AS (SELECT 4*i,c,1 FROM r UNION ALL SELECT 4*i,h,-1 FROM r UNION ALL SELECT 4*i+1,y,1 FROM r UNION ALL SELECT 4*i+1,s,1 FROM r UNION ALL SELECT 4*i+2,c,1 FROM r UNION ALL SELECT 4*i+2,h,1 FROM r UNION ALL SELECT 4*i+3,y,1 FROM r UNION ALL SELECT 4*i+3,s,-1 FROM r),
x AS MATERIALIZED @exact(t),b AS MATERIALIZED (SELECT i,ln(@at(x,4*i)/@at(x,4*i+1))/ln(n) lo,ln(@at(x,4*i+2)/@at(x,4*i+3))/ln(n) hi FROM r)
SELECT json_object('bounds',json_group_array(json_array(@real(lo),@real(hi)) ORDER BY i),'low',@real(max(lo)),'high',@real(min(hi))) FROM b
-- part F08.curve
@arr(:a,3) AND @range(:a->0,.01,1000) AND @range(:a->1,.2,3) AND @size(:a->2,1,6) AND @all(:a->2,@count(j,1,1000000))
THEN
SELECT json_object('at',json_group_array(@real((:a->>0)*pow(v,-(:a->>1))) ORDER BY i),'cutoff',@real(pow(:a->>0,1.0/(:a->>1)))) FROM @vals(:a->2)
-- part F08.deviations
@arr(:a,3) AND @range(:a->0,.01,1000) AND @size(:a->1,1,4) AND @all(:a->1,@range(j,.2,3)) AND @size(:a->2,1,6) AND @all(:a->2,@arr(j,2) AND @count(j->0,1,1000000) AND @range(j->1,0,1000))
THEN
SELECT json_group_array(json((SELECT json_group_array(@real(abs((:a->>0)*pow(r.j->>0,-b.v)-(r.j->>1))) ORDER BY b.i) FROM @vals(:a->1) b)) ORDER BY r.i) FROM @each(:a->2) r
-- part F20.reports
@arr(:a,2) AND @arr(:a->0,4) AND @all(:a->0,@null(j) OR @flag(j)) AND @flag(:a->1)
THEN
WITH k AS (SELECT :a->>'$[0][0]' a,:a->>'$[0][1]' b,:a->>'$[0][2]' c,:a->>'$[0][3]' d),m AS (SELECT v,v>>3&1 a,v>>2&1 b,v>>1&1 c,v&1 d FROM @seq(15)),
o AS MATERIALIZED (SELECT v,m.a a,m.b b,m.c c,m.d d,m.a AND m.b AND m.c AND m.d x,(m.a AND m.c) OR (m.b AND m.d) y,(m.a OR m.b) AND (m.c OR m.d) z FROM m,k WHERE coalesce(k.a=m.a,1) AND coalesce(k.b=m.b,1) AND coalesce(k.c=m.c,1) AND coalesce(k.d=m.d,1) AND (NOT (:a->>1) OR (m.a>=m.b AND m.c>=m.d)))
SELECT json_object('rows',json_group_array(json_array(@bool(a),@bool(b),@bool(c),@bool(d)) ORDER BY v),'outcomes',json_group_array(json_array(@bool(x),@bool(y),@bool(z)) ORDER BY v),'counts',json_array(coalesce(sum(x),0),coalesce(sum(y),0),coalesce(sum(z),0)),
 'differ',json(coalesce(json_group_array(json_array(@bool(a),@bool(b),@bool(c),@bool(d)) ORDER BY v) FILTER(WHERE y!=z),'[]')),'distinct',(SELECT json_group_array(json_array(@bool(x),@bool(y),@bool(z)) ORDER BY x,y,z) FROM (SELECT DISTINCT x,y,z FROM o))) FROM o
-- part F20.openings
@arr(:a,1) AND @all(:a->0,@name(j))
THEN
SELECT json(count(DISTINCT v)) FROM @vals(:a->0)
-- part F17.contacts
@arr(:a,3) AND @all(:a->1,@upto(j,20)) AND @all(:a->2,@upto(j,20)) AND @same(:a->1,:a->2) AND @met(:a->0,json_array_length(:a->1))
THEN
WITH p AS MATERIALIZED (SELECT x.i i,x.v job,y.v area FROM @vals(:a->1) x JOIN @vals(:a->2) y ON x.i=y.i) SELECT json(count(*)) FROM @each(:a->0) JOIN p a ON a.i=j->>0 JOIN p b ON b.i=j->>1 WHERE a.area=b.area AND a.job!=b.job
-- part F17.assignments
@arr(:a,4) AND @count(:a->0,1,5) AND @size(:a->2,0,12) AND @all(:a->2,@null(j) OR @upto(j,20)) AND @all(:a->3,@upto(j,20)) AND @same(:a->2,:a->3) AND @met(:a->1,json_array_length(:a->2)) AND (SELECT count(*)-count(v) FROM @vals(:a->2))<=4
THEN
WITH p AS MATERIALIZED (SELECT x.i i,x.v job,y.v area,count(*) FILTER(WHERE x.v IS NULL) OVER (ORDER BY x.i ROWS BETWEEN 1 FOLLOWING AND UNBOUNDED FOLLOWING) later FROM @vals(:a->2) x JOIN @vals(:a->3) y ON x.i=y.i),
e AS MATERIALIZED (SELECT a.job p,a.later q,b.job r,b.later s FROM @each(:a->1) JOIN p a ON a.i=j->>0 JOIN p b ON b.i=j->>1 WHERE a.area=b.area),k AS MATERIALIZED (SELECT @int(:a->>0) k),
n AS MATERIALIZED (SELECT v m,(SELECT count(*) FROM e,k WHERE coalesce(p,v/@int(pow(k,q))%k)!=coalesce(r,v/@int(pow(k,s))%k)) n FROM @seq(pow(:a->>0,(SELECT count(*)-count(job) FROM p))-1))
SELECT json_object('counts',json_group_array(n ORDER BY m),'distinct',(SELECT json_group_array(n ORDER BY n) FROM (SELECT DISTINCT n FROM n))) FROM n
-- part F10.rates
@arr(:a,2) AND @size(:a->0,1,20) AND @all(:a->0,@arr(j,2) AND @whole(j->0) AND @count(j->1,1,1000000) AND (j->>0)<=(j->>1)) AND @size(:a->1,1,20) AND @all(:a->1,@arr(j,2) AND @whole(j->0) AND @count(j->1,1,1000000) AND (j->>0)<=(j->>1)) AND @same(:a->0,:a->1)
THEN
WITH r AS MATERIALIZED (SELECT x.i i,1.0*(x.j->>0) a,1.0*(x.j->>1) n,1.0*(y.j->>0) b,1.0*(y.j->>1) m FROM @each(:a->0) x JOIN @each(:a->1) y ON x.i=y.i)
SELECT json_object('overall',@real(sum(a)/sum(n)),'standardized',@real(sum(a*m/n)/sum(m)),'change',@real(sum(a*m/n)/sum(m)-sum(b)/sum(m)),'each',json_group_array(@real(a/n) ORDER BY i)) FROM r
-- part F11.joint
@arr(:a,1) AND @all(:a->0,@arr(j,2) AND @every(j,@null(e) OR (@name(e) AND (e->>'$') IN ('yes','yes*','no'))))
THEN
SELECT json_object('both',count(a+b),'strict',count(*) FILTER(WHERE a=2 AND b=2),'inclusive',count(*) FILTER(WHERE a>0 AND b>0)) FROM (SELECT CASE j->>0 WHEN 'no' THEN 0 WHEN 'yes*' THEN 1 WHEN 'yes' THEN 2 END a,CASE j->>1 WHEN 'no' THEN 0 WHEN 'yes*' THEN 1 WHEN 'yes' THEN 2 END b FROM @each(:a->0))
-- part F11.block
@arr(:a,4) AND @upto(:a->0,30) AND @three(:a->1,8) AND @three(:a->2,8) AND @upto(:a->3,8) AND (:a->>3)<=(SELECT sum(v) FROM @vals(:a->1)) AND (:a->>3)<=(SELECT sum(v) FROM @vals(:a->2)) AND (SELECT sum(v) FROM @vals(:a->1))+(SELECT sum(v) FROM @vals(:a->2))-(:a->>3)<=(:a->>0)
THEN
-- The four cells without a "no". The other reported pairs need a "no" on at least one side.
WITH m AS MATERIALIZED (SELECT :a->>'$[1][0]' l0,:a->>'$[1][1]' l1,:a->>'$[1][2]' l2,:a->>'$[2][0]' r0,:a->>'$[2][1]' r1,:a->>'$[2][2]' r2,:a->>3 k),s AS MATERIALIZED @seq(8),
q AS MATERIALIZED (SELECT DISTINCT a.v a,a.v+b.v+c.v+d.v q FROM m,s a,s b,s c,s d WHERE a.v+b.v<=l0 AND c.v+d.v<=l1 AND a.v+c.v<=r0 AND b.v+d.v<=r1),
z AS (SELECT a,q,k,min(l0+l1-q,r2) x,min(r0+r1-q,l2) y,l2,r2 FROM q,m) SELECT json_group_array(json_array(a,q) ORDER BY a,q) FROM z WHERE q<=k AND k<=q+x+y+min(r2-x,l2-y)
-- part F11.totals
@arr(:a,1) AND @size(:a->0,0,6) AND @all(:a->0,@size(j,1,12) AND @every(j,@arr(e,2) AND @upto(e->0,20) AND @upto(e->1,20)))
THEN
WITH RECURSIVE o AS MATERIALIZED (SELECT DISTINCT b.key k,@int(x.value->>0) p,@int(x.value->>1) q FROM json_each(:a->0) b,json_each(b.value) x),t(k,a,b) AS (SELECT 0,0,0 UNION SELECT t.k+1,a+p,b+q FROM t JOIN o ON o.k=t.k),e AS MATERIALIZED (SELECT a,b FROM t WHERE k=json_array_length(:a->0))
SELECT json_object('totals',(SELECT json_group_array(json_array(a,b) ORDER BY a,b) FROM e),'strict',(SELECT json_group_array(a ORDER BY a) FROM (SELECT DISTINCT a FROM e)),'inclusive',(SELECT json_group_array(b ORDER BY b) FROM (SELECT DISTINCT b FROM e)))
-- rule 1/extra.applications
-- part F15.open
@arr(:a,2) AND @all(:a->0,@name(j)) AND @pairs(:a->1)
THEN
WITH x AS MATERIALIZED (SELECT DISTINCT v FROM @vals(:a->0)),d AS MATERIALIZED (SELECT DISTINCT min(j->>0,j->>1) a,max(j->>0,j->>1) b FROM @each(:a->1)) SELECT json(count(*)) FROM x JOIN x y ON x.v<y.v WHERE NOT EXISTS(SELECT 1 FROM d WHERE a=x.v AND b=y.v)
-- part F15.followups
@arr(:a,3) AND @size(:a->0,0,5) AND @all(:a->0,@arr(j,2) AND @name(j->0) AND @whole(j->1)) AND (SELECT count(*)=count(DISTINCT j->>0) FROM @each(:a->0)) AND @size(:a->1,0,5) AND @all(:a->1,@arr(j,2) AND @whole(j->0) AND @name(j->1)) AND (SELECT count(*)=count(DISTINCT j->>1) FROM @each(:a->1))
 AND json_array_length(:a->1)<=json_array_length(:a->0) AND @all(:a->2,@arr(j,3) AND @whole(j->0) AND @name(j->1) AND @name(j->2))
THEN
WITH RECURSIVE q AS MATERIALIZED (SELECT i,j->>0 topic,j->>1 at FROM @each(:a->0)),s AS MATERIALIZED (SELECT i,j->>0 at,j->>1 who FROM @each(:a->1)),d AS MATERIALIZED (SELECT j->>0 at,j->>1 who,j->>2 topic FROM @each(:a->2)),
m AS MATERIALIZED (SELECT s.i s,q.i q,EXISTS(SELECT 1 FROM d WHERE d.at>s.at AND d.who=s.who AND d.topic=q.topic) hit FROM s JOIN q ON q.at<s.at),t(k,used,n) AS (SELECT 0,0,0 UNION ALL SELECT k+1,used|(1<<q),n+hit FROM t JOIN m ON s=k AND used>>q&1=0)
SELECT json_group_array(n ORDER BY n) FROM t WHERE k=json_array_length(:a->1)
-- part C01.ratio
@arr(:a,3) AND @all(:a,@range(j,0,1e6)) AND min(:a->>0,:a->>1)>(:a->>2)
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>0,1),(0,:a->>2,-1),(1,:a->>1,1),(1,:a->>2,1),(2,:a->>0,1),(2,:a->>2,1),(3,:a->>1,1),(3,:a->>2,-1)),x AS MATERIALIZED @exact(t) SELECT json_object('ratio',@div(:a->>0,:a->>1),'range',json_array(@real(@at(x,0)/@at(x,1)),@real(@at(x,2)/@at(x,3))))
-- part C02.scores
@arr(:a,4) AND @size(:a->0,1,20) AND @pairs(:a->0) AND @share(:a->1) AND @flag(:a->2) AND @size(:a->3,1,8) AND @all(:a->3,@name(j))
THEN
-- Every walk down from a person adds alpha to the power of its length. A circle has no end.
WITH RECURSIVE e AS MATERIALIZED (SELECT j->>0 p,j->>1 c FROM @each(:a->0) GROUP BY 1,2,CASE WHEN :a->>2 THEN i END),r(a,b) AS (SELECT p,c FROM e UNION SELECT a,c FROM r JOIN e ON p=b),who AS (SELECT p FROM e UNION SELECT c FROM e),
ok AS MATERIALIZED (SELECT NOT EXISTS(SELECT 1 FROM r WHERE a=b) AND NOT EXISTS(SELECT 1 FROM @vals(:a->3) WHERE v NOT IN (SELECT p FROM who)) ok),w(i,b,z) AS (SELECT i,v,1.0 FROM @vals(:a->3),ok WHERE ok UNION ALL SELECT i,c,z*(:a->>1) FROM w JOIN e ON p=b)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_group_array(@real(s) ORDER BY i) FROM (SELECT i,sum(z) s FROM w GROUP BY i)) END FROM ok
-- part C02.odds
@arr(:a,2) AND @size(:a->0,0,10) AND @all(:a->0,@small(j)) AND @share(:a->1) AND (:a->>1)>0 AND (:a->>1)<1
THEN
WITH t AS (SELECT 0 g,v,1 u FROM @vals(:a->0)),x AS MATERIALIZED (SELECT coalesce((SELECT s FROM @exact(t)),0.0) s,:a->>1 b) SELECT json_object('log_odds_change',@real(s),'odds_ratio',@real(exp(s)),'new_pct',@real(100*@risk(ln(b/(1-b))+s))) FROM x
-- part C04.retention
@arr(:a,3) AND @whole(:a->0) AND @count(:a->1,1,1000000) AND (:a->>0)<=(:a->>1) AND @small(:a->2)
THEN
SELECT json_object('calculated_pct',@div(100*(:a->>0),:a->>1),'hazard_ratio',@real(exp(:a->>2)))
-- part C04.histories
@arr(:a,2) AND @upto(:a->0,40) AND @size(:a->1,1,7) AND @all(:a->1,@upto(j,40))
THEN
WITH RECURSIVE p AS MATERIALIZED (SELECT @int(:a->>0) n),k AS MATERIALIZED (SELECT i,@int(v) k FROM @vals(:a->1)),s AS MATERIALIZED @seq(40),
t(w,never,one) AS (SELECT 0,n,0 FROM p UNION SELECT w+1,never-x.v,one+x.v-y.v FROM t CROSS JOIN p CROSS JOIN k ON i=w AND i<json_array_length(:a->1)-1 CROSS JOIN s x ON x.v<=min(never,k) CROSS JOIN s y ON y.v<=min(one,k-x.v) AND k-x.v-y.v<=n-never-one)
SELECT json_group_array(json_array(a,b) ORDER BY a,b) FROM (SELECT DISTINCT n-never-one+y.v a,never b FROM t,p,k,s y WHERE w=json_array_length(:a->1)-1 AND i=w AND never<=k AND y.v<=min(one,k-never) AND k-never-y.v<=n-never-one)
-- part C05.top
@arr(:a,5) AND @people(:a->0,1,12) AND @ties(:a->1,:a->0) AND @people(:a->2,1,12) AND @same(:a->0,:a->2) AND NOT EXISTS(SELECT 1 FROM @vals(:a->0) WHERE v NOT IN (SELECT v FROM @vals(:a->2))) AND @upto(:a->3,12) AND @flag(:a->4)
THEN
WITH n AS MATERIALIZED (SELECT i,v p,(SELECT count(*) FROM @each(:a->1) WHERE (j->>1)=v) n FROM @vals(:a->0)),t AS MATERIALIZED (SELECT p,b.v q FROM n a JOIN @vals(:a->2) b ON a.i=b.i WHERE n>0 AND (SELECT CASE WHEN :a->>4 THEN count(DISTINCT n) ELSE count(*) END FROM n c WHERE c.n>a.n)<(:a->>3))
SELECT json_object('incoming',(SELECT json_group_array(n ORDER BY n DESC) FROM n WHERE n>0),'first',(SELECT json_group_array(p ORDER BY p) FROM t),'second',(SELECT json_group_array(q ORDER BY q) FROM t),'both',(SELECT json_group_array(p ORDER BY p) FROM t WHERE p IN (SELECT q FROM t)))
-- part C05.between
@arr(:a,2) AND @people(:a->0,0,7) AND @ties(:a->1,:a->0)
THEN
WITH RECURSIVE s AS MATERIALIZED (SELECT i,v p FROM @vals(:a->0)),e AS MATERIALIZED (SELECT x.i a,y.i b FROM @each(:a->1) JOIN s x ON x.p=j->>0 JOIN s y ON y.p=j->>1),r(a,b,d) AS (SELECT i,i,0 FROM s UNION SELECT r.a,e.b,d+1 FROM r JOIN e ON e.a=r.b WHERE d<7),
d AS MATERIALIZED (SELECT a,b,min(d) d FROM r GROUP BY a,b),q(a,b,k) AS (SELECT i,i,0 FROM s UNION ALL SELECT q.a,e.b,k+1 FROM q JOIN e ON e.a=q.b JOIN d ON d.a=q.a AND d.b=e.b AND d.d=k+1),w AS MATERIALIZED (SELECT a,b,k d,1.0*count(*) n FROM q GROUP BY a,b)
SELECT json_group_array(@real((SELECT coalesce(sum(x.n*y.n/z.n),0.0) FROM w x JOIN w y ON y.a=x.b JOIN w z ON z.a=x.a AND z.b=y.b WHERE x.b=s.i AND x.a!=s.i AND y.b!=s.i AND x.a!=y.b AND x.d+y.d=z.d)) ORDER BY i) FROM s
-- part C06.inflow
@arr(:a,3) AND @whole(:a->1) AND @count(:a->2,1,1000000) AND @all(:a->0,@whole(j) AND (j->>'$')>=(:a->>2))
THEN
SELECT json_object('origins_at_threshold',n,'origins_with_arrivals',json_array(n,n+CASE WHEN c>1 THEN h ELSE 0 END),'students',json_array(s,s+h*(c-1))) FROM (SELECT count(*) n,@int(coalesce(sum(v),0)) s,@int(:a->>1) h,@int(:a->>2) c FROM @vals(:a->0))
-- part C06.minimum
@arr(:a,2) AND @count(:a->0,1,20000) AND @size(:a->1,1,5) AND @all(:a->1,@count(j,1,1000))
THEN
SELECT json_group_array(@int(:a->>0)*(@int(v)-1)/(100*@int(v))+1 ORDER BY i) FROM @vals(:a->1)
-- part C06.scores
@arr(:a,5) AND @all(:a->0,@arr(j,3) AND @name(j->0) AND @name(j->1) AND @whole(j->2) AND (j->>0)!=(j->>1)) AND @once(:a->0) AND @whole(:a->1) AND @range(:a->2,-1,1) AND @size(:a->3,0,8) AND @all(:a->3,@name(j)) AND @flag(:a->4)
THEN
WITH e AS MATERIALIZED (SELECT CASE WHEN :a->>4 THEN j->>1 ELSE j->>0 END a,CASE WHEN :a->>4 THEN j->>0 ELSE j->>1 END b FROM @each(:a->0) WHERE (j->>2)>=(:a->>1))
SELECT json_group_array(@real((SELECT count(*) FROM e WHERE a=v)+1.0*(:a->>2)*(SELECT count(*) FROM e JOIN e f ON f.a=e.b WHERE e.a=v)) ORDER BY i) FROM @vals(:a->3)
-- part C06.qualify
@arr(:a,2) AND @all(:a->0,@whole(j)) AND @whole(:a->1)
THEN
SELECT json(count(*)) FROM @vals(:a->0) WHERE v>=(:a->>1)
-- part C07.net
@arr(:a,2) AND @cnt(:a->0) AND @cnt(:a->1)
THEN
SELECT json(@int(:a->>0)-@int(:a->>1))
-- rule 1/extra.health
-- part C09.gaps
@arr(:a,2) AND @size(:a->0,1,20) AND @all(:a->0,@arr(j,2) AND @number(j->0) AND @number(j->1)) AND @range(:a->1,0,100)
THEN
WITH r AS @each(:a->0),t(g,v,u) AS (SELECT i,j->>0,1 FROM r UNION ALL SELECT i,j->>1,-1 FROM r UNION ALL VALUES(-1,:a->>'$[0][0][0]',1),(-1,:a->>'$[0][0][1]',-1),(-1,:a->>1,-2)),x AS MATERIALIZED @exact(t)
SELECT json_object('differences',json_group_array(@real(@at(x,i)) ORDER BY i),'minimum_first',@real(@at(x,-1))) FROM r
-- part C09.partial
@arr(:a,3) AND @range(:a->0,-1e6,1e6) AND @range(:a->1,1e-3,1e6) AND @count(:a->2,3,1000000)
THEN
SELECT @real(t/sqrt(t*t+(:a->>2)-2)) FROM (SELECT 1.0*(:a->>0)/(:a->>1) t)
-- part C23.sizes
@arr(:a,2) AND @arr(:a->0,2) AND @all(:a->0,@count(j,1,1000000)) AND @whole(:a->1)
THEN
SELECT json_object('printed_gap',@int(max(v)-min(v)),'size_ratios',json_group_array(@div(:a->>1,v) ORDER BY i),'possible_overlap',json_array(0,@int(min(min(v),:a->>1)))) FROM @vals(:a->0)
-- part C23.rate
@arr(:a,2) AND @whole(:a->0) AND @whole(:a->1) AND (:a->>0)<=(:a->>1)
THEN
SELECT @div(:a->>0,:a->>1)
-- part C10.contrast
@arr(:a,6) AND @number(:a->0) AND @range(:a->1,.001,100) AND @number(:a->2) AND @range(:a->3,.001,100) AND @range(:a->4,.01,100) AND @size(:a->5,0,10) AND @all(:a->5,@range(j,-1,1))
THEN
WITH r AS @vals(:a->5),t(g,v,u) AS (VALUES(-1,:a->>0,1),(-1,:a->>2,-1),(-2,:a->>1,1),(-2,:a->>3,-1) UNION ALL SELECT i,1,1 FROM r UNION ALL SELECT i,v,-1 FROM r),x AS MATERIALIZED @exact(t),p AS MATERIALIZED (SELECT @at(x,-1) d,@at(x,-2) q,1.0*(:a->>1) s,1.0*(:a->>3) t,1.0*(:a->>4) z)
SELECT json_object('difference',@real(d),'absolute_z',(SELECT json_group_array(@div(abs(d),sqrt(q*q+2*@at(x,i)*s*t)) ORDER BY i) FROM r),'critical_rho',@real((s*s+t*t-d/z*(d/z))/(2*s*t))) FROM p
-- part C12.reverse
@arr(:a,1) AND @size(:a->0,1,20) AND @all(:a->0,@range(j,-1e6,100) AND (j->>'$')<100)
THEN
WITH r AS @vals(:a->0),t(g,v,u) AS (SELECT i,100,1 FROM r UNION ALL SELECT i,v,-1 FROM r),x AS MATERIALIZED @exact(t) SELECT json_object('remaining',json_group_array(@real(s) ORDER BY i),'reversed',json_group_array(@real(100*v/s) ORDER BY i)) FROM r JOIN x ON g=i
-- part C16.bounds
@arr(:a,4) AND @size(:a->0,1,10) AND @all(:a->0,@number(j)) AND @number(:a->1) AND @range(:a->2,0,1e6) AND @range(:a->3,0,1e6)
THEN
WITH r AS @vals(:a->0),t(g,v,u) AS (SELECT 0,v,1 FROM r UNION ALL SELECT 1,v,1 FROM r UNION ALL VALUES(1,:a->>1,1),(2,:a->>2,1),(2,:a->>3,-1),(3,:a->>2,1),(3,:a->>3,1)),x AS MATERIALIZED @exact(t)
SELECT json_object('change',@real(@at(x,0)),'reference_contrast',@real(@at(x,1)),'se',json_array(@real(abs(@at(x,2))),@real(@at(x,3))),'cap',@div(abs(@at(x,0)),abs(@at(x,2))))
-- part C16.overlap
@arr(:a,3) AND @whole(:a->0) AND @upto(:a->1,3000000) AND @whole(:a->2) AND (:a->>1)-2*(:a->>0)>=0 AND (:a->>1)-2*(:a->>0)<=(:a->>0) AND (:a->>2)<=(:a->>0)
THEN
SELECT json_array(json_array(min(a,b),a-min(a,b),b-min(a,b)),json_array(max(0,a+b-n),a-max(0,a+b-n),b-max(0,a+b-n))) FROM (SELECT @int(:a->>0) n,@int((:a->>1)-2*(:a->>0)) a,@int(:a->>2) b)
-- part C15.roles
@arr(:a,1) AND @all(:a->0,@arr(j,2) AND @name(j->0) AND @name(j->1) AND (j->>0) IN ('child','association') AND (j->>1) IN ('monthly','fortnightly'))
THEN
SELECT json(count(DISTINCT j->>0)) FROM @each(:a->0) WHERE (j->>0)='association' OR (j->>1)='fortnightly'
-- part C15.curves
@arr(:a,5) AND @upto(:a->0,100) AND @upto(:a->1,10) AND @count(:a->2,1,30) AND @upto(:a->3,30) AND (:a->>3)<(:a->>2) AND @size(:a->4,0,8) AND @all(:a->4,@upto(j,50))
THEN
WITH y AS MATERIALIZED (SELECT i,d.v d,@int((:a->>0)*d.v-d.v*d.v+(:a->>1)*t.v*d.v) y FROM @vals(:a->4) t,@seq(:a->>2) d),m AS MATERIALIZED (SELECT i,max(y) top,sum(y) FILTER(WHERE d=(:a->>3)+1)-sum(y) FILTER(WHERE d=(:a->>3)) step FROM y GROUP BY i)
SELECT json_group_array(json_array(json((SELECT json_group_array(d ORDER BY d) FROM y WHERE y.i=m.i AND y=top)),step) ORDER BY i) FROM m
-- part C11.means
@arr(:a,2) AND @upto(:a->1,30) AND @size(:a->0,1,20) AND @all(:a->0,@size(j,max(1,:a->>1),30) AND @every(j,@upto(e,100)))
THEN
WITH r AS MATERIALIZED (SELECT x.key i,1.0*y.value v FROM json_each(:a->0) x,json_each(x.value) y) SELECT json_array(@real((SELECT avg(m) FROM (SELECT avg(v) m FROM r GROUP BY i))),@real((SELECT avg(v) FROM r)))
-- part C11.values
@arr(:a,2) AND @size(:a->0,0,10) AND @all(:a->0,@small(j)) AND @small(:a->1)
THEN
WITH r AS @vals(:a->0),t(g,v,u) AS (SELECT i,:a->>1,1 FROM r UNION ALL SELECT i,v,-1 FROM r),x AS MATERIALIZED @exact(t) SELECT json_group_array(@real(exp(@at(x,i))) ORDER BY i) FROM r
-- part C11.interval
@arr(:a,4) AND @range(:a->0,0,1000) AND @range(:a->1,0,100) AND @small(:a->2) AND @range(:a->3,0,10) AND (:a->>0)>(:a->>1)
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>0,1),(0,:a->>1,-1),(1,:a->>0,1),(1,:a->>1,1)),x AS MATERIALIZED @exact(t) SELECT json_array(@real(ln(@at(x,0))-(:a->>2)-(:a->>3)),@real(ln(@at(x,1))-(:a->>2)+(:a->>3)))
-- rule 1/extra.relations
-- part F12.gaps
@arr(:a,2) AND @all(:a->0,@arr(j,3) AND @upto(j->0,1000) AND @flag(j->1) AND (@null(j->2) OR (@name(j->2) AND (j->>2) IN ('low','high')))) AND @flag(:a->1)
THEN
SELECT json_object('route',@real(avg(y) FILTER(WHERE h IS NOT NULL AND (m OR NOT f))-avg(y) FILTER(WHERE h IS NULL AND f)),'helper',@real(avg(y) FILTER(WHERE h='high' AND (m OR NOT f))-avg(y) FILTER(WHERE h='low' AND (m OR NOT f)))) FROM (SELECT j->>0 y,j->>1 f,j->>2 h,:a->>1 m FROM @each(:a->0))
-- part R05.tables
@arr(:a,6) AND @count(:a->0,2,400) AND @upto(:a->1,100) AND @upto(:a->2,100) AND @upto(:a->3,100) AND @upto(:a->4,100) AND @upto(:a->5,400)
THEN
WITH p AS MATERIALIZED (SELECT @int(:a->>0) n,@int(:a->>1) t,@int(:a->>2) m,@int(:a->>3) x,@int(:a->>4) y),q AS MATERIALIZED @seq(:a->>0),a AS MATERIALIZED (SELECT s.v s,k.v k FROM p,q s,q k WHERE s.v>0 AND s.v<n AND k.v<=s.v AND @near(k.v,s.v,x,100)),b AS MATERIALIZED (SELECT n-s.v s,k.v k FROM p,q s,q k WHERE s.v>0 AND s.v<n AND k.v<=s.v AND @near(k.v,s.v,y,100)),
o AS MATERIALIZED (SELECT s,a.k a,b.k b FROM p,a JOIN b USING(s) WHERE a.k+b.k>0 AND CASE WHEN a.k+b.k>0 THEN @near((a.k+b.k),n,t,100) AND @near(a.k,(a.k+b.k),m,100) END)
SELECT json_object('candidates',json_group_array(json_array(s,a,b) ORDER BY s,a,b),'count',count(*),'low',min(s),'high',max(s),'asked',count(*) FILTER(WHERE s=(:a->>5))) FROM o
-- part R05.sum
@arr(:a,1) AND @all(:a->0,@whole(j))
THEN
SELECT json(@int(coalesce(sum(v),0))) FROM @vals(:a->0)
-- part R07.status
@arr(:a,4) AND @all(:a,@whole(j)) AND (:a->>0)<(:a->>2) AND (:a->>2)<=(:a->>3)
THEN
SELECT json_quote(CASE WHEN (:a->>3)<=(:a->>1) THEN 'conflict' WHEN (:a->>2)>(:a->>1) THEN 'compatible' ELSE 'unknown' END)
-- part R07.flows
@arr(:a,4) AND @all(:a->0,@arr(j,4) AND @every(j,@name(e))) AND @all(:a->1,@name(j)) AND @name(:a->2) AND @name(:a->3)
THEN
SELECT json(count(*)) FROM @each(:a->0) WHERE (j->>0)='transfer' AND (j->>1) IN (SELECT v FROM @vals(:a->1)) AND (j->>2)=(:a->>2) AND (j->>3)=(:a->>3)
-- part R08.losses
@arr(:a,3) AND @count(:a->0,2,4) AND @all(:a->1,@upto(j,7)) AND @all(:a->2,@upto(j,7)) AND json_array_length(:a->1)=2*(:a->>0) AND json_array_length(:a->2)=2*(:a->>0) AND (SELECT count(*)=count(DISTINCT v) FROM @vals(:a->1)) AND (SELECT count(*)=count(DISTINCT v) FROM @vals(:a->2))
 AND NOT EXISTS(SELECT 1 FROM @vals(:a->1) WHERE v>=2*(:a->>0) OR v=i OR @int(v)/@int(:a->>0)!=i/@int(:a->>0)) AND NOT EXISTS(SELECT 1 FROM @vals(:a->2) WHERE v>=2*(:a->>0) OR @int(v)/@int(:a->>0)=i/@int(:a->>0))
THEN
WITH RECURSIVE g AS MATERIALIZED (SELECT @int(:a->>0) g),s AS MATERIALIZED @seq(7),x AS MATERIALIZED (SELECT 1 w,i,v FROM @vals(:a->1) UNION ALL SELECT 0,i,v FROM @vals(:a->2)),
m AS MATERIALIZED (SELECT x.w w,x.i i,s.v p,s.v!=x.v gone FROM x,s,g WHERE s.v<2*g AND s.v!=x.i AND (s.v/g=x.i/g)=x.w),t(w,k,used,n) AS (SELECT 0,0,0,0 UNION ALL SELECT 1,0,0,0 UNION ALL SELECT t.w,k+1,used|(1<<p),n+gone FROM t JOIN m ON m.w=t.w AND m.i=k AND used>>p&1=0),
h AS MATERIALIZED (SELECT w,n,count(*) c FROM t,g WHERE k=2*g GROUP BY w,n) SELECT json_group_object(a.n||','||b.n,a.c*b.c) FROM h a JOIN h b ON a.w=1 AND b.w=0
-- part R08.counts
@arr(:a,4) AND @count(:a->0,1,3000) AND @upto(:a->1,1000) AND @upto(:a->2,1000) AND @upto(:a->3,1000)
THEN
WITH q AS MATERIALIZED @seq(:a->>0),p AS MATERIALIZED (SELECT @int(:a->>0) n,@int(:a->>1) x,@int(:a->>2) y,@int(:a->>3) z),m AS MATERIALIZED (SELECT v,@near(v,n,x,1000) a,@near(v,n,y,1000) b,@near(v,n,z,1000) c FROM q,p)
SELECT json_group_array(json_array(f.v,g.v,h.v) ORDER BY f.v,g.v) FROM p,m f,m g,m h WHERE f.a AND g.b AND h.c AND h.v=n-f.v-g.v
-- part R13.adjusted
@arr(:a,2) AND @share(:a->0) AND @share(:a->1) AND (:a->>1)<1
THEN
WITH t(g,v,u) AS (VALUES(0,:a->0,1),(0,:a->1,-1),(1,1,1),(1,:a->1,-1)),x AS MATERIALIZED @exact(t),z AS MATERIALIZED (SELECT 100*@at(x,0)/@at(x,1) z),
-- Six places, and a value in the middle goes up. x*1e6 may miss the middle by a few steps in floats, so the step is settled on the numbers as written. Beyond 2^53 a float holds no six places.
k AS MATERIALIZED (SELECT v g,floor(z*1e6+.5)+v-8 k FROM z,@seq(16) WHERE abs(z)<9007199254),y(g,v,u) AS (SELECT g,2e8,:a->0 FROM k UNION ALL SELECT g,-2e8,:a->1 FROM k UNION ALL SELECT g,1,1 FROM k UNION ALL SELECT g,-1,:a->1 FROM k UNION ALL SELECT g,-2*k,1 FROM k UNION ALL SELECT g,2*k,:a->1 FROM k),r AS MATERIALIZED @exact(y)
SELECT json_object('pct',@real(z),'rounded',@real(coalesce((SELECT max(k) FROM k JOIN r USING(g) WHERE s>=0),floor(z*1e6+.5))/1e6)) FROM z
-- part R13.mass
@arr(:a,4) AND @share(:a->0) AND @share(:a->1) AND @share(:a->2) AND @range(:a->3,-1,1) AND (:a->>0)!=.5
THEN
-- Four cells times 2(2q-1), so that nothing is divided before the signs are known.
WITH p AS MATERIALIZED (SELECT :a->>0 q,:a->>1 c,:a->>2 o,:a->>3 k),t0(g,v,u) AS (SELECT 0,c,1 FROM p UNION ALL SELECT 0,k,1 FROM p UNION ALL SELECT 0,k,-c FROM p),y AS MATERIALIZED (SELECT 0 w,q,c,o a FROM p UNION ALL SELECT 1,q,c,coalesce((SELECT s FROM @exact(t0)),0.0) FROM p),
b(w,k,v,u) AS (SELECT w,0,a,2*q FROM y UNION ALL SELECT w,0,q,2*q FROM y UNION ALL SELECT w,0,a,-1 FROM y UNION ALL SELECT w,0,c,1 FROM y UNION ALL SELECT w,0,q,-2 FROM y),
t(g,v,u) AS (SELECT 4*w,v,u FROM b UNION ALL SELECT 4*w+z.v,-b.v,u FROM b,@seq(3) z WHERE z.v>0 UNION ALL SELECT 4*w+1,q,4*q FROM y UNION ALL SELECT 4*w+1,q,-2 FROM y UNION ALL SELECT 4*w+2,c,2 FROM y UNION ALL SELECT 4*w+2,q,2 FROM y UNION ALL SELECT 4*w+2,1,-2 FROM y UNION ALL SELECT 4*w+3,a,4*q FROM y UNION ALL SELECT 4*w+3,a,-2 FROM y
 UNION ALL SELECT 8,q,2 FROM p UNION ALL SELECT 8,1,-1 FROM p UNION ALL SELECT 9,c,1 FROM p UNION ALL SELECT 9,q,1 FROM p UNION ALL SELECT 9,1,-1 FROM p),x AS MATERIALIZED @exact(t),
m AS MATERIALIZED (SELECT v i,v/4 w,v%4 k,100000*(@at(x,v)/(2*@at(x,8))) m FROM @seq(7))
SELECT CASE WHEN (SELECT min(m) FROM m)<0 THEN 'reject' ELSE json_object('p2',@real(@at(x,9)/@at(x,8)),'tables',json_array((SELECT json_group_array(@real(m) ORDER BY k) FROM m WHERE w=0),(SELECT json_group_array(@real(m) ORDER BY k) FROM m WHERE w=1)),'shifted',@real((SELECT sum(abs(f.m-h.m))/2 FROM m f JOIN m h ON f.k=h.k AND f.w=0 AND h.w=1))) END
-- part R13.marks
@arr(:a,1) AND @all(:a->0,@every(j,@bit(e)))
THEN
WITH r AS MATERIALIZED (SELECT i,(SELECT @int(coalesce(sum(v),0)) FROM @vals(j)) n FROM @each(:a->0)) SELECT json_object('rows',json_group_array(n ORDER BY i),'total',coalesce(sum(n),0)) FROM r
-- part R13.change
@arr(:a,1) AND @small(:a->0)
THEN
-- exp(b)-1 without a difference
SELECT @real(200*exp((:a->>0)/2.0)*sinh((:a->>0)/2.0))
-- part R22.compare
@arr(:a,2) AND @all(:a,@every(j,@arr(e,2) AND @name(e->0) AND @name(e->1) AND (e->>0) IN ('+','-','ns','?') AND (e->>1) IN ('+','-','ns','?'))) AND @same(:a->0,:a->1)
THEN
WITH r AS MATERIALIZED (SELECT x.j t,y.j s FROM @each(:a->0) x JOIN @each(:a->1) y ON x.i=y.i),z AS (SELECT m.v m,CASE WHEN m.v>1 THEN t->>(1-p.v) ELSE t->>p.v END a,s->>p.v b FROM r,@seq(3) m,@seq(1) p),f AS (SELECT m,CASE WHEN m%2=1 AND a='+' THEN '-' WHEN m%2=1 AND a='-' THEN '+' ELSE a END a,b FROM z WHERE b!='?')
SELECT json_group_array(json_array((SELECT count(*) FROM f WHERE m=v AND a=b),(SELECT count(*) FROM f WHERE m=v AND a!=b AND a!='?'),(SELECT count(*) FROM f WHERE m=v AND a='?')) ORDER BY v) FROM @seq(3)
-- part R03.weights
@arr(:a,4) AND @size(:a->0,1,6) AND @all(:a->0,@share(j)) AND @all(:a->1,@share(j)) AND @upto(:a->2,3) AND @size(:a->3,1,10) AND @all(:a->3,@share(j)) AND json_array_length(:a->1)+(:a->>2)>0
THEN
-- Number m names one way to fill the gaps, digit by digit in base l.
WITH p AS MATERIALIZED (SELECT json_array_length(:a->0) l,@int(json_array_length(:a->1)+(:a->>2)) n,json_array_length(:a->3) k),c AS MATERIALIZED @seq(pow(json_array_length(:a->0),:a->>2)-1),
f AS MATERIALIZED (SELECT c.v m,x.v v FROM c,@vals(:a->1) x UNION ALL SELECT c.v,x.v FROM p,c,@seq((:a->>2)-1) d JOIN @vals(:a->0) x ON x.i=c.v/@int(pow(l,d.v))%l),b AS @vals(:a->3),t1(g,v,u) AS (SELECT m,v,1 FROM f UNION ALL SELECT -1,v,1 FROM b),t2(g,v,u) AS (SELECT m,v,k FROM f,p UNION ALL SELECT c.v,b.v,-n FROM c,b,p),
x AS MATERIALIZED @exact(t1),y AS MATERIALIZED @exact(t2),z AS MATERIALIZED (SELECT v,@at(x,v)/n m,sign(@at(y,v)) s FROM c,p)
SELECT json_object('range',json_array(@real(min(m)),@real(max(m))),'counts',json_array(count(*) FILTER(WHERE s<0),count(*) FILTER(WHERE s=0),count(*) FILTER(WHERE s>0)),'other',@real(@at(x,-1)/(SELECT k FROM p))) FROM z
-- part R03.variance
@arr(:a,1) AND @size(:a->0,2,50) AND @all(:a->0,@upto(j,1000))
THEN
WITH r AS (SELECT count(*) n,1.0*(count(*)*sum(v*v)-sum(v)*sum(v)) s FROM @vals(:a->0)),v AS (SELECT s/(n*n) a,s/(n*(n-1)) b FROM r) SELECT json_object('variances',json_array(@real(a),@real(b)),'sd',json_array(@real(floor(sqrt(a)*1000+.5)/1000),@real(floor(sqrt(b)*1000+.5)/1000))) FROM v
-- rule 1/extra.bridges
-- part R23.compare
@arr(:a,2) AND @all(:a->0,@null(j) OR (@arr(j,2) AND @every(j,@name(e) AND (e->>'$') IN ('higher','lower')))) AND @all(:a->1,@name(j) AND (j->>'$') IN ('higher','lower','unclear')) AND @same(:a->0,:a->1)
THEN
SELECT json_group_array(@tri(CASE WHEN (x.j->>0)=(x.j->>1) THEN 'higher' WHEN (x.j->>0)!=(x.j->>1) THEN 'lower' END=y.v) ORDER BY x.i) FROM @each(:a->0) x JOIN @vals(:a->1) y ON x.i=y.i
-- part R23.tally
@arr(:a,2) AND @all(:a->0,@every(j,@arr(e,2) AND @name(e->0) AND @name(e->1) AND (e->>0)!=(e->>1)) AND NOT EXISTS(SELECT 1 FROM @sub(j) GROUP BY e->>0,e->>1 HAVING count(*)>1)) AND @name(:a->1)
THEN
WITH e AS MATERIALIZED (SELECT y.value->>0 a,y.value->>1 b,:a->>1 who FROM json_each(:a->0) x,json_each(x.value) y) SELECT json_array(count(*) FILTER(WHERE b=who),count(*) FILTER(WHERE a=who),count(DISTINCT a) FILTER(WHERE b=who),count(DISTINCT b) FILTER(WHERE a=who)) FROM e
-- part R24.friend
@arr(:a,1) AND (@null(:a->0) OR @count(:a->0,1,6))
THEN
SELECT @tri((:a->>0)>3)
-- part R24.contrast
@arr(:a,4) AND @number(:a->0) AND @number(:a->1) AND @range(:a->2,0,1e6) AND @range(:a->3,0,1e6)
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>0,1),(0,:a->>1,-1),(1,:a->>2,1),(1,:a->>3,-1),(2,:a->>2,1),(2,:a->>3,1)),x AS MATERIALIZED @exact(t),p AS MATERIALIZED (SELECT @at(x,0) d,abs(@at(x,1)) lo,@at(x,2) hi)
SELECT json_object('egoMinusAlter',@real(d),'se',json_array(@real(lo),@real(hi)),'absRatio',json_array(@div(abs(d),hi),@div(abs(d),lo))) FROM p
-- part R25.turnover
@arr(:a,4) AND @count(:a->0,1,1000000) AND @whole(:a->1) AND @whole(:a->2) AND @whole(:a->3) AND (:a->>3)<=(:a->>2) AND (:a->>2)<=(:a->>1) AND (:a->>1)<=(:a->>0)
THEN
SELECT json_object('sameNames',same-other,'differentSize',seen-same,'changed',seen-same+other,'sameSizePct',@div(100*other,same),'completePct',@div(100*(seen-same+other),seen),'missing',n-seen,'allPctIfMissingBinary',json_array(@div(100*(seen-same+other),n),@div(100*(n-same+other),n)))
FROM (SELECT @int(:a->>0) n,@int(:a->>1) seen,@int(:a->>2) same,@int(:a->>3) other)
-- part R25.lists
@arr(:a,2) AND @upto(:a->0,12) AND @upto(:a->1,12) AND (:a->>0)<=(:a->>1)
THEN
WITH RECURSIVE c(w,n,r,v) AS (SELECT 0,@int(:a->>0),0,1 UNION ALL SELECT 1,@int(:a->>1)-@int(:a->>0),0,1 UNION ALL SELECT w,n,r+1,v*(n-r)/(r+1) FROM c WHERE r<n) SELECT json_group_array(x.v*coalesce((SELECT y.v FROM c y WHERE y.w=1 AND y.r=x.n-x.r),0) ORDER BY x.r) FROM c x WHERE x.w=0
-- part R26.capped
@arr(:a,2) AND @size(:a->0,2,20) AND @all(:a->0,@whole(j)) AND @range(:a->1,0,100)
THEN
SELECT json_object('people',n,'nominations',s,'unweightedPct',@real(100.0*top/nullif(n,0)),'weightedMinusUnweightedPp',@real((:a->>1)-100.0*top/nullif(n,0))) FROM (SELECT @int(sum(v)) n,@int(sum(i*v)) s,(SELECT v FROM @vals(:a->0) ORDER BY i DESC LIMIT 1) top FROM @vals(:a->0))
-- part R26.changes
@arr(:a,5) AND @people(:a->0,0,7) AND @people(:a->1,0,7) AND @people(:a->2,0,7) AND NOT EXISTS(SELECT 1 FROM (SELECT v FROM @vals(:a->1) UNION ALL SELECT v FROM @vals(:a->2)) WHERE v NOT IN (SELECT v FROM @vals(:a->0))) AND (@null(:a->3) OR @flag(:a->3)) AND (@null(:a->4) OR @flag(:a->4))
THEN
WITH w AS MATERIALIZED (SELECT i,v p FROM @vals(:a->0)),k AS MATERIALIZED (SELECT (SELECT coalesce(sum(1<<w.i),0) FROM @vals(:a->1) JOIN w ON p=v) x,(SELECT coalesce(sum(1<<w.i),0) FROM @vals(:a->2) JOIN w ON p=v) y),s AS MATERIALIZED @seq((1<<json_array_length(:a->0))-1),
m AS MATERIALIZED (SELECT DISTINCT (a.v|b.v)-(a.v&b.v) d FROM k,s a,s b WHERE a.v&x=x AND b.v&y=y AND coalesce((a.v!=x)=(:a->>3),1) AND coalesce((b.v!=y)=(:a->>4),1)) SELECT json_group_array(n ORDER BY n) FROM (SELECT DISTINCT (d&1)+(d>>1&1)+(d>>2&1)+(d>>3&1)+(d>>4&1)+(d>>5&1)+(d>>6&1) n FROM m)
-- rule 1/extra.comparisons
-- part F04.unions
@arr(:a,2) AND @upto(:a->0,1000) AND @upto(:a->1,1000)
THEN
SELECT json_group_array(v ORDER BY v) FROM @seq((:a->>0)+(:a->>1)) WHERE v>=max(:a->>0,:a->>1)
-- part R28.paths
@arr(:a,1) AND @count(:a->0,1,4)
THEN
WITH RECURSIVE s AS MATERIALIZED @seq((:a->>0)-1),t(o) AS (SELECT '' UNION ALL SELECT o||v FROM t JOIN s ON instr(o,v)=0),f AS (SELECT o FROM t WHERE length(o)=(:a->>0)),k AS MATERIALIZED @seq(:a->>0)
SELECT json_group_array(json((SELECT json_group_array(json((SELECT json_group_array(instr(o,s.v)<=k.v ORDER BY s.v) FROM s)) ORDER BY k.v) FROM k)) ORDER BY o) FROM f
-- part R29.concentration
@arr(:a,1) AND @size(:a->0,2,30) AND @all(:a->0,@range(j,0,1e9))
THEN
WITH x AS MATERIALIZED (SELECT i,1.0*v v FROM @vals(:a->0)),s AS (SELECT avg(x.v/max(x.v,y.v)/(x.v/max(x.v,y.v)+y.v/max(x.v,y.v)))-.5 s FROM x JOIN x y ON x.i!=y.i WHERE max(x.v,y.v)>0 GROUP BY x.i) SELECT @real(avg(s*s)) FROM s
-- part R30.losses
@arr(:a,1) AND @size(:a->0,0,50) AND @all(:a->0,@number(j))
THEN
WITH r AS @vals(:a->0),t(g,v,u) AS (SELECT 0,abs(v),1 FROM r UNION ALL SELECT 1,v,v FROM r),x AS MATERIALIZED @exact(t) SELECT json_array(@real(@at(x,0)),@real(@at(x,1)))
-- rule 1/extra.corrections
-- part R31_X03.increment
@arr(:a,3) AND @share(:a->0) AND @share(:a->1) AND @arr(:a->2,4) AND @all(:a->2,json_type(j) IS 'true') AND (:a->>0)<=(:a->>1)
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>1,1),(0,:a->>0,-1)) SELECT @real(coalesce((SELECT s FROM @exact(t)),0.0))
-- part R15.times
@arr(:a,1) AND @size(:a->0,0,10) AND @all(:a->0,@size(j,1,10) AND @every(j,@small(e)))
THEN
WITH t AS (SELECT x.key g,y.value v,1 u FROM json_each(:a->0) x,json_each(x.value) y),x AS MATERIALIZED @exact(t) SELECT json_group_array(@real(exp(@at(x,i))) ORDER BY i) FROM @each(:a->0)
-- part R15.months
@arr(:a,4) AND @small(:a->0) AND @range(:a->1,-1,1) AND @range(:a->2,0,80) AND @size(:a->3,1,6) AND @all(:a->3,@arr(j,2) AND @range(j->0,-.05,.05) AND @count(j->1,1,1000000))
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>0,1),(0,:a->>1,:a->>2)),x AS MATERIALIZED (SELECT coalesce((SELECT s FROM @exact(t)),0.0) s),r AS (SELECT i,1.0*(j->>0)*(:a->>2)*(:a->>2)/(j->>1) v FROM @each(:a->3)) SELECT json_object('ageTerm',json_group_array(@real(v) ORDER BY i),'months',json_group_array(@real(exp(s+v)) ORDER BY i)) FROM r,x
-- part R32.risk
@arr(:a,2) AND @range(:a->0,0,100) AND @share(:a->1) AND (:a->>0)>0 AND (:a->>1)>0
THEN
WITH t(g,v,u) AS (VALUES(0,:a->>0,:a->>1),(1,:a->>0,:a->>1),(1,1,-(:a->>1)),(2,:a->>0,:a->>1),(2,1,-1)),x AS MATERIALIZED @exact(t) SELECT CASE WHEN @at(x,2)>0 THEN 'reject' ELSE json_array(@real(100*@at(x,0)),@real(100*@at(x,1))) END
-- part R32.range
@arr(:a,1) AND @size(:a->0,1,20) AND @all(:a->0,@arr(j,3) AND @every(j,@number(e)) AND (j->>1)<=(j->>2))
THEN
WITH r AS @each(:a->0),t(g,v,u) AS (SELECT 2*i,j->>1,1 FROM r UNION ALL SELECT 2*i,j->>0,-1 FROM r UNION ALL SELECT 2*i+1,j->>2,1 FROM r UNION ALL SELECT 2*i+1,j->>0,-1 FROM r),x AS MATERIALIZED @exact(t) SELECT json_group_array(json_array(@real(@at(x,2*i)),@real(@at(x,2*i+1))) ORDER BY i) FROM r
