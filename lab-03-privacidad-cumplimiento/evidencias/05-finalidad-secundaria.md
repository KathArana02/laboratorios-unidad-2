# Evidencia 05 — Análisis de una finalidad secundaria

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Analizar si los datos de clientes pueden usarse para enviar promociones personalizadas basadas en edad, ciudad y comportamiento de compra.

## Procedimiento
Se comparó la propuesta con las finalidades del inventario (evidencia 01) y con los datos que existen en la base.

## Resultado

**1. ¿El hecho de que la organización ya tenga los datos significa automáticamente que puede utilizarlos para cualquier finalidad?**
No. Se recopilaron para atender y facturar. Enviar publicidad es otra finalidad y debe revisarse si se informó al cliente y bajo qué condiciones. Tener acceso técnico al dato no equivale a tener autorización para usarlo.

**2. ¿Qué preguntas debería realizar la organización antes de implementar este tratamiento?**
- ¿El aviso de privacidad menciona esta finalidad?
- ¿Se necesita el consentimiento del cliente? ¿Cómo se demuestra?
- ¿Cómo puede el cliente negarse, y en cuánto tiempo se aplica?
- ¿Es necesario personalizar por edad o basta un mensaje general?
- ¿Participará un proveedor externo que reciba los datos?
- ¿Cuánto tiempo se conservará el historial de campañas?

Las dos primeras debe contestarlas el área jurídica o de privacidad, no el DBA.

**3. ¿Qué datos serían realmente necesarios?**

| Dato | ¿Necesario? | Motivo |
|---|---|---|
| Correo | Sí | Es el medio de envío |
| Aceptación de publicidad | Sí | Hoy **no existe** en la base |
| Rango de edad | Solo si la promoción depende de ella | No hace falta la edad exacta |
| Ciudad | Solo si la promoción es local | — |
| Categoría de compra | Posiblemente | Hoy **no existe** en la base; sería recopilar un dato nuevo |
| Teléfono, RFC y código postal | No | No ayudan a enviar un correo |

**4. ¿Necesitaría el área de marketing acceso directo a `clientes`?**
No. Puede definir a quién va dirigida la campaña y recibir solo resultados. El envío puede hacerlo un proceso automático que lea los correos autorizados.

**5. ¿Qué controles técnicos podrían limitar la información entregada?**
- Una tabla de preferencias que registre si el cliente aceptó, cuándo y por qué medio.
- Una vista que muestre solo a quienes aceptaron, con el correo y el segmento.
- Un rol de marketing con permiso solo sobre esa vista.
- Registro de cada extracción y fecha de eliminación de las listas.

## Análisis
El riesgo principal no es técnico. La consulta para obtener los correos es sencilla y funcionaría hoy mismo; justo por eso hace falta una regla que diga cuándo no debe ejecutarse.

## Conclusión
La base actual no permite distinguir quién aceptó recibir publicidad. Mientras no exista ese registro y la revisión del área de privacidad, la campaña no debería realizarse.
