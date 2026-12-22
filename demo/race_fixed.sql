-- Safe concurrent addition uses a parent-row lock inside add_track_to_playlist().
-- In two psql sessions call SELECT add_track_to_playlist(1,18,98);
-- and SELECT add_track_to_playlist(1,19,97); one waits for the other.
SELECT add_track_to_playlist(1,18,98);
SELECT count(*) <= (SELECT max_tracks FROM playlists WHERE id=1)
FROM playlist_tracks pt JOIN playlists p ON p.id=pt.playlist_id WHERE p.id=1;
