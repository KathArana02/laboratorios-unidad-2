-- LAB-03 Unidad II | Actividad 2: minimización
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16
-- Requiere los objetos creados en el LAB-01. Los datos son ficticios.

-- Soporte recibe 4 de las 9 columnas: las que usa para atender al cliente
CREATE TABLE clientes_soporte (
  id BIGINT PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  correo VARCHAR(150) NOT NULL,
  telefono VARCHAR(20)
);

INSERT INTO clientes_soporte (id, nombre, correo, telefono)
SELECT id, nombre, correo, telefono FROM clientes;

SELECT * FROM clientes_soporte;
