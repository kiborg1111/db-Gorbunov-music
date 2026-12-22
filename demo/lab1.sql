-- 1. Duplicate artist name must fail with UNIQUE violation.
-- Используем существующую строку, чтобы не зависеть от конкретных seed-данных.
-- expect: error unique
INSERT INTO artists (name, country)
SELECT name, country
FROM artists
LIMIT 1;

-- 2. Invalid track duration must fail CHECK.
-- expect: error check
INSERT INTO tracks (album_id, title, duration_sec, track_number)
VALUES (1, 'Bad Duration', 0, 99);

-- 3. Missing album FK must fail.
-- expect: error fk
INSERT INTO tracks (album_id, title, duration_sec, track_number)
VALUES (999999, 'No Album', 180, 1);
