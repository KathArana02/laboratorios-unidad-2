# Informe Final — Lab 02: Cifrado y Protección de Credenciales

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Primera entrega:** octubre de 2026. **Resultados y TLS agregados:** 16 de diciembre de 2026

## 1. Introducción
En los sistemas de bases de datos modernos, la seguridad de la información requiere un enfoque de defensa en profundidad. Este laboratorio aborda los riesgos asociados con la exposición incontrolada de datos en reposo y en tránsito dentro de PostgreSQL 16. A través de actividades prácticas, se evaluaron los mecanismos para proteger credenciales de autenticación, cifrar columnas con información confidencial, verificar el estado de cifrado TLS en la red y establecer una política formal de gestión de claves criptográficas.

## 2. Protección de credenciales
Existe una diferencia fundamental entre el almacenamiento en texto claro, el hash unidireccional y el cifrado reversible:
- **Texto claro:** Guarda la contraseña exactamente como la ingresa el usuario. Si la tabla es leída por un atacante, todas las cuentas quedan comprometidas inmediatamente.
- **Hash unidireccional:** Aplica una función matemática no reversible (como `crypt` con `gen_salt` mediante `pgcrypto`). Transforma la contraseña en una huella digital fija. No se puede recuperar la contraseña original a partir del hash; la autenticación se realiza comparando hashes.
- **Cifrado:** Es un proceso bidireccional mediante una clave. Permite recuperar la información original, por lo que **no** debe emplearse para contraseñas, ya que la exposición de la clave comprometería todas las credenciales.

## 3. Protección de datos sensibles
Se protegió el registro del **RFC de los clientes** utilizando cifrado simétrico a nivel de columna con la función `pgp_sym_encrypt()` de `pgcrypto`. A diferencia de las contraseñas, ciertos datos sensibles necesitan ser consultados y procesados en su formato original por aplicaciones autorizadas. El cifrado simétrico asegura que el dato permanezca ilegible en el disco y solo se descifre en memoria cuando un usuario legítimo proporcione la clave secreta correcta mediante `pgp_sym_decrypt()`.

## 4. TLS (Transport Layer Security)
TLS resuelve el problema de la interceptación de tráfico en la red (*sniffing* y ataques *Man-in-the-Middle*). Otorga confidencialidad, integridad y autenticación cliente-servidor.
Durante la verificación en PostgreSQL mediante las consultas `SHOW ssl` y `pg_stat_ssl`, se confirmó que el servidor local mantenía la directiva `ssl` en estado `off`. Por lo tanto, esas conexiones transmitían datos sin cifrar.

Después, en el contenedor `dba-u2-pg`, se activó TLS con un certificado autofirmado. La aplicación se conectó con `sslmode=verify-full` y la sesión quedó cifrada con **TLSv1.3** y `TLS_AES_256_GCM_SHA384`. Una conexión sin cifrado fue rechazada. El detalle está en `evidencias/04-tls.md`.

## 5. Gestión de claves
Las claves criptográficas nunca deben almacenarse en archivos de código fuente, scripts `.sql` o repositorios de control de versiones. Si una clave maestra se incluye directamente en una consulta SQL, queda registrada en el historial de comandos, en los logs del servidor y en el tráfico de red. En entornos reales, las claves deben inyectarse dinámicamente en tiempo de ejecución mediante variables de entorno o ser gestionadas a través de repositorios seguros de secretos como HashiCorp Vault, AWS Secrets Manager o Azure Key Vault.

## 6. Resultados
- **Scripts SQL completados:** Se estructuraron los archivos `01-credenciales.sql`, `02-cifrado-datos.sql` y `03-verificacion-tls.sql`.
- **Evidencias documentadas:** Se completaron los 7 archivos Markdown en `evidencias/` respetando estrictamente las secciones de Objetivo, Comando/Procedimiento, Resultado obtenido, Análisis y Conclusión.
- **Validación técnica:** Se demostró la generación de sal aleatoria (`gen_salt`), la verificación de hashes, el cifrado/descifrado de columnas y la activación de TLS en PostgreSQL 16.

| Prueba | Resultado |
| :--- | :--- |
| Misma contraseña transformada dos veces | Dos hashes diferentes |
| Contraseña correcta / incorrecta | `t` / `f` |
| RFC con la clave correcta | Recuperado |
| RFC con una clave incorrecta | `Wrong key or corrupt data` |
| TLS al inicio / al final | `off` / TLSv1.3 |
| Conexión sin TLS al final | Rechazada |

