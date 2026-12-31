-- rule 1/C10.association
WITH c(f,m,e,s) AS (VALUES('bonding','alone',-127,32),('bonding','together',-151,35),('bonding','own ties',-101,36),('bonding','race',-196,39),
 ('bridging','alone',21,41),('bridging','together',-53,39),('bridging','own ties',-43,39),('bridging','race',-70,43)),
v AS (SELECT e/1e3 b,(100*e-196*s)/1e5 l,(100*e+196*s)/1e5 h FROM c WHERE @arr(:a,2) AND @name(:a->0) AND @name(:a->1) AND f=(:a->>0) AND m=(:a->>1))
SELECT coalesce((SELECT json_object('logOdds',@real(b),'interval',json_array(@real(l),@real(h)),'oddsRatio',@real(exp(b)),'oddsInterval',json_array(@real(exp(l)),@real(exp(h))),'differs',@bool(l>0 OR h<0)) FROM v),'reject');
-- rule 1/C10.race
WITH c(f,g,b,e,s) AS (VALUES('bonding','Black',-196,296,107),('bonding','Asian',-196,-190,224),('bonding','Native',-196,-20,216),('bonding','Other',-196,248,101),
 ('bridging','Black',-70,153,96),('bridging','Asian',-70,-179,226),('bridging','Native',-70,-44,241),('bridging','Other',-70,-35,110))
SELECT coalesce((SELECT json_object('logOdds',@real((b+e)/1e3),'oddsRatio',@real(exp((b+e)/1e3)),'interaction',json_array(@real(e/1e3),@real(s/1e3))) FROM c WHERE @arr(:a,2) AND @name(:a->0) AND @name(:a->1) AND f=(:a->>0) AND g=(:a->>1)),'reject');
-- rule 1/C10.levels
WITH r AS @rows('$[0]'),c AS (SELECT j->>2 s,1-(j->>1) g,j->>3 y FROM r),o AS (SELECT j->>1 s,1-(j->>2) g,j->>3 y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_object('community',@compare(c),'own',@compare(o)) END;
