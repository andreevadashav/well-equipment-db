-- Выполнять один раз после исходной генерации и экспериментов с индексами.
WITH selected_equipment AS (
 SELECT i.equipment_id,i.well_id,i.depth_m,ROW_NUMBER() OVER(ORDER BY i.removed_on,i.equipment_id) AS rn
 FROM core.equipment_installation i JOIN core.equipment e USING(equipment_id) JOIN core.equipment_model m USING(model_id) JOIN core.equipment_type t USING(type_id)
 WHERE t.name='УЭЦН' AND i.removed_on<=DATE '2026-01-01' AND NOT EXISTS(SELECT 1 FROM core.equipment_installation x WHERE x.equipment_id=i.equipment_id AND x.installation_id<>i.installation_id)
 ORDER BY i.removed_on,i.equipment_id LIMIT 20
)
INSERT INTO core.equipment_installation(well_id,equipment_id,installed_on,removed_on,depth_m)
SELECT well_id,equipment_id,DATE '2026-01-01',DATE '2026-01-01'+(120+rn*7)::integer,depth_m FROM selected_equipment RETURNING *;
