SELECT 'field' AS table_name, count(*) FROM core.field
UNION ALL
SELECT 'well' AS table_name, count(*) FROM core.well
UNION ALL
SELECT 'equipment_type' AS table_name, count(*) FROM core.equipment_type
UNION ALL
SELECT 'manufacturer' AS table_name, count(*) FROM core.manufacturer
UNION ALL
SELECT 'equipment_model' AS table_name, count(*) FROM core.equipment_model
UNION ALL
SELECT 'equipment' AS table_name, count(*) FROM core.equipment
UNION ALL
SELECT 'equipment_installation' AS table_name, count(*) FROM core.equipment_installation
UNION ALL
SELECT 'well_lift' AS table_name, count(*) FROM core.well_lift
UNION ALL
SELECT 'tubing_stage' AS table_name, count(*) FROM core.tubing_stage
UNION ALL
SELECT 'well_isolation_equipment' AS table_name, count(*) FROM core.well_isolation_equipment
UNION ALL
SELECT 'operation_method' AS table_name, count(*) FROM core.operation_method
UNION ALL
SELECT 'well_operation_history' AS table_name, count(*) FROM core.well_operation_history;

SELECT well_status, COUNT(*) AS quantity, ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),2) AS percentage FROM core.well_operation_history GROUP BY well_status ORDER BY quantity DESC;
