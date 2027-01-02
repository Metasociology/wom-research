-- Checks behind eight comparisons of health studies. Each part has the domain, THEN and the query. The query runs only inside the domain.
--! each(x) = (SELECT key i,$x->fullkey j FROM json_each($x))
--! vals(x) = (SELECT key i,value v FROM json_each($x))
--! all(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @each($x) WHERE NOT coalesce(($c),0)))
-- The same for a list inside a list. Its items are e, because j inside a query that also makes a j is not the outer one.
--! sub(x) = (SELECT key i,$x->fullkey e FROM json_each($x))
--! every(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @sub($x) WHERE NOT coalesce(($c),0)))
--! size(x,m,n) = (@list($x) AND json_array_length($x)>=$m AND json_array_length($x)<=$n)
--! count(x,m,n) = (@upto($x,$n) AND ($x->>'$')>=$m)
--! signed(x,n) = (@range($x,-$n,$n) AND ($x->>'$')=CAST(($x->>'$') AS INTEGER))
--! once(x) = (SELECT count(v)=count(DISTINCT v) FROM @vals($x))
--! codes(x,n,m) = (@arr($x,$n) AND @all($x,@null(j) OR @count(j,1,$m)))
--! wholes(x,n,m) = (@arr($x,$n) AND @all($x,@upto(j,$m)))
--! ticks(x,n,m) = (@arr($x,$n) AND @all($x,@signed(j,$m)))
--! w(x,k) = CAST($x->>$k AS INTEGER)
--! text(x) = (json_type($x) IS 'text')
--! number_(x) = (json_type($x) IN ('integer','real'))
--! hundredths(x) = (@range($x,0,100) AND round(($x->>'$')*100)/100.0=($x->>'$'))
--! h(x) = CAST(round(($x)*100) AS INTEGER)
-- Tenths of a percent, half goes up.
--! percent(k,n) = ((2000*($k)+($n))/(2*($n)))
--! seq(n) = (WITH RECURSIVE z(v) AS (SELECT 0 UNION ALL SELECT v+1 FROM z WHERE v<$n) SELECT v FROM z)
-- rule 2/contrast.H08
-- part path
@arr(:a,3) AND json_type(:a->0) IS 'object' AND @hundredths(:a->0->'overall') AND @share(:a->0->'global_p') AND @arr(:a->0->'nonreturn_pct',6) AND @all(:a->0->'nonreturn_pct',@hundredths(j)) AND @arr(:a->0->'p_vs_1',6) AND @all(:a->0->'p_vs_1',@null(j) OR @share(j)) AND @all(:a->0->'watch',@count(j,1,6))
 AND json_type(:a->0->'scheffe_upper') IS 'object' AND NOT EXISTS(SELECT 1 FROM json_each(:a->0->'scheffe_upper') WHERE NOT(key GLOB '[1-6]-[1-6]' AND substr(key,1,1)!=substr(key,3) AND type IN ('integer','real') AND coalesce(value BETWEEN 0 AND 1,0)))
 AND NOT EXISTS(SELECT 1 FROM json_each(:a->0->'scheffe_upper') GROUP BY min(substr(key,1,1),substr(key,3)),max(substr(key,1,1),substr(key,3)) HAVING count(*)>1)
THEN
SELECT CASE WHEN NOT(@count(:a->1,1,6) AND @count(:a->2,1,6)) OR (:a->>1)=(:a->>2) THEN 'null' ELSE (WITH p AS (SELECT :a->0 t,@w(:a,1) i,@w(:a,2) j),r AS (SELECT *,@h(t->'nonreturn_pct'->>(i-1)) x,@h(t->'nonreturn_pct'->>(j-1)) y,@h(t->>'overall') o FROM p)
 SELECT json_object('watch',@bool(i IN (SELECT v FROM @vals(t->'watch'))),'delta_pp',@real((x-y)/100.0),'vs_overall_pp',@real((x-o)/100.0),'global_p',@real(t->>'global_p'),'vs_1_p',@real(CASE WHEN min(i,j)=1 THEN t->'p_vs_1'->>(max(i,j)-1) END),
  'scheffe_p_below',@real((SELECT value FROM json_each(t->'scheffe_upper') WHERE key IN (i||'-'||j,j||'-'||i)))) FROM r) END
