-- shared: the sets of working ties are many, so the cases go to several processes
-- rule 1/F02.structure
WITH RECURSIVE w AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>'$' p FROM w),u AS (SELECT i,json_array(json(j->0),json(j->1)) j FROM t),h AS (SELECT u.i i,u.j j FROM u JOIN t USING(i) WHERE (t.j->>2)=2),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM w WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @upto(j->2,2) AND (j->>2)>0)) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,u) AND NOT @twice(u) END ok),
e AS MATERIALIZED (SELECT * FROM @links(s,u) WHERE (SELECT ok FROM ok)),st AS MATERIALIZED (SELECT * FROM @links(s,h) WHERE (SELECT ok FROM ok)),
v AS (SELECT x.a a,x.b b,y.b c FROM st x JOIN st y ON y.a=x.a AND x.b<y.b),deg AS MATERIALIZED (SELECT i,(SELECT count(*) FROM st WHERE a=i) d FROM s),
odd AS (SELECT min(x.p,y.p) p,max(x.p,y.p) q FROM st JOIN s x ON x.i=a JOIN s y ON y.i=b WHERE a<b AND (SELECT d FROM deg WHERE i=a)+(SELECT d FROM deg WHERE i=b)>2 AND NOT EXISTS(SELECT 1 FROM e m JOIN e n ON n.b=m.b WHERE m.a=st.a AND n.a=st.b)),
l AS (SELECT 1 k,a,b FROM e UNION ALL SELECT 2,a,b FROM st),walk(k,a,b) AS (SELECT k,i,i FROM s,(SELECT 1 k UNION ALL SELECT 2) WHERE (SELECT ok FROM ok) UNION SELECT walk.k,walk.a,l.b FROM walk JOIN l ON l.k=walk.k AND l.a=walk.b),
g AS MATERIALIZED (SELECT k,h,count(*) n,min(d) d FROM (SELECT k,a,min(b) h FROM walk GROUP BY k,a) JOIN deg ON i=a GROUP BY k,h)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('forbidden',(SELECT count(*) FROM v WHERE NOT EXISTS(SELECT 1 FROM e WHERE e.a=v.b AND e.b=v.c)),'strongForbidden',(SELECT count(*) FROM v WHERE NOT EXISTS(SELECT 1 FROM st WHERE st.a=v.b AND st.b=v.c)),
 'exceptions',(SELECT json_group_array(json_array(p,q)) FROM (SELECT * FROM odd ORDER BY p,q)),'groups',(SELECT json_group_array(n) FROM (SELECT n FROM g WHERE k=1 ORDER BY n)),'strongGroups',(SELECT json_group_array(n) FROM (SELECT n FROM g WHERE k=2 ORDER BY n)),
 'cliques',@bool(NOT EXISTS(SELECT 1 FROM g WHERE k=2 AND d!=n-1))) END FROM ok;
-- rule 1/F02.transmission
WITH RECURSIVE w AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>'$' p FROM w),u AS (SELECT i,json_array(json(j->0),json(j->1)) j FROM t),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,4) AND @list(:a->0) AND @list(:a->1) AND @share(:a->2) AND (@null(:a->3) OR @whole(:a->3))) OR json_array_length(:a->1)>12 OR EXISTS(SELECT 1 FROM w WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @upto(j->2,2) AND (j->>2)>0)) THEN 0
 ELSE (:a->>2)>0 AND (:a->>2)<1 AND (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,u) AND NOT @twice(u) END ok),
c AS MATERIALIZED (SELECT 1.0*(:a->>2) p,json_array_length(:a->1) m,coalesce(:a->>3,99) steps FROM ok WHERE ok),
used AS MATERIALIZED (SELECT p,1<<(row_number() OVER()-1) z FROM (SELECT DISTINCT p FROM (SELECT j->>0 p FROM t UNION SELECT j->>1 FROM t)) WHERE (SELECT ok FROM ok)),
e AS MATERIALIZED (SELECT i,x.z a,y.z b FROM t JOIN used x ON x.p=j->>0 JOIN used y ON y.p=j->>1 UNION ALL SELECT i,y.z,x.z FROM t JOIN used x ON x.p=j->>0 JOIN used y ON y.p=j->>1),
sets(v) AS (SELECT 0 FROM c UNION ALL SELECT v+1 FROM sets,c WHERE v+1<1<<m),
-- People in reach as a mask, wider by one step at a time. new holds the people of the last step.
walk(v,k,seen,new) AS (SELECT v,0,z,z FROM sets,used UNION ALL SELECT v,k+1,seen|new,(SELECT coalesce(sum(b),0) FROM (SELECT DISTINCT b FROM e WHERE walk.v>>e.i&1 AND walk.new&a AND NOT (walk.seen|walk.new)&b)) FROM walk,c WHERE new!=0 AND k<steps),
r AS MATERIALIZED (SELECT v,(SELECT count(*) FROM t WHERE v>>i&1) k,coalesce(n,0)/2.0 r FROM sets LEFT JOIN (SELECT v,sum((SELECT count(*) FROM used WHERE new&z)) n FROM walk WHERE k>0 GROUP BY v) USING(v)),
-- What each tie adds, without subtracting two totals.
l AS MATERIALIZED (SELECT j->>2 s,(SELECT sum(p*(y.r-x.r)*pow(p,x.k)*pow(1-p,m-1-x.k)) FROM r x JOIN r y ON y.v=x.v|(1<<t.i) WHERE NOT x.v>>t.i&1) l FROM t,c)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('pairs',@real((SELECT sum(r*pow(p,k)*pow(1-p,m-k)) FROM r,c)),'weakLoss',@real((SELECT avg(l) FROM l WHERE s=1)),'strongLoss',@real((SELECT avg(l) FROM l WHERE s=2))) END FROM ok;
