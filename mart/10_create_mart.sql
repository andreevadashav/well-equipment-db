BEGIN;

-- Создание схемы аналитической витрины
CREATE SCHEMA IF NOT EXISTS mart;

CREATE EXTENSION IF NOT EXISTS btree_gist;

COMMENT ON SCHEMA mart IS
'Аналитическая витрина оборудования скважин по методологии Кимбалла';

-- 1. Измерение времени
CREATE TABLE mart.dim_date (
    date_id DATE PRIMARY KEY,
    year_num SMALLINT NOT NULL,
    quarter_num SMALLINT NOT NULL
        CHECK (quarter_num BETWEEN 1 AND 4),
    month_num SMALLINT NOT NULL
        CHECK (month_num BETWEEN 1 AND 12),
    month_name VARCHAR(20) NOT NULL
);

COMMENT ON TABLE mart.dim_date IS
'Измерение времени с месячной детализацией';

-- 2. Измерение способов эксплуатации
CREATE TABLE mart.dim_operation_method (
    method_key BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    method_id BIGINT UNIQUE,
    method_code VARCHAR(40) NOT NULL UNIQUE,
    method_name VARCHAR(200) NOT NULL
);

COMMENT ON TABLE mart.dim_operation_method IS
'Измерение способов эксплуатации скважин';

-- 3. Измерение скважин с историчностью SCD-2
CREATE TABLE mart.dim_well (
    well_key BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    well_id BIGINT NOT NULL,
    well_code VARCHAR(40) NOT NULL,
    well_name VARCHAR(200) NOT NULL,
    field_id BIGINT NOT NULL,
    field_name VARCHAR(200) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,

    UNIQUE (well_id, valid_from),

    CHECK (
        valid_to IS NULL
        OR valid_to > valid_from
    ),

    CHECK (
        is_current = (valid_to IS NULL)
    ),

    EXCLUDE USING gist (
        well_id WITH =,
        daterange(valid_from, valid_to, '[)') WITH &&
    )
);

CREATE UNIQUE INDEX ux_dim_well_current
    ON mart.dim_well (well_id)
    WHERE is_current = TRUE;

COMMENT ON TABLE mart.dim_well IS
'Измерение скважин с сохранением истории изменений SCD-2';

-- 4. Таблица фактов
CREATE TABLE mart.fact_well_monthly (
    fact_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    date_id DATE NOT NULL
        REFERENCES mart.dim_date(date_id),

    well_key BIGINT NOT NULL
        REFERENCES mart.dim_well(well_key),

    method_key BIGINT NOT NULL
        REFERENCES mart.dim_operation_method(method_key),

    well_status VARCHAR(100) NOT NULL,

    equipment_count INTEGER NOT NULL
        CHECK (equipment_count >= 0),

    pump_count INTEGER NOT NULL
        CHECK (pump_count >= 0),

    leaking_isolation_count INTEGER NOT NULL
        CHECK (leaking_isolation_count >= 0),

    CHECK (pump_count <= equipment_count),

    UNIQUE (date_id, well_key)
);

COMMENT ON TABLE mart.fact_well_monthly IS
'Ежемесячные факты состояния и оборудования скважин';

COMMIT;