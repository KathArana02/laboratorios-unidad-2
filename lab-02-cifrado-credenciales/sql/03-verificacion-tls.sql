-- 11. ACTIVIDAD 5: VERIFICAR EL ESTADO DE TLS EN POSTGRESQL

-- Consultar configuración de SSL/TLS del servidor
SHOW ssl;
SHOW ssl_min_protocol_version;
SHOW port;
SHOW listen_addresses;

-- Información del cliente actual
SELECT inet_client_addr(), inet_client_port();

-- Verificar si la sesión activa utiliza TLS
SELECT ssl, version, cipher 
FROM pg_stat_ssl 
WHERE pid = pg_backend_pid();

-- ACTIVIDAD 6: activar TLS
-- Antes deben existir server.crt y server.key en el directorio de datos,
-- con propietario postgres y permisos 600 para la llave.
-- ALTER SYSTEM SET ssl = on;
-- Después se reinicia el servidor y se repiten las consultas anteriores desde:
--   psql "host=localhost dbname=comercial user=app_ventas sslmode=verify-full sslrootcert=/ruta/server.crt"
