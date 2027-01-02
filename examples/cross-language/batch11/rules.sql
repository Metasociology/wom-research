-- rule 1/C23.control
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 p,j->>1 t,(j->>2)*(j->>3) e,j->>4 y FROM t),a AS (SELECT t s,1-e g,y FROM r),b AS (SELECT e s,1-t g,y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,5) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3) AND @range(j->4,0,1e9))) OR (SELECT count(*)!=count(DISTINCT p) FROM r) THEN 'reject'
ELSE json_object('efficacy',json(@compare(a)),'ties',json(@compare(b))) END;
-- rule 1/C23.tasks
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 p,j->>1 t,j->>2 x FROM t)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND (@null(j->2) OR @bit(j->2)))) OR EXISTS(SELECT 1 FROM r GROUP BY p,t HAVING count(*)>1) THEN 'reject'
ELSE (SELECT json_group_array(json(o)) FROM (SELECT json_array(t,@real(avg(x)),count(x)) o FROM r GROUP BY t ORDER BY t)) END;
-- rule 1/C23.places
WITH e AS @rows('$[0]'),t AS @rows('$[1]'),r AS (SELECT i,j->>0 p,j->>1 n FROM t)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,2) AND @name(j->0) AND @whole(j->1) AND (j->>1)>0)) OR (SELECT count(*)!=count(DISTINCT p) FROM r)
 OR EXISTS(SELECT 1 FROM e WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1))) OR EXISTS(SELECT 1 FROM e WHERE (j->>0) NOT IN (SELECT p FROM r) OR (j->>1) NOT IN (SELECT p FROM r)) THEN 'reject'
ELSE (SELECT json_group_array(json(o)) FROM (SELECT json_array(p,@div((SELECT count(*) FROM e WHERE (j->>1)=p),n),@div((SELECT count(*) FROM e WHERE (j->>0)=p),n)) o FROM r ORDER BY i)) END;
-- rule 1/C23.feedback
WITH RECURSIVE q AS MATERIALIZED (SELECT 1.0*(:a->>0) d,1.0*(:a->>1) c,1.0*(:a->>2) t,1.0*(:a->>3) f,1.0*(:a->>4) b,:a->>5 n
 WHERE @arr(:a,6) AND NOT EXISTS(SELECT 1 FROM json_each(:a) WHERE key<5 AND NOT @range(:a->fullkey,-10,10)) AND @upto(:a->5,50) AND (:a->>5)>0),
-- Two paths that cancel must leave nothing, since later periods multiply what is left.
p(g,v,u) AS (SELECT 1,c,1.0 FROM q UNION ALL SELECT 1,t,f FROM q UNION ALL SELECT 2,t,f FROM q),z AS MATERIALIZED (SELECT * FROM @exact(p)),
s AS MATERIALIZED (SELECT q.*,(SELECT s FROM z WHERE g=1) w,(SELECT s FROM z WHERE g=2) h FROM q),
k(k,e,y,g) AS (SELECT 1,t*d,w*d,1.0 FROM s UNION ALL SELECT k+1,t*d+b*y,w*d*(1+f*b*g),1+f*b*g FROM k,s WHERE k<n)
SELECT coalesce((SELECT json_object('efficacy',(SELECT json_group_array(@real(e)) FROM (SELECT e FROM k ORDER BY k)),'violence',(SELECT json_group_array(@real(y)) FROM (SELECT y FROM k ORDER BY k)),'mediated',@real(CASE WHEN w*d!=0 THEN h/w END)) FROM s),'reject');
