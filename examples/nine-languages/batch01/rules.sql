-- rule 1/C07
WITH a AS (SELECT :a->0 city,:a->1 z,:a->2 rows,:a->3 wide),
c AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),
r AS (SELECT j->0 o,j->1 d,j->2 h,j->3 n,@arr(j,4) ok FROM (SELECT :a->fullkey j FROM json_each(:a,'$[2]'))),
good AS (SELECT @arr(:a,4) AND @list(city) AND @name(z) AND @list(rows) AND @flag(wide)
 AND NOT EXISTS(SELECT 1 FROM c WHERE NOT @name(j)) AND (SELECT count(*)=count(DISTINCT j->>'$') FROM c)
 AND EXISTS(SELECT 1 FROM c WHERE (j->>'$')=(z->>'$'))
 AND NOT EXISTS(SELECT 1 FROM r WHERE NOT(ok AND @name(o) AND @name(d) AND @flag(h) AND @cnt(n))) ok FROM a),
m AS (SELECT o->>'$' o,d->>'$' d,CAST(n->>'$' AS INTEGER) n FROM r,a WHERE (SELECT ok FROM good) AND (h->>'$') AND (o->>'$')!=(d->>'$')
 AND ((wide->>'$') OR ((o->>'$') IN (SELECT j->>'$' FROM c) AND (d->>'$') IN (SELECT j->>'$' FROM c)))),
s AS (SELECT coalesce(sum(n) FILTER(WHERE d=(z->>'$')),0) i,coalesce(sum(n) FILTER(WHERE o=(z->>'$')),0) e FROM a LEFT JOIN m)
SELECT CASE WHEN NOT ok OR max(i,e)>9007199254740991 THEN 'reject' ELSE json_object('inbound',i,'outbound',e,'net',i-e) END FROM good,s;
-- rule 1/C09
WITH v AS (SELECT :a->0 n,:a->1 m,:a->2 h),
g AS (SELECT n->>'$' n,(n->>'$')-(m->>'$') rest,m->>'$' m,h->>'$' h,@arr(:a,3) AND @upto(n,1000000) AND @upto(m,1000000) AND @upto(h,1000000) ok FROM v)
SELECT CASE WHEN NOT ok THEN 'reject' WHEN n<=0 OR m>n OR h>n THEN 'reject'
ELSE json_array(@div(max(0,h-m),rest),@div(min(rest,h),rest)) END FROM g;
-- rule 1/F06
WITH p AS (SELECT 0 g,:a->fullkey j FROM json_each(:a,'$[0]') UNION ALL SELECT 1,:a->fullkey FROM json_each(:a,'$[1]') WHERE @list(:a->1)),
e AS (SELECT DISTINCT g,min(j->>0,j->>1) a,max(j->>0,j->>1) b FROM p)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND (@list(:a->1) OR @null(:a->1)))
 OR EXISTS(SELECT 1 FROM p WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1)) OR (j->>0)=(j->>1)) THEN 'reject'
ELSE json_object('eligible',(SELECT count(*) FROM e WHERE g=0),'closed',CASE WHEN @list(:a->1) THEN (SELECT count(*) FROM e x JOIN e y USING(a,b) WHERE x.g=0 AND y.g=1) END) END;
-- rule 1/R05
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),
s AS (SELECT count(*) FILTER(WHERE k) s,count(*) FILTER(WHERE h) p,count(*) FILTER(WHERE k AND h) b FROM (SELECT (j->>0)+(j->>1)+((j->>2)>=3)>=2 k,(j->>3)=1 h FROM r))
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @bit(j->0) AND @bit(j->1) AND @upto(j->2,9) AND @bit(j->3))) THEN 'reject'
ELSE json_object('strong',s,'providers',p,'joint',b,'helpGivenStrong',@div(b,s),'strongGivenHelp',@div(b,p)) END FROM s;
-- rule 1/F10
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),
s AS (SELECT count(*) FILTER(WHERE (j->>1)=1) w,count(*) FILTER(WHERE (j->>1)=1 AND (j->>2)=1)>0 can,count(*)=count(DISTINCT j->>0) ids,(:a->>1)=1 got FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @bit(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND @bit(j->2))) OR NOT ids THEN 'reject'
ELSE json_object('willing',w,'feasible',@bool(can),'received',@bool(got),'unlisted',@bool(got AND NOT can)) END FROM s;
-- rule 1/F11
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),
s AS (SELECT CAST(max(j->>1) AS INTEGER) top,CAST(max(j->>1) FILTER(WHERE (j->>0)=(:a->>1)) AS INTEGER) used,count(*) FILTER(WHERE (j->>0)=(:a->>1)) found,count(*)=count(DISTINCT j->>0) ids FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND (@null(:a->1) OR @name(:a->1))) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND @upto(j->1,100)))
 OR NOT ids OR (@name(:a->1) AND NOT found) THEN 'reject' ELSE json_object('reachable',top,'mobilized',used) END FROM s;
