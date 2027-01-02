-- rule 1/R03.available
WITH r AS @rows('$[0]'),c AS @rows('$[2]'),s AS MATERIALIZED (SELECT j->>0 g,j->>1 n,(SELECT count(*) FROM c WHERE (c.j->>'$')=(r.j->>0)) k,(j->>0)=(:a->>1) o FROM r),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @name(:a->1) AND @list(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @whole(j->1))) OR EXISTS(SELECT 1 FROM c WHERE NOT @name(j)) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT g) AND total(o AND n>=1)=1 AND total(n)>1 AND total(k>n-o)=0 AND total(k)=json_array_length(:a->2) FROM s) END ok),
q AS (SELECT 1.0*sum(k*(1-o))/nullif(sum(k),0) a,1.0*sum(n*(1-o))/(sum(n)-1) b FROM s)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_object('observed',@real(a),'expected',@real(b),'excess',@real(a-b)) FROM q) END FROM ok;
-- rule 1/R03.density
WITH r AS @rows('$[0]'),w(w,c) AS (VALUES('friends',1.0),('family',.75),('acquaintances',.5),('strangers',0.0),('dislike',0.0)),q AS (SELECT count(*) n,count(c) k,total(c) t FROM r LEFT JOIN w ON w=(j->>'$'))
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@null(j) OR @name(j) AND (j->>'$') IN (SELECT w FROM w))) THEN 'reject' ELSE (SELECT json_object('density',@div(t,k),'missing',n-k,'ifZero',@div(t,n)) FROM q) END;
-- rule 1/R03.order
-- Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
WITH r AS @rows('$[0]'),v AS MATERIALIZED (SELECT j->>1 t,j->>2 f,1.0*(j->>3)-first_value(1.0*(j->>3)) OVER(ORDER BY i) y FROM r),k AS (SELECT avg(y) FILTER(WHERE t=1 AND f=1)-avg(y) FILTER(WHERE t=0 AND f=1) b,avg(y) FILTER(WHERE t=1 AND f=0)-avg(y) FILTER(WHERE t=0 AND f=0) a FROM v)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @number(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject' ELSE (SELECT json_object('before',@real(b),'after',@real(a),'interaction',@real(a-b)) FROM k) END;
-- rule 1/R03.related
-- Table 2, printed page 370.
WITH t(o,k,n,s) AS (VALUES('known','o','black',-1),('known','o','hispanic',-1),('known','p','extroversion',1),('discuss','o','black',-1),('discuss','o','female',-1),('discuss','o','hispanic',-1),('discuss','p','extroversion',1),('density','o','asian',-1),('density','p','extroversion',1),('density','a','quality',1),('density','u','openness',-1),
('sex','o','age squared',1),('sex','o','female',-1),('race','o','asian',1),('race','o','black',1),('race','o','hispanic',1),('race','o','native',-1),('race','o','other',1),('race','p','openness',1),('race','a','accuracy',1),('age','o','asian',-1),('age','p','extroversion',-1)),
r AS MATERIALIZED (SELECT k,n,s FROM t WHERE @arr(:a,1) AND @name(:a->0) AND o=(:a->>0) ORDER BY n)
SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM r) THEN 'reject' ELSE json_object('opportunity',(SELECT json_group_array(json_array(n,s)) FROM r WHERE k='o'),'preference',(SELECT json_group_array(json_array(n,s)) FROM r WHERE k='p'),'ability',(SELECT json_group_array(json_array(n,s)) FROM r WHERE k='a'),'unmarked',(SELECT json_group_array(json_array(n,s)) FROM r WHERE k='u')) END;
-- rule 1/R03.together
WITH r AS @rows('$[0]'),v AS MATERIALIZED (SELECT j->>1 a,j->>2 b,j->>3 c,1.0*(j->>4)-first_value(1.0*(j->>4)) OVER(ORDER BY i) y FROM r),x AS (SELECT b||' '||c s,1-a g,y FROM v),y AS (SELECT a||' '||c s,1-b g,y FROM v),z AS (SELECT a||' '||b s,1-c g,y FROM v)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3) AND @number(j->4))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_object('opportunity',json(@compare(x)),'preference',json(@compare(y)),'ability',json(@compare(z))) END;
-- rule 1/R05.explain
WITH r AS @rows('$[0]'),v AS MATERIALIZED (SELECT j->>1 a,j->>2 b,j->>3 c,1.0*(j->>4)-first_value(1.0*(j->>4)) OVER(ORDER BY i) y FROM r),x AS (SELECT b||' '||c s,1-a g,y FROM v),y AS (SELECT a||' '||c s,1-b g,y FROM v),z AS (SELECT a||' '||b s,1-c g,y FROM v)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND @bit(j->1) AND @bit(j->2) AND @bit(j->3) AND @bit(j->4))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_object('strength',json(@compare(x)),'parentChild',json(@compare(y)),'woman',json(@compare(z))) END;
-- rule 1/R05.supply
WITH r AS @rows('$[0]'),ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @whole(j->1) AND @share(j->2))) THEN 0 ELSE (SELECT count(*)>0 AND count(*)=count(DISTINCT j->>0) FROM r) END ok),
s AS MATERIALIZED (SELECT i,j->>0 k,1.0*(j->>1) n,1.0*(j->>2) p FROM r WHERE (SELECT ok FROM ok)),
-- One comparison for every ordered pair of kinds, as written. Fifty ties of which .58 help are 29.
v(g,v,u) AS (SELECT x.i||' '||y.i,x.n,x.p FROM s x JOIN s y ON x.i!=y.i UNION ALL SELECT x.i||' '||y.i,-y.n,y.p FROM s x JOIN s y ON x.i!=y.i),w AS MATERIALIZED (SELECT g FROM @exact(v) WHERE s<0)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE json_object('supply',(SELECT json_group_array(json_array(k,@real(n*p))) FROM (SELECT * FROM s ORDER BY i)),'total',@real((SELECT sum(n*p) FROM s)),'likeliest',(SELECT json_group_array(k) FROM (SELECT k FROM s WHERE p=(SELECT max(p) FROM s) ORDER BY k)),
 'largest',(SELECT json_group_array(k) FROM (SELECT k FROM s WHERE NOT EXISTS(SELECT 1 FROM w WHERE g LIKE s.i||' %') ORDER BY k))) END FROM ok;
