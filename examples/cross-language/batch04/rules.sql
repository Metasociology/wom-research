-- One answer sheet has room for five names. s holds the students, r the ties with a, b and the question q.
-- rule 1/C04.directions
WITH s AS @rows('$[0]'),o AS @rows('$[1]'),t AS @rows('$[2]'),r AS (SELECT i,j->>0 a,j->>1 b,j->>2 n FROM t)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2)) OR EXISTS(SELECT 1 FROM s WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM o WHERE NOT @name(j))
 OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND @upto(j->2,4) AND (j->>2)>=1)) OR EXISTS(SELECT 1 FROM s GROUP BY j HAVING count(*)>1) OR EXISTS(SELECT 1 FROM o GROUP BY j HAVING count(*)>1)
 OR EXISTS(SELECT j->>'$' FROM o UNION SELECT a FROM r UNION SELECT b FROM r EXCEPT SELECT j->>'$' FROM s) OR EXISTS(SELECT 1 FROM r WHERE a=b OR a IN (SELECT j->>'$' FROM o))
 OR EXISTS(SELECT 1 FROM r GROUP BY a,b HAVING count(*)>1) OR EXISTS(SELECT 1 FROM r GROUP BY a HAVING count(*)>5) THEN 'reject'
ELSE (SELECT json_group_array(json(z)) FROM (SELECT json_array(p,@int((SELECT total(n) FROM r WHERE b=p)),CASE WHEN p IN (SELECT j->>'$' FROM o) THEN NULL ELSE @int((SELECT total(n) FROM r WHERE a=p)) END,
 @bool(NOT EXISTS(SELECT 1 FROM o WHERE (j->>'$')!=p))) z FROM (SELECT i,j->>'$' p FROM s) ORDER BY i)) END;
-- rule 1/C04.foretell
WITH f(m,t,p) AS (VALUES('received closeness',2,.025),('given closeness',2,.075),('received consultation',2,.052),('given consultation',2,.141),('own closeness',3,.4),('own consultation',3,.777),('conversations',4,.526),('meetings',4,.966))
SELECT CASE WHEN NOT(@arr(:a,1) AND @name(:a->0)) THEN 'reject' ELSE coalesce((SELECT json_object('table',t,'p',p,'significant',@bool(p<.05),'model',CASE WHEN p<.05 THEN json_array(-.103,.046,.902) END) FROM f WHERE m=(:a->>0)),'reject') END;
-- rule 1/C05.waves
WITH s AS @rows('$[0]'),q AS @rows('$[1]'),t AS @rows('$[2]'),r AS (SELECT q.i q,t.j->>2 a,t.j->>3 b FROM t LEFT JOIN q ON (q.j->>0)=(t.j->>0) AND (q.j->>1)=(t.j->>1)),
g AS (SELECT q,b,count(*) n FROM r GROUP BY q,b)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2)) OR NOT EXISTS(SELECT 1 FROM s) OR EXISTS(SELECT 1 FROM s WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM q WHERE NOT(@arr(j,2) AND @whole(j->0) AND @name(j->1)))
 OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,4) AND @whole(j->0) AND @name(j->1) AND @name(j->2) AND @name(j->3))) OR EXISTS(SELECT 1 FROM s GROUP BY j HAVING count(*)>1) OR EXISTS(SELECT 1 FROM q GROUP BY j->>0,j->>1 HAVING count(*)>1)
 OR EXISTS(SELECT a FROM r UNION SELECT b FROM r EXCEPT SELECT j->>'$' FROM s) OR EXISTS(SELECT 1 FROM r WHERE q IS NULL OR a=b) OR EXISTS(SELECT 1 FROM r GROUP BY q,a,b HAVING count(*)>1) OR EXISTS(SELECT 1 FROM r GROUP BY q,a HAVING count(*)>5) THEN 'reject'
ELSE (SELECT json_group_array(json(z)) FROM (SELECT json_array(k,@int(w),m,@div(m,(SELECT count(*) FROM s)),@div((SELECT count(*) FROM r x JOIN r y ON x.q=y.q AND x.a=y.b AND x.b=y.a WHERE x.q=i),m),
 json((SELECT json_group_array(b) FROM (SELECT b FROM g WHERE q=i AND n=(SELECT max(n) FROM g WHERE q=i) ORDER BY b)))) z FROM (SELECT i,j->>0 w,j->>1 k,(SELECT count(*) FROM r WHERE q=i) m FROM q) ORDER BY k,w)) END;
-- rule 1/C05.alone
WITH s AS @rows('$[0]'),t AS @rows('$[1]'),r AS (SELECT j->>0 a,j->>1 b FROM t),l AS (SELECT i,j->>0 p,j->>1 w FROM s WHERE (j->>0) NOT IN (SELECT a FROM r UNION SELECT b FROM r) ORDER BY i)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM s WHERE NOT(@arr(j,2) AND @name(j->0) AND (@null(j->1) OR @bit(j->1)))) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1)))
 OR EXISTS(SELECT 1 FROM s GROUP BY j->>0 HAVING count(*)>1) OR EXISTS(SELECT a FROM r UNION SELECT b FROM r EXCEPT SELECT j->>0 FROM s) OR EXISTS(SELECT 1 FROM r WHERE a=b) OR EXISTS(SELECT 1 FROM r GROUP BY a,b HAVING count(*)>1) OR EXISTS(SELECT 1 FROM r GROUP BY a HAVING count(*)>5) THEN 'reject'
ELSE json_object('noProblem',(SELECT json_group_array(p) FROM l WHERE w=0),'withProblem',(SELECT json_group_array(p) FROM l WHERE w=1),'unknown',(SELECT json_group_array(p) FROM l WHERE w IS NULL)) END;
