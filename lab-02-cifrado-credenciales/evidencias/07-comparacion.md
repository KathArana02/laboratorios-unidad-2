# Evidencia 07 — Comparación de protección en reposo y en tránsito

## Objetivo
Diferenciar y clasificar los controles criptográficos adecuados para salvaguardar la información en reposo y en tránsito.

## Comando o procedimiento
Elaboración de una matriz comparativa basada en las diferentes necesidades de protección identificadas.

## Resultado obtenido

## 14. Actividad 7 — Comparar protección en reposo y protección en tránsito

| Situación | Mecanismo apropiado | ¿Qué protege? |
| :--- | :--- | :--- |
| Contraseña de usuario | Derivación de claves (Hash con sal) | Protege las credenciales en reposo contra acceso no autorizado en la base de datos |
| RFC almacenado en una tabla | Cifrado simétrico (pgp_sym_encrypt) | Protege la confidencialidad de los datos sensibles en reposo |
| Consulta enviada desde un cliente al servidor | Protocolo TLS (Transport Layer Security) | Protege la información en tránsito contra sniffing e intercepción en la red |
| Respaldo de una base de datos | Cifrado de respaldos | Protege la totalidad de los datos en reposo ante robo o pérdida de medios físicos |
| Clave criptográfica | Gestión segura de claves (Vault / Variables de entorno) | Protege el secreto maestro contra exposición en código, logs o repositorios |

## Análisis
Cada escenario demanda un mecanismo específico: las contraseñas exigen hashes unidireccionales, los datos recuperables exigen cifrado simétrico, y el canal de comunicación requiere protocolos como TLS.

## Conclusión
La seguridad integral de una base de datos requiere una arquitectura defensiva en capas que combine mecanismos para datos en reposo, datos en tránsito y gestión de secretos.