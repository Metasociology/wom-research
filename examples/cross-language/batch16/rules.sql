-- rule 1/F11.access
WITH r AS @rows('$[0]'),q AS (SELECT max(1.0*(j->>1)) h,count(*) n,min(1.0*(j->>1)) l,count(DISTINCT j->>0) d,max(1.0*(j->>1)) FILTER(WHERE (j->>0)=(:a->>1)) u FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND (@null(:a->1) OR @name(:a->1))) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @range(j->1,0,1e9))) THEN 'reject'
ELSE (SELECT CASE WHEN n!=d OR NOT @null(:a->1) AND u IS NULL THEN 'reject' ELSE json_object('highest',@real(h),'count',n,'range',@real(h-l),'used',@real(u)) END FROM q) END;
-- rule 1/F11.routes
-- Figure 1, printed page 473: from, to, sign.
WITH RECURSIVE arrow(x,y,s) AS (VALUES('origin','network',1),('education','network',1),('extensity','network',1),('network','tie',-1),('network','contact',1),('education','contact',1),('tie','contact',-1),('education','attained',1),('network','attained',1),('contact','attained',1)),
known AS (SELECT x FROM arrow UNION SELECT y FROM arrow),q AS MATERIALIZED (SELECT :a->>0 a,:a->>1 b WHERE @arr(:a,2) AND @name(:a->0) AND @name(:a->1) AND (:a->>0) IN known AND (:a->>1) IN known AND (:a->>0)!=(:a->>1)),
walk(p,x,s) AS (SELECT a,a,1 FROM q UNION ALL SELECT p||'>'||y,y,walk.s*arrow.s FROM walk JOIN arrow USING(x),q WHERE walk.x!=b)
SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM q) THEN 'reject' ELSE (SELECT json_group_array(json_array(p,s)) FROM (SELECT p,s FROM walk,q WHERE x=b ORDER BY p)) END;
-- rule 1/F11.propositions
-- Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
WITH r AS @rows('$[0]'),v AS MATERIALIZED (SELECT j->>1 o,j->>2 w,j->>3 c,(j->>4)-first_value(j->>4) OVER(ORDER BY i)+0.0 y FROM r),t AS (SELECT o s,1-c g,y FROM v WHERE c IS NOT NULL),u AS (SELECT o s,1-w g,c y FROM v WHERE c IS NOT NULL)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND @bit(j->1) AND (@null(j->2) AND @null(j->3) OR @bit(j->2) AND @bit(j->3)) AND @range(j->4,0,1e9))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_object('resources',json(@compare(t)),'tie',json(@compare(u)),'position',@real((SELECT avg(c) FILTER(WHERE o=1)-avg(c) FILTER(WHERE o=0) FROM v)),'informal',@real((SELECT avg(y) FILTER(WHERE c IS NOT NULL)-avg(y) FILTER(WHERE c IS NULL) FROM v))) END;
-- rule 1/F12.process
SELECT CASE WHEN NOT(@arr(:a,4) AND @bit(:a->0) AND @bit(:a->1) AND @bit(:a->2) AND (@null(:a->3) OR @bit(:a->3))) OR (:a->>1)>(:a->>0) OR (:a->>2)>(:a->>1) OR coalesce(:a->>3,0)>(:a->>2) THEN 'reject'
ELSE json_object('capital',@bool((:a->>2)=1),'processed',cast((:a->>1)+(:a->>2) AS INTEGER),'returned',@tri((:a->>3)=1)) END;
