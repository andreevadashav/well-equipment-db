INSERT INTO mart.fact_well_monthly (
    date_id,
    well_key,
    method_key,
    well_status,
    equipment_count,
    pump_count,
    leaking_isolation_count
)
SELECT
    h.snapshot_date,
    dw.well_key,
    dm.method_key,
    h.well_status,
    eq.equipment_count,
    eq.pump_count,
    iso.leaking_isolation_count
FROM core.well_operation_history h

JOIN mart.dim_date d
    ON d.date_id = h.snapshot_date

JOIN mart.dim_well dw
    ON dw.well_id = h.well_id
    AND h.snapshot_date >= dw.valid_from
    AND (
        dw.valid_to IS NULL
        OR h.snapshot_date < dw.valid_to
    )

JOIN mart.dim_operation_method dm
    ON dm.method_id IS NOT DISTINCT FROM h.method_id

CROSS JOIN LATERAL (
    SELECT
        COUNT(*)::integer AS equipment_count,
        COUNT(*) FILTER (
            WHERE et.code IN ('esp', 'rod_pump')
        )::integer AS pump_count
    FROM core.equipment_installation ei
    JOIN core.equipment e
        ON e.equipment_id = ei.equipment_id
    JOIN core.equipment_model em
        ON em.model_id = e.model_id
    JOIN core.equipment_type et
        ON et.type_id = em.type_id
    WHERE ei.well_id = h.well_id
        AND ei.installed_on <= h.snapshot_date
        AND (
            ei.removed_on IS NULL
            OR ei.removed_on > h.snapshot_date
        )
) eq

CROSS JOIN LATERAL (
    SELECT
        COUNT(*)::integer AS leaking_isolation_count
    FROM core.well_isolation_equipment wi
    LEFT JOIN core.equipment_installation ei
        ON ei.installation_id = wi.installation_id
    WHERE COALESCE(wi.well_id, ei.well_id) = h.well_id
        AND wi.is_leakproof = FALSE
        AND wi.valid_from <= h.snapshot_date
        AND (
            wi.valid_to IS NULL
            OR wi.valid_to > h.snapshot_date
        )
) iso;