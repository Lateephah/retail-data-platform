CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- Verify the schemas
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('staging', 'analytics');