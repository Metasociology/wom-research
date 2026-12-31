-- Three comparison programs as functions of their inputs. Each part has the domain, THEN and the query. The query runs only inside the domain.
--! each(x) = (SELECT key i,$x->fullkey j FROM json_each($x))
--! vals(x) = (SELECT key i,value v FROM json_each($x))
--! all(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @each($x) WHERE NOT coalesce(($c),0)))
-- The same for a list inside a list. Its items are e, because j inside a query that also makes a j is not the outer one.
--! sub(x) = (SELECT key i,$x->fullkey e FROM json_each($x))
--! every(x,c) = (@list($x) AND NOT EXISTS(SELECT 1 FROM @sub($x) WHERE NOT coalesce(($c),0)))
--! group(x) = (@null($x) OR @name($x))
--! role(a,b,c) = (CASE WHEN $a IS NULL OR $b IS NULL OR $c IS NULL THEN 'unknown' WHEN $a=$b AND $b=$c THEN 'coordinator' WHEN $a=$b THEN 'representative' WHEN $a=$c THEN 'itinerant' WHEN $b=$c THEN 'gatekeeper' ELSE 'liaison' END)
-- The person whose friends are counted belongs to the group but not to the friends.
--! fits(m,h,f,g) = (@cnt($m) AND @cnt($h) AND @cnt($f) AND @cnt($g) AND ($g->>'$')<=($h->>'$') AND ($g->>'$')<=($f->>'$') AND ($f->>'$')-($g->>'$')<=($m->>'$')-($h->>'$')-1)
--! p(f,g) = (1.0*$g/nullif($f,0))
--! e(m,h) = (1.0*$h/$m)
-- t holds u, no and yes: second-day attendance for the invitation u without and with attendance on the first.
--! world(t) = (SELECT json_object('observed_AB',json_array(json_array(0,@real(max(no) FILTER(WHERE u=0))),json_array(1,@real(max(yes) FILTER(WHERE u=1)))),'B_rate_if_A_0',@real(avg(no)),'B_rate_if_A_1',@real(avg(yes)),'difference',@real(avg(yes)-avg(no))) FROM $t)
-- rule 1/compare
-- part role
@arr(:a,1) AND @arr(:a->0,3) AND @all(:a->0,@group(j))
THEN
SELECT json_quote(@role(:a->>'$[0][0]',:a->>'$[0][1]',:a->>'$[0][2]'))
-- part tally
@arr(:a,1) AND @all(:a->0,@group(j)) AND json_array_length(:a->0)<=8 AND (SELECT count(v)=count(DISTINCT v) AND count(*)-count(v)<2 FROM @vals(:a->0))
THEN
WITH g AS MATERIALIZED (SELECT v FROM @vals(:a->0)),r AS MATERIALIZED (SELECT @role(x.v,y.v,z.v) r FROM g x,g y,g z)
SELECT json_object('coordinator',count(*) FILTER(WHERE r='coordinator'),'representative',count(*) FILTER(WHERE r='representative'),'itinerant',count(*) FILTER(WHERE r='itinerant'),'gatekeeper',count(*) FILTER(WHERE r='gatekeeper'),'liaison',count(*) FILTER(WHERE r='liaison'),'unknown',count(*) FILTER(WHERE r='unknown')) FROM r
-- part pairs
@arr(:a,1) AND @all(:a->0,@arr(j,2) AND @every(j,@arr(e,2) AND @name(e->0) AND @name(e->1)))
THEN
WITH t AS (SELECT (j->>'$[0][0]')=(j->>'$[1][0]') near,(j->>'$[0][1]')!=(j->>'$[1][1]') apart FROM @each(:a->0))
SELECT json_object('same_area',@real(avg(near)),'different_job',@real(avg(apart)),'both',@real(avg(near AND apart))) FROM t
-- part matrix
@arr(:a,2) AND @list(:a->0) AND json_array_length(:a->0) BETWEEN 1 AND 30 AND @upto(:a->1,json_array_length(:a->0)-1) AND @all(:a->0,@arr(j,json_array_length(:a->0)) AND @every(j,@bit(e)) AND (j->>i)=0)
THEN
SELECT json_object('in',@int(total(j->>@int(:a->>1))),'out',@int((SELECT sum(v) FROM @vals(:a->0->@int(:a->>1))))) FROM @each(:a->0)
-- part choices
@arr(:a,3) AND @all(:a->0,@name(j)) AND (SELECT count(*)=count(DISTINCT v) FROM @vals(:a->0)) AND @all(:a->1,@arr(j,2) AND @name(j->0) AND @name(j->1) AND (j->>0)!=(j->>1) AND (j->>0) IN (SELECT v FROM @vals(:a->0)) AND (j->>1) IN (SELECT v FROM @vals(:a->0)))
 AND NOT EXISTS(SELECT 1 FROM @each(:a->1) GROUP BY j->>0,j->>1 HAVING count(*)>1) AND @name(:a->2) AND (:a->>2) IN (SELECT v FROM @vals(:a->0))
THEN
SELECT json_object('in',count(*) FILTER(WHERE (j->>1)=(:a->>2)),'out',count(*) FILTER(WHERE (j->>0)=(:a->>2))) FROM @each(:a->1)
-- part claims
@arr(:a,1) AND @all(:a->0,@arr(j,3) AND @name(j->0) AND @name(j->1) AND @cnt(j->2)) AND NOT EXISTS(SELECT 1 FROM @each(:a->0) GROUP BY j->>0,j->>1 HAVING count(*)>1)
THEN
SELECT json_group_array(json_array(c,d) ORDER BY c) FROM (SELECT j->>1 c,@int(max(j->>2)-min(j->>2)) d FROM @each(:a->0) GROUP BY 1) WHERE d>0
-- rule 1/exposure
-- part measures
@arr(:a,4) AND @fits(:a->0,:a->1,:a->2,:a->3)
THEN
SELECT json_object('p',@real(p),'e',@real(e),'twice_p',@real(2*p),'bias',@real(1-p/nullif(e,0))) FROM (SELECT @p((:a->>2),(:a->>3)) p,@e((:a->>0),(:a->>1)) e)
-- part table
@arr(:a,1) AND @all(:a->0,@arr(j,5) AND @name(j->0) AND @fits(j->1,j->2,j->3,j->4)) AND (SELECT count(*)=count(DISTINCT j->>0) FROM @each(:a->0))
THEN
SELECT json_group_array(json_object('scenario',k,'p',@real(p),'e',@real(e),'twice_p',@real(2*p),'bias',@real(1-p/nullif(e,0))) ORDER BY k) FROM (SELECT j->>0 k,@p((j->>3),(j->>4)) p,@e((j->>1),(j->>2)) e FROM @each(:a->0))
-- rule 1/twins
-- part story
@arr(:a,1) AND @name(:a->0) AND (:a->>0) IN ('common_cause','influence')
THEN
WITH t(u,no,yes) AS (SELECT value,CASE WHEN (:a->>0)='influence' THEN 0 ELSE value END,CASE WHEN (:a->>0)='influence' THEN 1 ELSE value END FROM json_each('[0,1]'))
SELECT * FROM @world(t)
-- part world
@arr(:a,1) AND @arr(:a->0,2) AND @all(:a->0,@arr(j,2) AND @share(j->0) AND @share(j->1))
THEN
WITH t(u,no,yes) AS (SELECT i,j->>0,j->>1 FROM @each(:a->0))
SELECT * FROM @world(t)