## 7. Problemas encontrados
- **Inexistencia de `psql` en la variable PATH:** La herramienta CLI `psql` no estaba registrada en las variables de entorno del sistema operativo Windows. Se resolvió realizando la ejecución y verificación técnica directamente a través de la herramienta gráfica **pgAdmin 4**.
- **Servidor local sin certificados SSL activos:** Al consultar `pg_stat_ssl`, la columna `ssl` devolvió `false`. Se resolvió en un contenedor Docker, generando los archivos `.crt` y `.key` y activando `ssl = on`.
- **Orden de los pasos:** si `ssl = on` se aplica y se reinicia sin que exista el certificado, el servidor no arranca. Por eso se comprobó primero que los archivos estuvieran creados.

## 8. Conclusiones
La implementación de criptografía en bases de datos no es una solución única, sino la combinación de controles específicos para cada necesidad:
1. Las contraseñas exigen derivación de claves unidireccional con sal aleatoria.
2. Los datos de negocio sensibles exigen cifrado simétrico a nivel de columna o de disco.
3. El canal de comunicación exige TLS habilitado de forma obligatoria.
4. La seguridad de cualquier esquema criptográfico depende al 100% de la custodia de la clave secreta fuera del código fuente.

---

## 9. Preguntas de reflexión

### 1. ¿Por qué una contraseña no debe almacenarse como texto claro?
Porque cualquier usuario, administrador o atacante con acceso de lectura a la tabla o a un respaldo podría suplantar la identidad de todos los usuarios del sistema sin ningún obstáculo.

### 2. ¿Por qué un hash no es equivalente a un cifrado?
Un hash es una función unidireccional e irreversible (diseñada para no recuperar el texto original), mientras que el cifrado es un mecanismo bidireccional y reversible diseñado para ocultar y posteriormente recuperar la información mediante una clave.

### 3. ¿Por qué el cifrado de una columna no sustituye al control de acceso?
El cifrado protege la confidencialidad del dato en reposo o en archivos físicos, mientras que el control de acceso (RBAC) gestiona los permisos y operaciones que los usuarios autenticados pueden ejecutar dentro del motor de base de datos.

### 4. ¿Por qué TLS no sustituye a los mecanismos de autorización de PostgreSQL?
TLS solo asegura que la comunicación entre cliente y servidor sea privada e inalterable en la red; no valida si el usuario conectado tiene permisos para consultar, modificar o eliminar tablas en la base de datos.

### 5. ¿Qué ocurriría si una organización pierde una clave utilizada para cifrar información?
La información cifrada con esa clave se volverá matemáticamente irrecuperable de forma permanente, resultando en una pérdida total de los datos.

### 6. ¿Qué ocurriría si una clave criptográfica se publica accidentalmente en GitLab?
Cualquier persona con acceso al repositorio (o bots automatizados de rastreo) podría extraer la clave y descifrar la información confidencial si logra obtener acceso a la base de datos o a un respaldo.

### 7. ¿Por qué un repositorio privado no debe considerarse un almacén de secretos?
Aunque reduce la exposición pública, un repositorio privado distribuye el código a múltiples desarrolladores y sistemas CI/CD, incrementando la superficie de ataque y manteniendo las claves en el historial de Git de forma permanente.

### 8. ¿Qué diferencia existe entre proteger información almacenada y proteger información durante su transmisión?
Proteger información almacenada (en reposo) previene el acceso no autorizado ante filtraciones de discos, tablas o respaldos físicos; proteger información durante su transmisión (en tránsito) previene el espionaje e intercepción en los cables y enrutadores de la red.

### 9. ¿Por qué la gestión de claves es tan importante como el algoritmo criptográfico?
Porque los algoritmos criptográficos modernos son matemáticamente robustos y casi imposibles de romper por fuerza bruta; el punto débil siempre reside en la clave. Si la clave se compromete, todo el cifrado queda invalidado de inmediato.

### 10. ¿Qué mecanismo adicional implementarías en una organización para proteger los respaldos de las bases de datos?
Implementaría cifrado de respaldos en origen antes de su almacenamiento (*backup encryption*), junto con almacenamiento en ubicaciones geográficas redundantes fuera de línea (*offsite/air-gapped*) y control estricto de firmas digitales e integridad.
