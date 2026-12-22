-- Demonstration of a race in a naive capacity check (run as two sessions manually).
-- Setup: temporarily use playlist 1 with max_tracks=2 and ensure only one slot remains.
-- Session A:
BEGIN;
SELECT count(*) FROM playlist_tracks WHERE playlist_id=1;
-- If count < max_tracks, insert track 18 at a free position, but do not commit yet.
INSERT INTO playlist_tracks(playlist_id,track_id,position) VALUES(1,18,98) ON CONFLICT DO NOTHING;
-- Session B concurrently performs the same count and inserts a different track:
-- INSERT INTO playlist_tracks(playlist_id,track_id,position) VALUES(1,19,97) ON CONFLICT DO NOTHING;
-- Commit A and B. This naive check can exceed a logical max capacity if both read before insert.
COMMIT;
