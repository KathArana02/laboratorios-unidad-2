# Evidencia 08 — Análisis de escenario de seguridad

## Objetivo
Evaluar un escenario práctico de seguridad en bases de datos para identificar vulnerabilidades de almacenamiento, transmisión y gestión de credenciales, definiendo los mecanismos de mitigación requeridos.

## Comando o procedimiento
Se realizó la revisión técnica y análisis defensivo del caso de estudio presentado para clasificar los riesgos de seguridad y seleccionar los controles criptográficos apropiados.

## 15. Actividad 8 — Analizar un escenario de seguridad

### Pregunta 1: ¿Cuáles son los principales riesgos?
El principal riesgo es la suplantación de identidad y la filtración de credenciales por contraseñas y RFCs en texto claro. Asimismo, existe riesgo de intercepción de tráfico de red por falta de validación TLS adecuada, exposición de la clave criptográfica al estar hardcodeada en archivos SQL, y robo total de la información mediante respaldos sin cifrar.

### Pregunta 2: ¿Qué mecanismo utilizarías para cada elemento?
- Nombre y correo electrónico: Control de acceso basado en roles (RBAC) y enmascaramiento de datos.
- Contraseña: Hash con salteado mediante pgcrypto (crypt + gen_salt).
- RFC e información financiera: Cifrado simétrico a nivel de columna (pgp_sym_encrypt).
- Claves criptográficas: Gestor externo de secretos (Vault / variables de entorno).
- Conexiones y respaldos: Protocolo TLS con verify-full para comunicaciones y cifrado de archivos para respaldos.

### Pregunta 3: ¿Cuál de los problemas consideras más crítico y por qué?
El almacenamiento de contraseñas en texto claro y el guardado de claves en archivos SQL. Si un atacante accede a esos archivos o a la tabla de usuarios, compromete la seguridad completa del sistema sin necesidad de romper ningún algoritmo criptográfico.

### Pregunta 4: ¿Tener correctamente configurados los usuarios y permisos elimina estos riesgos?
No. El control de acceso gestiona quién puede hacer consultas dentro de la base de datos, pero no protege la información si los archivos son filtrados, si la red es interceptada o si las claves están escritas dentro del código.

## Análisis
El análisis del escenario demuestra que el control de acceso lógico (usuarios y permisos) es insuficiente si los datos sensibles están almacenados en texto plano o si las claves maestras están escritas dentro del código. La protección efectiva requiere combinar controles de acceso, cifrado en reposo, seguridad en tránsito y gestión externa de secretos.

## Conclusión
La seguridad en bases de datos exige aplicar el principio de defensa en profundidad; ningún control individual por sí solo garantiza la protección si se descuidan la gestión de claves y el cifrado en la capa de datos y red.