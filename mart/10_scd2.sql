BEGIN;

-- Закрытие старых версий скважин
UPDATE mart.dim_well
SET
    valid_to = DATE '2023-01-01',
    is_current = FALSE
WHERE well_code IN ('W-1', 'W-2', 'W-3')
    AND is_current = TRUE;

-- Создание новых версий скважин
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
    well_id,
    well_code,
    'Новое название ' || well_code,
    field_id,
    field_name,
    DATE '2023-01-01',
    NULL,
    TRUE
FROM mart.dim_well
WHERE well_code IN ('W-1', 'W-2', 'W-3')
    AND valid_to = DATE '2023-01-01'
    AND is_current = FALSE;

COMMIT;