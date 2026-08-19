-- =====================================================================
-- security/user_creation.sql
-- Application User Creation
-- =====================================================================

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'api') THEN
        CREATE USER api
            LOGIN
            PASSWORD 'strong-secret'
            IN ROLE app_write;
    ELSE
        ALTER ROLE api WITH LOGIN PASSWORD 'strong-secret';
        GRANT app_write TO api;
    END IF;
END
$$;

SELECT r.rolname AS member, g.rolname AS member_of
FROM pg_auth_members m
JOIN pg_roles r ON m.member = r.oid
JOIN pg_roles g ON m.roleid = g.oid
WHERE r.rolname = 'api';