-- rule 2/contrast.H09
--! row(x) = (@arr($x,2) AND @range($x->0,-1e6,1e6) AND @text($x->1) AND ($x->>1) IN ('','‡','*','**','***') AND (($x->>0)!=0 OR instr($x->>1,'*')=0))
-- part child
@arr(:a,2) AND @all(:a->0->'columns',@name(j)) AND @once(:a->0->'columns') AND @arr(:a->0->'partner_child',json_array_length(:a->0->'columns')) AND @arr(:a->0->'single_child',json_array_length(:a->0->'columns')) AND @all(:a->0->'partner_child',@row(j)) AND @all(:a->0->'single_child',@row(j))
THEN
SELECT CASE WHEN NOT @flag(:a->1) THEN 'null' ELSE (WITH r AS MATERIALIZED (SELECT c.i i,c.v n,(b.j->>0)*CASE WHEN c.v IN ('demand','disorder') THEN -1 ELSE 1 END>0 good,b.j->>1 m FROM @vals(:a->0->'columns') c JOIN @each(CASE WHEN :a->>1 THEN :a->0->'partner_child' ELSE :a->0->'single_child' END) b ON b.i=c.i)
 SELECT json_object('reference',CASE WHEN :a->>1 THEN 'partner_only' ELSE 'alone' END,'gains',json_group_array(n ORDER BY i) FILTER(WHERE good AND m LIKE '*%'),'losses',json_group_array(n ORDER BY i) FILTER(WHERE NOT good AND m LIKE '*%'),'marginal',json_group_array(n ORDER BY i) FILTER(WHERE m='‡'),'hypothesis',NULL) FROM r) END
-- rule 2/contrast.H12
-- part theory
@arr(:a,3)
THEN
SELECT CASE WHEN NOT(coalesce(@number_(:a->0) AND (:a->>0)>0 AND @text(:a->1) AND (:a->>1) IN ('','†','*','**','***') AND @flag(:a->2),0)) THEN 'null' WHEN (:a->>1) IN ('','†') THEN '"insufficient_at_05"' WHEN (:a->>0)=1 THEN 'null'
 WHEN :a->>2 THEN CASE WHEN (:a->>0)<1 THEN '"ratio_decreases"' ELSE '"ratio_increases"' END WHEN (:a->>0)>1 THEN '"strain_direction"' ELSE '"support_or_control_direction"' END
-- rule 2/contrast.nested
--! place(x) = (@text($x->'source_id') AND @text($x->'page') AND @text($x->'table') AND @text($x->'model'))
--! printed(x) = (@text($x) AND (($x->>'$') GLOB '[0-9].[0-9][0-9][0-9]' OR ($x->>'$') GLOB '-[0-9].[0-9][0-9][0-9]'))
--! milli(x) = CASE WHEN @printed($x) THEN CAST(replace($x->>'$','.','') AS INTEGER) END
--! here(x,m) = (($x->>'source_id')='H20' AND ($x->>'page')=CASE WHEN $m<5 THEN '1027' ELSE '1030' END AND ($x->>'table')=CASE WHEN $m<5 THEN '2' ELSE '3' END AND ($x->>'model')=CAST($m AS TEXT))
--! bounds(k) = json_object('lower',(SELECT json_array(top,den) FROM g WHERE way=$k AND s=-1),'printed',(SELECT json_array(top,den) FROM g WHERE way=$k AND s=0),'upper',(SELECT json_array(top,den) FROM g WHERE way=$k AND s=1))
-- part nested
@arr(:a,5) AND json_type(:a->0) IS 'object' AND @all(:a->0->'values',@place(j) AND @text(j->'term') AND @text(j->'contrast_group') AND json_type(j->'estimate') IS NOT NULL AND json_type(j->'se') IS NOT NULL) AND @all(:a->0->'rmse',@place(j) AND json_type(j->'rmse') IS NOT NULL)
 AND @all(:a->0->'reports',@text(j->'source_id') AND @text(j->'page') AND @text(j->'from_model') AND @text(j->'to_model') AND @text(j->'term') AND @text(j->'contrast_group') AND @text(j->'printed_p') AND @text(j->'prose'))
