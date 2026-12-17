-- LAB-01 Unidad II | Actividad 7: retención de datos
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16

-- Este script solo identifica registros. No elimina información.

-- 1. Registros que superan el periodo hipotético de cinco años
SELECT * FROM clientes
WHERE fecha_alta < CURRENT_DATE - INTERVAL '5 years';

-- 2. Prueba de la consulta con fechas simuladas.
--    ROLLBACK deshace el cambio, así que los datos no se modifican.
BEGIN;
UPDATE clientes SET fecha_alta = DATE '2020-03-10' WHERE id IN (2, 4);
SELECT id, fecha_alta FROM clientes
WHERE fecha_alta < CURRENT_DATE - INTERVAL '5 years'
ORDER BY id;
ROLLBACK;

-- 3. Comprobar que las fechas originales se conservaron
SELECT id, fecha_alta FROM clientes ORDER BY id;
