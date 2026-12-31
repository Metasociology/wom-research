-- rule 1/F08.brokerage
WITH w AS @rows('$[0]'),t AS @rows('$[1]'),u AS @rows('$[3]'),s AS MATERIALIZED (SELECT i,j->>'$' p FROM w),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,4) AND @list(:a->0) AND @list(:a->1) AND @name(:a->2) AND @list(:a->3)) OR EXISTS(SELECT 1 FROM w WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM u WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1))) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,t) AND NOT @twice(t) AND (:a->>2) IN (SELECT p FROM s) END ok),
e AS MATERIALIZED (SELECT x.p a,y.p b FROM @links(s,t) JOIN s x ON x.i=a JOIN s y ON y.i=b WHERE (SELECT ok FROM ok)),h AS MATERIALIZED (SELECT x.b a,y.b b FROM e x JOIN e y ON x.a=(:a->>2) AND y.a=x.a AND x.b<y.b WHERE NOT EXISTS(SELECT 1 FROM e z WHERE z.a=x.b AND z.b=y.b)),
k AS (SELECT DISTINCT min(j->>0,j->>1) a,max(j->>0,j->>1) b FROM u WHERE (SELECT ok FROM ok))
SELECT CASE WHEN NOT ok THEN 'reject' WHEN (SELECT count(*) FROM k JOIN h USING(a,b))!=json_array_length(:a->3) THEN 'reject' ELSE json_object('opportunities',(SELECT count(*) FROM h),'used',json_array_length(:a->3)) END FROM ok;
-- rule 1/F08.category
-- Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
WITH t AS @rows('$[0]'),r AS MATERIALIZED (SELECT i,j->>1 g,1.0*(j->>2) x,1.0*(j->>3) y FROM t),d AS MATERIALIZED (SELECT v.g g,v.x-w.x x,v.y-w.y y FROM r v JOIN r w ON v.g=w.g AND w.i<v.i),
m AS MATERIALIZED (SELECT coalesce(max(abs(x)),0) p,coalesce(max(abs(y)),0) q FROM d),u AS MATERIALIZED (SELECT pow(2,floor(log2(p))) p,pow(2,floor(log2(q))) q FROM m WHERE p>0 AND q>0),
k AS (SELECT g,sum(x/p*(x/p)) xx,sum(y/q*(y/q)) yy,sum(x/p*(y/q)) xy,(SELECT count(*) FROM r WHERE r.g=d.g) n FROM d,u GROUP BY g),s AS (SELECT sum(xx/n) xx,sum(yy/n) yy,sum(xy/n) xy FROM k),c AS (SELECT xy/sqrt(xx*yy) c,xy/xx*(u.q/u.p) s,m.p p,m.q q FROM m,s LEFT JOIN u)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,4) AND @name(j->0) AND @name(j->1) AND @number(j->2) AND @number(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM t) THEN 'reject'
ELSE (SELECT json_object('correlation',@real(c),'value',@real(abs(c)),'slope',@real(CASE WHEN p>0 AND q=0 THEN 0.0 ELSE s END)) FROM c) END;
-- rule 1/F08.contingency
WITH r AS @rows('$[0]'),t AS (SELECT 2*(j->>2)+(j->>3) s,(j->>1)>(:a->>1) g,1.0*(j->>4) y FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @whole(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND @whole(j->1) AND @bit(j->2) AND @bit(j->3) AND @share(j->4))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject' ELSE (@compare(t)) END;
