-- 1. Поиск прослушиваний по track_id без индекса.
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS idx_listenings_track_id;
DROP INDEX IF EXISTS idx_listenings_track_time;
DROP INDEX IF EXISTS idx_listenings_cover;
EXPLAIN ANALYZE SELECT * FROM listenings WHERE track_id = 5;
ROLLBACK;

-- 2. Тот же поиск после восстановления индексов.
-- expect: plan index
EXPLAIN ANALYZE SELECT * FROM listenings WHERE track_id = 5;

-- 3. Поиск прослушиваний за последние 7 дней без индекса по дате.
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS idx_listenings_recent;
DROP INDEX IF EXISTS idx_listenings_track_time;
EXPLAIN ANALYZE
SELECT * FROM listenings
WHERE listened_at >= now() - interval '7 days';
ROLLBACK;

-- 4. Поиск прослушиваний за период с индексом по дате.
-- expect: plan index
EXPLAIN ANALYZE
SELECT * FROM listenings
WHERE listened_at >= now() - interval '7 days';

-- 5. Поиск трека за период без подходящих индексов.
-- Временно удаляем индексы по track_id, составной индекс и индекс по дате.
-- expect: plan seq
BEGIN;
DROP INDEX IF EXISTS idx_listenings_track_id;
DROP INDEX IF EXISTS idx_listenings_track_time;
DROP INDEX IF EXISTS idx_listenings_cover;
DROP INDEX IF EXISTS idx_listenings_recent;
EXPLAIN ANALYZE
SELECT * FROM listenings
WHERE track_id = 3
  AND listened_at >= now() - interval '30 days';
ROLLBACK;

-- 6. Поиск трека за период с составным индексом.
-- expect: plan index
EXPLAIN ANALYZE
SELECT * FROM listenings
WHERE track_id = 3
  AND listened_at >= now() - interval '30 days';

-- 7. Поиск подстроки: обычный B-tree по названию здесь не помогает.
-- expect: plan seq
EXPLAIN ANALYZE
SELECT * FROM tracks
WHERE title LIKE '%Snow%';

-- 8. Размер таблицы, индексов и всего объекта.
SELECT pg_size_pretty(pg_relation_size('listenings')) AS table_size,
       pg_size_pretty(pg_indexes_size('listenings')) AS indexes_size,
       pg_size_pretty(pg_total_relation_size('listenings')) AS total_size;

-- 9. Использование частичного индекса по длительным прослушиваниям.
-- Условие запроса повторяет условие частичного индекса из db/31_indexes.sql.
-- expect: plan idx_listenings_long_partial
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT track_id
FROM listenings
WHERE track_id = 1
  AND duration_listened_sec > 200;
RESET enable_seqscan;

-- 10. Покрывающий индекс: VACUUM обновляет visibility map для Index Only Scan.
VACUUM ANALYZE listenings;
-- expect: plan only
EXPLAIN (ANALYZE, BUFFERS)
SELECT track_id, listened_at, duration_listened_sec
FROM listenings
WHERE track_id = 7;

-- 11. Полнотекстовый поиск через GIN и оператор @@.
-- Выражение должно совпадать с индексом idx_tracks_title_fts:
-- USING gin(to_tsvector('english', title)).
-- expect: plan index
ANALYZE tracks;
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, title
FROM tracks
WHERE to_tsvector('russian', title) @@ plainto_tsquery('russian', 'режиссер');
RESET enable_seqscan;

-- 12. Сравнение с LIKE: ведущий знак % не позволяет обычному B-tree
-- использовать индекс для поиска по началу строки.
-- expect: plan seq
EXPLAIN ANALYZE
SELECT id, title
FROM tracks
WHERE title LIKE '%Snow%';
