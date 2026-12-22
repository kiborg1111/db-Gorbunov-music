-- 100,000+ extra rows. Duration always stays within selected track duration.
SELECT setseed(0.5);
INSERT INTO listenings(track_id,listened_at,duration_listened_sec,source)
SELECT t.id, now()-random()*interval '90 days',
       1+floor(random()*t.duration_sec)::integer,
       (ARRAY['web','mobile','desktop'])[1+floor(random()*3)::integer]::listening_source
FROM generate_series(1,100000) g
CROSS JOIN LATERAL (SELECT id,duration_sec FROM tracks ORDER BY random() LIMIT 1) t;
ANALYZE listenings;
ANALYZE tracks;
