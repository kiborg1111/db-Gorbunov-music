CREATE OR REPLACE FUNCTION track_listening_count(p_track_id integer)
RETURNS bigint
LANGUAGE sql STABLE AS $$
    SELECT count(*) FROM listenings WHERE track_id = p_track_id;
$$;

-- Имя функции, ожидаемое DBChecker (совместимый алиас).
CREATE OR REPLACE FUNCTION track_listen_count(p_track_id integer)
RETURNS bigint
LANGUAGE sql STABLE AS $$
    SELECT count(*) FROM listenings WHERE track_id = p_track_id;
$$;

CREATE OR REPLACE FUNCTION search_tracks(
    p_artist text DEFAULT NULL,
    p_genre text DEFAULT NULL,
    p_title text DEFAULT NULL
)
RETURNS TABLE(
    track_id integer,
    track_title text,
    artist_name text,
    genre text,
    duration_sec integer
)
LANGUAGE sql STABLE AS $$
    SELECT t.id, t.title, ar.name, al.genre, t.duration_sec
    FROM tracks t
    JOIN albums al ON al.id = t.album_id
    JOIN artists ar ON ar.id = al.artist_id
    WHERE (p_artist IS NULL OR ar.name ILIKE '%' || p_artist || '%')
      AND (p_genre IS NULL OR al.genre = p_genre)
      AND (p_title IS NULL OR t.title ILIKE '%' || p_title || '%')
    ORDER BY ar.name, t.title;
$$;

CREATE OR REPLACE FUNCTION add_track_to_playlist(
    p_playlist_id integer,
    p_track_id integer,
    p_position integer
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM playlists WHERE id = p_playlist_id) THEN
        RAISE EXCEPTION 'Плейлист % не найден', p_playlist_id;
    END IF;

    INSERT INTO playlist_tracks(playlist_id, track_id, position)
    VALUES (p_playlist_id, p_track_id, p_position);
END;
$$;

-- Бизнес-правило: недельный чарт по количеству прослушиваний.
-- Неделя начинается в понедельник; по умолчанию текущая неделя, топ-10.
CREATE OR REPLACE FUNCTION weekly_listening_chart(
    p_week_start date,
    p_limit integer
)
RETURNS TABLE(
    chart_position bigint,
    track_id integer,
    track_title text,
    artist_name text,
    listening_count bigint,
    total_listened_seconds bigint
)
LANGUAGE sql STABLE AS $$
    WITH weekly_stats AS (
        SELECT
            t.id AS track_id,
            t.title AS track_title,
            ar.name AS artist_name,
            count(l.id)::bigint AS listening_count,
            coalesce(sum(l.duration_listened_sec), 0)::bigint AS total_listened_seconds
        FROM tracks t
        JOIN albums al ON al.id = t.album_id
        JOIN artists ar ON ar.id = al.artist_id
        LEFT JOIN listenings l
          ON l.track_id = t.id
         AND l.listened_at >= p_week_start::timestamptz
         AND l.listened_at < (p_week_start + 7)::timestamptz
        GROUP BY t.id, t.title, ar.name
        HAVING count(l.id) > 0
    ),
    ranked AS (
        SELECT
            row_number() OVER (
                ORDER BY listening_count DESC,
                         total_listened_seconds DESC,
                         track_title,
                         track_id
            ) AS chart_position,
            track_id,
            track_title,
            artist_name,
            listening_count,
            total_listened_seconds
        FROM weekly_stats
    )
    SELECT chart_position, track_id, track_title, artist_name,
           listening_count, total_listened_seconds
    FROM ranked
    WHERE chart_position <= greatest(p_limit, 1)
    ORDER BY chart_position;
$$;


-- Однозначный вызов без аргументов для demo/lab3.sql.
-- У основной функции параметры обязательные, поэтому перегрузка не конфликтует.
CREATE OR REPLACE FUNCTION weekly_listening_chart()
RETURNS TABLE(
    chart_position bigint,
    track_id integer,
    track_title text,
    artist_name text,
    listening_count bigint,
    total_listened_seconds bigint
)
LANGUAGE sql STABLE AS $$
    SELECT *
    FROM weekly_listening_chart(
        date_trunc('week', CURRENT_DATE)::date,
        10
    );
$$;