-- rule 1/F12
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),v AS (SELECT j->>0 g,j->>1 s FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND (j->>0) IN ('formal','low','high') AND @upto(j->1,100))) THEN 'reject'
ELSE (SELECT json_object('between',@real(avg(s) FILTER(WHERE g!='formal')-avg(s) FILTER(WHERE g='formal')),'within',@real(avg(s) FILTER(WHERE g='high')-avg(s) FILTER(WHERE g='low'))) FROM v) END;
-- rule 1/F17
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]'))
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @bit(j->0) AND @bit(j->1))) THEN 'reject'
ELSE (SELECT json_object('n',count(*),'local',count(*) FILTER(WHERE (j->>0)=1),'across',count(*) FILTER(WHERE (j->>1)=1),'joint',count(*) FILTER(WHERE (j->>0)=1 AND (j->>1)=1)) FROM r) END;
-- rule 1/R13
WITH r AS (SELECT 0 w,:a->fullkey j FROM json_each(:a,'$[0]') UNION ALL SELECT 1,:a->fullkey FROM json_each(:a,'$[1]')),
v AS (SELECT j->>0 id,count(*) n,min(w) w,max(j->>1)!=min(j->>1) act,max(j->>2)!=min(j->>2) rep FROM r GROUP BY 1)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND @bit(j->2)))
 OR EXISTS(SELECT 1 FROM r GROUP BY w HAVING count(*)>5 OR count(*)!=count(DISTINCT j->>0)) THEN 'reject'
ELSE json_object('reports',json_array((SELECT count(*) FROM r WHERE w=0 AND (j->>2)=1),(SELECT count(*) FROM r WHERE w=1 AND (j->>2)=1)),
 'exits',(SELECT count(*) FROM v WHERE n=1 AND w=0),'entries',(SELECT count(*) FROM v WHERE n=1 AND w=1),'behavior',(SELECT count(*) FROM v WHERE n=2 AND act),'reportsOnly',(SELECT count(*) FROM v WHERE n=2 AND NOT act AND rep)) END;
-- rule 1/R07
WITH r AS (SELECT key i,:a->fullkey j,atom e FROM json_each(:a,'$[0]')),
d AS (SELECT i,e,sum((e='promise')-(e='withdraw')) OVER(ORDER BY i) due FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT @name(j) OR e NOT IN ('A>B','B>A','close','time','promise','withdraw','end')) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM d WHERE due<0) OR EXISTS(SELECT 1 FROM r x JOIN r y ON x.i<y.i WHERE x.e='end') THEN 'reject'
ELSE json_object('phases',json(:a->0),'reciprocal',@bool((SELECT count(DISTINCT e)=2 FROM r WHERE e IN ('A>B','B>A'))),'intensive',@bool((SELECT count(DISTINCT e)=2 FROM r WHERE e IN ('close','time'))),
 'endpoint',CASE WHEN EXISTS(SELECT 1 FROM r WHERE e='end') THEN 'observed' ELSE 'censored' END) END;
-- rule 1/R22
WITH p AS (SELECT 0 g,:a->fullkey j FROM json_each(:a,'$[1]') UNION ALL SELECT 1,:a->fullkey FROM json_each(:a,'$[2]')),
x AS (SELECT DISTINCT j->>0 a,j->>1 b FROM p WHERE g=0),y AS (SELECT DISTINCT j->>0 a,j->>1 b FROM p WHERE g=1)
SELECT CASE WHEN NOT(@arr(:a,3) AND @name(:a->0) AND @list(:a->1) AND @list(:a->2)) OR EXISTS(SELECT 1 FROM p WHERE NOT(@arr(j,2) AND @name(j->0) AND @name(j->1)) OR (j->>0)=(j->>1)) THEN 'reject'
ELSE json_object('outgoing',(SELECT count(*) FROM x WHERE a=(:a->>0)),'incoming',(SELECT count(*) FROM x WHERE b=(:a->>0)),
 'added',(SELECT count(*) FROM (SELECT * FROM y EXCEPT SELECT * FROM x)),'omitted',(SELECT count(*) FROM (SELECT * FROM x EXCEPT SELECT * FROM y))) END;
