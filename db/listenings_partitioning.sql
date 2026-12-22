-- Дополнительная лабораторная часть: секционирование listenings по дате.
-- Исходная таблица listenings не изменяется.
-- Создаётся отдельная секционированная таблица и две секции RANGE.

DROP TABLE IF EXISTS listenings_partitioned CASCADE;

CREATE TABLE listenings_partitioned (
    id bigint,
    track_id integer NOT NULL,
    listened_at timestamp without time zone NOT NULL,
    duration_listened_sec integer NOT NULL
) PARTITION BY RANGE (listened_at);

-- Секция для дат до 2027 года.
CREATE TABLE listenings_partitioned_before_2027
    PARTITION OF listenings_partitioned
    FOR VALUES FROM (MINVALUE) TO ('2027-01-01');

-- Секция для дат начиная с 2027 года.
CREATE TABLE listenings_partitioned_2027_plus
    PARTITION OF listenings_partitioned
    FOR VALUES FROM ('2027-01-01') TO (MAXVALUE);

-- Копируем имеющиеся записи. Исходная listenings остаётся нетронутой.
INSERT INTO listenings_partitioned (id, track_id, listened_at, duration_listened_sec)
SELECT id, track_id, listened_at, duration_listened_sec
FROM listenings;

-- Проверка распределения записей по секциям.
SELECT tableoid::regclass AS partition_name, count(*) AS rows_count
FROM listenings_partitioned
GROUP BY tableoid
ORDER BY partition_name;

-- Пример запроса с фильтром по дате: PostgreSQL сможет исключить ненужную секцию.
EXPLAIN ANALYZE
SELECT track_id, listened_at, duration_listened_sec
FROM listenings_partitioned
WHERE listened_at >= timestamp '2026-12-01'
  AND listened_at < timestamp '2027-01-01';
