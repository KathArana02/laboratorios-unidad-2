# Evidencia 06 — Derechos ARCO (Actividades 6, 7 y 9)

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Identificar las implicaciones técnicas de los derechos de acceso, rectificación y oposición. La cancelación se analiza en la evidencia 08.

## Procedimiento
Se ejecutó `sql/04-derechos-arco.sql` con la clienta ficticia Ana López (id 1). La guía usa `ana@example.com`; se utilizó el correo registrado en la base.

## Resultado

| Paso | Resultado |
|---|---|
| Buscar los datos de la titular | 1 registro con sus 9 campos |
| Corregir el correo | `UPDATE 1` |
| Correo en `clientes` | `nuevo-correo@example.com` |
| Correo en `clientes_soporte` | `ana.lopez@example.test`: **sigue el anterior** |

Captura: `capturas/03-derechos-arco.png`.

## Actividad 6: acceso

**¿Qué información adicional debería proporcionar la organización además del resultado de la consulta?**

La consulta solo muestra una tabla. Para una respuesta completa se necesita además:

- Los datos de la persona en otras tablas, copias, respaldos y sistemas.
- Para qué se usa cada dato y quién puede consultarlo.
- Si se compartió con terceros.
- Cuánto tiempo se conservará y de dónde se obtuvo.

Antes de entregar algo hay que **comprobar la identidad** de quien lo solicita; de lo contrario, el derecho de acceso serviría para robar información. El DBA localiza los datos; el área de privacidad decide qué se entrega y en qué plazo.

## Actividad 7: rectificación

**1. ¿Cómo podría comprobarse que el cambio fue autorizado?**
Con una solicitud que tenga folio, la identidad verificada del titular y la aprobación del área responsable. Hoy no existe ese registro: la base solo muestra el valor nuevo.

**2. ¿Debería registrarse quién realizó el cambio?**
Sí: quién, cuándo, qué dato, el valor anterior y el folio que lo autorizó.

**3. ¿Por qué la trazabilidad será importante?**
Porque permite demostrar que se atendió la solicitud, detectar cambios indebidos y recuperar el valor anterior. Después del `UPDATE`, el correo original ya no está en `clientes`; aquí se conoce porque quedó en la copia de soporte, lo cual es una casualidad y no un control.

## Actividad 9: oposición

**¿Es necesario eliminar inmediatamente todos sus datos de la base?**
No necesariamente. Oponerse a una finalidad, como la publicidad, no es lo mismo que pedir la cancelación de todos los datos.

**1. ¿Qué información podría necesitar mantenerse?**
La necesaria para la relación vigente, como el contacto y la facturación, la que exija una obligación legal, y el registro de la propia oposición para poder respetarla.

**2. ¿Qué información podría dejar de utilizarse para determinada finalidad?**
El correo, la edad y la ciudad dejarían de usarse para publicidad, aunque el correo siga sirviendo para atender sus solicitudes.

**3. ¿Qué mecanismos técnicos podrían separar finalidades?**
Una tabla de preferencias por finalidad, vistas que excluyan a quienes se opusieron, roles distintos para cada área y una lista de exclusión que se revise antes de cada envío.

**4. ¿Por qué la decisión final no debe ser tomada únicamente por el DBA?**
Porque requiere interpretar la ley, los contratos y el aviso de privacidad. El DBA informa qué es técnicamente posible y ejecuta la decisión.

## Análisis
Corregir el dato en la tabla principal no bastó: soporte seguiría escribiendo al correo equivocado. Una solicitud atendida a medias puede parecer completa si nadie revisa las copias.

## Conclusión
Atender derechos ARCO depende más de saber **dónde están los datos** que de escribir la consulta. Por eso el inventario debe existir antes de recibir la primera solicitud.
