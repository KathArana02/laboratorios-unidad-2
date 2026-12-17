
-- 8.1 Crear una tabla de demostración
CREATE TABLE clientes_protegidos (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    rfc_cifrado BYTEA NOT NULL
);

-- Inserta un registro utilizando cifrado simétrico
INSERT INTO clientes_protegidos (nombre, rfc_cifrado) 
VALUES ('Ana López', pgp_sym_encrypt('LOPA900101ABC', 'CLAVE-DE-PRUEBA'));

-- Consulta para verificar el dato cifrado
SELECT * FROM clientes_protegidos;

-- 8.2 Recuperar el dato (Descifrar)
SELECT id, nombre, pgp_sym_decrypt(rfc_cifrado, 'CLAVE-DE-PRUEBA') AS rfc
FROM clientes_protegidos;

-- 8.2 Con una clave incorrecta se espera: ERROR: Wrong key or corrupt data
SELECT id, nombre, pgp_sym_decrypt(rfc_cifrado, 'CLAVE-INCORRECTA') AS rfc
FROM clientes_protegidos;
