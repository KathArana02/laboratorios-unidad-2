# Informe — LAB-01: Protección y privacidad de datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
- **Unidad:** II — Seguridad, privacidad y control de acceso
- **Fecha de ejecución:** 16 de diciembre de 2026

## Resumen

| Área | Necesita | Control aplicado | Comprobación |
|---|---|---|---|
| Soporte | Identificar al cliente | Vista con datos enmascarados | Lee la vista; la tabla le da `permission denied` |
| Analítica | Estudiar tendencias | Tokens y esquemas separados | Lee el conjunto con tokens; el mapa y la tabla le dan `permission denied` |
| Dirección | Estadísticas | Generalización, agregación y mínimo de 5 | No aparece ningún grupo menor a 5 |
| Administración | Operar la base | Acceso completo | Es un riesgo que permanece |

## 1. Clasificación

Requieren protección los nueve campos, pero no por la misma razón:

- **Identificadores directos:** nombre, correo, teléfono y RFC. Señalan a una persona concreta.
- **Cuasi-identificadores:** edad, ciudad, código postal y fecha de alta. Combinados pueden identificarla.
- **Identificador interno:** `id`. Enlaza al cliente con otras tablas.

En esta tabla solo hay una persona de 47 años en Mazatlán. Aunque se elimine su nombre, esos dos datos bastan para reconocerla.

## 2. Enmascaramiento

- **Qué se ocultó:** parte del correo, del teléfono y del RFC. La vista tampoco incluye edad, ciudad, código postal ni fecha de alta.
- **Para quién:** el rol `soporte`.
- **Por qué:** necesita reconocer al cliente, pero no sus datos completos.
- **Mecanismo:** la vista `v_clientes_soporte`, con permiso solo sobre ella y sin acceso a la tabla `clientes`.

**Riesgo que permanece:** el nombre sigue visible y la vista depende del formato del dato. Un correo sin `@` se mostraría completo.

## 3. Seudonimización

- **Cómo se generaron los tokens:** con `gen_random_uuid()`. Son aleatorios y no se derivan de los datos del cliente.
- **Dónde está el mapa:** en `pii.mapa_cliente`, un esquema separado.
- **Quién debería acceder:** solo personal autorizado para recuperar la identidad por un motivo justificado, con registro de cada consulta. Analítica no debe tener acceso.
- **Por qué se separaron los permisos:** el token protege mientras nadie tenga a la vez los datos y el mapa.

**Riesgo que permanece:** la edad y el código postal están completos, así que cada registro es distinguible.

## 4. Anonimización

- **Identificadores eliminados:** nombre, correo, teléfono, RFC, `id` y token.
- **Atributos generalizados:** la edad en rangos y el código postal en regiones.
- **Grupos suprimidos:** los tres grupos de edad y región, con 3, 1 y 1 clientes. La consulta con mínimo de 5 devolvió cero filas.
- **Reto:** al quitar la edad y ampliar la región, el resultado fue la zona `8xxxx` con 5 clientes.

**Riesgo que permanece:** alguien podría combinar el resultado con otros reportes o fuentes externas. El mínimo de 5 reduce el riesgo, pero no garantiza el anonimato.

## 5. Retención

- **Criterio:** cinco años desde la fecha de alta, como valor hipotético de la práctica. En un caso real debe confirmarlo el área jurídica y conviene contarlo desde el fin de la relación.
- **Qué debería conservarse:** los datos de clientes activos y los que exija una obligación fiscal, legal o contractual.
- **Qué podría eliminarse:** los datos de clientes sin relación vigente cuyo plazo venció y que ya no tengan una finalidad.
- **Controles previos:** aprobación del área responsable, respaldo probado, revisión de las copias (mapa, analítica y respaldos) y un registro de lo eliminado.

La consulta devolvió cero registros, porque todos los clientes se dieron de alta el día de la práctica. Con una simulación deshecha mediante `ROLLBACK` se comprobó que sí detecta registros vencidos. No se eliminó información.

## 6. Conclusiones

**¿Qué técnica utilizarías para un área de soporte?**

Enmascaramiento con una vista. Soporte necesita saber con quién habla y confirmar algunos dígitos, no ver el dato completo.

**¿Qué técnica utilizarías para un área de analítica?**

Seudonimización, porque permite seguir a un mismo cliente en el tiempo sin saber quién es. La complementaría con edad y código postal generalizados.

**¿Qué técnica utilizarías para publicar estadísticas?**

Anonimización: agregación, generalización y supresión de grupos pequeños, con una revisión del riesgo antes de publicar.

**¿Por qué ninguna de estas técnicas sustituye al control de acceso?**

Porque el dato original sigue en la base. La vista, los tokens y las estadísticas solo protegen si el usuario no puede consultar la tabla `clientes` ni el mapa. En la práctica, lo que impidió el acceso fueron los permisos.

## 7. Preguntas de reflexión

**1. ¿Cuál es la diferencia entre enmascaramiento y seudonimización?**

El enmascaramiento oculta parte de un dato al mostrarlo: soporte ve `an******@example.test`. La seudonimización sustituye la identidad por otro identificador: analítica ve un token en lugar del cliente.

**2. ¿Por qué la seudonimización no significa anonimización?**

Porque existe información que permite regresar a la persona: el mapa de correspondencia. La anonimización busca que ya no haya una forma razonable de hacerlo.

**3. ¿Por qué eliminar nombre y RFC no garantiza que un conjunto de datos sea anónimo?**

Porque los datos restantes pueden formar una combinación única. En esta práctica los cinco clientes tienen edades distintas, así que cada uno puede distinguirse.

**4. ¿Qué función tienen los cuasi-identificadores?**

Son útiles para el análisis, porque describen a los clientes, pero combinados pueden identificarlos. Por eso se generalizan en lugar de entregarse completos.

**5. ¿Por qué es importante separar el mapa de seudonimización?**

Porque es la llave que revela la identidad. Si está junto a los datos, quien acceda a ellos también obtiene a las personas.

**6. ¿Qué principio de seguridad se aplica al impedir que el analista acceda al mapa?**

La separación de funciones, junto con el mínimo privilegio.

**7. ¿Por qué una vista puede ser preferible a entregar acceso directo a la tabla?**

Porque muestra solo las columnas y el formato necesarios, y la regla se define una vez en la base para todas las aplicaciones.

**8. ¿Qué diferencia existe entre proteger un dato para visualización y protegerlo contra acceso no autorizado?**

La primera cambia lo que se ve; la segunda decide quién puede llegar al dato. Si solo se cambia la visualización, el dato completo sigue disponible por otro camino.

**9. ¿Por qué la retención forma parte de la protección de datos?**

Porque un dato que ya no se conserva no puede filtrarse. Guardar solo lo necesario y por el tiempo necesario reduce el daño de un incidente.

**10. ¿Qué riesgo existe si una organización conserva información indefinidamente?**

Acumula datos que ya no usa, pero que debe proteger y pagar. Si ocurre una filtración, afecta a más personas, incluidas las que dejaron de ser clientes, y la organización podría no tener cómo justificar que los conservaba.
