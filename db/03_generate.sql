SELECT setseed(0.42);
INSERT INTO listenings (track_id, listened_at, duration_listened_sec, source)
SELECT t.id,
       now() - random() * interval '180 days',
       1 + floor(random() * t.duration_sec)::integer,
       (ARRAY['web','mobile','desktop'])[1 + floor(random()*3)::integer]::listening_source
FROM generate_series(1,1200) g
CROSS JOIN LATERAL (
    SELECT id, duration_sec FROM tracks ORDER BY random() LIMIT 1
) t;
