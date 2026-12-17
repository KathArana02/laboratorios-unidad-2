# Evidencia 12 — Privacidad por diseño

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Evaluar el diseño de una tabla que guarda "todos los datos por si posteriormente necesitamos alguno".

## Procedimiento
Se revisó cada columna propuesta preguntando qué finalidad cumple en el registro de clientes.

## Resultado

**1. ¿Qué problemas identificas?**
- No hay una finalidad para la mayoría de las columnas.
- Pide datos delicados, como salario y estado civil, sin relación con vender.
- Guarda edad y fecha de nacimiento: un dato repetido que termina contradiciéndose.
- Todo es `TEXT`, sin llave primaria, campos obligatorios ni validación.
- El RFC, el salario y el teléfono quedarían juntos en una tabla, así que un solo acceso los expone.
- No prevé retención, roles ni forma de saber qué aceptó el cliente.

**2. ¿Qué principio de privacidad se está ignorando?**
Principalmente la minimización. También la limitación de finalidad, la proporcionalidad y la privacidad por diseño.

**3. ¿Qué preguntas realizarías antes de aprobar el diseño?**
- ¿Qué proceso usa cada columna y qué pasa si no la tenemos?
- ¿El cliente sabe que la pedimos y para qué?
- ¿Quién la consultará y por cuánto tiempo?
- ¿Puede guardarse con menos detalle?

**4. ¿Qué datos eliminarías?**
`salario`, `estado_civil`, `ocupacion` y `edad`.

**5. ¿Qué datos requerirían una justificación adicional?**

| Dato | Se justificaría si... |
|---|---|
| `fecha_nacimiento` | Hay que comprobar la mayoría de edad. Puede bastar un campo que indique si se verificó |
| `direccion` | Se entregan productos a domicilio |
| `rfc` y `codigo_postal` | El cliente solicita factura |
| `telefono` | El cliente elige ese medio de contacto |

**6. ¿Cómo aplicarías privacidad por defecto?**
Con una configuración inicial que exponga lo mínimo: campos opcionales vacíos, publicidad desactivada hasta que el cliente la acepte y ningún rol con acceso a las tablas hasta que se autorice.

## Diseño propuesto

```sql
CREATE TABLE clientes (
  id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  correo VARCHAR(150) NOT NULL,
  telefono VARCHAR(20),
  fecha_alta DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Solo para quien solicita factura
CREATE TABLE clientes_facturacion (
  cliente_id BIGINT PRIMARY KEY REFERENCES clientes(id),
  rfc VARCHAR(13) NOT NULL,
  codigo_postal VARCHAR(5) NOT NULL
);

-- Publicidad desactivada hasta que el cliente la acepte
CREATE TABLE clientes_preferencias (
  cliente_id BIGINT PRIMARY KEY REFERENCES clientes(id),
  acepta_publicidad BOOLEAN NOT NULL DEFAULT false,
  fecha_decision TIMESTAMPTZ
);
```

Es una propuesta conceptual; no se ejecutó en la base del laboratorio.

## Análisis
Separar las tablas permite dar a Facturación acceso al RFC sin abrir el resto, y eliminar los datos fiscales sin tocar el contacto. Agregar una columna cuando aparezca una necesidad es sencillo; retirar un dato que ya se copió a respaldos y reportes es mucho más difícil.

## Conclusión
"Por si acaso" no es una finalidad. El momento más barato para proteger un dato es antes de pedirlo.
