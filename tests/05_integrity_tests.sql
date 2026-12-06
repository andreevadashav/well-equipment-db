-- Execute each statement separately on an empty teaching database. Expected errors.
-- 23502
INSERT INTO core.field(code,name) VALUES ('TEST-001',NULL);
-- 23503
INSERT INTO core.well(field_id,code,name) VALUES (-1,'TEST-WELL-001','Тестовая скважина');
-- 23505 UNIQUE
INSERT INTO core.field(code,name) VALUES ('TEST-002','Месторождение 1'),('TEST-002','Месторождение 2');
-- 23505 PRIMARY KEY
INSERT INTO core.field(field_id,code,name) OVERRIDING SYSTEM VALUE VALUES (-100,'TEST-003','Месторождение 1'),(-100,'TEST-004','Месторождение 2');
-- 23514
INSERT INTO core.tubing_stage(lift_id,stage_no,diameter_mm,length_m,steel_grade,coating,tubing_type,tube_count) VALUES (-1,1,-73,1000,'Д','Без покрытия','НКТ',100);
-- 23P01
WITH f AS (INSERT INTO core.field(code,name) VALUES ('TEST-006','Тестовое месторождение') RETURNING field_id), w AS (INSERT INTO core.well(field_id,code,name) SELECT field_id,'TEST-WELL-006','Тестовая скважина' FROM f RETURNING well_id)
INSERT INTO core.well_lift(well_id,valid_from,valid_to) SELECT well_id,DATE '2025-01-01',DATE '2025-07-01' FROM w UNION ALL SELECT well_id,DATE '2025-04-01',DATE '2025-12-01' FROM w;
-- P0001
WITH f AS (INSERT INTO core.field(code,name) VALUES ('TEST-007','Тестовое месторождение') RETURNING field_id), w AS (INSERT INTO core.well(field_id,code,name) SELECT field_id,'TEST-WELL-007','Тестовая скважина' FROM f RETURNING well_id), t AS (INSERT INTO core.equipment_type(code,name) VALUES ('test_pump','Тестовый насос') RETURNING type_id), m AS (INSERT INTO core.manufacturer(name) VALUES ('Тестовый производитель') RETURNING manufacturer_id), em AS (INSERT INTO core.equipment_model(type_id,manufacturer_id,designation) SELECT type_id,manufacturer_id,'TEST-MODEL' FROM t CROSS JOIN m RETURNING model_id), e AS (INSERT INTO core.equipment(model_id,inventory_no) SELECT model_id,'TEST-EQUIP-007' FROM em RETURNING equipment_id), i AS (INSERT INTO core.equipment_installation(well_id,equipment_id,installed_on,depth_m) SELECT well_id,equipment_id,DATE '2025-01-01',1500 FROM w CROSS JOIN e RETURNING installation_id)
INSERT INTO core.well_isolation_equipment(installation_id,element_kind,depth_top_m,valid_from) SELECT installation_id,'packer',1500,DATE '2025-01-01' FROM i;
-- Expected 0 before seeding
SELECT COUNT(*) FROM core.field;
