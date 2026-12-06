-- PostgreSQL 15. Запуск один раз в пустой учебной БД.
BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE SCHEMA IF NOT EXISTS core;

CREATE TABLE core.field (
    field_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code varchar(40) NOT NULL UNIQUE,
    name varchar(200) NOT NULL
);
COMMENT ON TABLE core.field IS 'Месторождение';
COMMENT ON COLUMN core.field.field_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.field.code IS 'Уникальный код';
COMMENT ON COLUMN core.field.name IS 'Наименование';

CREATE TABLE core.well (
    well_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    field_id bigint NOT NULL REFERENCES core.field ON DELETE RESTRICT,
    code varchar(40) NOT NULL UNIQUE,
    name varchar(200) NOT NULL
);
COMMENT ON TABLE core.well IS 'Скважина';
COMMENT ON COLUMN core.well.well_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.well.field_id IS 'Ссылка на field';
COMMENT ON COLUMN core.well.code IS 'Код скважины';
COMMENT ON COLUMN core.well.name IS 'Наименование скважины';

CREATE TABLE core.equipment_type (
    type_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code varchar(40) NOT NULL UNIQUE,
    name varchar(120) NOT NULL
);
COMMENT ON TABLE core.equipment_type IS 'Тип оборудования';
COMMENT ON COLUMN core.equipment_type.type_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.equipment_type.code IS 'Уникальный код';
COMMENT ON COLUMN core.equipment_type.name IS 'Наименование';

CREATE TABLE core.manufacturer (
    manufacturer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(200) NOT NULL UNIQUE
);
COMMENT ON TABLE core.manufacturer IS 'Производитель';
COMMENT ON COLUMN core.manufacturer.manufacturer_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.manufacturer.name IS 'Наименование производителя';

CREATE TABLE core.equipment_model (
    model_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_id bigint NOT NULL REFERENCES core.equipment_type ON DELETE RESTRICT,
    manufacturer_id bigint NOT NULL REFERENCES core.manufacturer ON DELETE RESTRICT,
    designation varchar(120) NOT NULL,
    description text,
    UNIQUE (manufacturer_id, type_id, designation)
);
COMMENT ON TABLE core.equipment_model IS 'Модель оборудования';
COMMENT ON COLUMN core.equipment_model.model_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.equipment_model.type_id IS 'Ссылка на equipment_type';
COMMENT ON COLUMN core.equipment_model.manufacturer_id IS 'Ссылка на manufacturer';
COMMENT ON COLUMN core.equipment_model.designation IS 'Обозначение модели';
COMMENT ON COLUMN core.equipment_model.description IS 'Описание модели';

CREATE TABLE core.equipment (
    equipment_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id bigint NOT NULL REFERENCES core.equipment_model ON DELETE RESTRICT,
    inventory_no varchar(80) NOT NULL UNIQUE,
    serial_no varchar(80)
);
COMMENT ON TABLE core.equipment IS 'Экземпляр оборудования';
COMMENT ON COLUMN core.equipment.equipment_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.equipment.model_id IS 'Ссылка на equipment_model';
COMMENT ON COLUMN core.equipment.inventory_no IS 'Инвентарный номер';
COMMENT ON COLUMN core.equipment.serial_no IS 'Заводской номер';

CREATE TABLE core.equipment_installation (
    installation_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    well_id bigint NOT NULL REFERENCES core.well ON DELETE RESTRICT,
    equipment_id bigint NOT NULL REFERENCES core.equipment ON DELETE RESTRICT,
    installed_on date NOT NULL,
    removed_on date,
    depth_m numeric(9,2),
    CHECK (removed_on IS NULL OR removed_on > installed_on),
    CHECK (depth_m >= 0),
    EXCLUDE USING gist (equipment_id WITH =, daterange(installed_on, removed_on, '[)') WITH &&)
);
COMMENT ON TABLE core.equipment_installation IS 'Установка оборудования';
COMMENT ON COLUMN core.equipment_installation.installation_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.equipment_installation.well_id IS 'Ссылка на well';
COMMENT ON COLUMN core.equipment_installation.equipment_id IS 'Ссылка на equipment';
COMMENT ON COLUMN core.equipment_installation.installed_on IS 'Дата монтажа включительно';
COMMENT ON COLUMN core.equipment_installation.removed_on IS 'Дата демонтажа исключительно';
COMMENT ON COLUMN core.equipment_installation.depth_m IS 'Глубина установки, м';

