# LAB-01 — Protección y privacidad de datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Unidad:** II — Seguridad, privacidad y control de acceso
- **Fecha de ejecución:** 16 de diciembre de 2026

## Entorno

| Dato | Valor |
|---|---|
| Motor | PostgreSQL 16.16 |
| Forma de despliegue | Contenedor Docker en Windows |
| Contenedor | `dba-u2-pg` (imagen `postgres:16`) |
| Base de datos | `comercial` |

```powershell
docker run --name dba-u2-pg -e POSTGRES_PASSWORD=<REDACTED> -e POSTGRES_DB=comercial -e TZ=America/Mazatlan -v dba_u2_pgdata:/var/lib/postgresql/data -d postgres:16
```

## Contenido

| Actividad | Script | Evidencia |
|---|---|---|
| 1. Clasificación | `sql/01-clasificacion.sql` | `evidencias/01-clasificacion.pdf` |
| 2. Enmascaramiento | `sql/02-enmascaramiento.sql` | `evidencias/02-enmascaramiento.pdf` |
| 3 y 4. Seudonimización y separación de funciones | `sql/03-seudonimizacion.sql` | `evidencias/03-seudonimizacion.pdf` |
| 5 y 6. Anonimización y reidentificación | `sql/04-anonimizacion.sql` | `evidencias/04-anonimizacion.pdf` |
| 7. Retención | `sql/05-retencion.sql` | `evidencias/05-retencion.pdf` |

Las conclusiones y las preguntas de reflexión están en `informe.md`.

## Cómo reproducirlo

Ejecutar los scripts en orden, con el usuario `postgres`, en una base `comercial` vacía. Los errores `permission denied` de los scripts 02 y 03 son el resultado esperado: demuestran que el acceso fue rechazado.

## Notas

- Los datos de clientes son ficticios.
- Los tokens son aleatorios, por lo que cambian en cada ejecución.
