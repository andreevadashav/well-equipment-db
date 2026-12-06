WITH installation_history AS (
    SELECT e.inventory_no, i.installed_on, i.removed_on,
        i.removed_on - i.installed_on AS duration_days,
        LAG(i.removed_on - i.installed_on) OVER (
            PARTITION BY i.equipment_id ORDER BY i.installed_on
        ) AS previous_duration_days
    FROM core.equipment_installation i
    JOIN core.equipment e USING (equipment_id)
    WHERE i.removed_on IS NOT NULL
)
SELECT inventory_no, installed_on, removed_on, previous_duration_days, duration_days,
    core.calculate_duration_change(previous_duration_days, duration_days) AS change_percent
FROM installation_history
WHERE previous_duration_days IS NOT NULL
ORDER BY inventory_no;
