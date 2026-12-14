-- 1. Доли состояний по месторождению и месяцу
WITH counts AS (
 SELECT f.field_id,f.name AS field_name,h.snapshot_date,h.well_status,COUNT(*) AS well_count
 FROM core.well_operation_history h JOIN core.well w USING(well_id) JOIN core.field f USING(field_id)
 GROUP BY f.field_id,f.name,h.snapshot_date,h.well_status
), totals AS (SELECT *,SUM(well_count) OVER(PARTITION BY field_id,snapshot_date) AS total_wells FROM counts)
SELECT *,ROUND(well_count::numeric/NULLIF(total_wells,0)*100,2) AS percentage FROM totals ORDER BY snapshot_date,field_id,well_status;
-- 2. Рейтинг моделей насосов; среднее типа взвешено по установкам
WITH completed AS (
 SELECT t.type_id,t.name AS type_name,m.model_id,m.designation AS model_name,i.removed_on-i.installed_on AS days
 FROM core.equipment_installation i JOIN core.equipment e USING(equipment_id) JOIN core.equipment_model m USING(model_id) JOIN core.equipment_type t USING(type_id)
 WHERE t.code IN ('esp','rod_pump') AND i.installed_on IS NOT NULL AND i.removed_on IS NOT NULL AND i.removed_on > i.installed_on
), models AS (
 SELECT type_id,type_name,model_id,model_name,COUNT(*) AS installation_count,AVG(days) AS avg_model_days FROM completed GROUP BY type_id,type_name,model_id,model_name
), compared AS (SELECT m.*,(SELECT AVG(c.days) FROM completed c WHERE c.type_id=m.type_id) AS avg_type_days FROM models m)
SELECT type_name,model_name,installation_count,ROUND(avg_model_days,2) AS avg_model_days,ROUND(avg_type_days,2) AS avg_type_days,ROUND((avg_model_days-avg_type_days)/NULLIF(avg_type_days,0)*100,2) AS deviation_percentage,DENSE_RANK() OVER(PARTITION BY type_id ORDER BY avg_model_days DESC) AS model_rank FROM compared ORDER BY type_name,model_rank,model_name;
-- 3. Годовая динамика, включая годы без установок
WITH years AS (SELECT generate_series(2015,2026) AS installation_year), counts AS (
 SELECT w.field_id,EXTRACT(YEAR FROM i.installed_on)::integer AS installation_year,COUNT(*) AS installation_count
 FROM core.equipment_installation i JOIN core.well w USING(well_id) JOIN core.equipment e USING(equipment_id) JOIN core.equipment_model m USING(model_id) JOIN core.equipment_type t USING(type_id) WHERE t.code IN ('esp','rod_pump') GROUP BY 1,2
), full_statistics AS (SELECT f.field_id,f.name AS field_name,y.installation_year,COALESCE(c.installation_count,0) AS installation_count FROM core.field f CROSS JOIN years y LEFT JOIN counts c USING(field_id,installation_year)), dynamics AS (SELECT *,LAG(installation_count) OVER(PARTITION BY field_id ORDER BY installation_year) AS previous_year_count FROM full_statistics)
SELECT field_name,installation_year,installation_count,previous_year_count,installation_count-previous_year_count AS absolute_change,ROUND((installation_count-previous_year_count)::numeric/NULLIF(previous_year_count,0)*100,2) AS growth_percentage FROM dynamics ORDER BY field_id,installation_year;
-- 4. Скважины с негерметичными элементами на выбранную дату
WITH active_elements AS (SELECT COALESCE(iso.well_id,i.well_id) AS well_id,iso.is_leakproof FROM core.well_isolation_equipment iso LEFT JOIN core.equipment_installation i USING(installation_id) WHERE iso.valid_from<=DATE '2025-12-01' AND (iso.valid_to IS NULL OR iso.valid_to>DATE '2025-12-01') AND (iso.installation_id IS NULL OR (i.installed_on <= DATE '2025-12-01' AND (i.removed_on IS NULL OR i.removed_on > DATE '2025-12-01')))),
well_statistics AS (SELECT w.well_id,w.field_id,EXISTS(SELECT 1 FROM active_elements a WHERE a.well_id=w.well_id AND a.is_leakproof IS NOT NULL) AS known,EXISTS(SELECT 1 FROM active_elements a WHERE a.well_id=w.well_id AND a.is_leakproof IS FALSE) AS leaking FROM core.well w),
field_statistics AS (SELECT f.field_id,f.name AS field_name,COUNT(ws.well_id) AS total_wells,COUNT(*) FILTER(WHERE known) AS known_wells,COUNT(*) FILTER(WHERE leaking) AS leaking_wells FROM core.field f LEFT JOIN well_statistics ws USING(field_id) GROUP BY f.field_id,f.name)
SELECT field_name,total_wells,known_wells,leaking_wells,total_wells-known_wells AS wells_without_known_status,ROUND(leaking_wells::numeric/NULLIF(known_wells,0)*100,2) AS leaking_percentage FROM field_statistics ORDER BY field_id;
-- 5. Распределение на последний месячный срез и смена способа за период
WITH period AS (SELECT * FROM core.well_operation_history WHERE snapshot_date>=DATE '2015-01-01' AND snapshot_date<DATE '2026-01-01'),
current_distribution AS (SELECT COALESCE(m.name,'Неизвестно') AS method_name,COUNT(DISTINCT h.well_id) AS well_count FROM period h LEFT JOIN core.operation_method m USING(method_id) WHERE h.snapshot_date=(SELECT MAX(snapshot_date) FROM period) GROUP BY m.method_id,m.name),
method_sequence AS (SELECT well_id, snapshot_date, method_id, LAG(method_id) OVER (PARTITION BY well_id ORDER BY snapshot_date) AS previous_method_id FROM period WHERE method_id IS NOT NULL),
changed_wells AS (SELECT COUNT(DISTINCT well_id) AS changed_count FROM method_sequence WHERE previous_method_id IS NOT NULL AND method_id <> previous_method_id),period_statistics AS (SELECT COUNT(DISTINCT well_id) AS total_period_wells FROM period)
SELECT cd.*,SUM(cd.well_count) OVER() AS total_current_wells,ROUND(cd.well_count::numeric/NULLIF(SUM(cd.well_count) OVER(),0)*100,2) AS method_percentage,ps.total_period_wells,cw.changed_count,ROUND(cw.changed_count::numeric/NULLIF(ps.total_period_wells,0)*100,2) AS changed_percentage FROM current_distribution cd CROSS JOIN changed_wells cw CROSS JOIN period_statistics ps ORDER BY cd.well_count DESC;
