-- Лабораторная 3. Представления и материализованные отчёты.

-- Карточка трека: название, длительность, номер, альбом, жанр и исполнитель.
CREATE OR REPLACE VIEW v_track_card AS
SELECT
    t.id AS track_id,
    t.title AS track_title,
    t.duration_sec,
    t.track_number,
    al.id AS album_id,
    al.title AS album_title,
    al.genre,
    ar.id AS artist_id,
    ar.name AS artist_name
FROM tracks t
JOIN albums al ON al.id = t.album_id
JOIN artists ar ON ar.id = al.artist_id;

-- Сводка плейлистов: число треков и их суммарная длительность.
CREATE OR REPLACE VIEW v_playlist_summary AS
SELECT
    p.id AS playlist_id,
    p.name AS playlist_name,
    p.max_tracks,
    count(t.id)::integer AS track_count,
    coalesce(sum(t.duration_sec), 0)::bigint AS total_duration_sec,
    p.updated_at
FROM playlists p
LEFT JOIN playlist_tracks pt ON pt.playlist_id = p.id
LEFT JOIN tracks t ON t.id = pt.track_id
GROUP BY p.id, p.name, p.max_tracks, p.updated_at;

-- Материализованный топ треков по количеству прослушиваний.
-- При изменении listenings отчёт обновляется командой REFRESH MATERIALIZED VIEW.
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_top_tracks AS
SELECT
    t.id AS track_id,
    t.title AS track_title,
    ar.name AS artist_name,
    count(l.id)::bigint AS listening_count,
    coalesce(sum(l.duration_listened_sec), 0)::bigint AS total_listened_seconds
FROM tracks t
JOIN albums al ON al.id = t.album_id
JOIN artists ar ON ar.id = al.artist_id
LEFT JOIN listenings l ON l.track_id = t.id
GROUP BY t.id, t.title, ar.name;

-- Дополнительный месячный отчёт из прежней версии проекта.
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_monthly_listening_report AS
SELECT
    date_trunc('month', l.listened_at)::date AS month,
    count(*) AS listening_count,
    sum(l.duration_listened_sec)::bigint AS total_seconds
FROM listenings l
GROUP BY 1;
