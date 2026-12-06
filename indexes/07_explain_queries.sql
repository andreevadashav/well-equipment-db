-- Run before and after creating index 1.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM core.equipment_installation
WHERE well_id = (SELECT MIN(well_id) FROM core.well);

-- Experiment 2: run before and after creating index 2.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM core.equipment_installation
WHERE equipment_id = (SELECT MIN(equipment_id) FROM core.equipment_installation WHERE removed_on IS NOT NULL)
AND removed_on IS NOT NULL
ORDER BY installed_on DESC;
