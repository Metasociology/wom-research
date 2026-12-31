-- rule 1/C07.moves
WITH t AS @rows('$[0]'),r AS (SELECT j->>0 a,j->>1 b,j->>2 g,j->>3 n FROM t),u AS (SELECT * FROM r WHERE a!=b AND (@null(:a->1) OR g=(:a->>1))),
p AS (SELECT p,@int((SELECT total(n) FROM u WHERE b=p)) i,@int((SELECT total(n) FROM u WHERE a=p)) o FROM (SELECT a p FROM r UNION SELECT b FROM r))
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND (@null(:a->1) OR @name(:a->1))) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,4) AND @name(j->0) AND @name(j->1) AND @name(j->2) AND @whole(j->3)))
 OR NOT(@null(:a->1) OR EXISTS(SELECT 1 FROM r WHERE g=(:a->>1))) THEN 'reject' ELSE (SELECT json_group_array(json_array(p,i,o,i-o)) FROM (SELECT * FROM p ORDER BY p)) END;
-- rule 1/C07.position
WITH t AS @rows('$[0]'),r AS (SELECT i,j->>0 p,j->>1 h,j->>2 a,j->>3 d FROM t)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR NOT EXISTS(SELECT 1 FROM t) OR EXISTS(SELECT 1 FROM t WHERE NOT(@arr(j,4) AND @name(j->0) AND @whole(j->1) AND @whole(j->2) AND @whole(j->3))) OR (SELECT count(*)!=count(DISTINCT p) FROM r) THEN 'reject'
ELSE json_object('residents',(SELECT json_group_array(p) FROM (SELECT p FROM r WHERE h=(SELECT max(h) FROM r) ORDER BY p)),'arrivals',(SELECT json_group_array(p) FROM (SELECT p FROM r WHERE a=(SELECT max(a) FROM r) ORDER BY p)),
 'departures',(SELECT json_group_array(p) FROM (SELECT p FROM r WHERE d=(SELECT max(d) FROM r) ORDER BY p)),'net',(SELECT json_group_array(json_array(p,@int(a-d))) FROM (SELECT * FROM r ORDER BY i))) END;
-- rule 1/C09.composition
WITH r AS @rows('$[0]'),v AS (SELECT j->>2 s,1-(j->>1) g,j->>3 y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @name(j->2) AND @bit(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject' ELSE @compare(v) END;
-- rule 1/C09.pathway
-- Near one the differences lose their digits in floats. They are taken from the numbers as written and rounded once.
-- f holds the terms of 1+2abc-a*a-b*b-c*c+1e-12, l their digits in groups of four, the first at 1e-1100. s goes down from the highest group until the sign is sure.
WITH RECURSIVE q AS MATERIALIZED (SELECT :a->0 a,:a->1 c,:a->2 b WHERE @arr(:a,3) AND @range(:a->0,-1,1) AND @range(:a->1,-1,1) AND @range(:a->2,-1,1) AND abs(:a->>0)<1),
f(w,x,y,z) AS (SELECT 1,1.0,1.0,1.0 FROM q UNION ALL SELECT 2,a,b,c FROM q UNION ALL SELECT -1,a,a,1.0 FROM q UNION ALL SELECT -1,b,b,1.0 FROM q UNION ALL SELECT -1,c,c,1.0 FROM q UNION ALL SELECT 1,1e-12,1.0,1.0 FROM q),
d AS MATERIALIZED (SELECT CASE WHEN (0.0+x<0)+(0.0+y<0)+(0.0+z<0) IN (1,3) THEN -w ELSE w END w,@digits(x) x,@digits(y) y,@digits(z) z FROM f WHERE 0.0+x!=0 AND 0.0+y!=0 AND 0.0+z!=0),
m AS MATERIALIZED (SELECT w,@whole_(x) x,@whole_(y) y,@whole_(z) z,1100+@power(x)+@power(y)+@power(z) p FROM d),e(k,d) AS (VALUES(0,1),(1,10000),(2,100000000),(3,1000000000000),(4,10000000000000000)),
l AS MATERIALIZED (SELECT p/4+i.k+j.k+h.k k,sum(w*(x/i.d%10000)*(y/j.d%10000)*(z/h.d%10000)*CASE p%4 WHEN 0 THEN 1 WHEN 1 THEN 10 WHEN 2 THEN 100 ELSE 1000 END) v FROM m,e i,e j,e h GROUP BY 1),
s(k,v) AS (SELECT 300,0 FROM q UNION ALL SELECT k-1,v*10000+coalesce((SELECT l.v FROM l WHERE l.k=s.k-1),0) FROM s WHERE k>0 AND abs(v)<=100000000000000),
t(g,v,u) AS (SELECT 0,c,1.0 FROM q UNION ALL SELECT 0,a,@minus_text(b) FROM q UNION ALL SELECT 1,b,1.0 FROM q UNION ALL SELECT 1,a,@minus_text(c) FROM q UNION ALL SELECT 2,1.0,1.0 FROM q UNION ALL SELECT 2,a,@minus_text(a) FROM q),
n AS MATERIALIZED @exact(t),r AS (SELECT max(CASE g WHEN 0 THEN s END) d,max(CASE g WHEN 1 THEN s END) e,max(CASE g WHEN 2 THEN s END) o FROM n)
SELECT coalesce((SELECT json_object('direct',@real(d/o),'second',@real(e/o),'through',@real(a*(e/o))) FROM q,r WHERE (SELECT v FROM s ORDER BY k LIMIT 1)>=0),'reject');
