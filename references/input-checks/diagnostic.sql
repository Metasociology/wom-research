-- F06
WITH e AS (SELECT DISTINCT min(value->>0,value->>1) i,max(value->>0,value->>1) j FROM json_each(:a,'$[0]')),
p AS (SELECT DISTINCT min(value->>0,value->>1) i,max(value->>0,value->>1) j FROM json_each(:a,'$[1]') WHERE type='array')
SELECT CASE WHEN EXISTS(SELECT 1 FROM e WHERE i=j) OR EXISTS(SELECT 1 FROM p WHERE i=j) THEN 'invalid' ELSE
json_array((SELECT count(*) FROM e),CASE WHEN json_type(:a,'$[1]')='array' THEN (SELECT count(*) FROM e JOIN p USING(i,j)) END) END;
-- R05
WITH v AS (SELECT value->>0 i,value->>1 j,value->>2 n,value->>3 y FROM json_each(:a,'$[0]')),
u AS (SELECT i+j+(n>=3)>=2 s,y,(i IN (0,1) AND j IN (0,1) AND n BETWEEN 0 AND 9 AND y IN (0,1)) ok FROM v),
t AS (SELECT count(*)=count(*) FILTER(WHERE ok) good,total(s) m,total(y) n,total(s*y) w FROM u)
SELECT CASE WHEN good THEN json_array(m,n,w,w/m,w/n) ELSE 'invalid' END FROM t;
-- F10
WITH v AS (SELECT value->>0 i,value->>1 w,value->>2 x FROM json_each(:a,'$[0]')),
q AS (SELECT total(w) n,coalesce(max(w*x),0) f,:a->>1 r,count(*)=count(distinct i) AND count(*)=count(*) FILTER(WHERE w IN (0,1) AND x IN (0,1)) good FROM v)
SELECT CASE WHEN good AND r IN (0,1) THEN json_array(n,f,r,r AND NOT f) ELSE 'invalid' END FROM q;
-- F11
WITH v AS (SELECT value->>0 i,value->>1 x FROM json_each(:a,'$[0]'))
SELECT CASE WHEN count(*)=count(distinct i) AND count(*)=count(*) FILTER(WHERE x BETWEEN 0 AND 100)
AND ((:a->>1) IS NULL OR max(i=(:a->>1))) THEN json_array(max(x),max(x) FILTER(WHERE i=(:a->>1))) ELSE 'invalid' END FROM v;
-- F12
WITH v AS (SELECT value->>0 i,value->>1 x FROM json_each(:a,'$[0]'))
SELECT CASE WHEN count(*)=count(*) FILTER(WHERE i IN ('formal','low','high') AND x BETWEEN 0 AND 100)
THEN json_array(avg(x) FILTER(WHERE i!='formal')-avg(x) FILTER(WHERE i='formal'),
avg(x) FILTER(WHERE i='high')-avg(x) FILTER(WHERE i='low')) ELSE 'invalid' END FROM v;
-- F17
WITH v AS (SELECT value->>0 i,value->>1 j FROM json_each(:a,'$[0]'))
SELECT CASE WHEN count(*)=count(*) FILTER(WHERE i IN (0,1) AND j IN (0,1))
 THEN json_array(count(*),total(i),total(j),total(i*j)) ELSE 'invalid' END FROM v;
