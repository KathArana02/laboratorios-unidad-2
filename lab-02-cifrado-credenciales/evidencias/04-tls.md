# Evidencia 04 — Verificación TLS

## Objetivo
Verificar el estado de la configuración de SSL/TLS en el servidor PostgreSQL 16 y evaluar si la conexión activa del cliente se encuentra cifrada.

## Comando o procedimiento
La verificación se hizo en dos momentos:

1. **Estado inicial:** consultas en pgAdmin 4 sobre un PostgreSQL instalado en Windows.
2. **TLS activado:** el 16 de diciembre de 2026, en el contenedor `dba-u2-pg` con PostgreSQL 16.16, como parte del LAB-04.

Las preguntas de la Actividad 5 se responden sobre el estado inicial. La activación está en la sección de la Actividad 6.

## Resultado obtenido

## 11. Actividad 5 — Verificar el estado de TLS en PostgreSQL

### Parámetros verificados en el servidor:
- SHOW ssl: off
- SHOW ssl_min_protocol_version: TLSv1.2
- SHOW port: 5432
- SHOW listen_addresses: *
- Dirección y puerto del cliente: ::1 / 62944

### Preguntas:

1. ¿La conexión actual utiliza TLS?
   No, la columna ssl devuelve false (y SHOW ssl muestra off), por lo que la sesión activa no está utilizando cifrado TLS.

2. ¿Qué versión de TLS se está utilizando?
   Ninguna (aparece el valor [null]), aunque el parámetro ssl_min_protocol_version del servidor esté configurado en TLSv1.2.

3. ¿Qué algoritmo de cifrado aparece?
   Ninguno (aparece el valor [null]), al no haber una sesión cifrada activa.

4. ¿Qué diferencia existe entre una conexión protegida con TLS y una conexión sin TLS?
   Una conexión protegida con TLS cifra todo el tráfico de red garantizando confidencialidad e integridad, mientras que una conexión sin TLS transmite las consultas y sus resultados en texto claro. La contraseña depende del método: con `scram-sha-256` no viaja en claro, pero con `password` sí.

## 12 y 13. Actividad 6 — Conexión mediante psql con TLS

Se creó un certificado autofirmado para `localhost`, se activó `ssl = on` y se exigió TLS en `pg_hba.conf` con reglas `hostssl`:

```bash
openssl req -new -x509 -days 365 -nodes -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" -keyout server.key -out server.crt
```

```sql
ALTER SYSTEM SET ssl = on;
```

Conexión con la validación más estricta:

```bash
psql "host=localhost dbname=comercial user=app_ventas sslmode=verify-full sslrootcert=/var/lib/postgresql/data/server.crt"
```

```text
 current_user | ssl | version |         cipher
--------------+-----+---------+------------------------
 app_ventas   | t   | TLSv1.3 | TLS_AES_256_GCM_SHA384
```

Al intentar entrar sin cifrado (`sslmode=disable`), el servidor rechazó la conexión:

```text
FATAL:  no pg_hba.conf entry for host "127.0.0.1", user "app_ventas", database "comercial", no encryption
```

| Aspecto | Estado inicial | Después |
| :--- | :--- | :--- |
| `ssl` | off | on |
| Versión en la sesión | Ninguna | TLSv1.3 |
| Cifrado en la sesión | Ninguno | TLS_AES_256_GCM_SHA384 |
| Conexión sin TLS | Permitida | Rechazada |

La llave privada `server.key` no se incluye en el repositorio.

## Análisis
En el estado inicial, la versión mínima estaba establecida en TLSv1.2, pero `ssl` estaba en `off`, por lo que no se cifraba nada. Definir una versión mínima no sirve si TLS está apagado.

Después del cambio, `verify-full` comprobó dos cosas: que el certificado es el que el cliente reconoce como confiable y que el nombre `localhost` coincide. Con `require` solo se habría cifrado la conexión, sin verificar por completo con qué servidor se habla.

**Limitación:** el certificado es autofirmado. Sirve para la práctica porque el cliente recibe una copia. En una organización debe emitirlo una autoridad certificadora reconocida y renovarse antes de que venza.

## Conclusión
Activar `ssl = on` permite las conexiones cifradas, pero no obliga a usarlas. Para proteger la información en tránsito también hay que exigir TLS con reglas `hostssl` y configurar a los clientes con `verify-full`.
