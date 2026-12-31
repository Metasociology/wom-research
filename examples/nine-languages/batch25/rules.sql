-- Fourteen comparisons of health studies. Each part has the domain, THEN and the query. The query runs only inside the domain.
--! each(x) = (SELECT key i,$x->fullkey j FROM json_each($x))
--! all(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @each($x) WHERE NOT coalesce(($c),0)))
-- The same for a list inside a list. Its items are e, because j inside a query that also makes a j is not the outer one.
--! every(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM (SELECT key i,$x->fullkey e FROM json_each($x)) WHERE NOT coalesce(($c),0)))
-- Name k, value z and type t of an object. A list is JSON text in z. No name is empty and every value fits c.
--! items(x) = (SELECT key k,value z,type t FROM json_each($x))
--! table(x,c) = (json_type($x) IS 'object' AND NOT EXISTS(SELECT 1 FROM @items($x) WHERE k='' OR NOT coalesce(($c),0)))
--! count(x,m,n) = (@upto($x,$n) AND ($x->>'$')>=$m)
--! signed(x,n) = (@range($x,-$n,$n) AND ($x->>'$')=CAST(($x->>'$') AS INTEGER))
--! w(x,k) = CAST($x->>$k AS INTEGER)
--! text(x) = (json_type($x) IS 'text')
--! of(x,l) = (@text($x) AND ($x->>'$') IN $l)
--! wide(x) = @range($x,-1e300,1e300)
--! mark(x) = (@arr($x,2) AND @wide($x->0) AND @of($x->1,('','*','**','***')))
-- A number with few decimals times t, as a whole number.
--! decimal(x,t) = (@range($x,-1e6,1e6) AND round(($x->>'$')*$t)/$t=($x->>'$'))
--! t(x,k,t) = CAST(round(($x->>$k)*$t) AS INTEGER)
--! half_up(a,b) = ((2*($a)+($b))/(2*($b)))
-- rule 2/contrast.H01
-- part marks
@arr(:a,1) AND @arr(:a->0,4) AND @all(:a->0,@mark(j))
THEN
SELECT json_array(@bool(s),@bool(a),@bool(b),@bool(c),NULL,json_object('1a',@tri(CASE WHEN a AND b THEN 1 END),'1b',@tri(CASE WHEN a AND b THEN 0 END))) FROM (SELECT max(m) FILTER(WHERE i=0) s,max(x>0 AND m) FILTER(WHERE i=1) a,max(x>0 AND m) FILTER(WHERE i=2) b,max(x>0 AND m) FILTER(WHERE i=3) c FROM (SELECT i,j->>0 x,(j->>1)!='' m FROM @each(:a->0)))
-- rule 2/contrast.H03
-- part deficit
@arr(:a,1) AND @arr(:a->0,6) AND @all(:a->0,@decimal(j,1e5))
THEN
SELECT json_array(@bool((v->>0)<0 AND (v->>1)<0 AND (v->>2)>0),@real((@t(v,2,1e5)+@t(v,3,1e5))/1e5),@bool((v->>4)<0),@bool((v->>5)>0)) FROM (SELECT :a->0 v)
-- part family
@arr(:a,1) AND @arr(:a->0,2) AND @all(:a->0,@whole(j))
THEN
SELECT CAST(@w(:a->0,1)-@w(:a->0,0) AS TEXT)
-- rule 2/contrast.H07
-- part means
@arr(:a,1) AND @arr(:a->0,4) AND @all(:a->0,@decimal(j,1e6))
THEN
SELECT json_array(@real(a/1e6),@real(b/1e6),@bool(abs(b)>abs(a))) FROM (SELECT @t(v,1,1e6)-@t(v,0,1e6) a,@t(v,3,1e6)-@t(v,2,1e6) b FROM (SELECT :a->0 v))
-- part lost
@arr(:a,1) AND @arr(:a->0,3) AND @upto(:a->0->0,10000000) AND @range(:a->0->1,0,100) AND @range(:a->0->2,0,100)
THEN
SELECT json_array(@w(:a->0,0),@real(:a->0->>1),@real(:a->0->>2),NULL)
-- rule 2/contrast.H10
-- part dimensions
@arr(:a,1) AND @arr(:a->0,5) AND @all(:a->0,CASE WHEN i<3 THEN @whole(j) ELSE @number(j) END)
THEN
SELECT json_array(a+b+c,@bool(p>0 AND q<0),@bool(abs(p)<1 AND abs(q)<1),NULL,CASE WHEN a=5 AND b=3 AND c=5 THEN json_array('PRQ','NRQ','shared_activities') END) FROM (SELECT @w(v,0) a,@w(v,1) b,@w(v,2) c,v->>3 p,v->>4 q FROM (SELECT :a->0 v))
-- rule 2/contrast.H13
-- part single
@arr(:a,2)
THEN
SELECT CASE WHEN coalesce(@mark(:a->0) AND @of(:a->1,('IRR','B')) AND ((:a->>1)='B' OR (:a->0->>0)>0),0) THEN (SELECT json_array(u,@real(x),m,CASE WHEN x=l THEN 'equal' WHEN x>l THEN 'above' ELSE 'below' END,NULL) FROM (SELECT :a->>1 u,:a->0->>0 x,:a->0->>1 m,(:a->>1)='IRR' l)) ELSE 'null' END
-- part pairs
@arr(:a,1) AND @table(:a->0,CASE t WHEN 'array' THEN @mark(z) AND k GLOB '[MF]/*' AND (k GLOB '*/B' OR k GLOB '*/IRR' AND (z->>0)>0) END) AND NOT EXISTS(SELECT 1 FROM @items(:a->0) WHERE k GLOB 'M*' AND 'F'||substr(k,2) NOT IN (SELECT k FROM @items(:a->0)))
THEN
SELECT json_group_object(substr(x.k,3),json_array(x.z->>1,y.z->>1,NULL)) FROM @items(:a->0) x JOIN @items(:a->0) y ON y.k='F'||substr(x.k,2) WHERE x.k GLOB 'M*'
-- rule 2/contrast.H15
--! site(x,m,n) = (@arr($x,4) AND @count($x->0,$m,$n) AND @of($x->1,('street','park','high','center')) AND (@null($x->2) OR @count($x->2,1,50)) AND @upto($x->3,6))
-- A total stands for the park. It must leave one person for every blank, or equal the sum when nothing is blank.
--! town(x,t) = (@all($x,@site(j,1,26)) AND json_array_length($x)>0 AND (SELECT count(*)=count(DISTINCT @w(j,0)) FROM @each($x)) AND (@null($t) OR @count($t,1,50) AND (SELECT CASE WHEN count(*)=0 THEN 0 WHEN count(j->>2)<count(*) THEN ($t->>'$')>=total(j->>2)+count(*)-count(j->>2) ELSE ($t->>'$')=sum(j->>2) END FROM @each($x) WHERE (j->>1)='park')))
--! places(x,joined,t) = (SELECT *,CASE WHEN p='park' AND total IS NOT NULL THEN total WHEN blank=0 THEN known END people FROM (SELECT p,$t total,count(*) n,sum(k) marks,count(*) FILTER(WHERE k>2) busy,CAST(total(m) AS INTEGER) known,count(*)-count(m) blank,CAST(total(k*m) AS INTEGER) felt,CAST(total(k) FILTER(WHERE m IS NULL) AS INTEGER) rest FROM (SELECT CASE WHEN $joined AND (j->>1)='center' THEN 'high' ELSE j->>1 END p,@w(j,2) m,@w(j,3) k FROM @each($x)) GROUP BY p))
-- part sites
@arr(:a,3) AND @flag(:a->1) AND @town(:a->0,:a->2)
THEN
SELECT json_group_object(p,json_array(n,marks,@real(1.0*marks/n),busy,known,blank,@real(1.0*people/n))) FROM @places(:a->0,:a->>1,@w(:a,2))
-- part figure
@arr(:a,3) AND @flag(:a->1) AND @town(:a->0,:a->2)
THEN
SELECT json_group_object(p,json_array(@real(@half_up(100*marks,n)/100.0),@real(@half_up(10*people,n)/10.0))) FROM @places(:a->0,:a->>1,@w(:a,2))
-- part people
@arr(:a,2) AND @town(:a->0,:a->1) AND (@null(:a->1) OR (SELECT count(*)-count(j->>2)=1 FROM @each(:a->0) WHERE (j->>1)='park'))
THEN
SELECT json_group_object(p,json_array(CASE WHEN people IS NOT NULL THEN felt+rest*(people-known) END,people)) FROM @places(:a->0,1,@w(:a,1))
-- part layout
--! words(x) = (@all($x,@arr(j,3) AND @range(j->0,-1e6,1e6) AND @range(j->1,-1e6,1e6) AND @text(j->2)) AND json_array_length($x)>0)
--! number_word(t) = ($t!='' AND $t NOT GLOB '*[^0-9]*')
--! at(k) = (SELECT x FROM c WHERE k=$k)
@arr(:a,1) AND @arr(:a->0,2) AND @words(:a->0->0) AND @words(:a->0->1)
THEN
WITH w AS MATERIALIZED (SELECT 0 p,i,j->>0 x,j->>1 y,j->>2 t FROM @each(:a->0->0) UNION ALL SELECT 1,i,j->>0,j->>1,j->>2 FROM @each(:a->0->1)),
heads(k,t) AS (VALUES(0,'A'),(1,'B'),(2,'C'),(3,'D'),(4,'E'),(5,'F'),(6,'SUM'),(7,'Participants'),(8,'Gathering/interview')),
h AS MATERIALIZED (SELECT k,count(x) n,max(x) x,max(y) y FROM heads LEFT JOIN w ON w.t=heads.t AND p=0 GROUP BY k),
u AS MATERIALIZED (SELECT a.x ax,a.y ay,(z.x-a.x)/6.0 ux,(z.y-a.y)/6.0 uy FROM h a,h z WHERE a.k=0 AND z.k=6),
-- Moves A to zero and turns the page so that one step to the right is the distance of two columns.
v AS MATERIALIZED (SELECT p,i,t,((x-ax)*ux+(y-ay)*uy)/(ux*ux+uy*uy) x,((y-ay)*ux-(x-ax)*uy)/(ux*ux+uy*uy) y FROM w,u),
c AS MATERIALIZED (SELECT k,v.x x,v.y y FROM heads JOIN v ON v.t=heads.t AND p=0),
l AS MATERIALIZED (SELECT x FROM v WHERE p=0 AND t='location' AND x<@at(7)),
fine AS MATERIALIZED (SELECT coalesce((SELECT min(n)=1 AND max(n)=1 FROM h) AND (SELECT ux*ux+uy*uy>0 FROM u) AND (SELECT count(*)=7 FROM c WHERE k<7 AND abs(x-k)<.2 AND abs(y)<.15) AND (SELECT count(*)=1 AND max(x)<@at(7)-1 FROM l) AND @at(7)<-1 AND @at(6)+2<@at(8),0) ok),
a AS MATERIALIZED (SELECT p,i,CAST(t AS INTEGER) site,v.y y FROM fine,v,l WHERE ok AND @number_word(t) AND abs(v.x-l.x)<.2 AND (p=1 OR v.y>.2)),
r AS MATERIALIZED (SELECT a.p,a.i,v.x x,v.t t FROM a JOIN v ON v.p=a.p AND abs(v.y-a.y)<.16),
cell AS MATERIALIZED (SELECT p,i,k,count(*)=1 AND min(@number_word(t)) good,CAST(max(t) AS INTEGER) q FROM r JOIN c ON k<8 AND abs(r.x-c.x)<.2 GROUP BY p,i,k),
place AS MATERIALIZED (SELECT p,i,group_concat(t,' ' ORDER BY r.x) s FROM r JOIN c ON k=8 AND abs(r.x-c.x)<1.28 GROUP BY p,i),
found AS MATERIALIZED (SELECT p,i,site,CASE (SELECT s FROM place o WHERE o.p=a.p AND o.i=a.i) WHEN 'Public park' THEN 'park' WHEN 'Park (in high-rise)' THEN 'high' WHEN 'Senior center' THEN 'center' WHEN 'Neighborhood street' THEN 'street' END kind,
 (SELECT q FROM cell o WHERE o.p=a.p AND o.i=a.i AND k=7) people,(SELECT q FROM cell o WHERE o.p=a.p AND o.i=a.i AND k=6) total,(SELECT count(*) FROM cell o WHERE o.p=a.p AND o.i=a.i AND k<6) marks,(SELECT min(good AND (k>5 OR q=1)) FROM cell o WHERE o.p=a.p AND o.i=a.i) good FROM a)
