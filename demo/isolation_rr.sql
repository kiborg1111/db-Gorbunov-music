-- Window A: run this, then window B updates a playlist description, then run second SELECT.
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT description FROM playlists WHERE id=1;
-- Window B: UPDATE playlists SET description='changed by B' WHERE id=1; COMMIT;
SELECT description FROM playlists WHERE id=1;
COMMIT;
