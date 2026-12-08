-- Sample time-series schema used by the example agent prompts.
-- Run it through the agent ("run examples/schema.sql") or directly:
--   tiger db query -f examples/schema.sql

CREATE TABLE IF NOT EXISTS sensor_readings (
    time        TIMESTAMPTZ      NOT NULL,
    device_id   TEXT             NOT NULL,
    temperature DOUBLE PRECISION,
    humidity    DOUBLE PRECISION
);

-- Turn it into a hypertable (TimescaleDB) partitioned on time.
SELECT create_hypertable('sensor_readings', 'time', if_not_exists => TRUE);

-- A useful index for per-device lookups.
CREATE INDEX IF NOT EXISTS sensor_readings_device_time_idx
    ON sensor_readings (device_id, time DESC);

-- Optional: native compression after 7 days.
ALTER TABLE sensor_readings SET (timescaledb.compress);
SELECT add_compression_policy('sensor_readings', INTERVAL '7 days', if_not_exists => TRUE);

-- Example rollup the agent can run via db_query:
-- SELECT time_bucket('1 hour', time) AS hour,
--        device_id,
--        avg(temperature) AS avg_temp,
--        avg(humidity)    AS avg_humidity
-- FROM sensor_readings
-- WHERE time > now() - INTERVAL '24 hours'
-- GROUP BY hour, device_id
-- ORDER BY hour DESC, device_id;
