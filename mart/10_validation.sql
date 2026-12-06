-- 1. Проверка количества записей в таблице фактов
SELECT
    COUNT(*) AS total_facts,
    COUNT(DISTINCT well_key) AS well_versions,
    COUNT(DISTINCT date_id) AS total_months,
    MIN(date_id) AS first_date,
    MAX(date_id) AS last_date
FROM mart.fact_well_monthly;


-- 2. Сверка количества записей с источником
SELECT
    (SELECT COUNT(*)
     FROM core.well_operation_history) AS source_rows,

    (SELECT COUNT(*)
     FROM mart.fact_well_monthly) AS fact_rows,

    (SELECT COUNT(*)
     FROM core.well_operation_history)
    -
    (SELECT COUNT(*)
     FROM mart.fact_well_monthly) AS difference;


-- 3. Проверка корректности исторических версий SCD-2
SELECT COUNT(*) AS incorrect_versions
FROM mart.fact_well_monthly f
JOIN mart.dim_well w
    ON w.well_key = f.well_key
WHERE f.date_id < w.valid_from
    OR (
        w.valid_to IS NOT NULL
        AND f.date_id >= w.valid_to
    );


-- 4. Демонстрация историчности скважины W-1
SELECT
    f.date_id,
    w.well_key,
    w.well_code,
    w.well_name,
    f.equipment_count,
    f.pump_count,
    f.leaking_isolation_count
FROM mart.fact_well_monthly f
JOIN mart.dim_well w
    ON w.well_key = f.well_key
WHERE w.well_code = 'W-1'
    AND f.date_id BETWEEN
        DATE '2022-11-01'
        AND DATE '2023-02-01'
ORDER BY f.date_id;


-- 5. Проверка корректности показателей
SELECT
    COUNT(*) FILTER (
        WHERE equipment_count < 0
    ) AS negative_equipment,

    COUNT(*) FILTER (
        WHERE pump_count < 0
    ) AS negative_pumps,

    COUNT(*) FILTER (
        WHERE pump_count > equipment_count
    ) AS incorrect_pump_count,

    COUNT(*) FILTER (
        WHERE leaking_isolation_count < 0
    ) AS negative_leaking_count
FROM mart.fact_well_monthly;


-- 6. Сверка количества оборудования с источником
SELECT
    (
        SELECT COUNT(*)
        FROM core.equipment_installation
        WHERE installed_on <= DATE '2025-12-01'
            AND (
                removed_on IS NULL
                OR removed_on > DATE '2025-12-01'
            )
    ) AS source_equipment_count,

    (
        SELECT SUM(equipment_count)
        FROM mart.fact_well_monthly
        WHERE date_id = DATE '2025-12-01'
    ) AS mart_equipment_count;
-- Проверка количества насосов в источнике и витрине
SELECT
    (
        SELECT COUNT(*)
        FROM core.equipment_installation i
        JOIN core.equipment e USING (equipment_id)
        JOIN core.equipment_model m USING (model_id)
        JOIN core.equipment_type et USING (type_id)
        WHERE et.code IN ('esp', 'rod_pump')
            AND i.installed_on <= DATE '2025-12-01'
            AND (
                i.removed_on IS NULL
                OR i.removed_on > DATE '2025-12-01'
            )
    ) AS source_pump_count,
    (
        SELECT SUM(pump_count)
        FROM mart.fact_well_monthly
        WHERE date_id = DATE '2025-12-01'
    ) AS mart_pump_count;