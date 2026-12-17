-- LAB-04 Unidad II | Actividades 3, 6, 11 y 15: configuración
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | PostgreSQL 16.16, base comercial

-- ANTES de reiniciar deben existir server.crt y server.key en el directorio de
-- datos. Si faltan y ssl = on, el servidor no arranca.
-- El certificado y pg_hba.conf se describen en configuracion/cambios.md.

ALTER SYSTEM SET listen_addresses = '127.0.0.1';
ALTER SYSTEM SET ssl = on;
ALTER SYSTEM SET idle_in_transaction_session_timeout = '5min';
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;

-- listen_addresses requiere reiniciar. Desde PowerShell:
--   docker restart dba-u2-pg
