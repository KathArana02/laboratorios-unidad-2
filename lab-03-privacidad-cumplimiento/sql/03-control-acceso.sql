-- LAB-03 Unidad II | Actividad 4: control de acceso por finalidad
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16
-- Requiere los objetos creados en el LAB-01. Los datos son ficticios.

-- El rol analista ya existía desde el LAB-01. Si no existe:
-- CREATE ROLE analista NOLOGIN;

CREATE VIEW v_analitica_clientes AS
SELECT ciudad,
       CASE
         WHEN edad < 18 THEN 'Menor de 18'
         WHEN edad BETWEEN 18 AND 29 THEN '18-29'
         WHEN edad BETWEEN 30 AND 44 THEN '30-44'
         WHEN edad BETWEEN 45 AND 59 THEN '45-59'
         ELSE '60 o más'
       END AS rango_edad
FROM clientes;

GRANT USAGE ON SCHEMA public TO analista;
GRANT SELECT ON v_analitica_clientes TO analista;

SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'analista';

-- Prueba como analista
SET ROLE analista;
SELECT * FROM v_analitica_clientes;   -- permitido
SELECT * FROM clientes;               -- se espera: permission denied
SELECT * FROM clientes_soporte;       -- se espera: permission denied
RESET ROLE;
