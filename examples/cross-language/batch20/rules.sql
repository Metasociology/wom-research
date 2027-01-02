-- rule 1/R07.kin
WITH r AS @rows('$[0]'),n AS (SELECT count(*) FILTER(WHERE s='none') a,count(*) FILTER(WHERE s='not asked') b,count(*) FILTER(WHERE s='refused') c,count(*) FILTER(WHERE s='helped') d,count(*)-count(s) e FROM (SELECT j->>1 s FROM r))
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND (@null(j->1) OR @name(j->1) AND (j->>1) IN ('none','not asked','refused','helped')))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE (SELECT json_object('none',a,'notAsked',b,'refused',c,'helped',d,'unknown',e,'helpedIfAsked',@div(d,c+d)) FROM n) END;
-- rule 1/R07.disposable
WITH b AS MATERIALIZED (SELECT key k,atom v,type t FROM json_each(:a) WHERE key<5),t AS (SELECT 1.0*(:a->>5) x,1.0*(:a->>6) y,1.0*(:a->>7) z)
SELECT CASE WHEN NOT(@arr(:a,8) AND @number(:a->5) AND (@null(:a->6) OR @number(:a->6)) AND @number(:a->7)) OR EXISTS(SELECT 1 FROM b WHERE NOT(@null(:a->k) OR @bit(:a->k))) OR (SELECT x>z OR coalesce(x>y OR y>z,0) FROM t) THEN 'reject'
ELSE (SELECT json_object('candidate',@tri((SELECT CASE WHEN min(v)=0 THEN 0 WHEN count(v)=4 THEN 1 END FROM b WHERE k<4)),'days',@real(coalesce(y,z)-x),'ended',@tri(y IS NOT NULL),'apart',@tri((SELECT CASE WHEN min(v)<max(v) THEN 1 WHEN count(v)=4 THEN 0 END FROM b WHERE k>0))) FROM t) END;
-- rule 1/R08.baselines
WITH r AS @rows('$[0]'),t AS @rows('$[1]'),s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 c,j->>2 u FROM r),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND @name(j->2))) THEN 0 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,t) AND NOT @twice(t) END ok),
e AS MATERIALIZED (SELECT * FROM @links(s,t) WHERE (SELECT ok FROM ok)),p AS MATERIALIZED (SELECT x.c=y.c same,x.u=y.u unit,EXISTS(SELECT 1 FROM e WHERE a=x.i AND b=y.i) tied FROM s x JOIN s y ON x.i<y.i WHERE (SELECT ok FROM ok)),
q AS (SELECT avg(same) FILTER(WHERE tied) a,avg(same) b,avg(same) FILTER(WHERE tied AND unit) c,avg(same) FILTER(WHERE unit) d,count(*) FILTER(WHERE tied AND NOT unit) e FROM p)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_object('whole',json_object('observed',@real(a),'expected',@real(b),'excess',@real(a-b)),'within',json_object('observed',@real(c),'expected',@real(d),'excess',@real(c-d)),'crossing',e) FROM q) END FROM ok;
-- rule 1/R08.consolidation
WITH r AS @rows('$[0]'),t AS (SELECT j->>1 s,1-(j->>0) g,1.0*(j->>2) y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @bit(j->0) AND @bit(j->1) AND @bit(j->2))) THEN 'reject' ELSE @compare(t) END;
-- rule 1/R08.turnover
WITH r AS @rows('$[0]'),n AS (SELECT avg(s) a,avg(s) FILTER(WHERE e=0) b,avg(e) FILTER(WHERE s=1) c,avg(e) FILTER(WHERE s=0) d FROM (SELECT j->>0 s,j->>1 e FROM r))
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @bit(j->0) AND @bit(j->1))) THEN 'reject' ELSE (SELECT json_object('formed',@real(a),'remaining',@real(b),'endedSame',@real(c),'endedDifferent',@real(d)) FROM n) END;
-- rule 1/R22.formation
WITH r AS @rows('$[0]'),t AS @rows('$[1]'),u AS @rows('$[2]'),s AS MATERIALIZED (SELECT i,j->>0 p,j->>1 h FROM r),
ok AS MATERIALIZED (SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @bit(j->1))) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND NOT @badties(s,t) AND NOT @badties(s,u) AND NOT EXISTS(SELECT 1 FROM t GROUP BY j->>0,j->>1 HAVING count(*)>1) AND NOT EXISTS(SELECT 1 FROM u GROUP BY j->>0,j->>1 HAVING count(*)>1) END ok),
p AS MATERIALIZED (SELECT x.h h,EXISTS(SELECT 1 FROM t WHERE (j->>0)=x.p AND (j->>1)=y.p) a,EXISTS(SELECT 1 FROM u WHERE (j->>0)=x.p AND (j->>1)=y.p) b FROM s x JOIN s y ON x.i!=y.i WHERE (SELECT ok FROM ok)),
q AS (SELECT avg(b) FILTER(WHERE h=1 AND NOT a) a,avg(b) FILTER(WHERE h=1 AND a) b,avg(b) FILTER(WHERE h=0 AND NOT a) c,avg(b) FILTER(WHERE h=0 AND a) d FROM p)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_object('high',json_object('formed',@real(a),'kept',@real(b)),'low',json_object('formed',@real(c),'kept',@real(d))) FROM q) END FROM ok;
-- rule 1/R22.synthesis
WITH r AS @rows('$[0]'),n AS (SELECT count(DISTINCT j->>0) s,count(*) FILTER(WHERE (j->>4)='+') p,count(*) FILTER(WHERE (j->>4)='-') m,count(*) FILTER(WHERE (j->>4)='ns') z FROM r WHERE (j->>2)=(:a->>1) AND (j->>3)=(:a->>2))
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @name(:a->1) AND @name(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,5) AND @name(j->0) AND @name(j->1) AND @name(j->2) AND @name(j->3) AND @name(j->4) AND (j->>4) IN ('+','-','ns'))) OR EXISTS(SELECT 1 FROM r GROUP BY j->>0,j->>1,j->>2,j->>3 HAVING count(*)>1) THEN 'reject'
ELSE (SELECT json_object('studies',s,'positive',p,'negative',m,'ns',z,'reading',CASE WHEN p+m+z=0 THEN 'not assessed' WHEN p>0 AND m>0 THEN 'conflicting' WHEN p+m=0 THEN 'not significant' WHEN z>0 THEN 'mixed' WHEN p>0 THEN 'positive' ELSE 'negative' END) FROM n) END;
