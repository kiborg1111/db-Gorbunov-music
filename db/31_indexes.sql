CREATE INDEX IF NOT EXISTS idx_listenings_track_id
    ON listenings(track_id);

CREATE INDEX IF NOT EXISTS idx_tracks_album_id
    ON tracks(album_id);

CREATE INDEX IF NOT EXISTS idx_albums_artist_id
    ON albums(artist_id);

CREATE INDEX IF NOT EXISTS idx_playlist_tracks_playlist_id
    ON playlist_tracks(playlist_id);

CREATE INDEX IF NOT EXISTS idx_playlist_tracks_track_id
    ON playlist_tracks(track_id);

CREATE INDEX IF NOT EXISTS idx_listenings_track_time
    ON listenings(track_id, listened_at);

CREATE INDEX IF NOT EXISTS idx_listenings_recent
    ON listenings(listened_at DESC);

CREATE INDEX IF NOT EXISTS idx_listenings_long_partial
    ON listenings(track_id)
    WHERE duration_listened_sec > 200;

CREATE INDEX IF NOT EXISTS idx_listenings_cover
    ON listenings(track_id)
    INCLUDE (listened_at, duration_listened_sec);

CREATE INDEX IF NOT EXISTS idx_tracks_title_fts
    ON tracks USING gin(to_tsvector('russian', title));

VACUUM ANALYZE listenings;
ANALYZE tracks;