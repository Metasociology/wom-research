-- rule 1/C11.composition
WITH r AS @rows('$[0]'),v AS (SELECT j->>2 s,1-(j->>1) g,j->>3 y FROM r)
SELECT CASE WHEN NOT(@arr(:a,1) AND @list(:a->0)) OR EXISTS(SELECT 1 FROM r WHERE NOT(@arr(j,4) AND @name(j->0) AND @bit(j->1) AND @name(j->2) AND @bit(j->3))) OR (SELECT count(*)!=count(DISTINCT j->>0) FROM r) THEN 'reject' ELSE @compare(v) END;
