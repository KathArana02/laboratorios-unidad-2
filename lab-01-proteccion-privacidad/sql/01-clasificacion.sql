-- LAB-01 Unidad II | Preparación y Actividad 1: clasificación de los datos
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16

-- Los datos son ficticios.
CREATE TABLE clientes (
  id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  correo VARCHAR(150) NOT NULL,
  telefono VARCHAR(20),
  rfc VARCHAR(13),
  edad INTEGER,
  ciudad VARCHAR(80),
  codigo_postal VARCHAR(10),
  fecha_alta DATE DEFAULT CURRENT_DATE
);

INSERT INTO clientes (nombre, correo, telefono, rfc, edad, ciudad, codigo_postal) VALUES
('Ana López', 'ana.lopez@example.test', '6671234567', 'LOAA850315ABC', 41, 'Culiacán', '80000'),
('Carlos Pérez', 'carlos.perez@example.test', '6672345678', 'PECA900720DEF', 35, 'Culiacán', '80100'),
('María García', 'maria.garcia@example.test', '6673456789', 'GAMA780912GHI', 47, 'Mazatlán', '82000'),
('Luis Torres', 'luis.torres@example.test', '6674567890', 'TOLU920201JKL', 34, 'Los Mochis', '81200'),
('Laura Sánchez', 'laura.sanchez@example.test', '6675678901', 'SALA880525MNO', 38, 'Culiacán', '80200');

SELECT * FROM clientes;
\d clientes

-- Clasificación (la matriz completa está en evidencias/01-clasificacion.pdf):
--   Identificadores directos:  nombre, correo, telefono, rfc
--   Cuasi-identificadores:     edad, ciudad, codigo_postal, fecha_alta
--   Identificador interno:     id