-- rule 1/R03
WITH r AS (SELECT key i,:a->fullkey j,atom s FROM json_each(:a,'$[1]'))
SELECT CASE WHEN NOT(@arr(:a,2) AND @name(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT @name(j)) OR (SELECT count(*) FROM r)>5 THEN 'reject'
ELSE json_object('egoDifference',@real((SELECT avg(s!=(:a->>0)) FROM r)),'pairDifference',@real((SELECT avg(x.s!=y.s) FROM r x JOIN r y ON x.i<y.i))) END;
-- rule 1/F15
WITH r AS (SELECT g.value k,:a->e.fullkey j,e.atom t FROM json_each('[0,1,2,3]') g,json_each(:a,'$['||g.value||']') e),
v AS (SELECT t,max(k=0) has,max(k=1) pre,max(k=2) post,max(k=3) told FROM r GROUP BY t)
SELECT CASE WHEN NOT(@arr(:a,4) AND @list(:a->0) AND @list(:a->1) AND @list(:a->2) AND @list(:a->3)) OR EXISTS(SELECT 1 FROM r WHERE NOT @name(j))
 OR EXISTS(SELECT 1 FROM r GROUP BY k,t HAVING count(*)>1) OR EXISTS(SELECT 1 FROM v WHERE NOT has) THEN 'reject'
ELSE (SELECT json_object('openBefore',count(*) FILTER(WHERE NOT pre),'openAfter',count(*) FILTER(WHERE NOT post),'closed',count(*) FILTER(WHERE post AND NOT pre),'introducedAndClosed',count(*) FILTER(WHERE post AND NOT pre AND told)) FROM v) END;
-- rule 1/C01
WITH v AS (SELECT :a->>0 b,:a->>1 c,:a->>2 lo,:a->>3 hi,:a->>4 lag,@arr(:a,5) AND @num(:a->0) AND @num(:a->1) AND @num(:a->2) AND @num(:a->3) AND @cnt(:a->4) ok)
SELECT CASE WHEN NOT ok THEN 'reject' WHEN lo<0 OR lo>=hi OR c>0 THEN 'reject' WHEN lag!=1 THEN 'null'
ELSE json_quote(CASE WHEN b+2*c*lo>0 THEN CASE WHEN b+2*c*hi<0 THEN 'interior peak' ELSE 'increasing' END WHEN b+2*c*hi<0 THEN 'decreasing' ELSE 'flat' END) END FROM v;
-- rule 1/C02
WITH now AS (SELECT key i,:a->fullkey j,atom s FROM json_each(:a,'$[2]')),film AS (SELECT key f,:a->fullkey j,fullkey k FROM json_each(:a,'$[1]')),
crew AS (SELECT f,e.key i,:a->e.fullkey j,e.atom s,film.j->>0 y FROM film,json_each(:a,film.k||'[1]') e),
z AS (SELECT (SELECT min(i) FROM now WHERE s=(:a->>0)) pos,(SELECT count(*) FROM now) n)
SELECT CASE WHEN NOT(@arr(:a,6) AND @name(:a->0) AND @list(:a->1) AND @list(:a->2) AND @cnt(:a->3) AND @cnt(:a->4) AND @flag(:a->5)) OR EXISTS(SELECT 1 FROM now WHERE NOT @name(j))
 OR EXISTS(SELECT 1 FROM film WHERE NOT(@arr(j,2) AND @cnt(j->0) AND @list(j->1))) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM crew WHERE NOT @name(j)) OR EXISTS(SELECT 1 FROM crew GROUP BY f,s HAVING count(*)>1) OR EXISTS(SELECT 1 FROM now GROUP BY s HAVING count(*)>1) OR pos IS NULL OR (:a->>3)>=n THEN 'reject'
ELSE json_object('incoming',(SELECT count(*) FROM crew x JOIN crew y USING(f) WHERE x.i<y.i AND x.s=(:a->>0) AND x.y BETWEEN 1 AND 5),'eligible',@bool(pos<10),
 'teamLogOdds',@real(CASE WHEN pos<10 THEN (163*(:a->>3)+359*(:a->>4)+1224*(:a->>5))/1000.0 END)) END FROM z;
