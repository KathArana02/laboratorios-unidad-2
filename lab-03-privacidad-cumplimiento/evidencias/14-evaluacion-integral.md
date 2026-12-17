# Evidencia 14 — Evaluación integral de riesgos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Identificar los problemas de privacidad de una empresa con 50,000 clientes y proponer controles.

## Procedimiento
Se revisó cada afirmación del escenario y se relacionó con un principio.

## Resultado

| # | Problema | Principio afectado | Riesgo | Control propuesto |
|---|---|---|---|---|
| 1 | Todo el personal de analítica consulta `clientes` directamente | Mínimo privilegio | Exposición de 50,000 personas por cualquier cuenta comprometida | Retirar el acceso y usar vistas agregadas |
| 2 | Analítica ve nombre, correo, teléfono y RFC, pero solo genera estadísticas | Minimización | Uso indebido de datos que no necesita | Entregar ciudad, rango de edad y región, sin identificadores |
| 3 | Los datos se conservan desde hace 12 años | Retención | Una filtración incluye a personas que ya no son clientes | Revisar los registros antiguos y eliminarlos con aprobación |
| 4 | No existe una política de retención | Gobierno y responsabilidad | Nadie sabe qué eliminar ni cuándo | Política por grupo de datos, aprobada por el área jurídica |
| 5 | Los desarrolladores reciben copias completas | Minimización | Los datos salen del ambiente protegido | Datos ficticios o enmascarados |
| 6 | Las copias de desarrollo contienen información real | Confidencialidad | Los ambientes de desarrollo suelen tener menos controles | Prohibir datos reales; eliminar las copias existentes |
| 7 | Marketing usa los correos para promociones | Limitación de finalidad | Uso no informado, quejas y posibles sanciones | Revisar el aviso de privacidad y enviar solo a quien lo permita |
| 8 | No está documentada la finalidad de cada dato | Finalidad | No puede justificarse por qué se tiene cada dato | Inventario con finalidad y responsable |
| 9 | No se menciona cómo se respeta la oposición a la publicidad | Derechos ARCO | Se sigue contactando a quien pidió que no | Registro de preferencias y lista de exclusión |
| 10 | No se sabe cuántas copias existen | Ciclo de vida | Una cancelación o corrección queda incompleta | Inventario de copias con fecha de eliminación |
| 11 | No se menciona registro de consultas | Trazabilidad | No podría saberse quién extrajo información | Bitácora y revisión periódica |
| 12 | No hay un responsable identificado para los datos | Gobierno de datos | Nadie decide ni responde | Designar propietario y custodio |

Los problemas 1 a 8 están en el escenario. Los problemas 9 a 12 se deducen de lo que el escenario **no** menciona y habría que confirmarlos.

## Análisis

**Prioridad propuesta:**

1. **Copias de desarrollo (5 y 6).** Son datos reales fuera de producción y se repiten con cada desarrollador.
2. **Acceso de analítica (1 y 2).** Se corrige rápido con una vista y permisos, como se hizo en este laboratorio.
3. **Campañas de marketing (7 y 9).** Deben detenerse mientras el área de privacidad las revisa.
4. **Finalidad y retención (3, 4 y 8).** Requieren decisiones de varias áreas y toman más tiempo.

## Conclusión
Ninguno de los problemas se debe a una falla de PostgreSQL. La base puede funcionar correctamente y tener contraseñas fuertes, y aun así la empresa no podría explicar por qué tiene esos datos ni quién los usa.
