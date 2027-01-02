-- rule 1/C11.gap
WITH q AS (SELECT 1.0*(:a->>0) c,1.0*(:a->>1) t,1.0*(:a->>2) e,1.0*(:a->>3) m,1.0*(:a->>4) lo,1.0*(:a->>5) hi WHERE @arr(:a,6) AND NOT EXISTS(SELECT 1 FROM json_each(:a) WHERE NOT @range(:a->fullkey,-50,50))),
z AS (SELECT e+m*lo g1,e+m*hi g2,c+t*lo z1,c+t*hi z2 FROM q WHERE lo<hi)
SELECT coalesce((SELECT json_object('logOdds',json_array(@real(g1),@real(g2)),'probability',json_array(@real(1/(1+exp(-(z1+g1)))-1/(1+exp(-z1))),@real(1/(1+exp(-(z2+g2)))-1/(1+exp(-z2))))) FROM z),'reject');
-- rule 1/C11.pooled
WITH t AS @rows('$[0]'),r AS (SELECT i,j->>0 p,j->>1 q,1.0*(j->>2) y FROM t)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND (@null(j->2) OR @number(j->2)))) OR (SELECT count(*)!=count(DISTINCT p) FROM r) THEN 'reject'
ELSE (SELECT json_group_array(json(z)) FROM (SELECT json_array(p,@real((SELECT avg(y) FROM r o WHERE o.q=r.q)),@real((SELECT avg(y) FROM r o WHERE o.q=r.q AND o.p!=r.p))) z FROM r ORDER BY i)) END;
