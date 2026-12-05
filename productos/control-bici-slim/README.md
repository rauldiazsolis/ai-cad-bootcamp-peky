# control-bici-slim — Control remoto Slim USB-C (sin batería)

**Tipo:** producto · **Fuente:** [`control_bici_slim.scad`](control_bici_slim.scad) · **Familia:** variante de [`control-bici`](../control-bici/README.md)

## Propósito

Variante ultradelgada de la botonera, **sin batería interna**: se alimenta directo por USB-C OTG desde el celular. Menos volumen y peso a cambio de un cable.

## Diferencias con `control-bici`

| Aspecto | `control-bici` | `control-bici-slim` |
| :--- | :--- | :--- |
| Alimentación | LiPo 402030 interna | USB-C OTG del celular |
| Altura (frente → atrás) | `16 → 23 mm` | `10.5 → 15.0 mm` |
| Piso | Topes de batería | Rieles bajos + tope anti-empuje del USB-C |

Piezas, *snap-fit*, keycaps con rebaje y montura cola de milano siguen el mismo diseño que `control-bici`.

## Hoja de ruta v2 (borrador)

Comparte el *core* v2 ([`lib/control_bici_core.scad`](../../lib/control_bici_core.scad)) con `control-bici`. Además: canal o pasacables de **alivio de tensión (*strain relief*)** para el cable USB.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** `1.0.0` (publicada)

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `carcasa` | `1.0.0` | publicada | [carcasa_v1.0.stl](stl/carcasa_v1.0.stl) |
| `tapa` | `1.0.0` | publicada | [tapa_v1.0.stl](stl/tapa_v1.0.stl) |
| `bandeja` | `1.0.0` | publicada | [bandeja_v1.0.stl](stl/bandeja_v1.0.stl) |
| `keycap` | `1.0.0` | publicada | [keycap_v1.0.stl](stl/keycap_v1.0.stl) |
| `montura` | `1.0.0` | publicada | [montura_v1.0.stl](stl/montura_v1.0.stl) |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `2.0.0` | borrador | 2026-12-04 | Rediseño v2: core compartido con control-bici, strain relief USB. |
| `1.0.0` | publicada | 2026-12-04 | Lanzamiento inicial: sin LiPo, altura 10.5–15.0 mm. |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-006](../../ordenes/OI-006-control-bici-slim-v1.0/README_IMPRESION.md) | ⏳ Pendiente de impresión | 1× carcasa@1.0.0, 1× tapa@1.0.0, 1× bandeja@1.0.0, 3× keycap@1.0.0, 1× montura@1.0.0 |

<!-- catalogo:fin -->
