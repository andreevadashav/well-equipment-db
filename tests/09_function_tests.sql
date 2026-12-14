SELECT *, core.calculate_duration_change(previous_days,current_days) AS actual_result,
 core.calculate_duration_change(previous_days,current_days) IS NOT DISTINCT FROM expected_result AS test_passed
FROM (VALUES ('increase',100,125,25.00),('decrease',100,75,-25.00),('equal',100,100,0.00),('fraction',300,310,3.33),('zero current',100,0,-100.00),('zero previous',0,100,NULL),('both zero',0,0,NULL),('null previous',NULL,100,NULL),('null current',100,NULL,NULL),('both null',NULL,NULL,NULL)) t(test_name,previous_days,current_days,expected_result);
-- Выполнять отдельно; ожидается SQLSTATE 22023:
-- SELECT core.calculate_duration_change(-100,125);
-- SELECT core.calculate_duration_change(100,-25);
-- SELECT core.calculate_duration_change(0,-10);
