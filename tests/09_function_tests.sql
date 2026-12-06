SELECT
    core.calculate_duration_change(100, 150) AS increase_percent,
    core.calculate_duration_change(100, 50) AS decrease_percent,
    core.calculate_duration_change(100, 100) AS no_change,
    core.calculate_duration_change(NULL, 100) AS null_previous,
    core.calculate_duration_change(100, NULL) AS null_current,
    core.calculate_duration_change(0, 100) AS zero_previous,
    core.calculate_duration_change(100, 0) AS zero_current,
    core.calculate_duration_change(1096, 204) AS equipment_example;
-- Отдельный негативный тест: ожидается P0001.
-- SELECT core.calculate_duration_change(100, -50);