CREATE TABLE core.well_lift (
    lift_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    well_id bigint NOT NULL REFERENCES core.well ON DELETE RESTRICT,
    valid_from date NOT NULL,
    valid_to date,
    CHECK (valid_to IS NULL OR valid_to > valid_from),
    EXCLUDE USING gist (well_id WITH =, daterange(valid_from, valid_to, '[)') WITH &&)
);
COMMENT ON TABLE core.well_lift IS 'Конструкция лифта';
COMMENT ON COLUMN core.well_lift.lift_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.well_lift.well_id IS 'Ссылка на well';
COMMENT ON COLUMN core.well_lift.valid_from IS 'Начало действия включительно';
COMMENT ON COLUMN core.well_lift.valid_to IS 'Конец действия исключительно';

CREATE TABLE core.tubing_stage (
    lift_id bigint NOT NULL REFERENCES core.well_lift ON DELETE RESTRICT,
    stage_no smallint NOT NULL,
    diameter_mm numeric(7,2) NOT NULL,
    length_m numeric(9,2) NOT NULL,
    steel_grade varchar(30) NOT NULL,
    coating varchar(80),
    tubing_type varchar(80),
    tube_count integer NOT NULL,
    PRIMARY KEY (lift_id, stage_no),
    CHECK (stage_no > 0 AND diameter_mm > 0 AND length_m > 0 AND tube_count > 0)
);
COMMENT ON TABLE core.tubing_stage IS 'Ступень НКТ';
COMMENT ON COLUMN core.tubing_stage.lift_id IS 'Ссылка на well_lift';
COMMENT ON COLUMN core.tubing_stage.stage_no IS 'Номер ступени';
COMMENT ON COLUMN core.tubing_stage.diameter_mm IS 'Диаметр, мм';
COMMENT ON COLUMN core.tubing_stage.length_m IS 'Длина, м';
COMMENT ON COLUMN core.tubing_stage.steel_grade IS 'Марка стали';
COMMENT ON COLUMN core.tubing_stage.coating IS 'Покрытие';
COMMENT ON COLUMN core.tubing_stage.tubing_type IS 'Тип НКТ';
COMMENT ON COLUMN core.tubing_stage.tube_count IS 'Количество труб';

CREATE TABLE core.well_isolation_equipment (
    isolation_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    well_id bigint REFERENCES core.well ON DELETE RESTRICT,
    installation_id bigint REFERENCES core.equipment_installation ON DELETE RESTRICT,
    element_kind varchar(20) NOT NULL,
    depth_top_m numeric(9,2) NOT NULL,
    depth_bottom_m numeric(9,2),
    is_leakproof boolean,
    valid_from date NOT NULL,
    valid_to date,
    CHECK (valid_to IS NULL OR valid_to > valid_from),
    CHECK (depth_top_m >= 0 AND (depth_bottom_m IS NULL OR depth_bottom_m >= depth_top_m)),
    CHECK ((element_kind = 'packer' AND installation_id IS NOT NULL AND well_id IS NULL) OR (element_kind = 'cement_bridge' AND installation_id IS NULL AND well_id IS NOT NULL)),
    EXCLUDE USING gist (installation_id WITH =, daterange(valid_from, valid_to, '[)') WITH &&) WHERE (installation_id IS NOT NULL)
);
COMMENT ON TABLE core.well_isolation_equipment IS 'Разобщающее оборудование';
COMMENT ON COLUMN core.well_isolation_equipment.isolation_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.well_isolation_equipment.well_id IS 'Ссылка на well';
COMMENT ON COLUMN core.well_isolation_equipment.installation_id IS 'Ссылка на equipment_installation';
COMMENT ON COLUMN core.well_isolation_equipment.element_kind IS 'Вид: packer или cement_bridge';
COMMENT ON COLUMN core.well_isolation_equipment.depth_top_m IS 'Верхняя глубина, м';
COMMENT ON COLUMN core.well_isolation_equipment.depth_bottom_m IS 'Нижняя глубина, м';
COMMENT ON COLUMN core.well_isolation_equipment.is_leakproof IS 'Герметичность; NULL — неизвестно';
COMMENT ON COLUMN core.well_isolation_equipment.valid_from IS 'Начало действия включительно';
COMMENT ON COLUMN core.well_isolation_equipment.valid_to IS 'Конец действия исключительно';

