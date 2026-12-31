-- rule 1/C15.network
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 role,j->>1 k,j->>2 w,j->>3 n FROM t),z AS (SELECT role,w,coalesce(n,-1)>=CASE k WHEN 'tie' THEN 24 ELSE 12 END s,coalesce(n,366)>=CASE k WHEN 'tie' THEN 24 ELSE 12 END m FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,4) AND @name(j->0) AND @name(j->1) AND (j->>1) IN ('tie','club') AND @name(j->2) AND (@null(j->3) OR @range(j->3,0,366)))) OR EXISTS(SELECT 1 FROM r GROUP BY role,w HAVING count(*)>1) THEN 'reject'
ELSE (SELECT json_object('size',json_array(count(*) FILTER(WHERE s),count(*) FILTER(WHERE m)),'diversity',json_array(count(DISTINCT CASE WHEN s THEN role END),count(DISTINCT CASE WHEN m THEN role END))) FROM z) END;
-- rule 1/C15.added
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 p,j->>1 d0,j->>2 d1,j->>3 s0,j->>4 s1,1.0*(j->>5) a,1.0*(j->>6) b FROM t),
k AS (SELECT a,b,CASE WHEN d1>d0 THEN 1 WHEN d1<d0 OR s1<s0 THEN 4 WHEN s1>s0 THEN 2 ELSE 3 END k FROM r),
m AS (SELECT k,sum(y)/count(*)*2 m FROM (SELECT k,b y FROM k UNION ALL SELECT k,-a FROM k) GROUP BY k)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,7) AND @name(j->0) AND @whole(j->1) AND @whole(j->2) AND @whole(j->3) AND @whole(j->4) AND @number(j->5) AND @number(j->6)))
 OR EXISTS(SELECT 1 FROM r WHERE d0>s0 OR d1>s1) OR (SELECT count(*)!=count(DISTINCT p) FROM r) THEN 'reject'
ELSE json_object('newRole',@real((SELECT m FROM m WHERE k=1)-(SELECT m FROM m WHERE k=3)),'sameRoles',@real((SELECT m FROM m WHERE k=2)-(SELECT m FROM m WHERE k=3)),'other',(SELECT count(*) FROM k WHERE k=4)) END;
-- rule 1/C15.trajectory
WITH q AS (SELECT 1.0*(:a->>0) d,509+61.0*(:a->>1) b WHERE @arr(:a,2) AND @range(:a->0,0,8) AND @range(:a->1,0,6))
SELECT coalesce((SELECT json_object('turn',@real(b/152),'againstNone',@real(d*(b-76*d)/1000),'yearly',@real((61*d-491)/1000)) FROM q),'reject');
-- rule 1/C16.items
-- Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
WITH t AS @rows('$[0]'),v AS MATERIALIZED (SELECT i,1.0*(j->>0) a,1.0*(j->>1) b FROM t),d AS MATERIALIZED (SELECT v.i i,v.a-f.a a,v.b-f.b b,(v.a-f.a)+(v.b-f.b) c FROM v JOIN v f ON f.i=0),
u AS MATERIALIZED (SELECT a/(SELECT max(abs(a)) FROM d) a,b/(SELECT max(abs(b)) FROM d) b,c/(SELECT max(abs(c)) FROM d) c FROM d),w AS MATERIALIZED (SELECT a-avg(a) OVER() a,b-avg(b) OVER() b,c-avg(c) OVER() c FROM u),
parts AS (SELECT v.i g,a v,1 u FROM v UNION ALL SELECT i,b,1 FROM v UNION ALL SELECT v.i,f.a,-1 FROM v JOIN v f ON f.i=0 UNION ALL SELECT v.i,f.b,-1 FROM v JOIN v f ON f.i=0)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,2) AND @number(j->0) AND @number(j->1))) THEN 'reject'
ELSE (SELECT json_object('included',@real(CASE WHEN EXISTS(SELECT 1 FROM @exact(parts) WHERE s!=0) THEN sum(a*c)/(sqrt(sum(a*a))*sqrt(sum(c*c))) END),'excluded',@real(sum(a*b)/(sqrt(sum(a*a))*sqrt(sum(b*b))))) FROM w) END;
-- rule 1/C16.apart
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 p,j->>1 g,1.0*(j->>2) a0,1.0*(j->>3) a1,1.0*(j->>4) b0,1.0*(j->>5) b1,1.0*(j->>6) c0,1.0*(j->>7) c1 FROM t),
s AS (SELECT g,a1 a,b1 b,c1 c,1 n,a1<a0 AND b1<b0 z FROM r UNION ALL SELECT g,-a0,-b0,-c0,0,0 FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,8) AND @name(j->0) AND @name(j->1) AND @number(j->2) AND @number(j->3) AND @number(j->4) AND @number(j->5) AND @number(j->6) AND @number(j->7))) OR (SELECT count(*)!=count(DISTINCT p) FROM r) THEN 'reject'
ELSE (SELECT json_group_array(json(o)) FROM (SELECT json_array(g,@div(sum(a),sum(n)),@div(sum(b),sum(n)),@div(sum(c),sum(n)),@div(sum(z),sum(n))) o FROM s GROUP BY g ORDER BY g)) END;
-- rule 1/C16.fixed
WITH t AS @rows('$[0]'),r AS MATERIALIZED (SELECT i,j->>0 p,1.0*(j->>1) x,1.0*(j->>2) y FROM t),k AS (SELECT 'within' k,p g,i,x,y FROM r UNION ALL SELECT 'pooled','',i,x,y FROM r),
d AS MATERIALIZED (SELECT k,g,x-first_value(x) OVER(PARTITION BY k,g ORDER BY i) x,y-first_value(y) OVER(PARTITION BY k,g ORDER BY i) y FROM k),m AS MATERIALIZED (SELECT k,max(abs(x)) p,max(abs(y)) q FROM d GROUP BY k),
u AS (SELECT k,p,q,x/p-avg(x/p) OVER(PARTITION BY k,g) x,coalesce(y/q,0) y FROM d JOIN m USING(k) WHERE p>0),s AS (SELECT k,sum(x*y)/sum(x*x)*(q/p) s FROM u GROUP BY k)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @name(j->0) AND @number(j->1) AND @number(j->2))) THEN 'reject'
ELSE json_object('within',@real((SELECT s FROM s WHERE k='within')),'pooled',@real((SELECT s FROM s WHERE k='pooled')),'repeated',(SELECT count(*) FROM (SELECT 1 FROM r GROUP BY p HAVING count(*)>1))) END;
-- rule 1/C16.periods
WITH t(g,a,b,c,d,e,f,h,k) AS (VALUES('45-64',42,46,-88,68,4092,396,7054,1000),('65-74',107,60,-37,61,6332,503,6074,882),('75+',37,70,-2,67,8651,480,7774,692))
SELECT coalesce((SELECT json_object('socializing',json_array(json_array(@real(a/1e4),@real(b/1e4)),json_array(@real(c/1e4),@real(d/1e4))),'loneliness',json_array(json_array(@real(e/1e4),@real(f/1e4)),json_array(@real(h/1e4),@real(k/1e4))),'change',@real((h-e)/1e4)) FROM t WHERE @arr(:a,1) AND @name(:a->0) AND g=(:a->>0)),'reject');
