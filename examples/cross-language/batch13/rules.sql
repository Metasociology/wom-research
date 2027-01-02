-- rule 1/F06.sanction
WITH RECURSIVE r AS @rows('$[0]'),t AS @rows('$[2]'),s AS MATERIALIZED (SELECT i,j->>0 p,(j->>1)=1 h,j->2 c FROM r),
q AS MATERIALIZED (SELECT @arr(:a,3) AND @list(:a->0) AND (@null(:a->2) OR @list(:a->2)) AND (@list(:a->1) OR @range(:a->1,0,1e9)) ok,@list(:a->1) tasks),
ok AS MATERIALIZED (SELECT CASE WHEN NOT ok OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND CASE WHEN tasks THEN @list(j->2) AND NOT EXISTS(SELECT 1 FROM json_each(j->2) WHERE type!='text' OR value='') ELSE @range(j->2,0,1e9) END)) OR @list(:a->2) AND @badties(s,t) THEN 0
 ELSE (SELECT count(*)=count(DISTINCT p) FROM s) AND (@null(:a->2) OR NOT @twice(t)) AND CASE WHEN tasks THEN json_array_length(:a->1)>0 AND NOT EXISTS(SELECT 1 FROM json_each(:a,'$[1]') WHERE type!='text' OR value='') AND (SELECT count(*)=count(DISTINCT value) FROM json_each(:a,'$[1]')) ELSE (:a->>1)>0 END END ok,tasks FROM q),
e AS MATERIALIZED (SELECT l.* FROM @links(s,t) l JOIN s x ON x.i=a JOIN s y ON y.i=b WHERE x.h AND y.h AND (SELECT ok FROM ok)),
walk(a,b) AS (SELECT i,i FROM s WHERE h AND (SELECT ok FROM ok) UNION SELECT walk.a,e.b FROM walk JOIN e ON e.a=walk.b),
-- Groups: everybody alone, those connected, and all together when the ties are unknown.
g(g,i) AS MATERIALIZED (SELECT 'alone '||a,a FROM walk WHERE a=b UNION ALL SELECT 'joint '||h,a FROM (SELECT a,min(b) h FROM walk GROUP BY a) WHERE @list(:a->2) UNION ALL SELECT 'all',a FROM walk WHERE a=b AND @null(:a->2)),
-- Amounts are compared as written, so .1 and .7 together reach .8.
v(g,v,u) AS (SELECT g,1.0*(c->>'$'),1 FROM g JOIN s USING(i) WHERE NOT (SELECT tasks FROM ok) UNION ALL SELECT DISTINCT g,1.0*(:a->>1),-1 FROM g WHERE NOT (SELECT tasks FROM ok)),
good AS MATERIALIZED (SELECT g FROM @exact(v) WHERE s>=0 UNION ALL SELECT DISTINCT g FROM g x WHERE (SELECT tasks FROM ok) AND NOT EXISTS(SELECT 1 FROM json_each(:a,'$[1]') n WHERE n.value NOT IN (SELECT c.value FROM g y JOIN s ON s.i=y.i JOIN json_each(s.c) c WHERE y.g=x.g))),
big AS (SELECT g FROM good JOIN g USING(g) WHERE g NOT LIKE 'alone%' GROUP BY g HAVING count(*)>1),
z AS (SELECT (SELECT json_group_array(p) FROM (SELECT p FROM s WHERE 'alone '||i IN (SELECT g FROM good) ORDER BY p)) a,CASE WHEN NOT EXISTS(SELECT 1 FROM big) THEN 'false' WHEN @null(:a->2) THEN 'null' ELSE 'true' END j)
SELECT CASE WHEN NOT ok THEN 'reject' ELSE (SELECT json_object('externality',@bool(EXISTS(SELECT 1 FROM walk)),'alone',json(a),'joint',json(j),'possible',json(CASE WHEN a!='[]' THEN 'true' ELSE j END)) FROM z) END FROM ok;
-- rule 1/F06.credit
WITH r AS @rows('$[0]')
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @range(j->1,0,1e9) AND (@null(j->2) OR @share(j->2)))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE (SELECT json_object('outstanding',@real(total(1.0*(j->>1))),'callable',json_array(@real(total(1.0*(j->>1)*coalesce(j->>2,0))),@real(total(1.0*(j->>1)*coalesce(j->>2,1))))) FROM r) END;
-- rule 1/F06.family
WITH q AS (SELECT 1.0*(:a->>0) a,1.0*(:a->>1) b,1.0*(:a->>2) r WHERE @arr(:a,3) AND @range(:a->0,0,1e9) AND @range(:a->1,0,1e9) AND @share(:a->2))
SELECT coalesce((SELECT json_object('product',@real((b-a)*r),'minimum',@real(min(b,r)-min(a,r)),'additive',@real(b-a)) FROM q WHERE a<=b),'reject');
-- rule 1/F06.invest
WITH q AS MATERIALIZED (SELECT 1.0*(:a->>0) c,1.0*(:a->>1) o WHERE @arr(:a,3) AND @range(:a->0,0,1e9) AND @range(:a->1,0,1e9) AND @list(:a->2) AND NOT EXISTS(SELECT 1 FROM json_each(:a,'$[2]') WHERE NOT @range(:a->fullkey,0,1e9))),
v(g,v,u) AS (SELECT 1,c,-1 FROM q UNION ALL SELECT 1,o,1 FROM q UNION ALL SELECT 1,1.0*value,1 FROM json_each(:a,'$[2]') WHERE EXISTS(SELECT 1 FROM q)),z AS (SELECT o>c a,(SELECT s>0 FROM @exact(v)) t FROM q)
SELECT coalesce((SELECT json_object('alone',@bool(a),'together',@bool(t),'underinvestment',@bool(t AND NOT a)) FROM z),'reject');
