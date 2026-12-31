-- rule 1/C12.clustering
WITH RECURSIVE r AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 x FROM r),
ok AS MATERIALIZED (SELECT @arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @whole(:a->2) AND (:a->>2)>=1 AND (SELECT count(*) BETWEEN 1 AND 12 AND count(*)=count(DISTINCT p) FROM s)
 AND NOT EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @bit(j->1))) AND NOT @badties(s,t) AND NOT @twice(t) ok),
e AS MATERIALIZED (SELECT * FROM @links(s,t) WHERE (SELECT ok FROM ok)),
walk(a,b,d) AS (SELECT i,i,0 FROM s WHERE (SELECT ok FROM ok) UNION SELECT walk.a,e.b,d+1 FROM walk JOIN e ON e.a=walk.b WHERE d<11),
near AS MATERIALIZED (SELECT a,b FROM (SELECT a,b,min(d) d FROM walk GROUP BY a,b) WHERE d=(:a->>2)),
-- Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
sets(m) AS (SELECT 0 WHERE (SELECT ok FROM ok) UNION ALL SELECT m+1 FROM sets WHERE m+1<1<<(SELECT count(*) FROM s)),
now AS MATERIALIZED (SELECT sum((x=1)<<i) q,sum(x=1) k FROM s WHERE (SELECT ok FROM ok)),
pick AS MATERIALIZED (SELECT m FROM sets,now WHERE (m&1)+(m>>1&1)+(m>>2&1)+(m>>3&1)+(m>>4&1)+(m>>5&1)+(m>>6&1)+(m>>7&1)+(m>>8&1)+(m>>9&1)+(m>>10&1)+(m>>11&1)=k AND EXISTS(SELECT 1 FROM near)),
c AS MATERIALIZED (SELECT pick.m m,count(*) a,sum(pick.m>>b&1) h FROM pick CROSS JOIN near ON pick.m>>a&1 GROUP BY pick.m),
o AS (SELECT c.h h,c.a a FROM c JOIN now ON q=c.m),e2 AS (SELECT avg(1.0*c.h/c.a) e,1.0*sum(c.h*o.a>=o.h*c.a)/count(*) z,1.0*o.h/o.a q FROM c,o)
SELECT CASE WHEN NOT ok THEN 'reject' WHEN NOT EXISTS(SELECT 1 FROM o) THEN json_object('observed',NULL,'expected',NULL,'excess',NULL,'asClustered',NULL)
ELSE (SELECT json_object('observed',@real(q),'expected',@real(e),'excess',@real(q/nullif(e,0)-1),'asClustered',@real(z)) FROM e2) END FROM ok;
-- rule 1/C12.direction
WITH r AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>0 p,(j->>1)=1 x0,(j->>2)=1 x1,(j->>3)=1 x2 FROM r),
e AS MATERIALIZED (SELECT a.i a,b.i b FROM t JOIN s a ON a.p=j->>0 JOIN s b ON b.p=j->>1),
one AS MATERIALIZED (SELECT a,b,EXISTS(SELECT 1 FROM e y WHERE y.a=e.b AND y.b=e.a) m FROM e),
pair(role,ego,other) AS (SELECT CASE WHEN m THEN 'mutual' ELSE 'named' END,a,b FROM one UNION ALL SELECT 'namedBy',b,a FROM one WHERE NOT m),
q AS (SELECT role,l,2*g.x2+CASE l WHEN 'same' THEN f.x2 ELSE f.x1 END k FROM pair JOIN s g ON g.i=ego JOIN s f ON f.i=other JOIN (SELECT 'same' l UNION ALL SELECT 'prior') WHERE g.x1 AND CASE l WHEN 'same' THEN f.x1 ELSE f.x0 END),
-- Cells are both quit, ego only, alter only, neither.
z AS (SELECT o,role,l,count(q.k) FILTER(WHERE q.k=0) c0,count(q.k) FILTER(WHERE q.k=1) c1,count(q.k) FILTER(WHERE q.k=2) c2,count(q.k) FILTER(WHERE q.k=3) c3
 FROM (SELECT 1 o,'named' role UNION ALL SELECT 2,'namedBy' UNION ALL SELECT 3,'mutual') JOIN (SELECT 'same' l UNION ALL SELECT 'prior') LEFT JOIN q USING(role,l) GROUP BY role,l),
w AS (SELECT o,role,l,json_object('table',json_array(c0,c1,c2,c3),'difference',@real(1.0*c0/nullif(c0+c2,0)-1.0*c1/nullif(c1+c3,0))) v FROM z)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3))) OR (SELECT count(*)!=count(DISTINCT p) FROM s)
 OR @badties(s,t) OR EXISTS(SELECT 1 FROM t GROUP BY j->>0,j->>1 HAVING count(*)>1) THEN 'reject'
