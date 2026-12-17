-- LAB-01 Unidad II | Actividad 2: enmascaramiento
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16

CREATE ROLE soporte NOLOGIN;

-- La vista muestra solo una parte del correo, el teléfono y el RFC.
-- No modifica los datos guardados en clientes.
CREATE VIEW v_clientes_soporte AS
SELECT id, nombre,
  CONCAT(LEFT(correo, 2), '******', SUBSTRING(correo FROM POSITION('@' IN correo))) AS correo,
  CONCAT('*******', RIGHT(telefono, 4)) AS telefono,
  CONCAT('**********', RIGHT(rfc, 4)) AS rfc
FROM clientes;

-- Soporte consulta la vista, pero no la tabla
GRANT USAGE ON SCHEMA public TO soporte;
GRANT SELECT ON v_clientes_soporte TO soporte;
REVOKE ALL ON clientes FROM soporte;

SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'soporte';

-- Prueba como soporte
SET ROLE soporte;
SELECT current_user;
SELECT * FROM v_clientes_soporte;   -- permitido
SELECT * FROM clientes;             -- se espera: permission denied for table clientes
RESET ROLE;
