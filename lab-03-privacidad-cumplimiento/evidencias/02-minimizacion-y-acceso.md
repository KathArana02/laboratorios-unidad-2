# Evidencia 02 — Minimización, finalidad y control de acceso (Actividades 2, 3 y 4)

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Entregar a cada área solo la información que necesita y comprobar que no puede obtener más.

## Procedimiento
Se ejecutaron `sql/01-minimizacion.sql`, `02-finalidad.sql` y `03-control-acceso.sql`.

## Resultado

| Área | Recibe | No recibe |
|---|---|---|
| Soporte (`clientes_soporte`) | id, nombre, correo y teléfono | RFC, edad, ciudad, código postal y fecha de alta |
| Analítica (consultas agregadas) | Ciudad: Culiacán 3, Los Mochis 1, Mazatlán 1. Edad: 30-44, 4; 45-59, 1 | Datos de personas |
| Analítica (`v_analitica_clientes`) | Ciudad y rango de edad | Nombre, correo, teléfono y RFC |

Pruebas con el rol `analista`:

| Consulta | Resultado |
|---|---|
| `v_analitica_clientes` | Permitida: 5 filas |
| `clientes` | `permission denied for table clientes` |
| `clientes_soporte` | `permission denied for table clientes_soporte` |

Capturas: `capturas/01-minimizacion-y-finalidad.png` y `02-control-de-acceso.png`.

## Actividad 2: preguntas

**1. ¿Todos los campos son necesarios para atención al cliente?**
No. El escenario indica nombre, correo, teléfono e información básica. El RFC, la edad, la ciudad y el código postal no se usan para contestar una solicitud.

**2. ¿Por qué soporte necesitaría conocer el RFC?**
Solo si atendiera aclaraciones de facturas. En ese caso puede turnar el asunto a Facturación o ver los últimos caracteres, como en la vista enmascarada del LAB-01.

**3. ¿Necesita conocer la edad?**
No. No cambia la atención que recibe el cliente.

**4. ¿Necesita conocer el código postal?**
No para atender solicitudes generales. Si soporte diera seguimiento a entregas habría que justificarlo.

**5. ¿Qué principio de privacidad está relacionado con esta decisión?**
La minimización de datos, junto con la limitación de finalidad.

## Actividad 3: pregunta

**¿Por qué esta información puede ser más apropiada para analítica que entregar la tabla completa?**
Porque responde lo que Analítica necesita, cuántos clientes hay por ciudad y edad, sin exponer a ninguna persona. Si el archivo se filtra, el daño es mucho menor.

## Actividad 4: preguntas

**1. ¿Qué información puede consultar el rol?**
La ciudad y el rango de edad en `v_analitica_clientes`. También conserva el permiso del LAB-01 sobre `analitica.clientes`, que contiene tokens.

**2. ¿Puede consultar directamente `clientes`?**
No. Se comprobó con `permission denied`.

**3. ¿Puede obtener nombre, correo y RFC?**
No con sus permisos. Ninguno de los dos objetos los contiene y no tiene acceso al mapa que relaciona los tokens.

**4. ¿Qué principio de privacidad estás aplicando?**
Minimización y limitación de finalidad.

**5. ¿Qué principio de seguridad estás aplicando?**
Mínimo privilegio.

## Análisis
La vista quita los identificadores directos, pero **no agrega**: muestra una fila por cliente. En estos datos solo hay una persona en Mazatlán y una en Los Mochis, así que quien las conozca puede reconocer su fila. Los totales tienen el mismo problema cuando un grupo es de 1.

Además, `analista` tiene ahora dos accesos para la misma función. Si la vista es suficiente, debería retirarse el permiso sobre `analitica.clientes`, que tiene edad exacta y código postal completo. Se registra como recomendación y no se aplicó, porque ese objeto forma parte del LAB-01.

`clientes_soporte` cumple con la minimización, pero es una copia que puede quedar desactualizada, como se comprobó en la Actividad 7. Una vista evitaría ese problema.

## Conclusión
Crear estructuras reducidas funciona solo si se acompaña de permisos. Lo que impidió a `analista` ver los datos personales no fue la vista, sino no tener acceso a la tabla.
