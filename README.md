# Проектирование базы данных оборудования на скважинах
Андреева Д.В. | PostgreSQL 15 | учебные синтетические данные.

Схема core: 12 сущностей, центральная — скважина. Схема mart: звезда, один факт и три измерения, SCD2 для скважины.

## Разделы
- docs — предметная область, сущности, модели Draw.io, нормализация и проверки DDL.
- ddl — создание core и функция изменения длительности.
- data — генерация и дополнительные установки.
- indexes — B-tree, частичный B-tree, BRIN, HASH, GIN; GiST используется ограничениями EXCLUDE.
- queries — пять аналитических бизнес-вопросов и результаты.
- mart — создание, загрузка, SCD2, аналитика и проверки.
- tests — проверки целостности, данных и функции.

## Воспроизведение на отдельной пустой учебной БД
1. docker compose up -d; подключиться через DBeaver по параметрам docker-compose.yml.
2. ddl/05_create_core.sql, data/06_generate_data.sql, data/08_extend_data.sql (однократно).
3. indexes/07_explain_queries.sql до и после indexes/07_create_indexes.sql; повторить замеры.
4. ddl/09_create_function.sql; tests/09_function_tests.sql; queries/08_business_queries.sql.
5. mart/10_create_mart.sql, 10_load_dimensions.sql, 10_scd2.sql, 10_load_fact.sql, 10_validation.sql, 10_analytics.sql.

Не запускать создание схем повторно на рабочей БД без резервной копии. Скрипты восстановлены по результатам DBeaver и исходному репозиторию; полный повторный запуск новой сборки ещё не выполнен. Старые презентация и Word с моделями сохранены для сверки; новые скриншоты находятся в screenshots/revision. Отдельные отчёты 7–10 и презентация требуют обновления. См. docs/UPDATE_STATUS.md.
