-- rule 1/C01.curve
WITH r AS @rows('$[2]'),v AS (SELECT j->>0 p,j->>1 y,j->>2 x FROM r),k AS (SELECT (:a->>0) b,(:a->>1) c,-(:a->>0)/nullif(2.0*(:a->>1),0) t),
s AS (SELECT count(*) n,min(x) lo,max(x) hi,count(*) FILTER(WHERE x>t) m,count(DISTINCT p) FILTER(WHERE x>t) q FROM v,k)
SELECT CASE WHEN NOT(@arr(:a,3) AND @number(:a->0) AND @number(:a->1) AND @list(:a->2)) OR n=0 OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @whole(j->1) AND @share(j->2)))
 OR EXISTS(SELECT 1 FROM v GROUP BY p,y HAVING count(*)>1) THEN 'reject'
ELSE json_object('turn',@real(t),'inside',@bool(lo<t AND t<hi),'beyond',json_array(q,m),'slopes',json_array(@real(b+2.0*c*lo),@real(b+2.0*c*hi))) END FROM k,s;
-- rule 1/C01.stages
WITH k(id,a,b,c,d) AS (VALUES('2007-2011',2.58,1.96,-1.64,1.11),('2012-2017',2.15,1.22,-2.54,1.38))
SELECT CASE WHEN NOT(@arr(:a,1) AND @name(:a->0)) THEN 'reject' ELSE coalesce((SELECT json_object('linear',json_array(a,b),'squared',json_array(c,d),'turn',@real(-a/(2*c))) FROM k WHERE id=(:a->>0)),'reject') END;
-- rule 1/C02.record
WITH t AS @rows('$[1]'),h AS @rows('$[2]'),
hit AS (SELECT t.j->>1 k FROM t WHERE (t.j->>0)!=(:a->>0) AND EXISTS(SELECT 1 FROM h WHERE (h.j->>0)=(t.j->>0) AND (h.j->>1)=(t.j->>1) AND (h.j->>2)<(:a->>3)))
SELECT CASE WHEN NOT(@arr(:a,4) AND @name(:a->0) AND @list(:a->1) AND @list(:a->2) AND @number(:a->3))
 OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1) AND (j->>1) IN ('actor','writer','director')))
 OR EXISTS(SELECT 1 FROM h WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND (j->>1) IN ('actor','writer','director') AND @number(j->2)))
 OR EXISTS(SELECT 1 FROM t GROUP BY j->>0,j->>1 HAVING count(*)>1) OR NOT EXISTS(SELECT 1 FROM t WHERE (j->>0)=(:a->>0) AND (j->>1)='actor') THEN 'reject'
ELSE (SELECT json_object('actors',count(*) FILTER(WHERE k='actor'),'writers',count(*) FILTER(WHERE k='writer'),'director',@bool(count(*) FILTER(WHERE k='director')>0)) FROM hit) END;
-- rule 1/C02.mediated
WITH r AS @rows('$[0]'),v AS (SELECT j->>2 s,1-(j->>1) g,j->>3 y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE @compare(v) END;
-- rule 1/C02.within
WITH r AS @rows('$[0]'),v AS (SELECT j->>0 s,1-(j->>1) g,j->>2 y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND @bit(j->2))) THEN 'reject' ELSE @compare(v) END;
-- rule 1/C02.chances
WITH q AS (SELECT :a->>0 p,:a->>1 a,:a->>2 b,@arr(:a,3) AND @range(:a->0,1e-9,1-1e-9) AND @range(:a->1,-20,20) AND @range(:a->2,-20,20) ok),
v AS (SELECT p,1/(1+(1.0-p)/p*exp(-a)) u,1/(1+(1.0-p)/p*exp(-b)) v,1/(1+(1.0-p)/p*exp(-(a+b))) w FROM q WHERE ok)
SELECT coalesce((SELECT json_object('own',@real(u),'team',@real(v),'both',@real(w),'excess',@real(w-u-v+p)) FROM v),'reject');
