# LAB-03 — Privacidad, cumplimiento y gobierno de datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos. **Unidad II.**

**Entorno:** PostgreSQL 16.16 en un contenedor Docker (`dba-u2-pg`), con la base `comercial` del LAB-01. Los datos son ficticios.

## Contenido

| Ruta | Contenido |
|---|---|
| `sql/01` a `04` | Minimización, finalidad, control de acceso y derechos ARCO |
| `evidencias/` | Las 8 evidencias solicitadas, más `02`, `06` y `13` con las demás actividades |
| `capturas/` | Resultados de las consultas |

## 1. Introducción

Una base de datos puede ser segura y aun así guardar datos que no debería. Este laboratorio parte de una pregunta anterior a la tecnología: por qué se tiene cada dato, quién lo necesita, para qué y durante cuánto tiempo. Después convierte las respuestas en estructuras y permisos de PostgreSQL.

## 2. Inventario de datos

| Grupo | Campos |
|---|---|
| Identificadores directos | nombre, correo, teléfono y RFC |
| Combinados pueden identificar | edad, ciudad, código postal y fecha de alta |
| Interno | id |

Detalle: [01-inventario-datos.md](evidencias/01-inventario-datos.md).

## 3. Finalidades

| Área | Finalidad | Datos |
|---|---|---|
| Atención al cliente | Responder solicitudes | nombre, correo y teléfono |
| Facturación | Emitir facturas | nombre, RFC y código postal |
| Analítica | Estadísticas | ciudad y rango de edad, sin identificar |

Usar los correos para promociones es una finalidad distinta y debe revisarse antes: [05-finalidad-secundaria.md](evidencias/05-finalidad-secundaria.md).

## 4. Minimización

- Soporte recibe 4 columnas de 9.
- La edad exacta puede sustituirse por un rango.
- El RFC y el código postal deberían pedirse solo a quien solicita factura.

Detalle: [02-minimizacion-y-acceso.md](evidencias/02-minimizacion-y-acceso.md) y [12-privacidad-diseno.md](evidencias/12-privacidad-diseno.md).

## 5. Control de acceso

El rol `analista` consulta `v_analitica_clientes`. Al intentar leer `clientes` y `clientes_soporte` obtuvo `permission denied` en ambos casos.

## 6. Derechos ARCO

| Derecho | Implicación técnica observada |
|---|---|
| Acceso | Una consulta localiza los datos en una tabla, pero la persona está en cuatro |
| Rectificación | El correo se corrigió en `clientes` y **la copia de soporte conservó el anterior** |
| Cancelación | Hay que revisar tablas, copias, respaldos y sistemas antes de eliminar |
| Oposición | Requiere separar finalidades; no siempre implica eliminar |

Detalle: [06-derechos-arco.md](evidencias/06-derechos-arco.md) y [08-ciclo-vida.md](evidencias/08-ciclo-vida.md).

## 7. Retención

El periodo depende de la finalidad y de las obligaciones aplicables, por grupo de datos y no para toda la tabla. No se fijaron años porque corresponde confirmarlos al área jurídica: [10-retencion.md](evidencias/10-retencion.md).

## 8. Gobierno de datos

Gerencia Comercial es propietaria y decide; el DBA es custodio e implementa; el área de privacidad y jurídica confirma plazos y respuestas. La matriz completa está en [11-gobierno-datos.md](evidencias/11-gobierno-datos.md) y la clasificación de controles en [13-controles.md](evidencias/13-controles.md).

## 9. Evaluación integral

Se identificaron 12 problemas en el escenario de 50,000 clientes. Los más urgentes son las copias con datos reales en desarrollo y el acceso directo de analítica. Detalle: [14-evaluacion-integral.md](evidencias/14-evaluacion-integral.md). La propuesta de separación está en [15-arquitectura.md](evidencias/15-arquitectura.md).

## 10. Conclusiones

La seguridad contesta cómo proteger un dato; la privacidad pregunta si debería tenerse. Lo que más me mostró la práctica fue la rectificación: la consulta funcionó y aun así el dato siguió mal en la copia de soporte. Cada copia es otra obligación, así que la mejor protección empieza por no crear copias ni pedir datos innecesarios.

## Verificación final

- **Seguridad y privacidad:** la seguridad protege contra accesos no autorizados; la privacidad cuida que el uso autorizado también sea adecuado.
- **Finalidad:** los datos se entregaron para algo concreto. Usarlos para otra cosa requiere revisarlo.
- **Minimización:** más datos significan más riesgo y más trabajo, no más valor.
- **ARCO:** obliga a localizar, corregir, eliminar y separar datos en todas sus copias.
- **Retención:** conservar sin límite aumenta el daño de una filtración.
- **Gobierno:** el propietario de los datos decide qué se usa y para qué, con apoyo del área de privacidad.
- **DBA:** implementa, informa y documenta. La finalidad, los plazos y las respuestas legales corresponden a otras áreas.

## Preguntas de reflexión

**1. ¿Una base de datos técnicamente segura necesariamente cumple con todos los requisitos de privacidad?**
No. Puede tener cifrado y contraseñas fuertes, y guardar datos sin finalidad o durante demasiado tiempo.

**2. ¿Por qué el principio de mínimo privilegio también contribuye a la privacidad?**
Porque reduce cuántas personas ven los datos. Si solo accede quien los necesita, hay menos oportunidades de uso indebido.

**3. ¿Por qué el DBA no debería decidir por sí solo la finalidad del tratamiento de los datos?**
Porque es una decisión del negocio con consecuencias legales. El DBA conoce cómo se guardan, pero no tiene la autoridad ni toda la información para decidir su uso.

**4. ¿Por qué los desarrolladores no deberían recibir automáticamente copias completas de bases de datos productivas?**
Porque necesitan datos con la misma estructura, no a las personas reales. Pueden probar con datos ficticios o enmascarados.

**5. ¿Por qué una copia utilizada para desarrollo también puede representar un riesgo de privacidad?**
Porque contiene los mismos datos con menos protección: equipos personales, permisos amplios y copias que nadie elimina.

**6. ¿Por qué la retención debe formar parte del ciclo de vida de los datos?**
Porque define su final. Sin ella, los datos se recopilan y se usan, pero nunca se eliminan.

**7. ¿Qué relación existe entre privacidad por diseño y diseño de bases de datos?**
Las decisiones de privacidad se toman al elegir columnas, tablas y permisos. Es más fácil no crear una columna que eliminarla después de todos los respaldos.

**8. ¿Qué controles técnicos implementarías para reducir el riesgo de exposición de datos personales?**
Roles por función, vistas con datos limitados, enmascaramiento, seudonimización, cifrado de los datos que lo justifiquen, TLS, auditoría y datos ficticios en desarrollo.

**9. ¿Qué información debería conocer un DBA para responder técnicamente a una solicitud ARCO?**
Dónde está la persona en todas las tablas, copias, respaldos y sistemas; cómo se relacionan; qué restricciones impiden eliminar; qué decidió el área responsable y con qué folio.

**10. ¿Qué responsabilidades deberían corresponder al DBA, al responsable de privacidad, al área jurídica y al propietario de los datos?**

| Figura | Responsabilidad |
|---|---|
| DBA | Implementar controles, localizar datos, ejecutar y documentar |
| Responsable de privacidad | Coordinar solicitudes, aviso de privacidad y cumplimiento |
| Área jurídica | Interpretar obligaciones, plazos y excepciones |
| Propietario de los datos | Definir finalidad, autorizar accesos y aprobar correcciones |
