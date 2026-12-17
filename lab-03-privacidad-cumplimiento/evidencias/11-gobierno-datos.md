# Evidencia 11 — Matriz de gobierno de datos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Relacionar cada dato con su finalidad, su responsable, quién puede usarlo y qué ocurre al terminar su uso.

## Procedimiento
Se partió del inventario (evidencia 01) y de los permisos creados en el LAB-01 y en este laboratorio.

## Resultado

| Dato | Finalidad | Responsable | Usuarios autorizados | Protección | Retención | Acción al finalizar |
|---|---|---|---|---|---|---|
| nombre | Identificar al cliente y facturar | Gerencia Comercial | Atención al cliente y Facturación | Permisos por rol | Relación vigente; después, plazo jurídico | Eliminar en todas las copias |
| correo | Contactar al cliente | Gerencia Comercial | Atención al cliente | Vista enmascarada o tabla reducida | Relación vigente; después, plazo jurídico | Eliminar en todas las copias |
| telefono | Contactar al cliente | Gerencia Comercial | Atención al cliente | Vista enmascarada o tabla reducida | Relación vigente; después, plazo jurídico | Eliminar en todas las copias |
| rfc | Facturar | Gerencia Comercial, con Facturación | Facturación | Enmascarado para soporte; posible cifrado | Plazo fiscal a confirmar | Eliminar |
| edad | Estadísticas | Gerencia Comercial | Analítica, en rangos; Dirección, en totales | Generalización en vista | Hasta la siguiente estadística | Conservar solo totales |
| ciudad | Estadísticas | Gerencia Comercial | Analítica; Dirección, en totales | Agregación | Relación vigente | Conservar solo totales |
| codigo_postal | Datos fiscales y región | Gerencia Comercial, con Facturación | Facturación; Analítica, solo la región | Permisos por rol y generalización | Plazo fiscal a confirmar | Eliminar |

## Funciones

| Figura | Qué hace |
|---|---|
| Gerencia Comercial (propietaria) | Decide para qué se usan los datos, quién accede y cuándo se corrigen o eliminan |
| DBA (custodio) | Implementa permisos, protección y eliminación. **Administra los datos, pero no los usa** |
| Área de privacidad y jurídica | Confirma plazos, finalidades y respuestas a los titulares |
| Áreas usuarias | Usan solo lo autorizado para su función |

## Análisis
El DBA no aparece como usuario autorizado de ningún dato. Su cuenta puede verlos todos, pero esa capacidad técnica no es una autorización para consultarlos con cualquier fin.

Facturación aparece en la matriz, pero **todavía no tiene un rol** en la base. Es una diferencia entre lo que debería existir y lo implementado.

Los responsables son una propuesta para el escenario y las áreas tendrían que aceptarlos.

## Conclusión
La matriz permite responder rápido quién decide sobre un dato. Sin ella, esa decisión termina tomándola quien tenga el acceso técnico.
