-- LAB-03 Unidad II | Actividades 6, 7 y 8: derechos ARCO
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16
-- Requiere los objetos creados en el LAB-01. Los datos son ficticios.

-- Acceso: localizar los datos del titular
SELECT id, nombre, correo, telefono, rfc, edad, ciudad, codigo_postal, fecha_alta
FROM clientes
WHERE correo = 'ana.lopez@example.test';

-- Rectificación: corregir solo el dato solicitado
UPDATE clientes SET correo = 'nuevo-correo@example.com' WHERE id = 1;
SELECT id, nombre, correo FROM clientes WHERE id = 1;

-- La copia para soporte conserva el correo anterior
SELECT id, nombre, correo FROM clientes_soporte WHERE id = 1;

-- Cancelación: localizar dónde existe el titular. No se ejecuta ningún DELETE.
SELECT 'clientes' AS lugar, count(*) AS registros FROM clientes WHERE id = 1
UNION ALL
SELECT 'clientes_soporte', count(*) FROM clientes_soporte WHERE id = 1
UNION ALL
SELECT 'pii.mapa_cliente', count(*) FROM pii.mapa_cliente WHERE cliente_id = 1
UNION ALL
SELECT 'analitica.clientes', count(*)
FROM analitica.clientes a
JOIN pii.mapa_cliente m ON m.token = a.cliente_token
WHERE m.cliente_id = 1;
