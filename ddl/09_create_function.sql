CREATE OR REPLACE FUNCTION core.calculate_duration_change(p_previous_days INTEGER, p_current_days INTEGER)
RETURNS NUMERIC LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
    IF p_previous_days IS NULL OR p_current_days IS NULL THEN RETURN NULL; END IF;
    IF p_previous_days < 0 OR p_current_days < 0 THEN
        RAISE EXCEPTION 'Duration cannot be negative' USING ERRCODE = '22023';
    END IF;
    IF p_previous_days = 0 THEN RETURN NULL; END IF;
    RETURN ROUND((p_current_days::NUMERIC - p_previous_days) / p_previous_days * 100, 2);
END;
$$;
COMMENT ON FUNCTION core.calculate_duration_change(INTEGER, INTEGER)
IS 'Расчёт процентного изменения продолжительности эксплуатации оборудования';
