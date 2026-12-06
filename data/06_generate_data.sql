-- PostgreSQL 15. Synthetic educational dataset, run once on empty core.
BEGIN;
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM core.field) OR EXISTS (SELECT 1 FROM core.equipment_type) OR EXISTS (SELECT 1 FROM core.manufacturer) OR EXISTS (SELECT 1 FROM core.operation_method) THEN
 RAISE EXCEPTION 'Core must be empty before generation'; END IF;
END $$;
INSERT INTO core.field(code,name)
SELECT 'F-'||g, 'Учебное месторождение '||g FROM generate_series(1,10) g;
INSERT INTO core.well(field_id,code,name)
SELECT f.field_id,'W-'||g,'Скважина '||g FROM generate_series(1,1000) g
JOIN core.field f ON f.code='F-'||(1+floor(10*power((g-1)/1000.0,1.5))::int);
INSERT INTO core.equipment_type(code,name) VALUES
('esp','УЭЦН'),('rod_pump','Штанговый насос'),('packer','Пакер'),('gaslift_valve','Газлифтный клапан'),('anchor','Якорь'),('check_valve','Обратный клапан');
INSERT INTO core.manufacturer(name) SELECT 'Учебный производитель '||g FROM generate_series(1,10) g;
INSERT INTO core.equipment_model(type_id,manufacturer_id,designation,description)
SELECT t.type_id,m.manufacturer_id,t.code||'-'||g,'Синтетическая модель'
FROM core.equipment_type t CROSS JOIN generate_series(1,10) g
JOIN core.manufacturer m ON m.name='Учебный производитель '||g;
INSERT INTO core.operation_method(code,name) VALUES ('mechanical','Механизированный'),('gaslift','Газлифтный'),('combined','Комбинированный');
-- Stable ordinal numbers independent of identity sequence gaps.
CREATE TEMP TABLE gen_w ON COMMIT DROP AS SELECT well_id,substring(code from 3)::int n FROM core.well;
CREATE TEMP TABLE gen_install ON COMMIT DROP AS
SELECT w.well_id,w.n,s, k.kind,
 'EQ-'||w.n||'-'||s||'-'||k.kind AS inv,
 (DATE '2015-01-01'+(s*interval '3 years')+((w.n%90)*interval '1 day'))::date AS start_date,
 CASE WHEN s<3 THEN (DATE '2015-01-01'+((s+1)*interval '3 years')+((w.n%90)*interval '1 day'))::date END AS end_date,
 (1200+w.n%1600+CASE WHEN k.kind='packer' THEN -100 ELSE 0 END)::numeric AS depth
FROM gen_w w CROSS JOIN generate_series(0,3) s
CROSS JOIN LATERAL (VALUES (CASE WHEN w.n%10=0 THEN 'gaslift_valve' WHEN w.n%5=0 THEN 'rod_pump' ELSE 'esp' END), (CASE WHEN w.n%2=0 THEN 'packer' WHEN w.n%4=1 THEN 'anchor' ELSE 'check_valve' END)) k(kind);
INSERT INTO core.equipment(model_id,inventory_no,serial_no)
SELECT m.model_id,g.inv,CASE WHEN g.n%17<>0 THEN 'SN-'||g.inv END
FROM gen_install g JOIN core.equipment_type t ON t.code=g.kind
JOIN core.equipment_model m ON m.type_id=t.type_id AND m.designation=t.code||'-'||(1+(g.n+g.s)%10);
INSERT INTO core.equipment_installation(well_id,equipment_id,installed_on,removed_on,depth_m)
SELECT g.well_id,e.equipment_id,g.start_date,g.end_date,g.depth FROM gen_install g JOIN core.equipment e ON e.inventory_no=g.inv;
INSERT INTO core.well_lift(well_id,valid_from,valid_to)
SELECT w.well_id,(DATE '2015-01-01'+s*interval '4 years')::date,
CASE WHEN s<2 THEN (DATE '2015-01-01'+(s+1)*interval '4 years')::date END
FROM gen_w w CROSS JOIN generate_series(0,2) s;
INSERT INTO core.tubing_stage(lift_id,stage_no,diameter_mm,length_m,steel_grade,coating,tubing_type,tube_count)
SELECT l.lift_id,s,CASE WHEN s=1 THEN 89 ELSE 73 END, (70+w.n%65)*9.5,
CASE WHEN w.n%3=0 THEN 'Е' ELSE 'Д' END,CASE WHEN w.n%4=0 THEN 'Защитное' ELSE 'Без покрытия' END,'НКТ',70+w.n%65
FROM core.well_lift l JOIN gen_w w USING(well_id) CROSS JOIN LATERAL generate_series(1,CASE WHEN w.n%5=0 THEN 1 ELSE 2 END) s;
INSERT INTO core.well_isolation_equipment(installation_id,element_kind,depth_top_m,depth_bottom_m,is_leakproof,valid_from,valid_to)
SELECT i.installation_id,'packer',i.depth_m,i.depth_m+2,CASE WHEN g.n%19=0 THEN NULL WHEN (g.n+g.s)%13=0 THEN false ELSE true END,i.installed_on,i.removed_on
FROM gen_install g JOIN core.equipment e ON e.inventory_no=g.inv JOIN core.equipment_installation i USING(equipment_id) WHERE g.kind='packer';
INSERT INTO core.well_isolation_equipment(well_id,element_kind,depth_top_m,depth_bottom_m,is_leakproof,valid_from)
SELECT well_id,'cement_bridge',1800+n%500,1820+n%500,CASE WHEN n%30=0 THEN NULL ELSE true END,DATE '2022-01-01' FROM gen_w WHERE n%10=0;
INSERT INTO core.well_operation_history(well_id,method_id,snapshot_date,well_status)
SELECT w.well_id,CASE WHEN (w.n+q.m)%97=0 THEN NULL ELSE o.method_id END,
(DATE '2015-01-01'+q.m*interval '1 month')::date,
CASE WHEN (w.n+q.m)%31=0 THEN 'repair' WHEN (w.n+q.m)%23=0 THEN 'stopped' ELSE 'active' END
FROM gen_w w CROSS JOIN generate_series(0,131) q(m)
JOIN core.operation_method o ON o.code=CASE WHEN w.n%10=0 THEN 'gaslift' WHEN w.n%20=3 AND q.m>=72 THEN 'combined' ELSE 'mechanical' END;
COMMIT;
-- Verification
SELECT 'field' AS table_name,count(*) FROM core.field
UNION ALL SELECT 'well',count(*) FROM core.well
UNION ALL SELECT 'equipment_type',count(*) FROM core.equipment_type
UNION ALL SELECT 'manufacturer',count(*) FROM core.manufacturer
UNION ALL SELECT 'equipment_model',count(*) FROM core.equipment_model
UNION ALL SELECT 'equipment',count(*) FROM core.equipment
UNION ALL SELECT 'equipment_installation',count(*) FROM core.equipment_installation
UNION ALL SELECT 'well_lift',count(*) FROM core.well_lift
UNION ALL SELECT 'tubing_stage',count(*) FROM core.tubing_stage
UNION ALL SELECT 'well_isolation_equipment',count(*) FROM core.well_isolation_equipment
UNION ALL SELECT 'operation_method',count(*) FROM core.operation_method
UNION ALL SELECT 'well_operation_history',count(*) FROM core.well_operation_history;
