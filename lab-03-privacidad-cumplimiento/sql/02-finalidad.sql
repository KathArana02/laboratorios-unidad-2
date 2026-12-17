-- LAB-03 Unidad II | Actividad 3: separación por finalidad
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16
-- Requiere los objetos creados en el LAB-01. Los datos son ficticios.

-- Clientes por ciudad
SELECT ciudad, COUNT(*) AS cantidad_clientes
FROM clientes
GROUP BY ciudad
ORDER BY cantidad_clientes DESC;

-- Clientes por rango de edad
SELECT CASE
         WHEN edad < 18 THEN 'Menor de 18'
         WHEN edad BETWEEN 18 AND 29 THEN '18-29'
         WHEN edad BETWEEN 30 AND 44 THEN '30-44'
         WHEN edad BETWEEN 45 AND 59 THEN '45-59'
         ELSE '60 o más'
       END AS rango_edad,
       COUNT(*) AS cantidad
FROM clientes
GROUP BY 1
ORDER BY rango_edad;
