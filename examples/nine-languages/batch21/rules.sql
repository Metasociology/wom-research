-- rule 1/R13.forward
WITH r AS @rows('$[0]'),t AS (SELECT j->>2 s,(j->>1)!=(:a->>1) g,1.0*(j->>3) y FROM r WHERE NOT @null(j->3) AND (j->>1) IN (:a->>1,:a->>2))
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @name(:a->1) AND @name(:a->2) AND (:a->>1)!=(:a->>2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @name(j->1) AND @upto(j->2,5) AND (@null(j->3) OR @upto(j->3,5)))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_set(@compare(t),'$.missing',(SELECT count(*) FROM r WHERE @null(j->3))) END;
-- rule 1/R13.reverse
WITH r AS @rows('$[0]'),t AS (SELECT j->>1 s,(j->>2)=0 g,1.0*((j->>3)=(:a->>1)) y FROM r WHERE NOT @null(j->3))
SELECT CASE WHEN NOT(@arr(:a,2) AND @list(:a->0) AND @name(:a->1)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @name(j->1) AND @upto(j->2,5) AND (@null(j->3) OR @name(j->3)))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject'
ELSE json_set(@compare(t),'$.missing',(SELECT count(*) FROM r WHERE @null(j->3))) END;
-- rule 1/R13.published
-- Table 1, printed page 1606, in thousandths. m is 1 for p < .05 against the community response.
WITH t(o,v,n,m) AS (VALUES('substances','expressive',129,1),('substances','utilitarian',80,0),('substances','theistic',-211,1),('trouble','expressive',203,1),('trouble','utilitarian',77,0),('trouble','theistic',-226,1),('volunteering','expressive',-305,1),('volunteering','utilitarian',-303,1),('volunteering','theistic',27,0),
('substances','community',0,NULL),('trouble','community',0,NULL),('volunteering','community',0,NULL)),z AS (SELECT x.n-y.n n,CASE WHEN x.m IS NULL OR y.m IS NULL THEN coalesce(x.m,y.m) END m FROM t x JOIN t y USING(o) WHERE @arr(:a,3) AND @name(:a->0) AND @name(:a->1) AND @name(:a->2) AND o=(:a->>0) AND x.v=(:a->>1) AND y.v=(:a->>2) AND x.v!=y.v)
SELECT coalesce((SELECT json_object('ratio',@real(exp(n/1000.0)),'differs',@tri(m)) FROM z),'reject');
-- rule 1/R13.second
-- Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
WITH t(p,a,b,c,d,e,f,g) AS (VALUES('expressivist',1106,'***',876,'***',25,'','***'),('utilitarian',534,'**',848,'***',205,'','**'),('theistic',553,'**',733,'**',1242,'***','***'),('moral relativist',225,'',-120,'',-391,'**','***'),('friends using substances',-9,'',-81,'',15,'',''),('friends in trouble',-6,'',-172,'',-67,'',''),
('friends volunteering',49,'',-20,'',82,'',''),('friends of the same religion',18,'',-40,'',58,'',''),('adult network closure',-162,'**',-168,'*',61,'','**'),('dating',35,'',34,'',-150,'',''),('number of friends',177,'',270,'*',-28,'',''))
SELECT coalesce((SELECT json_object('expressive',json_array(@real(a/1000.0),b),'utilitarian',json_array(@real(c/1000.0),d),'theistic',json_array(@real(e/1000.0),f),'joint',g) FROM t WHERE @arr(:a,1) AND @name(:a->0) AND p=(:a->>0)),'reject');
