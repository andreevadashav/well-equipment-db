# Результаты этапов 5–6
Проверки: NOT NULL 23502; FK 23503; UNIQUE 23505; PK 23505 field_pkey; CHECK 23514 tubing_stage_check; EXCLUDE 23P01; TRIGGER P0001 Invalid packer type or period. Все семь ожидаемых ошибок получены. После тестов field: 0. Тест триггера не изолирует отдельно проверку периода и типа.

Количество строк по таблицам: field: 10, well: 1000, equipment_type: 6, manufacturer: 10, equipment_model: 60, equipment: 8000, equipment_installation: 8000, well_lift: 3000, tubing_stage: 5400, well_isolation_equipment: 2100, operation_method: 3, well_operation_history: 132000. Всего 159589.
Месячные срезы: active 122140 (92,53%), stopped 5604 (4,25%), repair 4256 (3,22%). Синтетические данные, не отраслевая статистика.