THEN
SELECT CASE WHEN NOT coalesce(@count(:a->1,1,8) AND @count(:a->2,1,8) AND @text(:a->3) AND @text(:a->4) AND (@w(:a,1)||' '||@w(:a,2)||' '||(:a->>3)) IN ('1 2 main','2 3 main','2 3 interaction','5 6 men','7 8 women') AND (:a->>4) IN ('pre_gt7','pre_3_7','pre_1_3','pre_le1','post_le1','post_1_3','post_3_7','post_gt7'),0) THEN 'null' ELSE (
WITH p AS MATERIALIZED (SELECT @w(:a,1) a,@w(:a,2) b,:a->>3 term,:a->>4 period),
said AS MATERIALIZED (SELECT CASE WHEN count(*)=1 THEN max(json_object('page',j->>'page','prose',j->>'prose','p',nullif(j->>'printed_p',''))) END r FROM p,@each(:a->0->'reports') WHERE (j->>'source_id')='H20' AND (j->>'page')=CASE WHEN a<5 THEN '1028' ELSE '1029' END AND (j->>'from_model')=CAST(a AS TEXT) AND (j->>'to_model')=CAST(b AS TEXT) AND (j->>'term')=term AND (j->>'contrast_group')=period),
m AS (SELECT a m FROM p UNION ALL SELECT b FROM p),
v AS MATERIALIZED (SELECT m,max(j) j FROM m,p,@each(:a->0->'values') WHERE @here(j,m) AND (j->>'term')=term AND (j->>'contrast_group')=period GROUP BY m HAVING count(*)=1),
e AS MATERIALIZED (SELECT m,max(j) j FROM m,@each(:a->0->'rmse') WHERE @here(j,m) GROUP BY m HAVING count(*)=1),
c AS MATERIALIZED (SELECT * FROM (SELECT v.m m,@milli(v.j->'estimate') beta,@milli(v.j->'se') se,@milli(e.j->'rmse') err FROM v JOIN e ON e.m=v.m) WHERE beta IS NOT NULL AND se>0 AND err>0),
f AS MATERIALIZED (SELECT y.beta-x.beta change,CASE WHEN a=2 THEN a ELSE b END whole,CASE WHEN a=2 THEN x.se ELSE y.se END sf,CASE WHEN a=2 THEN y.se ELSE x.se END sr,CASE WHEN a=2 THEN x.err ELSE y.err END ef,CASE WHEN a=2 THEN y.err ELSE x.err END er FROM p JOIN c x ON x.m=a JOIN c y ON y.m=b),
-- Squared points as numerator and denominator. Every printed number may be off by half of its last digit.
g AS MATERIALIZED (SELECT way,s,(x-y)*(x+y) top,2000*l*2000*l den FROM (SELECT way,s,l,(2*sf+s)*l x,(2*sr-s)*(2*n-s) y FROM (SELECT *,2*d+s l FROM (SELECT sf,sr,w.v way,z.v-1 s,CASE WHEN w.v=0 THEN ef ELSE er END n,CASE WHEN w.v=0 THEN er ELSE ef END d FROM f,@seq(1) w,@seq(2) z))))
SELECT CASE WHEN EXISTS(SELECT 1 FROM g WHERE abs(top)>9007199254740991) THEN 'reject' ELSE json_object('author_report',json((SELECT r FROM said)),'arithmetic',json((SELECT json_object('full_model',whole,'change',@real(change/1000.0),'direct',json(@bounds(0)),'reciprocal',json(@bounds(1))) FROM f)),
 'difference_test',json((SELECT json_object('approx_abs_ratio',@real(round(abs(change)*1000*sqrt(1.0*den/top))/1e6)) FROM f,g WHERE way=0 AND s=0 AND top>0))) END) END
