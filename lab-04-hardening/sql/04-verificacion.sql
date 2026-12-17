-- LAB-04 Unidad II | Verificación después del hardening
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | PostgreSQL 16.16, base comercial

-- 1. Como administrador, desde el propio servidor:
--      docker exec -it -u postgres dba-u2-pg psql -d comercial
SELECT name, setting FROM pg_settings
WHERE name IN ('listen_addresses', 'port', 'ssl', 'ssl_min_protocol_version',
               'password_encryption', 'log_connections', 'log_disconnections',
               'idle_in_transaction_session_timeout')
ORDER BY name;

-- La columna error debe estar vacía
SELECT line_number, type, database, user_name, address, auth_method, error
FROM pg_hba_file_rules;

SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin, rolconnlimit
FROM pg_roles
WHERE rolname NOT LIKE 'pg_%'
ORDER BY rolname;

-- 2. Como app_ventas, con sslmode=verify-full:
SELECT current_user, ssl, version, cipher FROM pg_stat_ssl WHERE pid = pg_backend_pid();
SELECT count(*) FROM clientes;          -- permitido: 5
-- DELETE FROM clientes;                -- probado: permission denied. No ejecutar como administrador.

-- 3. Como consulta, con sslmode=verify-full:
SELECT * FROM v_analitica_clientes;     -- permitido
-- SELECT * FROM clientes;              -- probado: permission denied
