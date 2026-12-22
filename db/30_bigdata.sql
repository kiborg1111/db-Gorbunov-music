SET session_replication_role = replica;

SELECT setseed(0.5);

INSERT INTO listenings (track_id, listened_at, duration_listened_sec)
SELECT
    1 + (random() * 15)::int,
    now() - (random() * interval '90 days'),
    30 + (random() * 280)::int
FROM generate_series(1, 100000);

SET session_replication_role = DEFAULT;

VACUUM ANALYZE listenings;
VACUUM ANALYZE tracks;