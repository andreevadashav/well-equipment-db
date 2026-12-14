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

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM core.well_operation_history
WHERE snapshot_date >= DATE '2025-12-01' AND snapshot_date < DATE '2026-01-01';

EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM core.equipment WHERE serial_no = 'SN-EQ-1000-0-gaslift_valve';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM core.equipment WHERE inventory_no LIKE '%997-3%';
