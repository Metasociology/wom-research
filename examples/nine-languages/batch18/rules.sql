-- rule 1/F17.membership
WITH RECURSIVE ok AS MATERIALIZED (SELECT @arr(:a,3) AND @range(:a->0,0,1e9) AND @share(:a->1) AND @list(:a->2) AND NOT EXISTS(SELECT 1 FROM json_each(:a,'$[2]') WHERE NOT @range(:a->fullkey,0,1e9)) ok),
p(t,x) AS (SELECT 0,1.0*(:a->>0) FROM ok WHERE ok UNION ALL SELECT t+1,x*(1-(:a->>1))+(:a->2->>t) FROM p WHERE t<json_array_length(:a->2))
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('path',(SELECT json_group_array(@real(x)) FROM (SELECT x FROM p ORDER BY t)),'peak',(SELECT min(t) FROM p WHERE x>=(SELECT max(x) FROM p)-1e-9)) END FROM ok;
-- rule 1/F17.reciprocity
WITH r AS @rows('$[0]'),e AS MATERIALIZED (SELECT i,j->>0 a,j->>1 b,coalesce(j->>2,'') k FROM r),k(k) AS (VALUES('receiver'),('anyone'),('')),
h AS (SELECT k,CASE WHEN EXISTS(SELECT 1 FROM e l WHERE l.i>e.i AND l.b=e.a AND l.a=e.b) THEN 0 WHEN EXISTS(SELECT 1 FROM e l WHERE l.i>e.i AND l.b=e.a) THEN 1 ELSE 2 END o FROM e WHERE a=(:a->>1)),
n AS (SELECT k,json_array(count(o) FILTER(WHERE o=0),count(o) FILTER(WHERE o=1),count(o) FILTER(WHERE o=2)) n FROM k LEFT JOIN h USING(k) GROUP BY k)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @name(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND (@null(j->2) OR @name(j->2) AND (j->>2) IN ('receiver','anyone')))) OR EXISTS(SELECT 1 FROM e WHERE a=b) THEN 'reject'
ELSE json_object('specific',json((SELECT n FROM n WHERE k='receiver')),'generalized',json((SELECT n FROM n WHERE k='anyone')),'unknown',json((SELECT n FROM n WHERE k=''))) END;
-- rule 1/F17.spillover
WITH r AS @rows('$[0]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @range(:a->1,0,1e9) AND @number(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND (@null(j->1) OR @name(j->1)) AND @whole(j->2))) THEN 0 ELSE (SELECT count(*)=count(DISTINCT j->>0) FROM r) END ok),
s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 a,j->>2 n,(:a->>2)!=0 sh FROM r WHERE (SELECT ok FROM ok)),o AS MATERIALIZED (SELECT *,coalesce(sum(n) OVER(PARTITION BY a),0)-n o,max(sh AND a IS NULL AND n>0) OVER() lost FROM s),
v(g,v,u) AS (SELECT i,1.0*(:a->>1),1.0*n FROM o UNION ALL SELECT i,1.0*(:a->>2),1.0*o FROM o),e AS MATERIALIZED (SELECT * FROM @exact(v))
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_group_array(json_array(p,@real(CASE WHEN NOT lost AND (NOT sh OR a IS NOT NULL) THEN coalesce(s,0.0) END))) FROM (SELECT * FROM o LEFT JOIN e ON g=i ORDER BY i)) END FROM ok;
-- rule 1/F20.accumulate
WITH RECURSIVE r AS @rows('$[0]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,5) AND @arr(:a->0,2) AND @share(:a->1) AND @range(:a->2,0,10) AND @name(:a->3) AND @upto(:a->4,50)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @range(j->1,0,1e9) AND (j->>1)>0 AND @range(j->2,0,10))) THEN 0
 ELSE (:a->>3) IN ('proportional','equal') AND (SELECT count(DISTINCT j->>0)=2 FROM r) END ok),
p(i,t,x) AS (SELECT i,0,1.0*(j->>1) FROM r WHERE (SELECT ok FROM ok) UNION ALL SELECT i,t+1,(:a->>1)*x+1.0*(:a->>2)*(:a->'$[0]'->i->>2)*CASE WHEN (:a->>3)='equal' THEN 1 ELSE x END FROM p WHERE t<(:a->>4)),m AS MATERIALIZED (SELECT * FROM p),
e AS (SELECT a.t t,a.x a,b.x b FROM m a JOIN m b ON a.i=0 AND b.i=1 AND a.t=b.t WHERE a.t IN (0,(:a->>4))),z AS (SELECT * FROM e UNION ALL SELECT * FROM e WHERE (:a->>4)=0)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('paths',(SELECT json_group_array(json(p)) FROM (SELECT json_group_array(@real(x)) p FROM (SELECT * FROM m ORDER BY i,t) GROUP BY i ORDER BY i)),'gap',(SELECT json_group_array(@real(a-b)) FROM (SELECT * FROM z ORDER BY t)),'ratio',(SELECT json_group_array(@real(a/nullif(b,0))) FROM (SELECT * FROM z ORDER BY t))) END FROM ok;
-- rule 1/F20.network
-- As written, 10.3 less 10 is .3. In floats it is a little more.
WITH r AS @rows('$[0]'),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @number(:a->1) AND @range(:a->2,0,1e9)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND (@null(j->1) OR @bit(j->1)) AND (@null(j->2) OR @bit(j->2)) AND (@null(j->3) OR @number(j->3) AND (j->>3)<=(:a->>1)) AND @range(j->4,0,1e9))) THEN 0 ELSE (SELECT count(*)=count(DISTINCT j->>0) FROM r) END ok),
s AS MATERIALIZED (SELECT i,j->>0 p,(j->>1)=1 a,(j->>2)=1 b,j->>3 t,1.0*(j->>4) m FROM r WHERE (SELECT ok FROM ok)),v(g,v,u) AS (SELECT i,1.0*t,-1 FROM s WHERE t IS NOT NULL UNION ALL SELECT i,1.0*(:a->>1),1 FROM s WHERE t IS NOT NULL UNION ALL SELECT i,1.0*(:a->>2),-1 FROM s WHERE t IS NOT NULL),
x AS MATERIALIZED (SELECT * FROM @exact(v)),k AS MATERIALIZED (SELECT p,m,a AND b AND CASE WHEN t IS NOT NULL THEN coalesce(s,0)<=0 END k FROM s LEFT JOIN x ON g=i)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('ready',(SELECT json_group_array(p) FROM (SELECT p FROM k WHERE k ORDER BY p)),'unknown',(SELECT json_group_array(p) FROM (SELECT p FROM k WHERE k IS NULL ORDER BY p)),'amounts',(SELECT json_group_array(@real(m)) FROM (SELECT m FROM k WHERE k ORDER BY m))) END FROM ok;
