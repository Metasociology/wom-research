-- rule 1/F10.claim
WITH ok AS MATERIALIZED (SELECT 1 z WHERE @arr(:a,5) AND @list(:a->0) AND @list(:a->1) AND (@null(:a->3) OR @bit(:a->3)) AND (@null(:a->4) OR @bit(:a->4)) AND (@null(:a->2) OR @arr(:a->2,2))),
c AS MATERIALIZED (SELECT NOT EXISTS(SELECT 1 FROM json_each(:a,'$[0]') d JOIN json_each(:a,'$[1]') o ON d.value=o.value) s,(:a->>'$[2][0]')<(:a->>'$[2][1]') t,(:a->>3)=1 r,(:a->>4)=1 g FROM ok
 WHERE json_array_length(:a->0)>0 AND json_array_length(:a->1)>0 AND NOT EXISTS(SELECT 1 FROM (SELECT * FROM json_each(:a,'$[0]') UNION ALL SELECT * FROM json_each(:a,'$[1]')) WHERE type!='text' OR value='') AND (@null(:a->2) OR @number(:a->'$[2][0]') AND @number(:a->'$[2][1]')))
SELECT coalesce((SELECT json_object('separate',@bool(s),'ordered',@tri(t),'rivals',@tri(r),'origin',@tri(g),'ready',@tri(s AND t AND r AND g)) FROM c),'reject');
-- rule 1/F10.hiring
WITH q AS (SELECT :a->>0 m,:a->>1 o,:a->>2 j,(:a->>3)=1 c WHERE @arr(:a,4) AND @whole(:a->0) AND @whole(:a->1) AND @whole(:a->2) AND @bit(:a->3)),n AS (SELECT *,CASE WHEN c THEN m ELSE m+o END n FROM q),p AS (SELECT *,CASE WHEN n>0 THEN min(j,n)*1.0/n ELSE 0.0 END p FROM n)
SELECT coalesce((SELECT json_object('members',@real(CASE WHEN m>0 THEN p END),'outsiders',@real(CASE WHEN o>0 THEN CASE WHEN c THEN 0.0 ELSE p END END)) FROM p),'reject');
-- rule 1/F10.loan
WITH r AS @rows('$[0]'),q AS (SELECT count(*) FILTER(WHERE (j->>1)=1) w,count(*) FILTER(WHERE (j->>1)=1 AND (j->>2)=1)>0 a,count(*)=count(DISTINCT j->>0) u,(:a->>1)=1 c,(:a->>2)=1 g FROM r)
SELECT CASE WHEN NOT(@arr(:a,3) AND @list(:a->0) AND @bit(:a->1) AND @bit(:a->2)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,3) AND @name(j->0) AND @bit(j->1) AND @bit(j->2))) THEN 'reject'
ELSE (SELECT CASE WHEN NOT u OR g AND c AND NOT a THEN 'reject' ELSE json_object('willing',w,'feasible',@tri(CASE WHEN a OR g THEN 1 WHEN c THEN 0 END),'received',@bool(g)) END FROM q) END;
-- rule 1/F10.motives
WITH q AS MATERIALIZED (SELECT :a->>0 w,:a->>1 g,:a->>2 b,:a->>3 s WHERE @arr(:a,4) AND (@null(:a->0) OR @name(:a->0) AND (:a->>0) IN ('nobody','recipient','community')) AND (@null(:a->1) OR @bit(:a->1)) AND (@null(:a->2) OR @bit(:a->2)) AND (@null(:a->3) OR @bit(:a->3))),
-- Source, repaid by, guarantee, bounded, scheduled. A null leaves the matter open.
k(z,w,g,b,s) AS (VALUES('bounded solidarity','nobody',null,1,null),('enforceable trust','community',null,null,null),('enforceable trust','recipient',1,null,null),('market exchange','recipient',0,null,1),('reciprocity','recipient',0,null,0),('value introjection','nobody',null,0,null)),
f AS (SELECT DISTINCT z FROM k,q WHERE coalesce(k.w=q.w,1) AND coalesce(k.g=q.g,1) AND coalesce(k.b=q.b,1) AND coalesce(k.s=q.s,1))
SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM q) THEN 'reject' ELSE (SELECT json_group_array(z) FROM (SELECT z FROM f ORDER BY z)) END;
