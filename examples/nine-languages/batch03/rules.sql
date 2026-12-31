-- rule 1/C01.project
WITH RECURSIVE r AS MATERIALIZED @rows('$[0]'),
ok AS MATERIALIZED (SELECT @arr(:a,2) AND @list(:a->0) AND @whole(:a->1) AND NOT EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @name(j->1) AND @whole(j->2)))
 AND NOT EXISTS(SELECT 1 FROM r GROUP BY j->>0,j->>1,j->>2 HAVING count(*)>1) ok),
crew AS MATERIALIZED (SELECT DISTINCT j->>0 c,j->>1 p FROM r WHERE (SELECT ok FROM ok) AND (j->>2) BETWEEN (:a->>1)-2 AND (:a->>1)),
comp AS MATERIALIZED (SELECT c,row_number() OVER(ORDER BY c)-1 i FROM (SELECT DISTINCT c FROM crew)),
size AS MATERIALIZED (SELECT count(*) n FROM comp),
e AS MATERIALIZED (SELECT a.i i,b.i j,count(*) w FROM crew x JOIN crew y USING(p) JOIN comp a ON a.c=x.c JOIN comp b ON b.c=y.c WHERE x.c!=y.c AND (SELECT n FROM size)<=12 GROUP BY 1,2),
seen(i) AS (SELECT min(i) FROM e UNION SELECT e.j FROM seen JOIN e USING(i)),
d AS MATERIALIZED (SELECT DISTINCT i FROM e WHERE NOT EXISTS(SELECT i FROM e EXCEPT SELECT i FROM seen)),
cnt AS MATERIALIZED (SELECT count(*) n FROM d),
-- The coefficients of det(tI-M) and of adj(tI-M)1, multiplied by factorials so that nothing has to be divided.
-- Step k holds k! times the k-th matrix of Faddeev and Leverrier in rows [16i+j, group, value], and the coefficient under key -1.
fad(k,b) AS (SELECT 0,(SELECT json_group_array(json_array(g,l,v)) FROM (SELECT 17*i g,0 l,1 v FROM d UNION ALL SELECT -1,0,1)) FROM cnt WHERE n>0 UNION ALL
 SELECT k+1,(WITH p AS MATERIALIZED (SELECT value->>0 g,value->>1 l,value->>2 v FROM json_each(fad.b) WHERE (value->>0)>=0),
  a AS MATERIALIZED (SELECT 16*e.i+(g&15) g,l,sum(w*v) v FROM p JOIN e ON e.j=g>>4 GROUP BY 1,2),
  c AS MATERIALIZED (SELECT l,-sum(v) v FROM a WHERE (g>>4)=(g&15) GROUP BY l),
  m0 AS MATERIALIZED (SELECT g,l,sum(v) v FROM (SELECT g,l,(fad.k+1)*v v FROM a UNION ALL SELECT 17*d.i,l,v FROM d,c UNION ALL SELECT -1,l,v FROM c) GROUP BY 1,2),
  m1 AS MATERIALIZED @pass(m0),m2 AS MATERIALIZED @pass(m1),m3 AS MATERIALIZED @pass(m2)
  SELECT json_group_array(json_array(g,l,v)) FROM m3 WHERE v!=0) FROM fad,cnt WHERE k<n),
fact(k,f) AS (SELECT n,1 FROM cnt UNION ALL SELECT k-1,f*k FROM fact WHERE k>0),
raw AS MATERIALIZED (SELECT k,x.value->>0 g,x.value->>1 l,x.value->>2 v FROM fad,json_each(fad.b) x),
c0 AS MATERIALIZED (SELECT (SELECT n FROM cnt)-k g,l+16 l,v*f v FROM raw JOIN fact USING(k) WHERE g=-1),c1 AS MATERIALIZED @pass(c0),c2 AS MATERIALIZED @pass(c1),c3 AS MATERIALIZED @pass(c2),
coef AS MATERIALIZED (SELECT DISTINCT g e,(SELECT @dense((SELECT l,v FROM c3 y WHERE y.g=x.g))) h FROM c3 x),
zero AS MATERIALIZED (SELECT @dense((SELECT 0 l,0 v)) z),
newton(e,t,p,q,stride,done) AS (
 SELECT n,(SELECT @dense((SELECT 16 l,max(s) v FROM (SELECT sum(w) s FROM e GROUP BY i)))),(SELECT h FROM coef WHERE coef.e=n),z,2,0 FROM cnt,zero WHERE n>0
 UNION ALL
 SELECT CASE WHEN x.e>0 THEN x.e-1 ELSE n END,
  CASE WHEN x.e>0 THEN x.t ELSE (WITH s0 AS (SELECT s.p*(CASE WHEN s.p<0 THEN 1 ELSE x.stride END)/s.q r FROM (SELECT @value(x.p) p,@value(x.q) q) s),
    s1 AS (SELECT abs(r) a,CASE WHEN r<0 THEN 1 ELSE -1 END sg,CASE WHEN r=0 THEN 0 ELSE CAST(floor(ln(abs(r))/ln(1e8)) AS INTEGER) END u FROM s0),
    s2 AS (SELECT sg,u,a/pow(1e8,u) y FROM s1),s3 AS (SELECT sg,u,CAST(y AS INTEGER) d0,(y-CAST(y AS INTEGER))*1e8 y FROM s2),s4 AS (SELECT sg,u,d0,CAST(y AS INTEGER) d1,CAST((y-CAST(y AS INTEGER))*1e8 AS INTEGER) d2 FROM s3),
    m0 AS MATERIALIZED (SELECT 0 g,l,sum(v) v FROM (SELECT key l,value v FROM json_each(x.t) UNION ALL SELECT u+16,sg*d0 FROM s4 UNION ALL SELECT u+15,sg*d1 FROM s4 UNION ALL SELECT u+14,sg*d2 FROM s4) WHERE l>=0 GROUP BY l),
    m1 AS MATERIALIZED @pass(m0),m2 AS MATERIALIZED @pass(m1),m3 AS MATERIALIZED @pass(m2) SELECT @dense(m3)) END,
  CASE WHEN x.e>0 THEN @muladd(x.p,x.t,(SELECT h FROM coef WHERE coef.e=x.e-1)) ELSE (SELECT h FROM coef WHERE coef.e=n) END,
  CASE WHEN x.e>0 THEN @muladd(x.q,x.t,x.p) ELSE (SELECT z FROM zero) END,
  CASE WHEN x.e=0 AND @value(x.p)<0 THEN 1 ELSE x.stride END, -- a double step went past the leading root
  x.e=0 AND abs(coalesce(@value(x.p),0)*x.stride/@value(x.q))<=1e-70
  FROM newton x,cnt WHERE NOT x.done),