SELECT CASE WHEN (SELECT count(DISTINCT p) FROM a)!=2 OR EXISTS(SELECT 1 FROM found WHERE NOT coalesce(good AND site<1000000000 AND kind IS NOT NULL AND total=marks AND coalesce(people BETWEEN 1 AND 50,1),0)) THEN 'reject' ELSE (SELECT json_group_array(json_array(site,kind,people,total) ORDER BY site,p,i) FROM found) END
-- part agree
--! read(x) = (SELECT i,@w(j,0) s,j->>1 p,@w(j,2) n,@w(j,3) k FROM @each($x))
--! ids(q) = json((SELECT json_group_array(s ORDER BY s) FROM (SELECT DISTINCT s FROM $q)))
@arr(:a,2) AND @all(:a->0,@site(j,0,999999999)) AND @all(:a->1,@site(j,0,999999999)) AND (SELECT count(*)=count(DISTINCT s) FROM @read(:a->1)) AND NOT EXISTS(SELECT 1 FROM @read(:a->0) x JOIN @read(:a->0) y ON y.i=x.i+1 WHERE x.s>y.s)
THEN
WITH a AS MATERIALIZED @read(:a->0),b AS MATERIALIZED @read(:a->1)
SELECT CASE WHEN (SELECT count(*)!=(SELECT count(*) FROM b) OR count(*)!=count(DISTINCT s) FROM a) OR EXISTS(SELECT 1 FROM a WHERE s NOT IN (SELECT s FROM b))
 THEN json_array('sites',(SELECT count(*) FROM a),(SELECT count(*) FROM b),@ids(b WHERE s NOT IN (SELECT s FROM a)),@ids(a WHERE s NOT IN (SELECT s FROM b)),@ids(a GROUP BY s HAVING count(*)>1))
 ELSE coalesce((SELECT json_array('cell',s,CASE f WHEN 1 THEN 'place' WHEN 2 THEN 'participants' ELSE 'SUM' END,json(x),json(y)) FROM (SELECT a.i,a.s,f,CASE f WHEN 1 THEN json_quote(a.p) WHEN 2 THEN json_quote(a.n) ELSE json_quote(a.k) END x,CASE f WHEN 1 THEN json_quote(b.p) WHEN 2 THEN json_quote(b.n) ELSE json_quote(b.k) END y FROM a JOIN b ON b.s=a.s CROSS JOIN (SELECT 1 f UNION ALL SELECT 2 UNION ALL SELECT 3)) WHERE x!=y ORDER BY i,f LIMIT 1),'null') END
