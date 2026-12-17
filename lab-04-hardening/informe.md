# Informe — LAB-04: Hardening de PostgreSQL

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Preguntas del informe

**1. ¿Cuál era la principal superficie de ataque?**
Las reglas de acceso. El servidor escuchaba en todas las interfaces y aceptaba a cualquier usuario desde cualquier dirección.

**2. ¿Qué configuración representaba el mayor riesgo?**
Las seis reglas `trust`. Permitían entrar como `postgres` sin contraseña desde el contenedor, así que cualquier programa que se ejecutara ahí tendría control total.

**3. ¿Qué cambio produjo la mayor reducción de exposición?**
Reemplazar `pg_hba.conf`. Con un solo archivo se eliminó la entrada sin contraseña, se impidió el acceso del administrador por red y se exigió TLS.

**4. ¿Qué diferencia existe entre firewall y `pg_hba.conf`?**
El firewall decide si la comunicación llega al servidor y trabaja con direcciones y puertos. `pg_hba.conf` actúa cuando la conexión ya llegó y además distingue usuario, base y método de autenticación.

**5. ¿Qué diferencia existe entre autenticación y autorización?**
La autenticación comprueba quién es; la autorización, qué puede hacer. En la prueba, `app_ventas` se autenticó correctamente y aun así no pudo borrar clientes.

**6. ¿Por qué una cuenta de aplicación no debe ser SUPERUSER?**
Porque una falla en la aplicación daría al atacante todo el servidor: leer cualquier tabla, crear cuentas y desactivar controles. Con `app_ventas` el daño se limita a lo que esa cuenta puede hacer.

**7. ¿Por qué cambiar el puerto de PostgreSQL no constituye hardening suficiente?**
Porque un escaneo lo encuentra. Reduce intentos automáticos, pero no impide entrar a quien lo localice. En esta práctica se mantuvo 5432.

**8. ¿Por qué `listen_addresses='*'` puede ser innecesario?**
Porque abre el servicio en interfaces por las que nadie legítimo se conecta. Aquí todos los clientes estaban en el mismo contenedor y bastó `127.0.0.1`.

**9. ¿Qué papel tiene el sistema operativo en la seguridad de PostgreSQL?**
Protege los archivos. Quien pueda leer el directorio de datos obtiene la información sin usar SQL, y quien pueda modificar `pg_hba.conf` decide quién entra. Además, `peer` confía en el usuario del sistema.

**10. ¿Qué controles deberían revisarse periódicamente?**
Cuentas y privilegios, reglas de `pg_hba.conf`, conexiones fallidas en el registro, vencimiento del certificado, versión instalada, extensiones, permisos de archivos y reglas del firewall.

## Preguntas de las actividades

**Actividad 1. ¿Por qué conocer la superficie de ataque debe preceder al hardening?**
Porque no se puede reducir lo que no se conoce. Sin ese paso se cambian valores al azar y pueden quedar abiertas justo las entradas importantes o bloquearse una que sí se usa.

**Actividad 2. ¿Por qué es importante conocer la ubicación física de estos archivos?**

| Tipo | Ubicación encontrada |
|---|---|
| Datos | `/var/lib/postgresql/data` |
| Configuración | `/var/lib/postgresql/data/postgresql.conf` |
| Autenticación | `/var/lib/postgresql/data/pg_hba.conf` y `pg_ident.conf` |
| Logs | `log`, dentro del directorio de datos |

Para protegerlos, respaldarlos y saber cuál se está usando realmente. En este servidor, los parámetros cambiados con `ALTER SYSTEM` se guardan en otro archivo, `postgresql.auto.conf`, que tiene prioridad sobre `postgresql.conf`. Como el colector de bitácora está apagado, los registros salen por Docker y no por la carpeta `log`.

**Actividad 3. Interfaces de escucha**

| Dato | Valor |
|---|---|
| Configuración encontrada | `*`: todas las interfaces |
| Interfaces necesarias | `127.0.0.1` |
| Interfaces innecesarias | Las demás, incluida la red de Docker e IPv6 |

La arquitectura con red privada reduce mejor la exposición: desde Internet no existe una ruta al servidor. En la primera, todo depende de que el firewall no tenga un error.

**Actividad 7. Autenticación** (`password_encryption = scram-sha-256`)

1. *¿Qué diferencia existe entre autenticación y autorización?* Ver la pregunta 5 del informe.
2. *¿Qué protege `scram-sha-256`?* La contraseña: no se envía en claro ni se guarda en el servidor; se guarda un verificador.
3. *¿Por qué no debe confundirse con cifrado reversible?* Porque del verificador no se puede obtener la contraseña. No existe una clave para descifrarlo.
4. *¿Qué sucede si una cuenta tiene permisos excesivos aunque utilice una contraseña fuerte?* La contraseña dificulta entrar, pero no limita el daño si alguien entra o si el propio usuario se equivoca.

