# Evidencia 01 — Inventario y finalidad de los datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Identificar qué datos se almacenan, para qué se usan y si realmente son necesarios.

## Procedimiento
Se revisó cada columna de `clientes` y se comparó con los procesos del escenario: atención al cliente, facturación y analítica.

## Resultado

| Campo | ¿Es dato personal? | Finalidad | ¿Es necesario? | Nivel de acceso | Retención |
|---|---|---|---|---|---|
| id | Sí, mientras pueda enlazarse con la persona | Relacionar registros | Sí | Interno | La misma que el registro |
| nombre | Sí | Identificar al cliente y facturar | Sí | Atención al cliente y Facturación | Mientras dure la relación; después, plazo a confirmar con el área jurídica |
| correo | Sí | Contactar al cliente | Sí | Atención al cliente | Mientras dure la relación; después, plazo a confirmar con el área jurídica |
| telefono | Sí | Contactar al cliente | Sí, si el cliente eligió ese medio | Atención al cliente | Mientras dure la relación; después, plazo a confirmar con el área jurídica |
| rfc | Sí | Emitir facturas | Solo para quien solicita factura | Facturación | Plazo fiscal a confirmar con el área jurídica |
| edad | Sí | Estadísticas | No como valor exacto; basta un rango | Analítica, solo en rangos | Hasta generar la estadística |
| ciudad | Sí, combinada con otros datos | Estadísticas | Parcialmente: puede obtenerse del código postal | Analítica, en totales | Mientras dure la relación; después, plazo a confirmar con el área jurídica |
| codigo_postal | Sí, combinado con otros datos | Datos fiscales de la factura | Solo para quien solicita factura | Facturación; Analítica, solo la región | La misma que el RFC |
| fecha_alta | Sí, combinada con otros datos | Calcular antigüedad y conservación | Sí | Interno | La misma que el registro |

## Justificación de las decisiones

- **id, nombre y correo:** sin ellos no se puede identificar ni atender al cliente.
- **telefono:** es útil si el cliente acepta llamadas. Si solo usa correo, no hace falta.
- **rfc y codigo_postal:** los necesita Facturación. Pedirlos a quien nunca solicita factura es recopilar de más.
- **edad:** ningún proceso operativo la usa. Además se desactualiza cada año y ya puede deducirse del RFC.
- **ciudad:** repite parte de lo que indica el código postal. Se conserva porque Analítica la usa, pero solo en totales.
- **fecha_alta:** permite saber cuándo revisar si el registro debe conservarse.

## Análisis
Cinco de los nueve campos son necesarios solo para una parte de los clientes, para un área o con menos detalle. Si se responde únicamente "¿lo usamos?", todos parecen útiles; al preguntar "¿para qué y quién?", se ve que ningún área necesita la tabla completa.

## Conclusión
El dato más cuestionable es la edad exacta. Se propone guardar un rango o dejar de pedirla. La decisión corresponde al propietario de los datos, con apoyo del área de privacidad.