-- rule 1/C04
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),t AS (SELECT key i,:a->fullkey j,type FROM json_each(:a,'$[1]')),
s AS (SELECT count(*) n,CASE WHEN count(*)=count(j->>1) THEN CAST(total(j->>1) AS INTEGER) END s FROM r),e AS (SELECT min(i) FILTER(WHERE type='false') stop,count(*) n FROM t)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @list(:a->1)) OR EXISTS(SELECT 1 FROM t WHERE NOT @flag(j)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND (@null(j->1) OR @upto(j->1,4) AND (j->>1)>=1)))
 OR EXISTS(SELECT 1 FROM r GROUP BY j->>0 HAVING count(*)>1) THEN 'reject'
ELSE json_object('n',s.n,'score',s,'relativeHazard',@real(exp(-0.103*s)),'time',coalesce(stop+1,e.n),'event',@bool(stop IS NOT NULL)) END FROM s,e;
-- rule 1/C05
WITH r AS (SELECT g.value g,e.key i,:a->e.fullkey j,e.fullkey k FROM json_each('[0,1]') g,json_each(:a,'$['||g.value||']') e),
v AS (SELECT g,i,:a->e.fullkey j,e.atom t FROM r,json_each(:a,r.k) e),
d AS (SELECT g,CAST(t AS INTEGER) t,count(*) n FROM v GROUP BY 1,2),top AS (SELECT g,t FROM (SELECT g,t,dense_rank() OVER(PARTITION BY g ORDER BY n DESC) p FROM d) WHERE p<=(:a->>2))
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @list(:a->1) AND @cnt(:a->2)) OR (:a->>2)<1 OR json_array_length(:a,'$[0]')!=json_array_length(:a,'$[1]') OR EXISTS(SELECT 1 FROM r WHERE NOT @list(j) OR json_array_length(j)>5) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM v WHERE NOT @cnt(j) OR t>=json_array_length(:a,'$[0]') OR t=i) OR EXISTS(SELECT 1 FROM v GROUP BY g,i,t HAVING count(*)>1) THEN 'reject'
ELSE json_object('study',json((SELECT json_group_array(t ORDER BY t) FROM top WHERE g=0)),'friendship',json((SELECT json_group_array(t ORDER BY t) FROM top WHERE g=1)),
 'overlap',json((SELECT json_group_array(t ORDER BY t) FROM top WHERE g=0 AND t IN (SELECT t FROM top WHERE g=1)))) END;
-- rule 1/C06
WITH r AS (SELECT key i,:a->fullkey j,fullkey k FROM json_each(:a,'$[0]')),v AS (SELECT i,e.key h,:a->e.fullkey j,e.atom x FROM r,json_each(:a,r.k) e),
e AS (SELECT i,h FROM v WHERE x>=(:a->>1)),n AS (SELECT i h,(SELECT CAST(sum(x) AS INTEGER) FROM v WHERE v.h=r.i) s,(SELECT count(*) FROM e WHERE e.h=r.i) o,(SELECT count(*) FROM e p JOIN e q ON p.h=q.i WHERE q.h=r.i AND p.i!=q.h) p FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @cnt(:a->1)) OR (:a->>1)<1 OR EXISTS(SELECT 1 FROM r WHERE NOT @arr(j,json_array_length(:a,'$[0]'))) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM v WHERE NOT @cnt(j) OR (i=h AND x!=0)) OR EXISTS(SELECT 1 FROM n WHERE s>9007199254740991) THEN 'reject'
ELSE (SELECT json_group_array(json_object('students',s,'origins',o,'paths',p) ORDER BY h) FROM n) END;
-- rule 1/C23
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),s AS (SELECT count(*) n,avg(j->>0) a,avg(j->>1) b FROM r)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @upto(:a->1,1000000) AND @upto(:a->2,1000000)) OR n NOT BETWEEN 1 AND 1000 OR (:a->>2)>(:a->>1) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @bit(j->0) AND @bit(j->1))) THEN 'reject'
ELSE json_array(@real(a),@real(b),@div(:a->>2,:a->>1)) END FROM s;
-- rule 1/C10
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),v AS (SELECT CASE WHEN (j->>0)>=(:a->>1) AND (j->>1)='SSS' THEN 0 WHEN (j->>0)>=(:a->>1) AND (j->>1)='DDD' THEN 1 ELSE 2 END k,j->>2 w FROM r),
s AS (SELECT count(*) n,total(w) t,total(w) FILTER(WHERE k=0) a,total(w) FILTER(WHERE k=1) b,total(w) FILTER(WHERE k=2) c FROM v)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @upto(:a->1,1000000) AND @arr(:a->2,2) AND @num(:a->2->0) AND @num(:a->2->1)) OR n NOT BETWEEN 1 AND 1000 THEN 'reject'
WHEN abs(:a->2->>0)>10 OR abs(:a->2->>1)>10 OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @upto(j->0,1000000) AND @name(j->1) AND (j->>1) GLOB '[SD][SD][SD]' AND @upto(j->2,1000000)) OR (j->>2)<1) THEN 'reject'
ELSE json_array(json_array(@div(a,t),@div(b,t),@div(c,t)),json_array(@real(-0.151*(:a->2->>0)),@real(-0.053*(:a->2->>1)))) END FROM s;
-- rule 1/C12
WITH v AS (SELECT :a->>0 g,@int(:a->1->>0) p,@int(:a->1->>1) q,@int(:a->>2) k,@int(:a->>3) n,
 @arr(:a,4) AND @name(:a->0) AND @arr(:a->1,2) AND @upto(:a->1->0,1000000) AND @upto(:a->1->1,1000000) AND @upto(:a->2,1000000) AND @upto(:a->3,1000000) ok)
