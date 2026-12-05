# tapa-salero — Tapa de salero "pokitín"

**Tipo:** repuesto (ingeniería inversa) · **Fuente:** [`tapa_salero.scad`](tapa_salero.scad)

## Propósito

Réplica paramétrica del tapón ("sombrerito") de un salero, medida con calibre a partir de la pieza original.

## Medidas críticas (medidas en la pieza real)

| Parámetro | Valor | Rol |
| :--- | :--- | :--- |
| `d_cuello` | `30.79 mm` | Diámetro exterior liso del cuello del salero |
| `alto_cuello` | `12.5 mm` | Altura útil de encastre |
| `saliente_relieve` | `0.14 mm` | Saliente radial de los 5 relieves del cuello |
| Holgura | `profile_holgura_deslizante(PLA_04)` = `0.25 mm` | Tomada de `lib/perfiles.scad` (calibrada en OI-001) |

## Decisiones de diseño

- **Funcional y estético separados:** tubo de encastre exacto + carcasa de doble pared (pared + aire + pared en la base) que se funde con el tubo en `z = alto_cuello`.
- **Cúpula Bézier con continuidad G1** desde la pendiente del cono: se imprime boca abajo **sin soportes**.
- **Chaflán exterior y abocinado en la boca** contra la pata de elefante y para facilitar la entrada.
- **Marca curva "pokitín" en relieve** (`0.6 mm`) que copia la curvatura de la cúpula.
- **1.0.1:** tubo y carcasa se revolucionan como un solo perfil 2D para que la malla quede estanca (antes se tocaban en un anillo).

## Validación pendiente

Probar el encastre en el salero real: debe entrar y salir con la mano, sin juego lateral, y cubrir los 5 relieves. Si queda flojo o duro, ajustar `saliente_relieve` o la holgura y abrir una versión MINOR con el motivo.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** `1.0.1` (publicada)

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `tapa` | `1.0.1` | publicada | [tapa_v1.0.stl](stl/tapa_v1.0.stl) |
| `tapa` | `1.0.0` | en-prueba | — |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `1.0.1` | publicada | 2026-12-05 | PATCH: fix de malla de la pieza tapa; perfiles congelados en proceso/ (sin dependencias de lib/). |
| `1.0.0` | en-prueba | 2026-12-02 | Primera réplica. |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-002](../../ordenes/OI-002-tapa-salero/README_IMPRESION.md) | 🟦 Impreso · validación pendiente | 1× tapa@1.0.0 |

<!-- catalogo:fin -->
