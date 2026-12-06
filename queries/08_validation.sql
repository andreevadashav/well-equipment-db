SELECT COUNT(*) AS total_installations,COUNT(DISTINCT equipment_id) AS unique_equipment,COUNT(*)-COUNT(DISTINCT equipment_id) AS additional_installations FROM core.equipment_installation;
SELECT equipment_id,COUNT(*) AS installation_count FROM core.equipment_installation GROUP BY equipment_id HAVING COUNT(*)>1 ORDER BY equipment_id;