-- R13
WITH t AS (SELECT a.key wave,b.value->>0 id,b.value->>1 act,b.value->>2 rep FROM json_each(:a) a,json_each(a.value) b),
v AS (SELECT id,count(*) n,count(distinct wave) m,max(act)-min(act) x,max(rep)-min(rep) y,min(wave) w FROM t GROUP BY id)
SELECT CASE WHEN EXISTS(SELECT 1 FROM v WHERE n!=m) OR EXISTS(SELECT 1 FROM t GROUP BY wave HAVING count(*)>5)
THEN 'invalid' ELSE json_array(json_array((SELECT total(rep) FROM t WHERE wave=0),(SELECT total(rep) FROM t WHERE wave=1)),
count(*) FILTER(WHERE w=0 AND n=1),count(*) FILTER(WHERE w=1),count(*) FILTER(WHERE x=1),count(*) FILTER(WHERE x=0 AND y=1)) END FROM v;
-- R07
WITH v AS (SELECT key i,value e,sum((value='promise')-(value='withdraw')) OVER(ORDER BY key) debt FROM json_each(:a,'$[0]'))
SELECT CASE WHEN min(debt)<0 OR min(i) FILTER(WHERE e='end')<max(i) OR
count(*) FILTER(WHERE e NOT IN ('A>B','B>A','promise','withdraw','close','end','time'))>0 THEN 'invalid'
ELSE json_array(json(:a->0),count(distinct e) FILTER(WHERE e IN ('A>B','B>A'))=2,count(distinct e) FILTER(WHERE e IN ('close','time'))=2,
CASE WHEN max(e='end') THEN 'observed' ELSE 'censored' END) END FROM v;
-- R22
WITH x AS (SELECT DISTINCT value->>0 i,value->>1 j FROM json_each(:a,'$[1]')),
y AS (SELECT DISTINCT value->>0 i,value->>1 j FROM json_each(:a,'$[2]'))
SELECT CASE WHEN EXISTS(SELECT 1 FROM x WHERE i=j) OR EXISTS(SELECT 1 FROM y WHERE i=j) THEN 'invalid'
ELSE json_array((SELECT count(*) FROM x WHERE i=(:a->>0)),(SELECT count(*) FROM x WHERE j=(:a->>0)),
(SELECT count(*) FROM (SELECT * FROM y EXCEPT SELECT * FROM x)),(SELECT count(*) FROM (SELECT * FROM x EXCEPT SELECT * FROM y))) END;
-- R03
WITH v AS (SELECT key i,value x FROM json_each(:a,'$[1]'))
SELECT CASE WHEN count(*)<=5 THEN json_array(avg(x!=(:a->>0)),(SELECT avg(a.x!=b.x) FROM v a JOIN v b ON a.i<b.i)) ELSE 'invalid' END FROM v;
-- F15
WITH q AS (SELECT a.key k,b.value t FROM json_each(:a) a,json_each(a.value)b),
v AS (SELECT t,max(k=0) allowed,max(k=1) pre,max(k=2) post,max(k=3) intro,count(*)=count(distinct k) ok FROM q GROUP BY t)
SELECT CASE WHEN count(*)=count(*) FILTER(WHERE ok AND allowed) THEN
json_array(total(NOT pre),total(NOT post),total(NOT pre AND post),total(intro AND NOT pre AND post)) ELSE 'invalid' END FROM v;
-- C01
WITH v AS (SELECT :a->>0 x,:a->>1 b,:a->>2 l,:a->>3 h,:a->>4 t),
d AS (SELECT *,x+2*b*l dl,x+2*b*h dh FROM v)
SELECT CASE WHEN l<0 OR l>=h OR b>0 OR t<0 THEN 'invalid' ELSE json_quote(CASE WHEN t=1 THEN CASE
 WHEN dl>0 AND dh<0 THEN 'interior peak' WHEN dl>0 THEN 'increasing' WHEN dh<0 THEN 'decreasing' ELSE 'flat' END END) END FROM d;
