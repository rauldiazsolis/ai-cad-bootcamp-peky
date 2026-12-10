# control-bici — Control remoto BLE para manillar (con batería)

**Tipo:** producto · **Fuente:** [`control_bici.scad`](control_bici.scad) · **Familia:** comparte arquitectura con [`control-bici-slim`](../control-bici-slim/README.md)

**Componentes del proyecto** (importados de `lib/` a [`comun/`](../../comun/), sin dependencias vivas): [`carcasa_inclinada.scad`](../../comun/carcasa_inclinada.scad) (carcasa, tapa, pilares, bandeja, keycap), [`montura_manillar.scad`](../../comun/montura_manillar.scad) (montura + canal cola de milano) y los dummies de electrónica. Perfiles congelados en [`proceso/perfiles.scad`](../../proceso/perfiles.scad). El `.scad` del producto solo define parámetros, lo propio (topes de batería, rieles del PCB) y la vista.

## Propósito

Botonera inalámbrica de 3 botones para el manillar de la bicicleta (control del celular por BLE), accionable con el pulgar sin soltar el puño.

## Hardware

| Componente | Detalle |
| :--- | :--- |
| Microcontrolador | ESP32-C3 SuperMini (`22.5 × 18.0 mm`), BLE |
| Batería | LiPo 402030 (recarga por USB-C) |
| Pulsadores | 3 × táctil `6 × 6 mm` |
| Montaje | Manillar `22.2 mm` (zona de puños) · `31.8 mm` cerca del stem |

## Piezas

| Pieza | Función |
| :--- | :--- |
| `carcasa` | Cuerpo inclinado hacia el pulgar (`16 → 23 mm`), rieles de PCB, topes de batería y calado USB-C |
| `tapa` | Tapa inclinada con labio guía y 2 pestañas *snap-fit* |
| `bandeja` | Porta-switches sin PCB, calza sobre 4 pernos guía |
| `keycap` | Botón con ala anti-escape y rebaje ciego que centra el vástago del switch |
| `montura` | Abrazadera al manillar con riel cola de milano y pasos para precinto |

## Decisiones de diseño

- **Inclinación ergonómica** hacia el ciclista para alcanzar los 3 botones con el pulgar.
- **Cola de milano:** la carcasa se desliza sobre la montura y se puede sacar sin herramientas.
- **Dummies de electrónica en la cama** (versión de prototipo) para probar el ensamble sin arriesgar componentes reales.
- **Holgura de la tapa** desde `lib/perfiles.scad` (`0.20 mm` a presión, calibrada en OI-001).

## Cómo exportar una pieza

```bash
python scripts/export.py proyectos/control-bici/productos/control-bici/control_bici.scad -D vista=pieza -D pieza=tapa -o proyectos/control-bici/productos/control-bici/stl/tapa_v1.3.stl
```

Piezas: `carcasa`, `tapa`, `bandeja`, `keycap`, `montura`. La cama de impresión la arma la orden, no el `.scad`.

## Deuda técnica

- **Montura distinta entre familias:** juego del riel `riel_recorte = 0.15 mm` (aquí) contra `0.05 mm` en el Slim, y riel apoyado sin penetración (aquí) contra `−0.1 mm` en el Slim. Se mantuvieron como parámetros para no cambiar geometría publicada; unificar en la próxima MINOR, después de probar el encastre real.

## Hoja de ruta v2 (borrador)

Fuente en desarrollo: [`v2/control_bici_core.scad`](../../v2/control_bici_core.scad), compartida con `control-bici-slim`.

