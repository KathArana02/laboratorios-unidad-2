# Línea base de seguridad para PostgreSQL 16 (Actividad 19)

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

Estado que debe cumplir el servidor. La columna "Laboratorio" indica si se aplicó en la práctica.

## Red

| Control | Valor esperado | Laboratorio |
|---|---|---|
| Interfaces autorizadas | Solo la que usan los clientes; nunca `*` sin justificación | Aplicado: `127.0.0.1` |
| Puerto | 5432, documentado | Aplicado |
| Firewall | Permitir 5432 solo desde redes autorizadas y denegar el resto | Diseñado, no aplicado |
| Redes permitidas | Dirección de la aplicación y red de administración | Aplicado: `127.0.0.1/32` |

## Autenticación

| Control | Valor esperado | Laboratorio |
|---|---|---|
| Método | `scram-sha-256`; sin `trust`, `password` ni `md5` | Aplicado |
| Credenciales | Únicas por cuenta, largas, fuera del código y con cambio ante sospecha | Parcial: cuentas separadas; sin gestor de secretos |
| Cuentas administrativas | Sin acceso por red; una por persona | Parcial: sin red, pero `postgres` es compartida |

## Autorización

| Control | Valor esperado | Laboratorio |
|---|---|---|
| Roles | Uno por función, con propósito documentado | Aplicado |
| Privilegios | Los mínimos; `CONNECT` retirado a `PUBLIC` | Aplicado |
| Cuentas de aplicación | Sin `SUPERUSER`, `CREATEROLE` ni `CREATEDB` | Aplicado |

## Configuración

| Control | Valor esperado | Laboratorio |
|---|---|---|
| `log_connections` y `log_disconnections` | `on` | Aplicado |
| `idle_in_transaction_session_timeout` | 5 min | Aplicado |
| `statement_timeout` | Por cuenta, según su trabajo | Aplicado: 30 s para `app_ventas` |
| Conexiones | Límite por cuenta y reserva para administración | Aplicado: 20 y 5; reserva de 3 |
| Extensiones | Solo las que tengan uso documentado | Aplicado: `pgcrypto` |

## Sistema operativo

| Control | Valor esperado | Laboratorio |
|---|---|---|
| Propietario de archivos | `postgres` | Verificado |
| Configuración y llave privada | `600` | Verificado |
| Directorio de datos | `700` | Verificado |

## Cifrado

| Control | Valor esperado | Laboratorio |
|---|---|---|
| TLS | `ssl = on`, mínimo TLSv1.2 y reglas `hostssl` | Aplicado |
| Validación del cliente | `sslmode=verify-full` | Aplicado |
| Certificado | De una autoridad confiable, con renovación programada | Parcial: autofirmado, 365 días |
| Información sensible | Enmascaramiento, tokens o cifrado según su uso | Aplicado en los LAB-01 y LAB-02 |

## Mantenimiento

| Control | Valor esperado | Laboratorio |
|---|---|---|
| Actualización | Revisar cada versión menor, probarla e instalarla con un respaldo previo | Propuesto |
| Revisión periódica | Mensual: cuentas, reglas y registros. Trimestral: línea base completa | Propuesto |
| Documentación | Cada cambio con fecha, motivo, responsable y forma de revertirlo | Aplicado: `cambios.md` |