-- rule 2/contrast.H16
-- part visits
@arr(:a,1) AND @arr(:a->0,3) AND @wide(:a->0->0) AND @of(:a->0->1,('','*','**','***')) AND @of(:a->0->2,('2weeks','12months'))
THEN
SELECT json_array(@bool((:a->0->>0)<0),@bool((:a->0->>1)!=''),:a->0->>2)
-- rule 2/contrast.H22
--! five(x) = (@arr($x,5) AND @all($x,@arr(j,2) AND @wide(j->0) AND @of(j->1,('','+','*','**','***'))))
--! signs(x,more) = json((SELECT json_array(@bool(max((j->>0)<0)),@bool(max((j->>0)>0))) FROM @each($x) WHERE (j->>1) LIKE '*%' OR $more AND (j->>1)='+'))
-- part domains
@arr(:a,2)
THEN
SELECT CASE WHEN @five(:a->0) AND @flag(:a->1) THEN @signs(:a->0,(:a->>1)) ELSE 'null' END
-- part tally
@arr(:a,1) AND @table(:a->0,t IN ('true','false'))
THEN
SELECT json_array(count(*) FILTER(WHERE t='true'),count(*) FILTER(WHERE t='false')) FROM @items(:a->0)
-- part groups
@arr(:a,2) AND @table(:a->0,CASE t WHEN 'array' THEN @five(z) END) AND @table(:a->1,t IN ('true','false'))
THEN
SELECT json_group_object(r.k,json_array(@signs(r.z,0),@signs(r.z,1),json(coalesce(s.t,'null')))) FROM @items(:a->0) r LEFT JOIN @items(:a->1) s ON s.k=r.k
-- rule 2/contrast.H24
-- part age
@arr(:a,2) AND @of(:a->0,('lower','higher')) AND @of(:a->1,('lower','higher'))
THEN
SELECT json_array(@bool((:a->>0)!=(:a->>1)),NULL)
-- part facets
@arr(:a,1) AND @table(:a->0,CASE t WHEN 'array' THEN @all(z,@arr(j,3) AND @name(j->0) AND @wide(j->1) AND @of(j->2,('','*','**','***'))) AND (SELECT count(*)=count(DISTINCT j->>0) FROM @each(z)) END)
THEN
SELECT json_group_object(k,json((SELECT json_group_array(j->>0 ORDER BY i) FROM @each(z) WHERE (j->>2)!=''))) FROM @items(:a->0)
-- rule 2/contrast.H26
-- part comparison
@arr(:a,3)
THEN
-- Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
WITH c(m,g,x,y,z) AS (VALUES('main_FE','nonretired',0,0,0),('main_FE','not_retired',0,0,0),('main_FE','retired',1457,4622,1525),('restricted_three','worker',0,0,0),('restricted_three','retired',1515,3513,1418),('restricted_three','seeker',1063,9380,1501))
SELECT coalesce((SELECT json_array(@real((a.x-b.x)/1e4),@real((a.y-b.y)/1e4),@real((a.z-b.z)/1e4)) FROM c a JOIN c b ON b.m=a.m WHERE @text(:a->0) AND @text(:a->1) AND @text(:a->2) AND a.m=(:a->>0) AND a.g=(:a->>1) AND b.g=(:a->>2)),'null')
-- part labels
@arr(:a,1) AND @arr(:a->0,3) AND @all(:a->0,@wide(j))
THEN
SELECT json_array(CASE WHEN (v->>0)>0 THEN 'exercise_up' ELSE 'exercise_not_up' END,CASE WHEN (v->>1)>0 THEN 'depression_up' ELSE 'depression_not_up' END,CASE sign(v->>2) WHEN 1 THEN 'health_worse' WHEN 0 THEN 'unchanged' ELSE 'health_better' END) FROM (SELECT :a->0 v)
-- part direction
@arr(:a,3) AND @all(:a,@number(j)) AND (:a->>1)!=(:a->>2)
THEN
SELECT CASE WHEN (:a->>0)=0 THEN '"unchanged"' WHEN ((:a->>0)>0)=((:a->>2)>(:a->>1)) THEN '"health_worse"' ELSE '"health_better"' END
-- rule 2/contrast.H27
-- part care
@arr(:a,2) AND @all(:a,@arr(j,2) AND @range(j->0,0,168) AND @range(j->1,0,168))
THEN
WITH h AS (SELECT :a->0->>0 f,:a->0->>1 m,:a->1->>0 g,:a->1->>1 n),t(g,v,u) AS MATERIALIZED (SELECT 0,m,1 FROM h UNION ALL SELECT 0,f,-1 FROM h UNION ALL SELECT 1,n,1 FROM h UNION ALL SELECT 1,g,-1 FROM h UNION ALL SELECT 2,g,1 FROM h UNION ALL SELECT 2,f,-1 FROM h UNION ALL SELECT 3,n,1 FROM h UNION ALL SELECT 3,m,-1 FROM h),
x AS MATERIALIZED @exact(t),d AS (SELECT max(s) FILTER(WHERE g=0) p,max(s) FILTER(WHERE g=1) q,max(s) FILTER(WHERE g=2) w,max(s) FILTER(WHERE g=3) k FROM x)
SELECT json_object('gap',json_array(@real(p),@real(q)),'change',json_array(@real(w),@real(k)),'growth',json_array(@div(w,f),@div(k,m)),'ratio',json_array(@div(m,f),@div(n,h.g))) FROM h,d
-- rule 2/contrast.H28
-- part margin
@arr(:a,1)
THEN
SELECT CASE WHEN coalesce(@all(:a->0,@arr(j,4) AND @every(j,@signed(e,1000))) AND json_array_length(:a->0) IN (1,2) AND NOT EXISTS(SELECT 1 FROM (SELECT @w(j,0) a,@w(j,1) b,@w(j,2) c,@w(j,3) d FROM @each(:a->0)) WHERE b-a!=d-c OR max(0,a,c,c+b)-min(0,a,c,c+b)>1000),0)
 THEN (SELECT json_array(json_array(@real(a),@real(b),@real(c),@real(d)),@real((abs(a)+abs(b)-abs(c)-abs(d))/2),@bool(min(abs(a),abs(b))>max(abs(c),abs(d)))) FROM (SELECT avg(j->>0) a,avg(j->>1) b,avg(j->>2) c,avg(j->>3) d FROM @each(:a->0))) ELSE 'null' END
