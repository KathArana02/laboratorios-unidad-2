# LAB-04 — Hardening y configuración segura de PostgreSQL

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos. **Unidad II.**

## Objetivo

Reducir la superficie de ataque de un servidor PostgreSQL, comparar su estado antes y después, y justificar cada cambio.

## Entorno

| Dato | Valor |
|---|---|
| Motor | PostgreSQL 16.16 |
| Despliegue | Contenedor Docker `dba-u2-pg` en Windows, imagen `postgres:16` |
| Base | `comercial`, la de los LAB-01 a LAB-03 |
| Puerto | 5432 dentro del contenedor; no se publicó en Windows |

Es un entorno académico aislado.

## Superficie de ataque inicial

| Elemento | Estado inicial | ¿Es necesario? | Riesgo |
|---|---|---|---|
| Puerto PostgreSQL | 5432 | Sí | Bajo por sí solo |
| Interfaces de escucha | `*`, todas | No; basta la local | Otros contenedores de la misma red podrían alcanzarlo |
| Conexiones remotas | Permitidas desde cualquier origen | No | Intentos de acceso desde equipos no previstos |
| Usuarios administrativos | `postgres`, único con inicio de sesión | Sí, pero no por red ni para aplicaciones | Control total si se compromete |
| SSL/TLS | `off` | Debe activarse | Datos legibles en la red |
| Métodos de autenticación | `trust` en 6 reglas | No | Entrada sin contraseña desde el contenedor |

Evidencia: ![Superficie de ataque](evidencias/01-superficie-ataque.png)

## Hallazgos

| # | Hallazgo | Severidad |
|---|---|---|
| 1 | Seis reglas `trust`: se podía entrar como `postgres` sin contraseña | Alta |
| 2 | Una regla para todos los usuarios y bases desde cualquier dirección | Alta |
| 3 | TLS desactivado | Alta |
| 4 | El servidor escuchaba en todas las interfaces | Media |
| 5 | No había cuenta de aplicación: todo se hacía con el superusuario | Media |
| 6 | No se registraban conexiones | Media |
| 7 | Sin límite para transacciones inactivas ni sentencias | Baja |

Los permisos de archivos eran correctos: `600` en la configuración y `700` en el directorio de datos.

## Cambios realizados

1. `listen_addresses` pasó de `*` a `127.0.0.1`.
2. Siete reglas de acceso se redujeron a tres: [pg_hba.conf](configuracion/pg_hba.conf).
3. Se activó TLS y se volvió obligatorio con `hostssl`.
4. Se crearon las cuentas `app_ventas` y `consulta`, con permisos mínimos.
5. El administrador solo puede entrar desde el propio servidor.
6. Se activó el registro de conexiones y se agregaron límites de tiempo.

## Justificación de los cambios

Cada cambio responde a un hallazgo. La tabla completa, con el estado anterior y el posterior, está en [configuracion/cambios.md](configuracion/cambios.md).

| Escucha | Reglas de acceso |
|---|---|
| ![Direcciones de escucha](evidencias/02-listen-addresses.png) | ![Reglas de pg_hba.conf](evidencias/03-pg-hba.png) |

## Verificación

| Prueba | Resultado |
|---|---|
| `app_ventas` con `verify-full` | Entra; TLSv1.3, `TLS_AES_256_GCM_SHA384` |
| `app_ventas` consulta `clientes` | Permitido: 5 registros |
| `app_ventas` intenta borrar `clientes` | `permission denied` |
| `app_ventas` sin cifrado | Rechazado: `no pg_hba.conf entry ... no encryption` |
| `postgres` por red | Rechazado: `no pg_hba.conf entry` |
| Contraseña incorrecta | `password authentication failed` |
| `consulta` lee la vista | Permitido |
| `consulta` lee `clientes` | `permission denied` |
| Conexión por IPv6 (`::1`) | `Connection refused`: ya no escucha ahí |

![Verificación](evidencias/06-verificacion.png)

## Checklist de hardening

| # | Control | Verificado | Evidencia |
|---|---|---|---|
| 1 | Puerto documentado | Sí | `01-superficie-ataque.png` |
| 2 | Interfaces de escucha justificadas | Sí | `02-listen-addresses.png` |
| 3 | `pg_hba.conf` revisado | Sí | `03-pg-hba.png` |
| 4 | Redes autorizadas restringidas | Sí | `03-pg-hba.png` |
| 5 | Autenticación segura, sin `trust` | Sí | `03-pg-hba.png` |
| 6 | Superusuarios identificados | Sí, solo `postgres` | `04-roles.png` |
| 7 | Cuentas de aplicación separadas | Sí | `04-roles.png` |
| 8 | Privilegios mínimos | Sí | `06-verificacion.png` |
| 9 | Extensiones revisadas | Sí | `04-roles.png` |
| 10 | TLS verificado y obligatorio | Sí | `05-tls.png` y `06-verificacion.png` |
| 11 | Configuración protegida | Sí, `600` | `07-permisos-y-certificado.png` |
| 12 | Directorio de datos protegido | Sí, `700` | `07-permisos-y-certificado.png` |
| 13 | Firewall documentado | Diseñado, no aplicado | `informe.md` |
| 14 | Actualizaciones documentadas | Propuesta | `configuracion/baseline.md` |
| 15 | Configuración registrada | Sí | `configuracion/cambios.md` |
| 16 | Conexiones registradas | Sí | `02-listen-addresses.png` |
| 17 | Límites de conexión por cuenta | Sí | `04-roles.png` |
| 18 | Administrador sin acceso por red | Sí | `06-verificacion.png` |
| 19 | Certificado de una autoridad confiable | **No**: es autofirmado | Pendiente en producción |
| 20 | Cuentas administrativas individuales | **No**: `postgres` es compartida | Pendiente en producción |

## Conclusiones

El servidor funcionaba bien antes de los cambios, y eso es justo lo que hace peligrosa una configuración por defecto: nada avisa que seis reglas permiten entrar sin contraseña. El cambio más importante no fue agregar algo, sino quitar lo que nadie necesitaba.

También aprendí que el orden importa. Si se activa TLS y se reinicia antes de crear el certificado, el servidor no arranca. Por eso cada cambio se documentó, se comprobó y tiene una forma de revertirse.

El informe con las preguntas está en [informe.md](informe.md). Las contraseñas están cubiertas en las capturas y sustituidas por `<REDACTED>` en los scripts.