- **Arquitectura compartida:** un solo *core* paramétrico para las variantes con batería y *slim*, con *standoffs* de PCB.
- **Estética orgánica y fijación:** redondeos orgánicos (BOSL2 `prismoid`, `hull()` / `minkowski()`), insertos *heat-set* M2/M2.5 y banda antideslizante en TPU para el manillar.
- **Membrana única en TPU:** reemplazar tapa + keycaps sueltos por una sola pieza superior (`0.8–1.2 mm` sobre los switches, relieves táctiles y labio estanco).
- **Materiales y lote piloto:** pruebas funcionales en PETG (SPARKX i7) y después lote piloto de 20–50 unidades sin dummies en ASA + TPU 95A/85A (impresora cerrada tipo K2), con camas separadas de estructura e interfaz.

**Antes de consolidar la v2:** imprimir y validar la 1.3 (snap-fit, recorrido de botones, ergonomía en la bici) y volcar lo aprendido acá.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** —

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `carcasa` | `1.3.1` | descartada | — |
| `carcasa` | `1.3.0` | obsoleta | — |
| `tapa` | `1.3.1` | publicada | [tapa_v1.3.stl](stl/tapa_v1.3.stl) |
| `tapa` | `1.3.0` | obsoleta | — |
| `bandeja` | `1.3.1` | descartada | — |
| `bandeja` | `1.3.0` | obsoleta | — |
| `keycap` | `1.3.1` | publicada | [keycap_v1.3.stl](stl/keycap_v1.3.stl) |
| `keycap` | `1.3.0` | obsoleta | — |
| `montura` | `1.3.1` | publicada | [montura_v1.3.stl](stl/montura_v1.3.stl) |
| `montura` | `1.3.0` | obsoleta | — |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `2.0.0` | borrador | 2026-12-04 | Rediseño v2: core compartido con control-bici-slim, insertos M2, membrana TPU y lote piloto en ASA. |
| `1.3.1` | descartada | 2026-12-05 | PATCH: .scad solo geometría (sin layout de cama), componentes importados a comun/ (carcasa inclinada, montura, dummies; origen lib@1.0.0) y perfiles congelados en proceso/, sin dependencias de lib/, Customizer con grupos y sin números mágicos; fix de la pestaña snap-fit. Customizer solo con decisiones de diseño: placa, batería y pulsador se eligen por desplegable y sus medidas salen de las fichas técnicas (lib@1.1.0 reimportada); calado USB-C expresado como holguras alrededor del conector; keycap separado en comun/keycap.scad. — Descartada 2026-12-09: la carcasa choca con la LiPo y la bandeja no calza en los pernos (OI-005, scripts/interferencias.py). |
| `1.3.0` | obsoleta | 2026-12-04 | Keycaps con rebaje ciego para centrar el vástago del switch y desplegables en el Customizer. |
| `1.2.0` | obsoleta | 2026-12-03 | Fix de malla: penetración $profile_eps en pilares y uniones internas. Primera versión numerada. Reemplazada por la 1.3, pero el operador puede imprimirla. |
| `1.1.0` | descartada | 2026-12-02 | Etiqueta retroactiva. Holgura a presión 0.20 mm. El slicer la rechazó por shells sueltos (intento OI-003-A#1). |
| `1.0.0` | descartada | 2026-12-02 | Etiqueta retroactiva. Reemplazada antes de imprimir por la recalibración de la holgura a presión (OI-001). |
| `0.1.0` | descartada | 2026-12-02 | Iteraciones de diseño previas a la publicación (pasos 1–4 en git). |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-003](../../ordenes/OI-003-control-bici-v1.1/README_IMPRESION.md) | ❌ Último intento fallido | 1× producto@1.1.0 |
| [OI-004](../../ordenes/OI-004-control-bici-v1.2/README_IMPRESION.md) | ⏳ Pendiente de impresión | 1× producto@1.2.0 |
| [OI-005](../../ordenes/OI-005-control-bici-v1.3/README_IMPRESION.md) | 🟧 Impreso · requiere ajuste | 1× carcasa@1.3.0, 1× tapa@1.3.0, 1× bandeja@1.3.0, 3× keycap@1.3.0, 1× montura@1.3.0 |

<!-- catalogo:fin -->
