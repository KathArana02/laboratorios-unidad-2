-- LAB-04 Unidad II | Actividades 8 y 9: roles y cuentas separadas
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | PostgreSQL 16.16, base comercial

-- Roles existentes, sin los predefinidos de PostgreSQL
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin, rolconnlimit
FROM pg_roles
WHERE rolname NOT LIKE 'pg_%'
ORDER BY rolname;

-- Sustituir <REDACTED> por una contraseña propia. No guardarla en este archivo.
CREATE ROLE app_ventas LOGIN PASSWORD '<REDACTED>' CONNECTION LIMIT 20;
CREATE ROLE consulta LOGIN PASSWORD '<REDACTED>' CONNECTION LIMIT 5;

-- Solo las cuentas autorizadas pueden conectarse a la base
REVOKE CONNECT ON DATABASE comercial FROM PUBLIC;
GRANT CONNECT ON DATABASE comercial TO app_ventas, consulta;
GRANT USAGE ON SCHEMA public TO app_ventas, consulta;

-- Aplicación: consulta, alta y modificación. Sin DELETE.
GRANT SELECT, INSERT, UPDATE ON clientes TO app_ventas;
GRANT USAGE ON SEQUENCE clientes_id_seq TO app_ventas;
ALTER ROLE app_ventas SET statement_timeout = '30s';

-- Consulta: solo la vista sin datos de contacto ni RFC (LAB-03)
GRANT SELECT ON v_analitica_clientes TO consulta;