root AS MATERIALIZED (SELECT t FROM newton WHERE done),
v0 AS MATERIALIZED (SELECT 16*((SELECT n FROM cnt)-1-k)+(g>>4) g,l+16 l,sum(v)*(f/(SELECT n FROM cnt)) v FROM raw JOIN fact USING(k) WHERE g>=0 AND k<(SELECT n FROM cnt) GROUP BY 1,2),
v1 AS MATERIALIZED @pass(v0),v2 AS MATERIALIZED @pass(v1),v3 AS MATERIALIZED @pass(v2),
vec AS MATERIALIZED (SELECT DISTINCT g,(SELECT @dense((SELECT l,v FROM v3 y WHERE y.g=x.g))) h FROM v3 x),
walk(i,e,h) AS (SELECT i,n,z FROM d,cnt,zero UNION ALL SELECT i,e-1,@muladd(h,(SELECT t FROM root),coalesce((SELECT vec.h FROM vec WHERE g=16*(e-1)+i),(SELECT z FROM zero))) FROM walk WHERE e>0),
y AS MATERIALIZED (SELECT i,@value(h) y FROM walk WHERE e=0)
SELECT CASE WHEN NOT ok OR n NOT BETWEEN 1 AND 12 THEN 'reject' ELSE json_object('shared',(SELECT json_group_array(json_array(p,q,w)) FROM (SELECT a.c p,b.c q,w FROM e JOIN comp a ON a.i=e.i JOIN comp b ON b.i=e.j WHERE e.i<e.j ORDER BY a.i,b.i)),
 'centrality',CASE WHEN EXISTS(SELECT i FROM e EXCEPT SELECT i FROM seen) THEN NULL ELSE (SELECT json_group_array(json_array(c,@real(coalesce(v,0.0)))) FROM (SELECT c,y/(SELECT max(y) FROM y) v FROM comp LEFT JOIN y USING(i) ORDER BY i)) END) END FROM ok,size;
-- rule 1/C02.status
WITH RECURSIVE c AS (SELECT key m,:a->fullkey j,fullkey f FROM json_each(:a,'$[0]')),
p AS MATERIALIZED (SELECT m,k.key s,:a->k.fullkey j FROM c,json_each(:a,c.f) k WHERE @list(c.j)),
ok AS MATERIALIZED (SELECT @arr(:a,2) AND @list(:a->0) AND @range(:a->1,0,1e9) AND NOT EXISTS(SELECT 1 FROM c WHERE NOT @list(j)) AND NOT EXISTS(SELECT 1 FROM p WHERE NOT @name(j)) AND NOT EXISTS(SELECT 1 FROM p GROUP BY m,j->>'$' HAVING count(*)>1) ok),
who AS MATERIALIZED (SELECT a,row_number() OVER(ORDER BY a)-1 i,count(*) OVER() n FROM (SELECT DISTINCT j->>'$' a FROM p) WHERE (SELECT ok FROM ok)),
b AS MATERIALIZED (SELECT DISTINCT x.i i,y.i j FROM p s JOIN p t ON s.m=t.m AND s.s<t.s JOIN who x ON x.a=s.j->>'$' JOIN who y ON y.a=t.j->>'$'),
-- Elimination in the order of the names. The matrix is one JSON array with 13 cells a row, the last for the right side.
g(k,n,m,ok) AS (SELECT 0,(SELECT n FROM who LIMIT 1),(SELECT json_group_array(@real(CASE WHEN j=12 THEN 1.0 ELSE (i=j)-(:a->>1)*EXISTS(SELECT 1 FROM b WHERE b.i=u.i AND b.j=u.j) END)) FROM (SELECT x.value i,y.value j FROM json_each('[0,1,2,3,4,5,6,7,8,9,10,11]') x,json_each('[0,1,2,3,4,5,6,7,8,9,10,11,12]') y ORDER BY 1,2) u),1
 WHERE (SELECT max(n) FROM who)<=12
 UNION ALL SELECT k+1,n,(SELECT json_group_array(@real(v)) FROM (SELECT CASE WHEN x.key/13=g.k OR f.value=0 THEN x.value ELSE x.value-f.value/(g.m->>(14*g.k))*q.value END v
   FROM json_each(g.m) x JOIN json_each(g.m) f ON f.key=x.key/13*13+g.k JOIN json_each(g.m) q ON q.key=g.k*13+x.key%13 ORDER BY x.key)),1
  FROM g WHERE k<n AND ok AND (m->>(14*k))>1e-12)
SELECT coalesce((SELECT json_group_array(json_array(a,@real((m->>(13*i+12))/(m->>(14*i))),(SELECT count(*) FROM b WHERE b.i=who.i))) FROM (SELECT * FROM who ORDER BY i) who JOIN g ON k=g.n HAVING count(*)>0),'reject');
