-- Run before and after creating index 1.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM core.equipment_installation
WHERE well_id = (SELECT MIN(well_id) FROM core.well);
