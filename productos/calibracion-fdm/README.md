# calibracion-fdm — Placa de calibración FDM

**Tipo:** calibración · **Fuente:** [`calibracion_fdm.scad`](calibracion_fdm.scad)

## Propósito

Medir las tolerancias reales de una combinación impresora + material + boquilla antes de diseñar encastres. Los resultados alimentan `lib/perfiles.scad` (valores en uso) y `CALIBRACION.md` (evidencia).

## Qué mide

| Elemento | Mide |
| :--- | :--- |
| Peine de agujeros + perno | Holgura deslizante y a presión (`+0.10` a `+0.40 mm`) |
| Bloque `20 × 20 × 10 mm` | Desviación dimensional X / Y / Z |
| Rampas `30°`–`65°` | Voladizo máximo sin soportes |
| Puente `20 mm` | Calidad de puentes |

## Cómo reimprimir

Para calibrar otro material o impresora: exportar con `python scripts/export.py productos/calibracion-fdm/calibracion_fdm.scad`, abrir una orden de impresión nueva y registrar los resultados como un perfil nuevo en `CALIBRACION.md`.

## Deuda técnica

- Números mágicos en el `.scad` (cotas del peine, bloque y rampas sin nombre).
- Etiquetas de las rampas de voladizo en `3.5 mm`, por debajo del mínimo de `4.0 mm` (regla 5 de `CLAUDE.md`).

Ambas se corrigen en la próxima versión MINOR (cambia la geometría de las etiquetas), cuando se recalibre otro material. No se tocan ahora para no alterar una versión validada.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** `1.0.0` (validada)

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `placa` | `1.0.0` | validada | [placa_v1.0.stl](stl/placa_v1.0.stl) |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `1.0.0` | validada | 2026-12-01 | Primera calibración de PLA en SPARKX i7. |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-001](../../ordenes/OI-001-calibracion-fdm/README_IMPRESION.md) | ✅ Validado | 1× placa@1.0.0 |

<!-- catalogo:fin -->
