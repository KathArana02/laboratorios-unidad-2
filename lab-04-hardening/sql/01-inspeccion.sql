-- LAB-04 Unidad II | Actividades 1 a 4, 7, 10, 11 y 15: estado inicial
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | PostgreSQL 16.16, base comercial

-- Solo consulta información. No cambia la configuración.

-- Versión, red, TLS y contraseñas
SELECT version();
SELECT name, setting FROM pg_settings
WHERE name IN ('port', 'listen_addresses', 'ssl', 'ssl_min_protocol_version', 'password_encryption')
ORDER BY name;

-- Conexiones activas
SELECT pid, usename, datname, client_addr, client_port, application_name
FROM pg_stat_activity
WHERE backend_type = 'client backend';

-- ¿La sesión actual usa TLS?
SELECT ssl, version, cipher FROM pg_stat_ssl WHERE pid = pg_backend_pid();

-- Archivos, registro y límites de conexión
SELECT name, setting FROM pg_settings
WHERE name IN ('config_file', 'hba_file', 'ident_file', 'data_directory', 'log_directory',
               'log_connections', 'log_disconnections', 'max_connections',
               'superuser_reserved_connections', 'statement_timeout',
               'idle_in_transaction_session_timeout')
ORDER BY name;

-- Reglas de acceso
SELECT line_number, type, database, user_name, address, auth_method
FROM pg_hba_file_rules
ORDER BY line_number;

-- Extensiones
SELECT extname, extversion FROM pg_extension ORDER BY extname;
