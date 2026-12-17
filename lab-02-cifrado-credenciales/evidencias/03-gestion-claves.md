# Evidencia 03 — Gestión de claves

## Objetivo
Identificar los riesgos asociados al almacenamiento inseguro de claves criptográficas dentro de scripts o repositorios de código.

## Comando o procedimiento
Se realizó un análisis de buenas prácticas de desarrollo para evaluar el impacto de incluir claves criptográficas en archivos SQL y repositorios Git.

## 9. Actividad 3 — El problema de la gestión de claves

## 9.1 Identificar una mala práctica

### Pregunta:
¿Qué ocurriría si esta clave fuera una clave utilizada realmente por una organización y el archivo se publicara en un repositorio Git?
Cualquier persona con acceso al repositorio (o bots automatizados de rastreo de código) podría extraer la clave secreta. Con esa clave, un atacante que obtenga acceso a la base de datos o a un respaldo podría descifrar toda la información confidencial de la organización, provocando una filtración masiva de datos y comprometiendo gravemente la seguridad.

## Resultado obtenido

El archivo temporal `sql/ejemplo-mala-practica.sql` no se conservó en la entrega, como indica la regla del laboratorio.

## 16. Actividad 9 — Verificación de secretos

Antes de publicar se buscaron secretos en los archivos del laboratorio:

```bash
grep -RniE 'password|passwd|secret|token|api_key|clave' .
```

| Coincidencias | Dónde | ¿Es un secreto real? |
| :--- | :--- | :--- |
| `Password123`, `OtraPassword` | `sql/01-credenciales.sql` y evidencia 01 | No. Son valores ficticios de la guía |
| `CLAVE-DE-PRUEBA`, `CLAVE-INCORRECTA` | `sql/02-cifrado-datos.sql` | No. Son claves ficticias |
| Nombres de columnas y explicaciones | Scripts, evidencias y README | No |
| Cadenas `postgresql://` con credenciales | Ninguna | — |

La búsqueda es útil, pero no detecta todo: un secreto guardado en una variable con otro nombre no aparecería.

## Análisis
El uso de claves criptográficas hardcodeadas en scripts SQL invalida la efectividad de cualquier algoritmo criptográfico. Una vez expuesta la clave en un repositorio, el cifrado carece de valor defensivo.

## Conclusión
Las claves criptográficas y secretos nunca deben formar parte del código fuente ni de los archivos .sql. Deben gestionarse externamente mediante gestores de secretos o variables de entorno.
