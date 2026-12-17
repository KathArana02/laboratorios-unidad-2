# Cambios aplicados y comparación antes y después

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Comparación (Actividad 16)

| Control | Antes | Después | Justificación |
|---|---|---|---|
| `listen_addresses` | `*` | `127.0.0.1` | Todos los clientes de la práctica están en el mismo contenedor |
| `pg_hba.conf` | 7 reglas; 6 con `trust` y una para cualquier origen | 3 reglas por base, usuario y origen | Solo entra quien tiene una necesidad identificada |
| Método de autenticación | `trust` local; `scram-sha-256` remoto | `peer` para el administrador; `scram-sha-256` para las demás cuentas | Nadie entra sin demostrar su identidad |
| Usuarios administrativos | `postgres`, con acceso por red | `postgres`, solo desde el propio servidor | Un robo de su contraseña no basta para entrar por red |
| Cuentas de aplicación | Ninguna | `app_ventas` y `consulta`, sin privilegios administrativos | Separar administración, aplicación y consulta |
| Puerto | 5432 | 5432 | Sin cambio: moverlo no protege |
| TLS | Desactivado | Activado y obligatorio; TLSv1.3 en la sesión | Evitar que se lean los datos en tránsito |
| Permisos SO | Archivos `600` y directorio `700`, de `postgres` | Igual; la llave privada también `600` | Ya eran correctos; se verificaron |
| Extensiones | `pgcrypto` y `plpgsql` | Igual | Ambas se usan o vienen con el sistema |
| Conexiones | Sin límites de tiempo y sin registro | 5 min en transacción inactiva, 30 s por sentencia para `app_ventas`, límite de 20 y 5 conexiones, y registro de entradas y salidas | Evitar bloqueos y saber quién se conecta |

Evidencia: `evidencias/02` a `08`.

## Análisis de la regla permisiva (Actividades 5 y 6)

Regla teórica: `host all all 0.0.0.0/0 scram-sha-256`

1. **Bases de datos:** todas.
2. **Usuarios:** todos, incluidos los superusuarios.
3. **Origen:** cualquier dirección IPv4.
4. **Autenticación:** contraseña con SCRAM.
5. **Por qué es una exposición innecesaria:** cualquiera que alcance el puerto puede probar contraseñas contra cualquier cuenta. Además, `host` acepta conexiones sin TLS.
6. **Qué se necesita saber para restringirla:** qué aplicación se conecta, desde qué dirección, a qué base y con qué cuenta.

En el servidor se encontró una equivalente:

| Dato | Valor |
|---|---|
| Regla actual | `host all all all scram-sha-256` (línea 128) |
| Problema | Cualquier usuario, a cualquier base, desde cualquier dirección y sin exigir TLS |
| Origen que realmente necesita acceso | 127.0.0.1, porque la aplicación y las pruebas corren en el contenedor |
| Base de datos | `comercial` |
| Usuario | `app_ventas` y `consulta` |
| Regla propuesta y aplicada | `hostssl comercial app_ventas 127.0.0.1/32 scram-sha-256` y la equivalente para `consulta` |

Las reglas `trust` eran un problema mayor: desde el propio contenedor se podía entrar como `postgres` sin contraseña.

Las tres reglas de replicación también se retiraron, porque no hay réplicas.

## Procedimiento

1. Crear las cuentas: `sql/02-roles.sql`.
2. Guardar los parámetros: `sql/03-configuracion.sql`.
3. Respaldar las reglas, crear el certificado y escribir el nuevo `pg_hba.conf`, dentro del contenedor:

```bash
cd /var/lib/postgresql/data
cp pg_hba.conf pg_hba.conf.original
openssl req -new -x509 -days 365 -nodes -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" -keyout server.key -out server.crt
# Copiar aquí el contenido de configuracion/pg_hba.conf
chown postgres:postgres server.key server.crt pg_hba.conf pg_hba.conf.original
chmod 600 server.key pg_hba.conf pg_hba.conf.original
```

4. Comprobar que existen los archivos y reiniciar: `docker restart dba-u2-pg`.
5. Verificar: `sql/04-verificacion.sql`.

## Cómo revertir

Copiar `pg_hba.conf.original` sobre `pg_hba.conf`, ejecutar `ALTER SYSTEM RESET` para cada parámetro y reiniciar.

`server.key` es secreta y no se incluye en el repositorio.
