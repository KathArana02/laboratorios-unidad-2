-- ACTIVIDAD 1: PROTECCIÓN DE CREDENCIALES

CREATE EXTENSION IF NOT EXISTS pgcrypto;
SELECT extname FROM pg_extension WHERE extname = 'pgcrypto';
CREATE TABLE IF NOT EXISTS clientes (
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
SELECT * FROM clientes;

-- Crear tabla insegura de prueba
CREATE TABLE usuarios_insegura (
    id BIGSERIAL PRIMARY KEY,
    usuario VARCHAR(50) NOT NULL,
    password VARCHAR(100) NOT NULL
);

-- Insertar un usuario con contraseña en texto claro
INSERT INTO usuarios_insegura (usuario, password)
VALUES ('juan', 'Password123');

-- Consultar la tabla
SELECT * FROM usuarios_insegura;

-- 7.3 La misma contraseña genera dos hashes diferentes, porque la sal es aleatoria
SELECT crypt('Password123', gen_salt('bf')) AS primer_hash;
SELECT crypt('Password123', gen_salt('bf')) AS segundo_hash;

-- 7.4 Crear tabla para credenciales protegidas
CREATE TABLE usuarios_segura (
    id BIGSERIAL PRIMARY KEY,
    usuario VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL
);

-- Inserta un usuario con contraseña protegida mediante hash
INSERT INTO usuarios_segura (usuario, password_hash)
VALUES ('juan', crypt('Password123', gen_salt('bf')));

-- Consultar la tabla para verificar el hash almacenado
SELECT * FROM usuarios_segura;

-- 7.5 Verificación de credencial (Login)

-- Prueba 1: Intento con la contraseña CORRECTA
SELECT usuario, 
       (password_hash = crypt('Password123', password_hash)) AS autenticado
FROM usuarios_segura 
WHERE usuario = 'juan';

-- Prueba 2: Intento con una contraseña INCORRECTA
SELECT usuario, 
       (password_hash = crypt('OtraPassword', password_hash)) AS autenticado
FROM usuarios_segura 
WHERE usuario = 'juan';
