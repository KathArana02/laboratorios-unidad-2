# Evidencia 13 — Controles técnicos y administrativos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Diferenciar las medidas que aplica la tecnología de las que dependen de reglas y responsabilidades.

## Procedimiento
Se clasificó cada medida según quién o qué la hace cumplir.

## Resultado

| Medida | Técnico | Administrativo | Justificación |
|---|---|---|---|
| Crear roles de PostgreSQL | ✔ | | El motor los aplica |
| Política de retención | | ✔ | Es una regla; su ejecución automática sería técnica |
| Cifrado de datos | ✔ | | Lo aplica el software |
| Procedimiento para solicitudes ARCO | | ✔ | Define pasos y responsables |
| Vista con información limitada | ✔ | | La aplica el motor |
| Clasificación de información | ✔ | ✔ | Las personas deciden la categoría; las etiquetas y permisos la aplican |
| Registro de auditoría | ✔ | ✔ | El sistema lo genera, pero solo sirve si alguien lo revisa con una regla |
| Política de control de acceso | | ✔ | Define quién debe tener acceso; los roles la hacen cumplir |

## Análisis
Las medidas trabajan en pareja. La política dice que Analítica no debe ver datos personales y los permisos de `analista` lo hacen cumplir. Un permiso sin política nadie sabe si es correcto; una política sin permiso depende de la buena voluntad.

## Conclusión
El DBA implementa los controles técnicos, pero necesita los administrativos para saber qué implementar.