**Actividad 8. Roles**

| Rol | LOGIN | SUPERUSER | CREATEROLE | CREATEDB | Función |
|---|---|---|---|---|---|
| `postgres` | Sí | Sí | Sí | Sí | Administración |
| `app_ventas` | Sí | No | No | No | Aplicación de ventas |
| `consulta` | Sí | No | No | No | Consulta de la vista |
| `analista` | No | No | No | No | Permisos de analítica (LAB-01 y 03) |
| `soporte` | No | No | No | No | Permisos de soporte (LAB-01) |

*¿Por qué no debería utilizarse una cuenta SUPERUSER como cuenta normal de una aplicación?* Porque a un superusuario no se le aplican los permisos: ignora `GRANT` y `REVOKE`. Todos los controles de los LAB-01 y 03 dejarían de funcionar.

**Actividad 9. Separación de cuentas**

| Cuenta | Propósito | LOGIN | Privilegios |
|---|---|---|---|
| DBA: `postgres` | Administración | Sí, solo local | Administrativos |
| APP: `app_ventas` | Aplicación | Sí, con TLS | `SELECT`, `INSERT` y `UPDATE` en `clientes` |
| CONSULTA: `consulta` | Consulta | Sí, con TLS | `SELECT` en `v_analitica_clientes` |

*¿Qué riesgo existe si la aplicación se conecta utilizando una cuenta administrativa?* Una inyección SQL o una contraseña filtrada entregaría todo el servidor. Además, en el registro no se distinguiría qué hizo la aplicación y qué hizo el DBA.

**Actividad 10. Extensiones**

| Extensión | Versión | ¿Necesaria? |
|---|---|---|
| `plpgsql` | 1.0 | Sí; viene incluida |
| `pgcrypto` | 1.3 | Sí en este entorno: se instaló para los LAB-01 y 02. En otro servidor que no la use podría retirarse |

**Actividad 11. Conexiones**

| Parámetro | Inicial | Función |
|---|---|---|
| `max_connections` | 100 | Máximo de conexiones simultáneas |
| `superuser_reserved_connections` | 3 | Lugares reservados para que el administrador pueda entrar cuando está lleno |
| `statement_timeout` | 0, sin límite | Cancela una sentencia que tarda demasiado |
| `idle_in_transaction_session_timeout` | 0, sin límite | Cierra una sesión que dejó una transacción abierta sin actividad |

*¿Por qué mantener conexiones indefinidamente abiertas puede representar un problema?* Cada una ocupa memoria y un lugar de los 100 disponibles. Si además dejó una transacción abierta, puede mantener bloqueos e impedir la limpieza de la base.

**Actividad 12. Permisos del sistema operativo**

| Elemento | Propietario y grupo | Permisos | ¿Lo leen otros usuarios? |
|---|---|---|---|
| `postgresql.conf`, `pg_hba.conf`, `pg_ident.conf` | `postgres:postgres` | `-rw-------` | No |
| Directorio de datos | `postgres:postgres` | `drwx------` | No |
| `server.key` | `postgres:postgres` | `-rw-------` | No |
| `server.crt` | `postgres:postgres` | `-rw-r--r--` | Es público, pero el directorio impide llegar a él |

*¿Por qué no es suficiente `GRANT` y `REVOKE`?* Porque solo se aplican dentro de PostgreSQL. Quien lea los archivos directamente no pasa por esos permisos. El usuario `root` del servidor siempre puede hacerlo, por lo que también hay que controlar quién administra el sistema y Docker.

**Actividad 13. Exposición de red**

En lugar de `ss` se leyó `/proc/net/tcp`, que da la misma información pero muestra los valores en hexadecimal. `1538` equivale a 5432.

| | Antes | Después |
|---|---|---|
| Dirección de escucha | `00000000` = 0.0.0.0 | `0100007F` = 127.0.0.1 |
| Puerto | 5432 | 5432 |
| ¿Expuesto fuera de la interfaz necesaria? | Sí, en la red de Docker | No |

**Actividad 14. Política de firewall**

| Origen | Destino | Puerto | Acción |
|---|---|---|---|
| 10.10.10.0/24 | 10.10.10.20 (PostgreSQL) | TCP 5432 | Permitir |
| Cualquier otro origen | 10.10.10.20 (PostgreSQL) | TCP 5432 | Denegar y registrar |

Es un diseño conceptual; no se modificó ningún firewall.