SELECT CASE WHEN NOT ok THEN 'reject' WHEN g NOT IN ('shared','influence') OR p+q=0 OR n=0 OR k>n THEN 'reject'
ELSE json_array(json_array(p*(n-k),p*k,q*k,q*(n-k)),CASE g WHEN 'shared' THEN json_array(@div(p*k+q*(n-k),(p+q)*n),@div(p*k+q*(n-k),(p+q)*n)) ELSE json_array(@div(k,n),@div(n-k,n)) END) END FROM v;
-- rule 1/C16
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),v AS (SELECT (j->>0)>=(:a->>1) old,(j->>1)>=(:a->>1) later,j->>2 y,j->>3 z,(j->>5)<(j->>4) less,(j->>7)>(j->>6) lonely FROM r)
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @upto(:a->1,1000000)) OR (:a->>1)<45 OR (SELECT count(*) FROM r) NOT BETWEEN 1 AND 1000 OR EXISTS(SELECT 1 FROM r WHERE NOT @arr(j,8)) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM r,json_each('[0,1,2,3,4,5,6,7]') c WHERE NOT @upto(j->c.value,1000000)) OR EXISTS(SELECT 1 FROM r WHERE (j->>0)<45 OR (j->>1)<(j->>0) OR (j->>6) NOT BETWEEN 1 AND 4 OR (j->>7) NOT BETWEEN 1 AND 4) THEN 'reject'
ELSE (SELECT json_array(@real(avg(z) FILTER(WHERE later)-avg(y) FILTER(WHERE old)),@real(avg(z-y) FILTER(WHERE old)),@real(avg(z-y) FILTER(WHERE old AND less)),@real(avg(z-y) FILTER(WHERE old AND lonely))) FROM v) END;
-- rule 1/C15
WITH r AS (SELECT :a->fullkey j FROM json_each(:a,'$[0]')),s AS (SELECT @int(:a->>1)+count(DISTINCT j->>0) FILTER(WHERE (j->>1)>=1+((j->>0)='child')) d,count(*) n FROM r)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @upto(:a->1,9) AND @bit(:a->2)) OR n NOT BETWEEN 1 AND 1000 OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,2) AND @name(j->0) AND (j->>0) IN ('child','club') AND @upto(j->1,2))) THEN 'reject'
ELSE json_array(d,CASE WHEN d<11 THEN 6+2*@int(:a->>2)-2*d END) END FROM s;
-- rule 1/C11
WITH r AS (SELECT key i,:a->fullkey j,fullkey k FROM json_each(:a,'$[0]')),v AS (SELECT i,:a->e.fullkey j,e.atom x FROM r,json_each(:a,r.k||'[0]') e),
p AS (SELECT i,avg(x) t,(SELECT j->>1 FROM r WHERE r.i=v.i) g,(SELECT j->>2 FROM r WHERE r.i=v.i) y FROM v GROUP BY i HAVING count(x)>=3)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR (SELECT count(*) FROM r) NOT BETWEEN 1 AND 1000 OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @arr(j->0,5) AND @bit(j->1) AND @bit(j->2))) THEN 'reject'
WHEN EXISTS(SELECT 1 FROM v WHERE NOT(@null(j) OR @upto(j,4) AND (j->>'$')>=1)) THEN 'reject'
ELSE (SELECT json_array(@real(avg(t)),@real(avg(y)),@real((avg(y) FILTER(WHERE g=0)+avg(y) FILTER(WHERE g=1))/2)) FROM p) END;