-- C02
WITH curr AS (SELECT key i,value v FROM json_each(:a,'$[2]')),
hist AS (SELECT a.key film,b.key pos,b.value id FROM json_each(:a,'$[1]') a,json_each(a.value,'$[1]') b WHERE (a.value->>0) BETWEEN 1 AND 5),
s AS (SELECT min(i) FILTER(WHERE v=(:a->>0)) j,count(*) n,count(distinct v) m FROM curr)
SELECT CASE WHEN j IS NULL OR n!=m OR (:a->>3)>=n THEN 'invalid' ELSE json_array(
(SELECT count(*) FROM hist a JOIN hist b ON a.film=b.film AND a.pos<b.pos WHERE a.id=(:a->>0)),
j<10,CASE WHEN j<10 THEN (163*(:a->>3)+359*(:a->>4)+1224*(:a->>5))/1000. END) END FROM s;
-- C04
WITH v AS (SELECT value->>0 i,value->>1 x FROM json_each(:a,'$[0]')),
q AS (SELECT count(*) n,count(distinct i) m,CASE WHEN count(x)=count(*) THEN total(x) END s FROM v),
p AS (SELECT min(key+1) FILTER(WHERE type='false') t,count(*) l FROM json_each(:a,'$[1]'))
SELECT CASE WHEN n!=m OR EXISTS(SELECT 1 FROM v WHERE x NOT BETWEEN 1 AND 4) THEN 'invalid'
ELSE json_array(n,s,exp(-0.103*s),coalesce(t,l),t IS NOT NULL) END FROM q,p;
-- C05
WITH t AS (SELECT a.key g,b.key i,c.value j FROM json_each(:a) a,json_each(a.value)b,json_each(b.value)c WHERE a.key<2 AND a.type='array'),
p AS (SELECT g,j,dense_rank() OVER(PARTITION BY g ORDER BY count(*) DESC) r FROM t GROUP BY g,j),
q AS (SELECT j,count(*) n,max(g=0) s,max(g=1) f FROM p WHERE r<=(:a->>2) GROUP BY j)
SELECT CASE WHEN json_array_length(:a,'$[0]')!=json_array_length(:a,'$[1]') OR (:a->>2)<=0 OR EXISTS(
 SELECT 1 FROM t GROUP BY g,i HAVING count(*)!=count(distinct j) OR count(*)>5 OR max(i=j) OR min(j)<0 OR max(j)>=json_array_length(:a,'$[0]'))
 THEN 'invalid' ELSE json_array(json_group_array(j ORDER BY j) FILTER(WHERE s),json_group_array(j ORDER BY j) FILTER(WHERE f),json_group_array(j ORDER BY j) FILTER(WHERE n=2)) END FROM q;
