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

Piezas, *snap-fit*, keycaps con rebaje y montura cola de milano usan los mismos componentes del proyecto que `control-bici`, en [`comun/`](../../comun/): [`carcasa_inclinada.scad`](../../comun/carcasa_inclinada.scad) y [`montura_manillar.scad`](../../comun/montura_manillar.scad).

## Deuda técnica

- **Montura:** `riel_recorte = 0.05 mm` y `riel_desfase = −0.1 mm` difieren de `control-bici` (`0.15` / `0`). Unificar en la próxima MINOR, después de probar el encastre real.

## Hoja de ruta v2 (borrador)

Comparte el *core* v2 ([`v2/control_bici_core.scad`](../../v2/control_bici_core.scad)) con `control-bici`. Además: canal o pasacables de **alivio de tensión (*strain relief*)** para el cable USB.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** —

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `carcasa` | `1.0.1` | descartada | — |
| `carcasa` | `1.0.0` | obsoleta | — |
| `tapa` | `1.0.1` | publicada | [tapa_v1.0.stl](stl/tapa_v1.0.stl) |
| `tapa` | `1.0.0` | obsoleta | — |
| `bandeja` | `1.0.1` | descartada | — |
| `bandeja` | `1.0.0` | obsoleta | — |
| `keycap` | `1.0.1` | publicada | [keycap_v1.0.stl](stl/keycap_v1.0.stl) |
| `keycap` | `1.0.0` | obsoleta | — |
| `montura` | `1.0.1` | publicada | [montura_v1.0.stl](stl/montura_v1.0.stl) |
| `montura` | `1.0.0` | obsoleta | — |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `2.0.0` | borrador | 2026-12-04 | Rediseño v2: core compartido con control-bici, strain relief USB. |
| `1.0.1` | descartada | 2026-12-05 | PATCH: .scad solo geometría (sin layout de cama), componentes importados a comun/ (carcasa inclinada, montura, dummies; origen lib@1.0.0) y perfiles congelados en proceso/, sin dependencias de lib/, Customizer con grupos y sin números mágicos; fix de la pestaña snap-fit. Customizer solo con decisiones de diseño: placa, batería y pulsador se eligen por desplegable y sus medidas salen de las fichas técnicas (lib@1.1.0 reimportada); calado USB-C expresado como holguras alrededor del conector; keycap separado en comun/keycap.scad. — Descartada 2026-12-09: la bandeja no calza en los pernos y choca con el ESP32 (OI-006, scripts/interferencias.py). |
| `1.0.0` | obsoleta | 2026-12-04 | Lanzamiento inicial: sin LiPo, altura 10.5–15.0 mm. |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-006](../../ordenes/OI-006-control-bici-slim-v1.0/README_IMPRESION.md) | 🟧 Impreso · requiere ajuste | 1× carcasa@1.0.0, 1× tapa@1.0.0, 1× bandeja@1.0.0, 3× keycap@1.0.0, 1× montura@1.0.0 |

<!-- catalogo:fin -->
