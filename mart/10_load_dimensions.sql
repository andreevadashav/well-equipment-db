BEGIN;

-- 1. Заполнение измерения времени
INSERT INTO mart.dim_date (
    date_id,
    year_num,
    quarter_num,
    month_num,
    month_name
)
SELECT
    d::date,
    EXTRACT(YEAR FROM d)::smallint,
    EXTRACT(QUARTER FROM d)::smallint,
    EXTRACT(MONTH FROM d)::smallint,
    (ARRAY[
        'Январь', 'Февраль', 'Март',
        'Апрель', 'Май', 'Июнь',
        'Июль', 'Август', 'Сентябрь',
        'Октябрь', 'Ноябрь', 'Декабрь'
    ])[EXTRACT(MONTH FROM d)::integer]
FROM generate_series(
    DATE '2015-01-01',
    DATE '2026-12-01',
    INTERVAL '1 month'
) AS d;

-- 2. Заполнение измерения способов эксплуатации
INSERT INTO mart.dim_operation_method (
    method_id,
    method_code,
    method_name
)
SELECT
    method_id,
    code,
    name
FROM core.operation_method;

-- Добавление неизвестного способа эксплуатации
INSERT INTO mart.dim_operation_method (
    method_id,
    method_code,
    method_name
)
VALUES (
    NULL,
    'UNKNOWN',
    'Не определён'
);

-- 3. Первоначальное заполнение измерения скважин
INSERT INTO mart.dim_well (
    well_id,
    well_code,
    well_name,
    field_id,
    field_name,
    valid_from,
    valid_to,
    is_current
)
SELECT
    w.well_id,
    w.code,
    w.name,
    f.field_id,
    f.name,
    DATE '2015-01-01',
    NULL,
    TRUE
FROM core.well w
JOIN core.field f
    ON f.field_id = w.field_id;

COMMIT;