-- C06
WITH flow AS (SELECT i.key a,j.key b,j.value x FROM json_each(:a,'$[0]') i,json_each(i.value) j),
e AS (SELECT a,b FROM flow WHERE x>=(:a->>1)), t AS (SELECT b,sum(x) s,count(*) FILTER(WHERE x>=(:a->>1)) n FROM flow GROUP BY b)
SELECT CASE WHEN EXISTS(SELECT 1 FROM flow WHERE x IS NULL OR x<0 OR (a=b AND x!=0)) OR (:a->>1)<=0 THEN 'invalid' ELSE
json_group_array(json_array(s,n,(SELECT count(*) FROM e i JOIN e j ON i.b=j.a AND i.a!=j.b WHERE j.b=t.b)) ORDER BY b) END FROM t;
-- C07
WITH city AS (SELECT value FROM json_each(:a,'$[0]')),
v AS (SELECT value->>0 i,value->>1 j,json_type(value,'$[2]') h,value->>3 n FROM json_each(:a,'$[2]')),
s AS (SELECT total(n*(j=(:a->>1))) a,total(n*(i=(:a->>1))) b FROM v
WHERE i!=j AND h='true' AND ((:a->>3) OR (i IN city AND j IN city)))
SELECT CASE WHEN EXISTS(SELECT 1 FROM v WHERE h NOT IN ('true','false') OR h IS NULL OR n<0) THEN 'invalid'
ELSE json_array(a,b,a-b) END FROM s;
-- C09
WITH v AS (SELECT :a->>0 n,:a->>1 m,:a->>2 y)
SELECT CASE WHEN n<=0 OR min(m,y)<0 OR max(m,y)>n THEN 'invalid' ELSE
json_array(1.*max(0,y-m)/(n-m),1.*min(n-m,y)/(n-m)) END FROM v;
-- C23
WITH v AS (SELECT value->>0 i,value->>1 j FROM json_each(:a,'$[0]'))
SELECT CASE WHEN (:a->>1)<(:a->>2) OR (:a->>2)<0 OR NOT count(*) OR count(*)!=count(*) FILTER(WHERE i IN(0,1) AND j IN(0,1))
THEN 'invalid' ELSE json_array(avg(i),avg(j),1.*(:a->>2)/(:a->>1)) END FROM v;
-- C10
WITH v AS (SELECT value->>0 n,value->>1 g,value->>2 w FROM json_each(:a,'$[0]')),
r AS (SELECT CASE WHEN n>=(:a->>1) AND g='SSS' THEN 0 WHEN n>=(:a->>1) AND g='DDD' THEN 1 ELSE 2 END k,w,
g GLOB '[SD][SD][SD]' AND n>=0 AND w>0 ok FROM v)
SELECT CASE WHEN count(*)>0 AND count(*)=count(*) FILTER(WHERE ok) THEN json_array(
json_array(total(w*(k=0))/sum(w),total(w*(k=1))/sum(w),total(w*(k=2))/sum(w)),
json_array(-.151*json_extract(:a,'$[2][0]'),-.053*json_extract(:a,'$[2][1]'))) ELSE 'invalid' END FROM r;
-- C12
WITH v AS (SELECT :a->>0 m,json_extract(:a,'$[1][0]') a,json_extract(:a,'$[1][1]') b,:a->>2 e,:a->>3 t),
q AS (SELECT *,e*1./t p,(a*e+b*(t-e))*1./((a+b)*t) r FROM v)
SELECT CASE WHEN m NOT IN('shared','influence') OR min(a,b,e)<0 OR t<=0 OR a+b=0 OR e>t THEN 'invalid'
ELSE json_array(json_array(a*(t-e),a*e,b*e,b*(t-e)),json_array(iif(m='shared',r,p),iif(m='shared',r,1-p))) END FROM q;
-- C16
WITH v AS (SELECT value->>0 a,value->>1 b,value->>2 x,value->>3 y,
(value->>5)<(value->>4) less,(value->>7)>(value->>6) lonely,:a->>1 t FROM json_each(:a,'$[0]'))
SELECT CASE WHEN NOT count(*) OR min(a)<45 OR min(t)<45 OR max(a>b) THEN 'invalid' ELSE
json_array(avg(y) FILTER(WHERE b>=t)-avg(x) FILTER(WHERE a>=t),avg(y-x) FILTER(WHERE a>=t),
avg(y-x) FILTER(WHERE a>=t AND less),avg(y-x) FILTER(WHERE a>=t AND lonely)) END FROM v;
-- C15
WITH v AS (SELECT value->>0 r,value->>1 f FROM json_each(:a,'$[0]')),
w AS (SELECT count(distinct r) FILTER(WHERE f>=1+(r='child'))+(:a->>1) d,
count(*)=count(*) FILTER(WHERE r IN('child','club') AND f IN(0,1,2)) AND count(*)>0 ok FROM v)
SELECT CASE WHEN ok AND (:a->>1) BETWEEN 0 AND 9 AND (:a->>2) IN (0,1) THEN
json_array(d,CASE WHEN d<11 THEN 6+2*(:a->>2)-2*d END) ELSE 'invalid' END FROM w;
-- C11
WITH p AS (SELECT a.key i,a.value->>1 g,a.value->>2 y,avg(b.value) t,count(b.value) n,
count(*)=5 AND count(*)=count(*) FILTER(WHERE b.type='null' OR b.value IN (1,2,3,4)) ok
FROM json_each(:a,'$[0]') a,json_each(a.value,'$[0]') b GROUP BY a.key)
SELECT CASE WHEN EXISTS(SELECT 1 FROM p WHERE NOT ok OR g NOT IN (0,1) OR y NOT IN (0,1)) THEN 'invalid'
ELSE json_array(avg(t),avg(y),(avg(y) FILTER(WHERE g=0)+avg(y) FILTER(WHERE g=1))/2.) END FROM p WHERE n>=3;
