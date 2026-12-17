# Evidencia 01 — Protección de credenciales

## Objetivo
Evaluar el impacto de almacenar contraseñas en texto claro e implementar un mecanismo de derivación de claves no reversible con salteado para la autenticación segura.

## Comando o procedimiento
Se ejecutaron los scripts de creación de tablas de usuarios, inserción de credenciales con salteado aleatorio mediante la extensión pgcrypto, y consultas de verificación de contraseñas.

## Resultado obtenido

**Fecha de los resultados:** 16 de diciembre de 2026, en PostgreSQL 16.16 (contenedor `dba-u2-pg`).

**Contraseña en texto claro** (`usuarios_insegura`):

```text
 id | usuario |  password
----+---------+-------------
  1 | juan    | Password123
```

**La misma contraseña, transformada dos veces:**

```text
primer_hash:   $2a$06$wHzqxgc/A4.6TPGbtpiAMOBgO12ZkGPyJ1N1pUbffmhD1ZxSrCYUC
segundo_hash:  $2a$06$7UfpHgk8.wXteWJij2U94Ou3.jHv9l1eqV9qNjuztkKaD1BpDS6jC
```

**Credencial protegida** (`usuarios_segura`):

```text
 id | usuario |                        password_hash
----+---------+--------------------------------------------------------------
  1 | juan    | $2a$06$iYFUDkxBlxt.MKUfAzLbpeeLYXVwDjeR9zpynMthU0V1LXT2TCYHC
```

**Verificación:**

| Contraseña probada | Resultado |
| :--- | :--- |
| `Password123` | `t` (correcta) |
| `OtraPassword` | `f` (incorrecta) |

En el hash, `$2a$` identifica a bcrypt y `06` es el costo. Es el valor por defecto de `gen_salt('bf')` y es bajo para un sistema real; se puede aumentar con `gen_salt('bf', 12)`.

La contraseña `Password123` es ficticia y proviene de la guía.

## 7.2 Identificar el problema

### Pregunta:
¿Qué ocurriría si una persona obtiene acceso de lectura a esta tabla?
Si un atacante o persona no autorizada obtiene acceso de lectura a la tabla 'usuarios_insegura', obtendrá directamente las contraseñas en texto claro de todos los usuarios (en este caso, 'Password123'). Esto representa una filtración directa de credenciales, comprometiendo la seguridad de los usuarios.

## 7.3 Generar una representación no reversible

### Preguntas:
1. ¿Son iguales?
   No, la cadena hash generada cambia en cada ejecución.
2. Si no son iguales, ¿por qué?
   Porque la función gen_salt('bf') genera una "sal" aleatoria diferente cada vez que se ejecuta el comando.
3. ¿Qué función cumple gen_salt()?
   Genera una sal aleatoria única para evitar que contraseñas idénticas produzcan el mismo hash, previniendo ataques mediante tablas precalculadas (rainbow tables).
4. ¿Qué función cumple crypt()?
   Aplica el algoritmo de derivación de clave (Blowfish/bcrypt) a la contraseña combinada con la sal para generar el hash final.
5. ¿Esto es cifrado reversible?
   No. Es una función unidireccional (hash) e irreversible; no se puede descifrar para obtener la contraseña original.

## 7.5 Verificar una contraseña

### Preguntas:
1. ¿Qué resultado obtuviste con la contraseña correcta?
   Se obtuvo el valor booleano true en la columna contraseña_correcta.
2. ¿Qué resultado obtuviste con la contraseña incorrecta?
   Se obtuvo el valor booleano false en la columna contraseña_correcta.
3. ¿Por qué no es necesario recuperar la contraseña original?
   Porque para autenticar a un usuario se aplica la misma función, con la misma sal, a la contraseña que escribe y se compara el resultado con el hash guardado. Si coinciden, se confirma que la clave es correcta sin necesidad de almacenar ni conocer el texto original.
4. ¿Por qué un hash no debe confundirse con cifrado?
   El hash es una función unidireccional e irreversible (no se puede descifrar), mientras que el cifrado es bidireccional y reversible (diseñado para ocultar datos y recuperarlos posteriormente mediante una clave).

## Análisis
El almacenamiento de contraseñas en texto claro expone totalmente las credenciales ante lecturas no autorizadas. La implementación de un hash unidireccional con sal aleatoria hace que, aunque la base de datos se filtre, las contraseñas no puedan leerse directamente y adivinarlas sea lento y costoso. Una contraseña débil todavía podría descubrirse probando combinaciones.

## Conclusión
Las credenciales de acceso nunca deben guardarse cifradas ni en texto claro; deben protegerse obligatoriamente mediante funciones de derivación de claves con salteado.