ELSE (SELECT json_group_object(role,json(v)) FROM (SELECT role,json_object('same',json(max(v) FILTER(WHERE l='same')),'prior',json(max(v) FILTER(WHERE l='prior'))) v FROM w GROUP BY o ORDER BY o)) END;
-- rule 1/C12.collective
WITH RECURSIVE r AS @rows('$[0]'),t1 AS @rows('$[1]'),t2 AS @rows('$[2]'),s AS MATERIALIZED (SELECT i,j->>0 p,(j->>1)=1 x1,(j->>2)=1 x2 FROM r),
ok AS MATERIALIZED (SELECT @arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2) AND (SELECT count(*)>0 AND count(*)=count(DISTINCT p) FROM s) AND NOT EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND @bit(j->2)))
 AND NOT @badties(s,t1) AND NOT @badties(s,t2) AND NOT @twice(t1) AND NOT @twice(t2) ok),
on_ AS MATERIALIZED (SELECT 1 w,i FROM s WHERE x1 AND (SELECT ok FROM ok) UNION ALL SELECT 2,i FROM s WHERE x2 AND (SELECT ok FROM ok)),
e AS MATERIALIZED (SELECT l.* FROM (SELECT 1 w,a,b FROM @links(s,t1) UNION ALL SELECT 2,a,b FROM @links(s,t2)) l JOIN on_ x ON x.w=l.w AND x.i=a JOIN on_ y ON y.w=l.w AND y.i=b),
walk(w,a,b) AS (SELECT w,i,i FROM on_ UNION SELECT walk.w,walk.a,e.b FROM walk JOIN e ON e.w=walk.w AND e.a=walk.b),
g AS MATERIALIZED (SELECT w,h,count(*) n,sum((SELECT x2 FROM s WHERE i=a)) kept FROM (SELECT w,a,min(b) h FROM walk GROUP BY w,a) GROUP BY w,h),
z AS (SELECT w,(SELECT json_group_array(n) FROM (SELECT n FROM g WHERE g.w=x.w ORDER BY n)) z,(SELECT avg(n) FROM g WHERE g.w=x.w) m,(SELECT total(n) FROM g WHERE g.w=x.w)/(SELECT count(*) FROM s) p FROM (SELECT 1 w UNION ALL SELECT 2) x)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('prevalence',(SELECT json_group_array(@real(p)) FROM (SELECT p FROM z ORDER BY w)),'sizes',(SELECT json_group_array(json(z)) FROM (SELECT z FROM z ORDER BY w)),
 'meanSize',(SELECT json_group_array(@real(m)) FROM (SELECT m FROM z ORDER BY w)),'whole',(SELECT count(*) FROM g WHERE w=1 AND kept=0),'partial',(SELECT count(*) FROM g WHERE w=1 AND kept>0 AND kept<n)) END FROM ok;
-- rule 1/C12.position
WITH RECURSIVE r AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 x FROM r),
ok AS MATERIALIZED (SELECT @arr(:a,2) AND @list(:a->0) AND @list(:a->1) AND (SELECT count(*) BETWEEN 2 AND 12 AND count(*)=count(DISTINCT p) FROM s) AND NOT EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @bit(j->1))) AND NOT @badties(s,t) AND NOT @twice(t) ok),
e AS MATERIALIZED (SELECT * FROM @links(s,t) WHERE (SELECT ok FROM ok)),
seen(i) AS (SELECT 0 WHERE (SELECT ok FROM ok) UNION SELECT e.b FROM seen JOIN e ON e.a=seen.i),n AS MATERIALIZED (SELECT count(*) n FROM s),
-- Square A+I again and again. A power of a million separates nearly equal roots. The matrix is one JSON array, 12 cells to a row.
sq(k,m) AS (SELECT 0,(SELECT json_group_array(v) FROM (SELECT (x.i=y.i OR EXISTS(SELECT 1 FROM e WHERE a=x.i AND b=y.i))*1.0 v FROM s x,s y ORDER BY x.i,y.i)) FROM n WHERE (SELECT count(*) FROM seen)=n
 UNION ALL SELECT k+1,(SELECT json_group_array(@real(v/top)) FROM (SELECT v,max(v) OVER() top FROM (SELECT x.key/n i,y.key%n j,sum(x.value*y.value) v FROM json_each(sq.m) x JOIN json_each(sq.m) y ON y.key/n=x.key%n GROUP BY 1,2) ORDER BY i,j)) FROM sq,n WHERE k<20),
v AS MATERIALIZED (SELECT s.i i,x,sq.m->>(s.i*n) v FROM sq,n,s WHERE k=20),z AS (SELECT avg(v/top) FILTER(WHERE x=1) p,avg(v/top) FILTER(WHERE x=0) q,count(*) k FROM (SELECT x,v,max(v) OVER() top FROM v))
SELECT CASE WHEN k=0 THEN 'reject' ELSE json_object('smokers',@real(p),'others',@real(q),'difference',@real(p-q)) END FROM z;
-- rule 1/C12.explanations
WITH q AS (SELECT :a->>0 k,1.0*(:a->>1) e WHERE @arr(:a,2) AND @name(:a->0) AND @range(:a->1,0,0.5))
SELECT coalesce((SELECT json_object('observed',@real(1-e),'assignedTies',@real(CASE k WHEN 'selection' THEN 0.5 ELSE 1-e END),'separateSettings',@real(CASE k WHEN 'shared' THEN 0.5 ELSE 1-e END),'contactEffect',@real(CASE k WHEN 'influence' THEN 1-2*e ELSE 0.0 END)) FROM q WHERE k IN ('selection','shared','influence')),'reject');
