-- rule 1/F15.act
WITH w AS @rows('$[0]'),s AS MATERIALIZED (SELECT i,j->>'$' p FROM w),o AS @rows('$[1]'),l AS @rows('$[2]'),u AS @rows('$[3]'),m AS @rows('$[6]'),f AS @rows('$[5]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,7) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2) AND @list(:a->3) AND @name(:a->4) AND @list(:a->5) AND @list(:a->6)) OR EXISTS(SELECT 1 FROM w WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM f WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND @name(j->2))) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND (:a->>4) IN (SELECT p FROM s) AND NOT @badties(s,o) AND NOT @badties(s,l) AND NOT @badties(s,u) AND NOT @badties(s,m) AND NOT @twice(o) AND NOT @twice(l) AND NOT @twice(u) AND NOT @twice(m) END ok),
e AS MATERIALIZED (SELECT k,x.p a,y.p b FROM (SELECT 'old' k,* FROM @links(s,o) UNION ALL SELECT 'now',* FROM @links(s,l) UNION ALL SELECT 'unseen',* FROM @links(s,u) UNION ALL SELECT 'met',* FROM @links(s,m)) JOIN s x ON x.i=a JOIN s y ON y.i=b WHERE (SELECT ok FROM ok)),
c AS MATERIALIZED (SELECT k,b p FROM e WHERE a=(:a->>4)),old AS MATERIALIZED (SELECT a,b FROM e WHERE k='old'),
bad AS (SELECT 1 FROM e WHERE k IN ('unseen','met') AND (a=(:a->>4) OR (a,b) IN old) UNION ALL SELECT 1 FROM e WHERE k='met' AND a NOT IN (SELECT p FROM c WHERE k='old') UNION ALL SELECT 1 FROM f,ok WHERE ok AND ((j->>2)!=(:a->>4) OR (j->>0)=(j->>1) OR (j->>0) NOT IN (SELECT p FROM c WHERE k='old') OR (j->>1) NOT IN (SELECT p FROM c WHERE k='old'))),
g AS (SELECT x.p a,y.p b FROM c x JOIN c y ON x.k='old' AND y.k='old' AND x.p<y.p WHERE (x.p,y.p) NOT IN old),
h AS MATERIALIZED (SELECT a,b,EXISTS(SELECT 1 FROM e WHERE k='unseen' AND e.a=g.a AND e.b=g.b) u,EXISTS(SELECT 1 FROM e WHERE k='now' AND e.a=g.a AND e.b=g.b) n,EXISTS(SELECT 1 FROM e WHERE k='met' AND e.a=g.a AND e.b=g.b) m,EXISTS(SELECT 1 FROM f WHERE (j->>0) IN (g.a,g.b) AND (j->>1) IN (g.a,g.b)) f FROM g)
SELECT CASE WHEN NOT ok OR EXISTS(SELECT 1 FROM bad) THEN 'reject' ELSE json_object('pairs',(SELECT json_group_array(json_array(a,b,k)) FROM (SELECT a,b,CASE WHEN u THEN 'undetermined' WHEN n AND m THEN 'catalyst' WHEN n THEN 'closed without record' WHEN m THEN 'introduced, no tie yet' WHEN f THEN 'middleman' ELSE 'position only' END k FROM h ORDER BY a,b)),
 'before',(SELECT count(*) FROM h WHERE NOT u),'after',(SELECT count(*) FROM c x JOIN c y ON x.k='now' AND y.k='now' AND x.p<y.p WHERE NOT EXISTS(SELECT 1 FROM e WHERE k='now' AND a=x.p AND b=y.p))) END FROM ok;
-- rule 1/F15.depend
WITH RECURSIVE w AS @rows('$[0]'),s AS MATERIALIZED (SELECT i,j->>'$' p FROM w),t AS @rows('$[1]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @name(:a->2)) OR EXISTS(SELECT 1 FROM w WHERE NOT @name(j)) THEN 0 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND (:a->>2) IN (SELECT p FROM s) AND NOT @badties(s,t) AND NOT @twice(t) END ok),
e AS MATERIALIZED (SELECT * FROM @links(s,t) WHERE (SELECT ok FROM ok)),m AS MATERIALIZED (SELECT i m FROM s WHERE p=(:a->>2)),
walk(a,b,k) AS (SELECT i,i,0 FROM s WHERE (SELECT ok FROM ok) UNION SELECT walk.a,e.b,k+1 FROM walk JOIN e ON e.a=walk.b WHERE k+1<(SELECT count(*) FROM s)),d AS MATERIALIZED (SELECT a,b,min(k) k FROM walk GROUP BY a,b),
-- One row for every shortest path and every beginning of one.
path(a,b,k) AS (SELECT a,a,0 FROM d WHERE a=b UNION ALL SELECT path.a,e.b,path.k+1 FROM path JOIN e ON e.a=path.b JOIN d ON d.a=path.a AND d.b=e.b AND d.k=path.k+1),n AS MATERIALIZED (SELECT a,b,k,count(*) n FROM path GROUP BY a,b),
cut(a,b) AS (SELECT i,i FROM s,m WHERE i!=m UNION SELECT cut.a,e.b FROM cut JOIN e ON e.a=cut.b,m WHERE e.b!=m)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('through',@real((SELECT total(1.0*x.n*y.n/z.n) FROM m JOIN n x ON x.b=m JOIN n y ON y.a=m JOIN n z ON z.a=x.a AND z.b=y.b AND z.k=x.k+y.k WHERE x.a<y.b AND x.a!=m AND y.b!=m)),'lost',(SELECT count(*) FROM d,m WHERE a<b AND a!=m AND b!=m AND NOT EXISTS(SELECT 1 FROM cut WHERE cut.a=d.a AND cut.b=d.b))) END FROM ok;
-- rule 1/F15.sides
WITH r AS @rows('$[0]'),s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 g FROM r),t AS @rows('$[1]'),f AS @rows('$[2]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1))) OR EXISTS(SELECT 1 FROM f WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND @name(j->2))) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,t) AND NOT @twice(t) END ok),
e AS MATERIALIZED (SELECT x.p a,y.p b FROM @links(s,t) JOIN s x ON x.i=a JOIN s y ON y.i=b WHERE (SELECT ok FROM ok)),
n AS (SELECT j->>0 a,j->>1 b,1 f FROM f WHERE (SELECT ok FROM ok) UNION ALL SELECT j->>0,j->>1,0 FROM t WHERE (SELECT ok FROM ok) AND NOT EXISTS(SELECT 1 FROM f WHERE (f.j->>2) IN (t.j->>0,t.j->>1))),
c AS (SELECT min(x.g,y.g) a,max(x.g,y.g) b,sum(f) f,sum(1-f) d FROM n JOIN s x ON x.p=n.a JOIN s y ON y.p=n.b WHERE x.g!=y.g GROUP BY 1,2)
SELECT CASE WHEN NOT ok OR EXISTS(SELECT 1 FROM f WHERE (j->>0)=(j->>1) OR (j->>2,j->>0) NOT IN e OR (j->>2,j->>1) NOT IN e) THEN 'reject' ELSE (SELECT json_group_array(json_array(a,b,f,d)) FROM (SELECT * FROM c ORDER BY a,b)) END FROM ok;
-- rule 1/F15.trust
-- Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
WITH r AS @rows('$[0]'),v AS MATERIALIZED (SELECT j->>1 g,j->>2 c,1.0*(j->>3)-first_value(1.0*(j->>3)) OVER(ORDER BY i) y FROM r),k AS (SELECT avg(y) FILTER(WHERE g=1 AND c=1)-avg(y) FILTER(WHERE g=0 AND c=1) a,avg(y) FILTER(WHERE g=1 AND c=0)-avg(y) FILTER(WHERE g=0 AND c=0) b FROM v)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @number(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject' ELSE (SELECT json_object('cohesive',@real(a),'loose',@real(b),'difference',@real(a-b)) FROM k) END;
