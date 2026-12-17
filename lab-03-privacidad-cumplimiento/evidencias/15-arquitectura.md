# Evidencia 15 — Propuesta de arquitectura de datos protegidos

- **Estudiante:** Arana Hernández Katherine
- **Grupo:** 4-3
- **Fecha:** 2026-12-16

## Objetivo
Separar la información según su finalidad y asignar controles a cada parte.

## Procedimiento
Se tomaron los objetos creados en los LAB-01 y LAB-03 y se agregaron los que faltan.

## Resultado

```text
                         BASE DE DATOS comercial
                                  │
      ┌──────────────┬────────────┴───┬──────────────────┐
      ▼              ▼                ▼                  ▼
  OPERACIÓN      IDENTIDAD        ANALÍTICA          AUDITORÍA
   (public)        (pii)         (analitica)        (auditoria)
      │              │                │                  │
      ▼              ▼                ▼                  ▼
  clientes       mapa_cliente     datos con token    quién, qué y
  vista para     (token →         vistas con         cuándo cambió
  soporte         persona)        rangos y totales
      │              │                │                  │
      ▼              ▼                ▼                  ▼
  Atención y     Solo con         Analítica y        Auditoría
  Facturación    autorización     Dirección          interna
```

| Parte | Estado |
|---|---|
| `clientes`, `v_clientes_soporte`, `clientes_soporte` | Implementado |
| `pii.mapa_cliente` y `analitica.clientes` | Implementado en el LAB-01 |
| `v_analitica_clientes` | Implementado |
| Rol y vista de Facturación | Propuesto |
| Registro de preferencias y solicitudes | Propuesto |
| `auditoria` | Propuesto; se trabaja en la Unidad III |

## Controles

| Aspecto | Control |
|---|---|
| Acceso | Un rol por función; ninguna área consulta `clientes` sin una finalidad autorizada |
| Minimización | Vistas con las columnas necesarias. Se prefieren a las copias porque no se desactualizan |
| Protección de información sensible | Enmascaramiento para soporte, tokens para analítica, posible cifrado del RFC y TLS en las conexiones |
| Retención | Plazo por grupo de datos y revisión periódica de registros vencidos |
| Trazabilidad | Registro de cambios con usuario, hora y valor anterior, separado de quien opera |
| Eliminación | Lista de lugares donde existe cada dato; se aplica también a respaldos y exportaciones |
| Atención de solicitudes | Registro con folio, identidad verificada, responsable, fecha y resultado |

## Ejemplo: corrección de un correo

1. El área de privacidad verifica la identidad y registra el folio.
2. El propietario aprueba y el DBA corrige `clientes`.
3. Las vistas muestran el valor nuevo de inmediato.
4. Auditoría conserva quién hizo el cambio y el valor anterior.
5. Se cierra el folio después de revisar las copias.

## Análisis
El punto débil es la administración: la cuenta `postgres` atraviesa todas las divisiones. La separación por esquemas limita a las áreas, pero no al administrador. Para él se necesitan cuentas individuales, auditoría fuera de su control y reglas claras.

## Conclusión
La arquitectura convierte cada principio en algo comprobable. Que Analítica no vea datos personales deja de ser una promesa y se vuelve un `permission denied`.
