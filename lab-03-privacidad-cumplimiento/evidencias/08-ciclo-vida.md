# Evidencia 08 — Derecho de cancelación y ciclo de vida

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Identificar todos los lugares donde puede existir la información de una persona antes de eliminarla.

## Procedimiento
Se buscó a la clienta con id 1 en las tablas de la base (`sql/04-derechos-arco.sql`). No se ejecutó ningún `DELETE`.

## Resultado

| Lugar | Registros |
|---|---|
| `clientes` | 1 |
| `clientes_soporte` | 1 |
| `pii.mapa_cliente` | 1 |
| `analitica.clientes` | 1 |

| Pregunta | Respuesta en este entorno |
|---|---|
| ¿Existen otras tablas relacionadas? | Sí, las tres de arriba. `pii.mapa_cliente` tiene una llave foránea que impediría borrar al cliente primero |
| ¿Existen respaldos? | No se han creado. En producción deberían existir |
| ¿Existen réplicas? | No |
| ¿Existen registros de auditoría? | No. Se trabajan en la Unidad III |
| ¿Existen copias para analítica? | Sí, `analitica.clientes` |
| ¿Existen archivos exportados? | No de la base. Las capturas de los laboratorios sí muestran sus datos, que son ficticios |
| ¿Existen sistemas externos? | No en la práctica. En una empresa podrían ser facturación, correo o un proveedor |

Mapa:

```text
clientes
│
├── clientes_soporte          (copia con nombre, correo y teléfono)
├── pii.mapa_cliente          (token que lleva a la persona)
│     └── analitica.clientes  (edad, ciudad y código postal)
├── v_clientes_soporte        (vista: se actualiza sola)
├── v_analitica_clientes      (vista: se actualiza sola)
├── respaldos                 (por verificar en producción)
├── réplicas                  (por verificar)
├── reportes y exportaciones  (por verificar)
└── sistemas externos         (por verificar)
```

## Análisis

**¿Por qué eliminar un registro de una tabla no necesariamente significa que toda la información relacionada con esa persona haya desaparecido de la organización?**

Porque el dato se copia. En una base pequeña, creada para una práctica, la misma persona ya aparece en cuatro tablas. En una empresa se suman respaldos, réplicas, hojas de cálculo, correos y proveedores.

Las vistas no guardan datos, así que se corrigen solas. Las copias no. Además:

- **Respaldos:** si se restaura uno anterior, el cliente eliminado reaparece. Hay que conservar una lista de identificadores eliminados y volver a aplicarla.
- **Auditoría:** puede ser necesario conservar que existió el registro, sin todos sus datos personales.
- **Orden:** la llave foránea obliga a borrar primero el token. Al borrarlo, la fila de analítica deja de poder relacionarse con la persona, pero conserva edad y código postal exactos.

## Procedimiento propuesto
1. Recibir la solicitud autorizada por el área responsable, con folio.
2. Confirmar si alguna obligación exige conservar parte de los datos.
3. Localizar a la persona en todos los lugares del mapa.
4. Eliminar o disociar en el orden que permiten las llaves, dentro de una transacción.
5. Avisar a los responsables de exportaciones y sistemas externos.
6. Registrar la fecha, el alcance y el resultado, sin copiar los datos eliminados.

## Conclusión
La cancelación es un proceso y no una sentencia. Un `DELETE` solo en `clientes` sería rechazado por la llave foránea y, aun sin ella, dejaría tres copias sin atender.
