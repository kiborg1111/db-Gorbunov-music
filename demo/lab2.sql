-- 1. Track catalog with artist and album (3-table JOIN).
SELECT ar.name AS artist_name, al.title AS album_title,
       t.title AS track_title, t.track_number, t.duration_sec
FROM tracks t
JOIN albums al ON al.id = t.album_id
JOIN artists ar ON ar.id = al.artist_id
ORDER BY artist_name, album_title, track_number
LIMIT 15;

-- 2. All artists and album counts.
SELECT ar.name,count(al.id) album_count FROM artists ar LEFT JOIN albums al ON al.artist_id=ar.id
GROUP BY ar.id,ar.name ORDER BY album_count DESC;

-- 3. Genres with at least two albums.
SELECT genre,count(*) album_count FROM albums GROUP BY genre HAVING count(*)>=2;

-- 4. Most listened tracks.
SELECT t.title,count(l.id) plays FROM tracks t LEFT JOIN listenings l ON l.track_id=t.id
GROUP BY t.id,t.title ORDER BY plays DESC LIMIT 10;

-- 5. Create a test artist without an album so the anti-join returns a row.
INSERT INTO artists (name, country, founded_year)
VALUES ('DBChecker Orphan Artist', 'Test', 2020)
ON CONFLICT (name) DO NOTHING;

-- Artists without albums (anti-join).
SELECT ar.name
FROM artists ar
LEFT JOIN albums al ON al.artist_id = ar.id
WHERE al.id IS NULL;

-- 6. Tracks in playlists using 4 tables.
SELECT p.name,t.title,ar.name FROM playlists p JOIN playlist_tracks pt ON pt.playlist_id=p.id
JOIN tracks t ON t.id=pt.track_id JOIN albums al ON al.id=t.album_id JOIN artists ar ON ar.id=al.artist_id
ORDER BY p.name,pt.position LIMIT 20;

-- 7. Tracks longer than the average duration.
SELECT title,duration_sec FROM tracks WHERE duration_sec>(SELECT avg(duration_sec) FROM tracks);

-- 8. Artists with at least one listening (EXISTS).
SELECT ar.name FROM artists ar WHERE EXISTS
(SELECT 1 FROM albums al JOIN tracks t ON t.album_id=al.id JOIN listenings l ON l.track_id=t.id WHERE al.artist_id=ar.id);

-- 9. Listening count and conditional mobile count by source.
SELECT source,count(*) total,count(*) FILTER(WHERE duration_listened_sec>180) long_listens
FROM listenings GROUP BY source;

-- 10. Top-3 longest tracks per genre (CTE + window).
WITH ranked AS (SELECT t.title,al.genre,t.duration_sec,
row_number() OVER(PARTITION BY al.genre ORDER BY t.duration_sec DESC) rn
FROM tracks t JOIN albums al ON al.id=t.album_id)
SELECT * FROM ranked WHERE rn<=3 ORDER BY genre,rn;

-- 11. Running cumulative listening time by date.
SELECT listened_at::date AS listening_day,
       sum(duration_listened_sec) AS daily_seconds,
       sum(sum(duration_listened_sec)) OVER (ORDER BY listened_at::date) AS running_seconds
FROM listenings
GROUP BY listened_at::date
ORDER BY listening_day
LIMIT 20;

-- 12. Modify a playlist using a track that exists, then compare before/after.
BEGIN;
SELECT count(*) AS before_count FROM playlist_tracks WHERE playlist_id = 1;
INSERT INTO playlist_tracks (playlist_id, track_id, position)
SELECT 1, t.id, 99
FROM tracks t
WHERE NOT EXISTS (
    SELECT 1 FROM playlist_tracks pt
    WHERE pt.playlist_id = 1 AND pt.track_id = t.id
)
ORDER BY t.id
LIMIT 1
ON CONFLICT DO NOTHING;
SELECT count(*) AS after_count FROM playlist_tracks WHERE playlist_id = 1;
ROLLBACK;

-- 13. Update playlist description and compare before/after, rolled back.
BEGIN;
SELECT description FROM playlists WHERE id = 1;
UPDATE playlists
SET description = COALESCE(description, '') || ' [test update]'
WHERE id = 1;
SELECT description FROM playlists WHERE id = 1;
ROLLBACK;

-- 14. Delete an actual playlist-track row and compare before/after, rolled back.
BEGIN;
SELECT count(*) AS before_count FROM playlist_tracks WHERE playlist_id = 1;
DELETE FROM playlist_tracks
WHERE (playlist_id, track_id) = (
    SELECT playlist_id, track_id
    FROM playlist_tracks
    WHERE playlist_id = 1
    ORDER BY position
    LIMIT 1
);
SELECT count(*) AS after_count FROM playlist_tracks WHERE playlist_id = 1;
ROLLBACK;

-- 15. Conditional summary by artist: totals, longer plays, mobile plays, percentage.
SELECT ar.name,count(l.id) total,
count(*) FILTER(WHERE l.duration_listened_sec>200) longer,
count(*) FILTER(WHERE l.source='mobile') mobile,
round(100.0*count(*) FILTER(WHERE l.source='mobile')/NULLIF(count(l.id),0),1) mobile_pct
FROM artists ar JOIN albums al ON al.artist_id=ar.id JOIN tracks t ON t.album_id=al.id
LEFT JOIN listenings l ON l.track_id=t.id GROUP BY ar.id,ar.name ORDER BY total DESC;
