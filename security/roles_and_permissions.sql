-- ============================================
-- Least-Privilege Roles and Permissions
-- ============================================
-- Read-only role
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_read') THEN
        CREATE ROLE app_read;
    END IF;
END
$$;

-- Read-write role
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_write') THEN
        CREATE ROLE app_write;
    END IF;
END
$$;

-- Allow both roles to connect to the database
GRANT CONNECT ON DATABASE bootcamp TO app_read;
GRANT CONNECT ON DATABASE bootcamp TO app_write;

-- Allow both roles to use the public schema
GRANT USAGE ON SCHEMA public TO app_read;
GRANT USAGE ON SCHEMA public TO app_write;

-- Read-only access: SELECT on all existing tables
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_read;

-- Ensure future tables also grant SELECT to app_read automatically
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO app_read;

-- Read-write access: SELECT, INSERT, UPDATE, DELETE on all existing tables
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_write;

-- Ensure future tables also grant read-write to app_write automatically
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_write;

-- Allow app_write to use sequences (needed for SERIAL/BIGSERIAL columns)
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO app_write;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT USAGE ON SEQUENCES TO app_write;