-- rule 2/contrast.H29
-- part printed
@arr(:a,4)
THEN
SELECT CASE WHEN @all(:a,@null(j) OR CASE WHEN i<2 THEN @flag(j) ELSE @count(j,1,5) END) THEN json_array(k,CASE WHEN (:a->>0)=1 THEN 'rested' WHEN (:a->>0)=0 AND (:a->>1)=1 THEN CASE k WHEN 0 THEN 'risk' WHEN 1 THEN 'border' WHEN 2 THEN 'insufficient' END END) ELSE 'null' END FROM (SELECT ((:a->>2)<=3)+((:a->>3)<=3) k)
-- part strata
@arr(:a,3)
THEN
SELECT CASE WHEN @all(:a,CASE WHEN i<2 THEN @arr(j,2) AND @upto(j->0,100) AND @upto(j->1,100) ELSE @upto(j,100) END) THEN json_array(a-m,d-m,d-a,c-a,d-b) ELSE 'null' END FROM (SELECT @w(:a->0,0) a,@w(:a->0,1) b,@w(:a->1,0) c,@w(:a->1,1) d,@w(:a,2) m)
-- part risk_gap
@arr(:a,1)
THEN
SELECT CASE WHEN @arr(:a->0,2) AND @all(:a->0,@upto(j,1000)) THEN CAST(@w(:a->0,0)-@w(:a->0,1) AS TEXT) ELSE 'null' END
-- part rest
@arr(:a,1) AND @arr(:a->0,2) AND @all(:a->0,@arr(j,3) AND @every(j,@whole(e)))
THEN
SELECT CASE WHEN n=0 THEN 'reject' ELSE json_array(a,b,c,d,@half_up(1000*a,n),@half_up(1000*b,n),@half_up(1000*c,n),@half_up(1000*d,n)) END FROM (SELECT *,a+b+c+d n FROM (SELECT @w(p,0)+@w(p,1)+@w(p,2) a,@w(q,0) b,@w(q,1) c,@w(q,2) d FROM (SELECT :a->0->0 p,:a->0->1 q)))
-- rule 2/contrast.H30
--! class(x) = (@arr($x,6) AND @range($x->0,1,5) AND @wide($x->1) AND @of($x->2,('','*','**','***')) AND @name($x->3) AND @name($x->4) AND @count($x->5,1,9007199254740991))
-- part classes
@arr(:a,2)
THEN
SELECT CASE WHEN NOT coalesce(@class(:a->0) AND @class(:a->1) AND (:a->0->>3)=(:a->1->>3) AND (:a->0->>4)=(:a->1->>4) AND (:a->0->>5)=(:a->1->>5),0) THEN 'null' WHEN NOT(@decimal(:a->0->1,1e8) AND @decimal(:a->1->1,1e8)) THEN 'reject'
 ELSE json_array(@bool((:a->0->>0)<(:a->1->>0) AND (:a->0->>1)<(:a->1->>1)),@bool((:a->0->>2)!=''),@bool((:a->1->>2)!=''),@real((@t(:a->0,1,1e8)-@t(:a->1,1,1e8))/1e8),NULL) END