*¿Por qué `pg_hba.conf` y el firewall no son controles equivalentes?* El firewall no sabe qué usuario ni qué base se solicita. `pg_hba.conf` sí, pero para evaluarlo el servidor ya recibió la conexión. Se complementan: si uno falla, queda el otro.

**Actividad 15. TLS**

| | Antes | Después |
|---|---|---|
| ¿La conexión usa TLS? | No | Sí |
| Versión | — | TLSv1.3 |
| Cipher | — | TLS_AES_256_GCM_SHA384 |

No bastó con activar `ssl`. Para integrarlo se cambió `host` por `hostssl`, de modo que una conexión sin cifrar se rechaza, y el cliente usó `verify-full` para comprobar el servidor.

## Caso integral (Actividad 18)

| # | Problema | Riesgo | Control propuesto |
|---|---|---|---|
| 1 | Acepta conexiones desde cualquier IPv4 | Intentos de acceso desde todo Internet | Limitar a la dirección de la aplicación |
| 2 | El servidor escucha en todas las interfaces | Servicio visible en redes innecesarias | `listen_addresses` con la interfaz privada |
| 3 | El firewall permite 5432 desde cualquier origen | No hay barrera antes de PostgreSQL | Lista de orígenes permitidos y denegar el resto |
| 4 | `pg_hba.conf` permite todos los usuarios | Se puede intentar entrar como superusuario | Reglas por usuario |
| 5 | `pg_hba.conf` permite todas las bases | Una cuenta alcanza bases que no le corresponden | Reglas por base y `REVOKE CONNECT` a `PUBLIC` |
| 6 | La aplicación usa una cuenta administrativa | Una inyección SQL compromete todo el servidor | Cuenta propia con permisos mínimos |
| 7 | El administrador puede entrar por red | Una contraseña robada es suficiente | Acceso administrativo solo local o desde la red de DBA |
| 8 | Las capas fallan al mismo tiempo: escucha, firewall y reglas están abiertos | Ningún control compensa a otro | Defensa en profundidad |
| 9 | No se menciona TLS | Datos y consultas legibles en el camino | `hostssl` y `verify-full` |
| 10 | No se menciona registro ni monitoreo | Un ataque de contraseñas pasaría inadvertido | Registrar conexiones y alertar por intentos fallidos |
| 11 | La cuenta administrativa se comparte con la aplicación | No puede atribuirse una acción a una persona o programa | Cuentas separadas |
| 12 | No se menciona una línea base | Nadie detecta que la configuración es insegura | Documentarla y revisarla cada trimestre |

Los puntos 9, 10 y 12 no aparecen en el escenario; habría que confirmarlos.

**¿Es suficiente tener contraseñas fuertes?**

No. Solo cubren la **autenticación**.

- **Autorización:** la aplicación tiene permisos administrativos; una contraseña fuerte no los reduce.
- **Red:** el puerto sigue abierto a todos, y una falla del propio servicio podría aprovecharse sin contraseña.
- **Configuración:** una regla `trust` anula cualquier contraseña, como se vio en este servidor.
- **Sistema operativo:** quien lea los archivos no necesita contraseña.
- **Monitoreo:** sin registro no se sabe si alguien la está adivinando o ya la robó.

## Reflexión

**¿Qué cambiarías primero si recibieras la responsabilidad de asegurar un servidor PostgreSQL que ya se encuentra funcionando en producción?**

Primero revisaría la configuración y las conexiones reales, sin cambiar nada, durante el tiempo necesario para conocer su uso. El **primer cambio** sería restringir quién puede llegar al servidor: el firewall y las reglas de `pg_hba.conf`, empezando por quitar `trust` y los orígenes abiertos.

Lo haría antes que otros cambios por estas razones:

- **Riesgo y exposición:** mientras cualquiera pueda intentar entrar, las demás debilidades también están expuestas. Es el cambio que más reduce los posibles atacantes.
- **Disponibilidad y continuidad:** `pg_hba.conf` se aplica con una recarga, sin reiniciar, y no corta las sesiones abiertas. Se puede revertir en segundos. Cambiar `listen_addresses`, en cambio, requiere reiniciar y programar una ventana.
- **Impacto:** si se olvida una aplicación legítima, dejará de conectarse. Por eso primero registraría las conexiones, haría un respaldo y tendría listo el archivo anterior.
- **Privilegios:** después crearía cuentas propias para las aplicaciones que usan la del administrador. Es igual de importante, pero exige cambiar y probar las aplicaciones.
- **Autenticación y red:** al final activaría TLS de forma gradual: primero permitido y, cuando todos los clientes lo usen, obligatorio.

No empezaría por cambiar el puerto ni por activar todo a la vez. Un hardening que detiene el servicio también es un problema de seguridad, porque la disponibilidad forma parte de ella.