-- rule 2/contrast.scale
-- part rounding
@arr(:a,3)
THEN
SELECT CASE WHEN NOT @wholes(:a,3,1000000) OR (:a->>1)=0 THEN 'null' ELSE (SELECT @bool((n-1)*20000<=(p+1)*(d+1) AND (n+1)*20000>=(p-1)*(d-1)) FROM (SELECT 2*@w(:a,0) n,2*@w(:a,1) d,2*@w(:a,2) p)) END
-- part orientation
@arr(:a,2)
THEN
SELECT CASE WHEN json_type(:a->1) IS 'true' AND @arr(:a->0,3) AND @all(:a->0,@number_(j)) THEN (SELECT json_group_array(CASE WHEN v=0 THEN 'same' WHEN (v>0)=(i=0) THEN 'favourable' ELSE 'unfavourable' END ORDER BY i) FROM @vals(:a->0)) ELSE 'null' END
-- part risk
@arr(:a,2)
THEN
SELECT CASE WHEN @count(:a->1,1,9007199254740991) AND @arr(:a->0,2) AND @all(:a->0,@arr(j,3) AND @every(j,@upto(e,(:a->>1)))) AND (SELECT sum(c.value) FROM @each(:a->0) r,json_each(r.j) c)=(:a->>1) THEN (SELECT json_array(x+y,y,x) FROM (SELECT @w(:a->0->0,2) x,@w(:a->0->1,2) y)) ELSE 'null' END
-- rule 2/contrast.H31
--! rank(x,m,n) = (@arr($x,2) AND @size($x->0,1,$m) AND @all($x->0,@count(j,1,$m)) AND @once($x->0) AND @count($x->1,1,$n))
-- part rates
@arr(:a,1) AND @wholes(:a->0,6,10000000) AND (SELECT sum(v) FILTER(WHERE i>1) BETWEEN 1 AND max(v) FILTER(WHERE i=1) AND max(v) FILTER(WHERE i=1)<=max(v) FILTER(WHERE i=0) FROM @vals(:a->0))
THEN
SELECT json_array(x,m+x,@percent(m+x,i),@percent(m+x,t)) FROM (SELECT @w(:a->0,0) i,@w(:a->0,1) t,@w(:a->0,2) m,@w(:a->0,3)+@w(:a->0,4)+@w(:a->0,5) x)
-- part age
@arr(:a,1) AND @upto(:a->0,130)
THEN
SELECT json_array(@bool(n>=19 AND n<80),@bool(n>=18 AND n<80),@bool(n>=20 AND n<65),@bool(n>=19 AND n<65)) FROM (SELECT :a->>0 n)
-- part screening
@arr(:a,1) AND @arr(:a->0,3) AND @all(:a->0,@null(j) OR @flag(j))
THEN
SELECT coalesce(CAST(4-2*(:a->0->>1)-(:a->0->>2) AS TEXT),'null')
-- part a02
@arr(:a,1) AND @codes(:a->0,3,5)
THEN
SELECT json_array(6-a,6-k,6-r,CASE WHEN a IS NULL OR r IS NULL THEN json('null') ELSE @bool(a>=4 AND r>=4) END) FROM (SELECT @w(:a->0,0) a,@w(:a->0,1) k,@w(:a->0,2) r)
-- part companions
@arr(:a,1) AND @size(:a->0,1,12) AND @all(:a->0,@count(j,1,12)) AND @once(:a->0)
THEN
WITH x AS (SELECT i,CASE v WHEN 8 THEN 2 ELSE @int(v) END v FROM @vals(:a->0)) SELECT json_array((SELECT v FROM x WHERE i=0),json((SELECT json_group_array(v ORDER BY v) FROM (SELECT DISTINCT v FROM x))))
-- part concordance
@arr(:a,1) AND @arr(:a->0,3) AND @rank(:a->0->0,12,13) AND @rank(:a->0->1,20,20) AND @rank(:a->0->2,25,25)
THEN
-- Code 6 of the first question has no counterpart, and the last code means something else.
WITH r AS (SELECT i,j->0 x,@w(j,1) w FROM @each(:a->0)),k AS (SELECT i,x,CASE WHEN w=CASE i WHEN 0 THEN 13 WHEN 1 THEN 20 ELSE 25 END OR (i=0 AND w=6) THEN NULL ELSE w-(i=0 AND w>6) END w FROM r),
s AS MATERIALIZED (SELECT i,CASE WHEN w IS NULL THEN NULL ELSE coalesce((SELECT 1+(c.i=0) FROM @vals(x) c WHERE c.v=w),0) END s FROM k)
SELECT json_group_array(s ORDER BY i) FROM (SELECT * FROM s UNION ALL SELECT 3,CASE WHEN count(s)=3 THEN sum(s) END FROM s)
-- part gap
@arr(:a,1) AND @wholes(:a->0,3,1000)
THEN
SELECT json_array(w-m,@bool(abs(w-m)=(:a->0->>2))) FROM (SELECT @w(:a->0,0) m,@w(:a->0,1) w)
-- part a11
@arr(:a,1) AND @arr(:a->0,2) AND @count(:a->0->0,1,9) AND CASE WHEN (:a->0->>0)=9 THEN @null(:a->0->1) ELSE @codes(:a->0->1,9,5) END
THEN
SELECT CASE WHEN (:a->0->>0)=9 THEN 'null' ELSE json_array(json((SELECT json_group_array(CASE WHEN i IN (0,2,3,5) THEN 6-@int(v) ELSE @int(v) END ORDER BY i) FROM @vals(:a->0->1) WHERE i NOT IN (4,8))),@tri((:a->0->1->>4)=2)) END
-- part chronic
@arr(:a,1) AND @codes(:a->0,13,2)
THEN
SELECT json_array(min(4,y),min(4,y+n)) FROM (SELECT count(*) FILTER(WHERE v=2) y,count(*) FILTER(WHERE v IS NULL) n FROM @vals(:a->0))
-- part c3
@arr(:a,1) AND @codes(:a->0,11,4)
THEN
SELECT json_array(CASE WHEN n=10 THEN raw END,CASE WHEN n=10 THEN turned END,@tri((:a->0->>5)=3)) FROM (SELECT count(v) n,@int(sum(v)) raw,@int(sum(CASE WHEN i IN (4,8) THEN 5-v ELSE v END)) turned FROM @vals(:a->0) WHERE i!=5)
-- part loneliness
@arr(:a,1) AND @codes(:a->0,3,4)
THEN
SELECT json_group_array(5-@int(v) ORDER BY i) FROM @vals(:a->0)
-- part support
@arr(:a,1) AND @arr(:a->0,4) AND @all(:a->0,@null(j) OR @count(j,1,5+(i=3)))
THEN
SELECT json_group_array(json(CASE WHEN v IS NOT NULL THEN json_array(t->>(v-1),(t->>v)-1) END) ORDER BY i) FROM (SELECT i,@int(v) v,CASE WHEN i<3 THEN '[0,1,3,5,10]' ELSE '[0,1,3,6,11,21]' END t FROM @vals(:a->0))
-- part indicators
@arr(:a,1) AND @arr(:a->0,14) AND @all(:a->0,@null(j) OR @count(j,CASE WHEN i IN (4,12) THEN 0 ELSE 1 END,'[5,5,5,5,10,4,4,5,5,5,5,6,10,5]'->>i))
THEN
SELECT json_group_array(CASE WHEN t.v<0 THEN 1-t.v-@int(x.v) ELSE @int(x.v) END ORDER BY x.i) FROM @vals(:a->0) x JOIN @vals('[-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5]') t ON t.i=x.i
-- part external
@arr(:a,1) AND @codes(:a->0,3,5)
THEN
SELECT json_array(6-@w(:a->0,2),6-@w(:a->0,0),6-@w(:a->0,1))
-- part directions
@arr(:a,1) AND @arr(:a->0,4) AND @all(:a->0,@arr(j,7) AND @every(j,@signed(e,1)))
THEN
SELECT json_group_array(json_array(i+1,('[1,2,3,4,6,7,8]'->>k)) ORDER BY i,k) FROM (SELECT r.i i,c.key k,c.value v FROM @each(:a->0) r,json_each(r.j) c) WHERE v!=('[1,-1,1,1,1,-1,-1]'->>k)*CASE WHEN i=0 THEN 1 ELSE -1 END
-- part targeted
@arr(:a,1) AND @wholes(:a->0,4,1000)
THEN
SELECT json_array(@w(:a->0,0)-m,@w(:a->0,1)-m,c-m,@bool(c>200)) FROM (SELECT @w(:a->0,2) c,@w(:a->0,3) m)
-- part paths
@arr(:a,1) AND @ticks(:a->0,5,10000)
THEN
SELECT json_array(d,p,q,p+q,d+p+q) FROM (SELECT 100*@w(:a->0,0) d,@w(:a->0,1)*@w(:a->0,2) p,@w(:a->0,3)*@w(:a->0,4) q)
-- rule 2/contrast.H33
-- part classify
@arr(:a,2) AND @count(:a->0,1,6) AND @arr(:a->1,3) AND @all(:a->1,@null(j) OR @flag(j))
THEN
WITH w AS (SELECT v/4 a,v/2%2 b,v%2 c FROM @seq(7)),s AS MATERIALIZED (SELECT a||b||c word,a+b+c n FROM w WHERE coalesce((:a->1->>0)=a,1) AND coalesce((:a->1->>1)=b,1) AND coalesce((:a->1->>2)=c,1))
SELECT json_object('group','["alone","close","close","organized","organized",null]'->>(@w(:a,0)-1),'possible',json_group_array(word ORDER BY word),'lower',min(n),'upper',max(n),'overlap',json_array(@bool(min(n)>=2),@bool(max(n)>=2))) FROM s
-- part compare
@arr(:a,1) AND @ticks(:a->0,3,10000)
THEN
SELECT json_object('direction',json_group_array(@int(sign(v)) ORDER BY i),'residual',@int(sum(v))) FROM @vals(:a->0)
-- rule 2/contrast.H34
--! home(x) = (@arr($x,4) AND @bit($x->0) AND @upto($x->1,10000) AND @upto($x->2,10000) AND @upto($x->3,10000))
--! kind(p,c,o) = (CASE WHEN $p THEN 1 ELSE 5 END+($c)+2*($o))
--! persons(x) = (1+@w($x,0)+@w($x,1)+@w($x,2)+@w($x,3))
--! type(x) = @kind(($x->>0)=1,($x->>1)>0,(($x->>2)>0 OR ($x->>3)>0))
--! step(p,q) = CASE WHEN $p NOT IN (1,5) THEN 3 WHEN $p=$q THEN 0 WHEN $p=1 AND $q=5 THEN 2 ELSE 1 END
--! between(u,v) = (SELECT json_array(n,p,q,@step(p,q),CASE WHEN p=q THEN 0 WHEN p=2 AND q=1 THEN 2 WHEN p IN (2,6) AND q=p+2 AND g>0 AND o=0 THEN 1 ELSE @step(p,q) END) FROM (SELECT @persons($v)-@persons($u) n,@type($u) p,@type($v) q,$v->>2 g,$v->>3 o))
--! gcd(x,y) = (WITH RECURSIVE g(p,q) AS (SELECT abs($x),$y UNION ALL SELECT q,p%q FROM g WHERE q!=0) SELECT p FROM g WHERE q=0)
--! fraction(x,y) = json((SELECT json_array($x/d,$y/d) FROM (SELECT @gcd($x,$y) d) WHERE d IS NOT NULL))
--! residents(x) = (@all($x,@arr(j,2) AND @name(j->0) AND @home(j->1)) AND NOT EXISTS(SELECT 1 FROM @each($x) GROUP BY j->>0 HAVING count(*)>1))
--! money(x) = (@arr($x,2) AND (@null($x->0) OR @signed($x->0,10000000)) AND (@null($x->1) OR @count($x->1,1,10000000)))
-- Changes, marital status, groups, and the groups again after an increase and after a decrease. Hundredths of a log.
--! plot(x,y) = ('{"complexity 1":[[0,-2,4],[0,-9,22],[0,-8,-29],[0,0,0],[0,0,0]],"complexity 2":[[0,1,11],[0,-11,23],[0,0,-19],[0,-16,-12],[0,-23,-42]],"size 1":[[0,-3,3],[0,-8,22],[0,-8,-29],[0,0,0],[0,0,0]],"size 2":[[0,0,9],[0,-11,22],[0,1,-18],[0,-15,-17],[0,-24,-36]]}'->($x||' '||@int($y)))
-- part living
@arr(:a,3)
THEN
SELECT CASE WHEN @all(:a,@flag(j)) THEN CAST(@kind(:a->>0,:a->>1,:a->>2) AS TEXT) ELSE '0' END
-- part change
@arr(:a,2)
THEN
SELECT CASE WHEN @all(:a,@count(j,1,8)) THEN CAST(@step((:a->>0),(:a->>1)) AS TEXT) ELSE '4' END
-- part roster
@arr(:a,1) AND @home(:a->0)
THEN
SELECT json_array(@persons(:a->0),@type(:a->0))
-- part observed
@arr(:a,2) AND @home(:a->0) AND @home(:a->1)
THEN
SELECT @between(:a->0,:a->1)
-- part panel
@arr(:a,2) AND @residents(:a->0) AND @residents(:a->1)
THEN
WITH a AS MATERIALIZED (SELECT i,j->>0 k,j->1 h FROM @each(:a->0)),b AS MATERIALIZED (SELECT i,j->>0 k,j->1 h FROM @each(:a->1))
SELECT json_array(json((SELECT json_group_array(json_array(a.k,json(@between(a.h,b.h))) ORDER BY a.i) FROM a JOIN b ON a.k=b.k)),json((SELECT json_group_array(k ORDER BY i) FROM a WHERE k NOT IN (SELECT k FROM b))),json((SELECT json_group_array(k ORDER BY i) FROM b WHERE k NOT IN (SELECT k FROM a))))
-- part needs
@arr(:a,2) AND @money(:a->0) AND @money(:a->1)
THEN
WITH x AS (SELECT @w(:a->0,0) p,@w(:a->0,1) q,@w(:a->1,0) r,@w(:a->1,1) s) SELECT json_array(@fraction(p,q),@fraction(r,s),@fraction((r*q-p*s),(q*s)),@tri(p<q),@tri(r<s)) FROM x
-- part trend
@arr(:a,1) AND @wholes(:a->0,3,10000000) AND @all(:a->0,(j->>'$')>0)
THEN
SELECT json_array((2000*t+n)/(2*n)-1000,(2000*t+c)/(2*c)-1000,100*c-112*n) FROM (SELECT @w(:a->0,0) n,@w(:a->0,1) c,@w(:a->0,2) t)
-- part totals
@arr(:a,2) AND @wholes(:a->0,3,1000000) AND @wholes(:a->1,3,1000) AND (SELECT sum(v)>0 FROM @vals(:a->0))
THEN
SELECT json_array(n+m,m,@percent(m,n+m),r,r+@w(:a->1,0)-1000) FROM (SELECT @w(:a->0,0) n,@w(:a->0,1)+@w(:a->0,2) m,@w(:a->1,1)+@w(:a->1,2) r)
-- part relative_deltas
@arr(:a,1) AND @ticks(:a->0,3,10000)
THEN
SELECT json_array(sign(l),l-s,h-s) FROM (SELECT @w(:a->0,0) s,@w(:a->0,1) l,@w(:a->0,2) h)
-- part linear
@arr(:a,3) AND @text(:a->0) AND (:a->>0) IN ('complexity','size') AND @count(:a->1,1,2) AND @arr(:a->2,10) AND @all(:a->2,@range(j,'[0,0,0,0,0,0,-10000,-100,0,1]'->>i,'[2,2,2,130,1,1,10000,100,1,10000]'->>i) AND (j->>'$')=CAST(j->>'$' AS INTEGER))
THEN
WITH p AS MATERIALIZED (SELECT @plot(:a->>0,:a->>1) t,@w(:a,1)-1 later,@w(:a->2,0) m,@w(:a->2,1) s,@w(:a->2,2) g)
SELECT CAST(100*(674-3*later+(t->0->>m)+(t->1->>s)+(t->2->>g)+CASE WHEN m=0 THEN 0 ELSE t->(2+m)->>g END+(SELECT @int(sum(v*CASE i WHEN 3 THEN -1 WHEN 4 THEN -9 WHEN 5 THEN 32 WHEN 7 THEN 9 WHEN 8 THEN -9 WHEN 9 THEN 2+later ELSE 0 END)) FROM @vals(:a->2)))+39*@w(:a->2,6) AS TEXT) FROM p
-- part comparisons
@arr(:a,4) AND @text(:a->0) AND (:a->>0) IN ('complexity','size') AND @count(:a->1,1,2) AND @upto(:a->2,2) AND @count(:a->3,1,2)
THEN
WITH p AS (SELECT @plot(:a->>0,:a->>1) t,@w(:a,2) g,@w(:a,3) m),x AS (SELECT g,t->(2+m)->>g e,t->0->>m c,t->2->>g o FROM p) SELECT json_array(CASE WHEN (:a->>1)=2 AND g>0 THEN e END,c+e,o+c+e,o+e) FROM x
-- part percentage
@arr(:a,1) AND @signed(:a->0,500)
THEN
SELECT CAST(CAST(floor(1000*(exp((:a->>0)/100.0)-1)+.5) AS INTEGER) AS TEXT)
