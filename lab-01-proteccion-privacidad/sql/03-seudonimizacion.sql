-- LAB-01 Unidad II | Actividades 3 y 4: seudonimización y separación de funciones
-- Estudiante: Arana Hernández Katherine | Grupo 4-3
-- Fecha: 2026-12-16 | Sesión: postgres en la base comercial, PostgreSQL 16.16

CREATE SCHEMA pii;         -- mapa que permite recuperar la identidad
CREATE SCHEMA analitica;   -- datos para análisis

CREATE TABLE pii.mapa_cliente (
  token UUID PRIMARY KEY,
  cliente_id BIGINT UNIQUE REFERENCES public.clientes(id)
);

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- El token es aleatorio: no se calcula a partir de los datos del cliente
INSERT INTO pii.mapa_cliente (token, cliente_id)
SELECT gen_random_uuid(), id FROM clientes;

SELECT * FROM pii.mapa_cliente;

-- Conjunto para analítica: sin nombre, correo, teléfono ni RFC
CREATE TABLE analitica.clientes AS
SELECT m.token AS cliente_token, c.edad, c.ciudad, c.codigo_postal, c.fecha_alta
FROM pii.mapa_cliente m
JOIN clientes c ON c.id = m.cliente_id;

SELECT * FROM analitica.clientes;

-- Separación de funciones.
-- La guía escribe el esquema con acento (analítica); se corrigió a analitica.
CREATE ROLE analista NOLOGIN;
GRANT USAGE ON SCHEMA analitica TO analista;
GRANT SELECT ON analitica.clientes TO analista;

SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'analista';

-- Prueba como analista
SET ROLE analista;
SELECT current_user;
SELECT * FROM analitica.clientes;    -- permitido
SELECT * FROM pii.mapa_cliente;      -- se espera: permission denied for schema pii
SELECT * FROM public.clientes;       -- se espera: permission denied for table clientes
RESET ROLE;