CREATE TABLE core.operation_method (
    method_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code varchar(40) NOT NULL UNIQUE,
    name varchar(120) NOT NULL
);
COMMENT ON TABLE core.operation_method IS 'Способ эксплуатации';
COMMENT ON COLUMN core.operation_method.method_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.operation_method.code IS 'Уникальный код';
COMMENT ON COLUMN core.operation_method.name IS 'Наименование';

CREATE TABLE core.well_operation_history (
    history_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    well_id bigint NOT NULL REFERENCES core.well ON DELETE RESTRICT,
    method_id bigint REFERENCES core.operation_method ON DELETE RESTRICT,
    snapshot_date date NOT NULL,
    well_status varchar(40) NOT NULL,
    UNIQUE (well_id, snapshot_date),
    CHECK (EXTRACT(DAY FROM snapshot_date) = 1)
);
COMMENT ON TABLE core.well_operation_history IS 'История эксплуатации';
COMMENT ON COLUMN core.well_operation_history.history_id IS 'Идентификатор записи';
COMMENT ON COLUMN core.well_operation_history.well_id IS 'Ссылка на well';
COMMENT ON COLUMN core.well_operation_history.method_id IS 'Ссылка на operation_method';
COMMENT ON COLUMN core.well_operation_history.snapshot_date IS 'Дата месячного среза';
COMMENT ON COLUMN core.well_operation_history.well_status IS 'Состояние скважины';

-- Проверка пакера и периода его состояния.
CREATE FUNCTION core.check_packer() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE i core.equipment_installation%ROWTYPE; k text;
BEGIN
    IF NEW.element_kind = 'packer' THEN
        SELECT * INTO STRICT i FROM core.equipment_installation
        WHERE installation_id = NEW.installation_id FOR UPDATE;
        SELECT t.code INTO STRICT k FROM core.equipment e
        JOIN core.equipment_model m USING (model_id)
        JOIN core.equipment_type t USING (type_id)
        WHERE e.equipment_id = i.equipment_id;
        IF k <> 'packer' OR NOT (daterange(NEW.valid_from, NEW.valid_to, '[)')
            <@ daterange(i.installed_on, i.removed_on, '[)')) THEN
            RAISE EXCEPTION 'Invalid packer type or period';
        END IF;
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER check_packer BEFORE INSERT OR UPDATE ON core.well_isolation_equipment
FOR EACH ROW EXECUTE FUNCTION core.check_packer();
CREATE FUNCTION core.guard_installation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM core.well_isolation_equipment s
        WHERE s.installation_id = OLD.installation_id AND
        (NEW.equipment_id <> OLD.equipment_id OR NEW.well_id <> OLD.well_id OR
         NOT (daterange(s.valid_from, s.valid_to, '[)') <@
              daterange(NEW.installed_on, NEW.removed_on, '[)')))) THEN
        RAISE EXCEPTION 'Installation conflicts with packer history';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER guard_installation BEFORE UPDATE ON core.equipment_installation
FOR EACH ROW EXECUTE FUNCTION core.guard_installation();
-- Классификация зарегистрированных экземпляров неизменна.
CREATE FUNCTION core.guard_classification() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_TABLE_NAME = 'equipment' THEN
        IF NEW.model_id <> OLD.model_id THEN RAISE EXCEPTION 'Immutable model'; END IF;
    ELSIF TG_TABLE_NAME = 'equipment_model' THEN
        IF NEW.type_id <> OLD.type_id THEN RAISE EXCEPTION 'Immutable type'; END IF;
    ELSIF TG_TABLE_NAME = 'equipment_type' THEN
        IF NEW.code <> OLD.code THEN RAISE EXCEPTION 'Immutable type code'; END IF;
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER guard_equipment BEFORE UPDATE ON core.equipment
FOR EACH ROW EXECUTE FUNCTION core.guard_classification();
CREATE TRIGGER guard_model BEFORE UPDATE ON core.equipment_model
FOR EACH ROW EXECUTE FUNCTION core.guard_classification();
CREATE TRIGGER guard_type BEFORE UPDATE ON core.equipment_type
FOR EACH ROW EXECUTE FUNCTION core.guard_classification();
COMMIT;
-- Проверка: ожидается 12 таблиц.
SELECT count(*) FROM information_schema.tables
WHERE table_schema = 'core' AND table_type = 'BASE TABLE';
