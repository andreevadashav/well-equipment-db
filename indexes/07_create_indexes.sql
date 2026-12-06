CREATE INDEX idx_installation_well_id ON core.equipment_installation USING btree (well_id);

CREATE INDEX idx_installation_equipment_completed
ON core.equipment_installation USING btree (equipment_id, installed_on DESC)
WHERE removed_on IS NOT NULL;

CREATE INDEX idx_history_snapshot_date_brin ON core.well_operation_history USING brin (snapshot_date);
