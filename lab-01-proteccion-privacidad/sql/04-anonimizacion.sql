-- LAB-01 Unidad II | Actividades 5 y 6: anonimización y riesgo de reidentificación
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16

-- 1. Generalizar la edad
SELECT CASE
         WHEN edad BETWEEN 18 AND 30 THEN '18-30'
         WHEN edad BETWEEN 31 AND 45 THEN '31-45'
         ELSE '46+'
       END AS rango_edad,
       COUNT(*) AS total
FROM clientes
GROUP BY 1;

-- 2. Generalizar la región
SELECT LEFT(codigo_postal, 2) AS region, COUNT(*) AS total
FROM clientes
GROUP BY 1;

-- 3. Combinar atributos. Aparecen grupos de una sola persona.
SELECT CASE
         WHEN edad BETWEEN 18 AND 30 THEN '18-30'
         WHEN edad BETWEEN 31 AND 45 THEN '31-45'
         ELSE '46+'
       END AS rango_edad,
       LEFT(codigo_postal, 2) AS region,
       COUNT(*) AS total
FROM clientes
GROUP BY 1, 2;

-- 4. Suprimir los grupos con menos de cinco registros (umbral didáctico)
SELECT CASE
         WHEN edad BETWEEN 18 AND 30 THEN '18-30'
         WHEN edad BETWEEN 31 AND 45 THEN '31-45'
         ELSE '46+'
       END AS rango_edad,
       LEFT(codigo_postal, 2) AS region,
       COUNT(*) AS total
FROM clientes
GROUP BY 1, 2
HAVING COUNT(*) >= 5;

-- 5. Reto: se elimina la edad, se amplía la región y se conserva el umbral
SELECT LEFT(codigo_postal, 1) || 'xxxx' AS zona, COUNT(*) AS total
FROM clientes
GROUP BY 1
HAVING COUNT(*) >= 5;
