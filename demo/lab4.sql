-- Transaction fails in the middle; entire transaction should roll back.
BEGIN;
UPDATE playlists SET description='temporary change' WHERE id=1;
INSERT INTO playlist_tracks(playlist_id,track_id,position) VALUES(1,1,1);
-- expect: error unique
COMMIT;
-- Verify description remains unchanged after failed transaction.
SELECT description FROM playlists WHERE id=1;

-- Reader can read view but cannot directly change tables.
SET ROLE app_reader;
SELECT * FROM v_track_catalog LIMIT 3;
-- expect: error permission
UPDATE tracks SET title='forbidden' WHERE id=1;
RESET ROLE;

-- Writer can use business function but direct table insert is forbidden.
SET ROLE app_writer;
SELECT add_track_to_playlist(2,19,97);
-- expect: error permission
INSERT INTO playlist_tracks(playlist_id,track_id,position) VALUES(2,18,96);
RESET ROLE;
