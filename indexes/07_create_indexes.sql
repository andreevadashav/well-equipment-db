CREATE INDEX idx_installation_well_id ON core.equipment_installation USING btree (well_id);

CREATE INDEX idx_installation_equipment_completed
ON core.equipment_installation USING btree (equipment_id, installed_on DESC)
WHERE removed_on IS NOT NULL;

CREATE INDEX idx_history_snapshot_date_brin ON core.well_operation_history USING brin (snapshot_date);

CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_equipment_serial_hash ON core.equipment USING HASH (serial_no);
CREATE INDEX idx_equipment_inventory_gin ON core.equipment USING GIN (inventory_no gin_trgm_ops);
ANALYZE core.equipment;
