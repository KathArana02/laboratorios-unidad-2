# Evidencia 02 — Cifrado de información sensible

## Objetivo
Aplicar cifrado simétrico a nivel de columna para proteger datos confidenciales que requieren ser recuperados posteriormente en texto claro.

## Comando o procedimiento
Se habilitó la extensión pgcrypto y se aplicaron las funciones de cifrado y descifrado simétrico PGP para la protección del RFC en la tabla `clientes_protegidos`.

## Resultado obtenido

**Fecha de los resultados:** 16 de diciembre de 2026, en PostgreSQL 16.16 (contenedor `dba-u2-pg`).

**Dato almacenado** (primeros 60 caracteres):

```text
 id |  nombre   |                         rfc_cifrado
----+-----------+--------------------------------------------------------------
  1 | Ana López | \xc30d0407030276a077854853cacf7cd23e01de7c0e39d3591acd22dbce
```

**Descifrado con la clave correcta:**

```text
 id |  nombre   |      rfc
----+-----------+---------------
  1 | Ana López | LOPA900101ABC
```

**Descifrado con una clave incorrecta:**

```text
ERROR:  Wrong key or corrupt data
```

El RFC y la clave son ficticios y provienen de la guía.

## 8. Actividad 2 — Cifrado de información sensible

### Preguntas:
1. ¿Qué diferencia existe entre crypt() y pgp_sym_encrypt()?
   crypt() es una función de hash unidireccional e irreversible diseñada para validar contraseñas, mientras que pgp_sym_encrypt() es un algoritmo de cifrado simétrico bidireccional diseñado para proteger datos que requieren ser recuperados posteriormente.
2. ¿Cuál de los dos mecanismos permite recuperar el dato original?
   pgp_sym_encrypt(), utilizando la función pgp_sym_decrypt() acompañada de la clave secreta correcta.
3. ¿Qué ocurre si se utiliza una clave incorrecta?
   PostgreSQL genera un error de ejecución (ERROR: Wrong key or corrupt data) y se niega a descifrar la información.
4. ¿Qué problema de seguridad representa colocar la clave directamente en una consulta?
   Expone la clave en texto plano dentro del historial de consultas, en los archivos de registro (logs) del servidor de base de datos y en el tráfico de red si la conexión no usa TLS, lo que permite que cualquier administrador o atacante con acceso a los logs pueda leer la clave secreta.

## Análisis
A diferencia de las contraseñas, los datos sensibles (como el RFC) requieren un mecanismo bidireccional. pgp_sym_encrypt satisface esta necesidad al cifrar el contenido en reposo, garantizando que solo quienes posean la clave secreta puedan recuperarlo.

## Conclusión
El cifrado simétrico protege la confidencialidad de datos en reposo, pero su seguridad depende críticamente de evitar escribir la clave secreta directamente en las sentencias SQL.
