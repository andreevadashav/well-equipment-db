-- 1. Анализ оборудования по месторождениям
-- на 1 декабря 2025 года

SELECT
    w.field_name,
    COUNT(DISTINCT w.well_id) AS well_count,
    SUM(f.equipment_count) AS equipment_count,
    SUM(f.pump_count) AS pump_count,
    SUM(f.leaking_isolation_count) AS leaking_count
FROM mart.fact_well_monthly f
JOIN mart.dim_well w
    ON w.well_key = f.well_key
WHERE f.date_id = DATE '2025-12-01'
GROUP BY w.field_name
ORDER BY w.field_name;


-- 2. Анализ оборудования по способам эксплуатации
-- на 1 декабря 2025 года

SELECT
    m.method_name,
    COUNT(DISTINCT w.well_id) AS well_count,
    SUM(f.equipment_count) AS equipment_count,
    SUM(f.pump_count) AS pump_count
FROM mart.fact_well_monthly f
JOIN mart.dim_operation_method m
    ON m.method_key = f.method_key
JOIN mart.dim_well w
    ON w.well_key = f.well_key
WHERE f.date_id = DATE '2025-12-01'
GROUP BY m.method_name
ORDER BY well_count DESC;
SELECT w.field_name,d.year_num,d.month_num,COUNT(*) AS total_wells,COUNT(*) FILTER(WHERE f.well_status='active') AS active_wells,ROUND(COUNT(*) FILTER(WHERE f.well_status='active')::numeric/NULLIF(COUNT(*),0)*100,2) AS active_percentage,SUM(f.equipment_count) AS total_equipment,SUM(f.pump_count) AS total_pumps,SUM(f.leaking_isolation_count) AS leaking_elements FROM mart.fact_well_monthly f JOIN mart.dim_well w USING(well_key) JOIN mart.dim_date d USING(date_id) WHERE d.year_num=2025 AND d.month_num=12 GROUP BY w.field_id,w.field_name,d.year_num,d.month_num ORDER BY active_percentage DESC;
