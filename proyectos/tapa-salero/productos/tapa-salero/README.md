# tapa-salero — Tapa de salero "pokitín"

**Tipo:** repuesto (ingeniería inversa) · **Fuente:** [`tapa_salero.scad`](tapa_salero.scad)

## Propósito

Réplica paramétrica del tapón ("sombrerito") de un salero, medida con calibre a partir de la pieza original.

## Medidas críticas

| Medida | Valor | Rol |
| :--- | :--- | :--- |
| Cuello del salero (medido) | `Ø 30.8–31.0 × 12.65 mm` | Hecho físico: `[Hidden]`, solo verifica el encastre |
| `d_int_tubo` | `31.18 mm` (objetivo 31.15–31.20) | Diámetro interior del tubo; margen total de 0.18–0.38 mm sobre el cuello |
| `alto_int_tubo` | `12.73 mm` (objetivo 12.70–12.76) | Altura interior del tubo desde la boca (z = 0) |
| `altura_total` | `20.00 mm` | Base del ala → cima |
| `vuelo_ala` | `5.30 mm` (objetivo 5.1–5.5) | Desde la unión visible cono/ala (cara superior del ala) hasta el borde del cordón |

**Cómo medir en OpenSCAD:** el tubo arranca en z = 0.2 porque la boca tiene un abocinado de 0.2 mm contra la pata de elefante; la altura interior se toma desde z = 0. El vuelo del ala es horizontal (ΔX), no perpendicular al cono.

## Decisiones de diseño

- **El tubo se define por su medida interior**, no como cuello + holgura de perfil: la 1.0.x (cuello + 0.28 de relieves + 0.25 de holgura) no entró en el salero.
- **Perfil continuo de un solo polígono revolucionado:** tubo + cono (pared + aire + pared en la base) que se funden en una sola pared a `z = alto_int_tubo` → cúpula Bézier tangente al cono (G1) que llega horizontal al eje (`planitud_cima`). Malla estanca.
- **Pared de la cúpula de espesor uniforme:** la cara interior es un offset normal de la exterior.
- **Abocinado en la boca** contra la pata de elefante y para facilitar la entrada.
- **Marca curva "pokitín" en relieve** (`0.6 mm`) que copia la curvatura de la cúpula.
- **Customizer mínimo:** solo 7 decisiones de diseño; hechos medidos y ajustes finos en `[Hidden]`. Una personalización se guarda como set del Customizer y se vuelca a los defaults al aprobarse.
- **Versión grabada bajo el ala (1.1.1):** `v<version_tapa>` en arco, deboss de 0.8 mm en la cara de la cama, espejado para leerse dando vuelta la tapa. El texto sale del `version_tapa` del `.scad` (no se copia a mano).
- **Impresión:** boca abajo con soporte en árbol solo bajo el techo interior de la cúpula (el techo plano hace hilos sin soporte); el tubo de encastre queda sin soporte.

## Validación pendiente

OI-007: probar el encastre de la 1.1.1 en el salero real. Debe entrar y salir con la mano, sin juego lateral, con el ala apoyada. Si queda duro o flojo, ajustar `d_int_tubo` y abrir una versión PATCH/MINOR con el motivo.

## Estado y trazabilidad

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

**Versión vigente:** `1.1.1` (publicada)

### Piezas

| Pieza | Versión | Estado | STL |
| :--- | :--- | :--- | :--- |
| `tapa` | `1.1.1` | publicada | [tapa_v1.1.stl](stl/tapa_v1.1.stl) |
| `tapa` | `1.1.0` | descartada | — |
| `tapa` | `1.0.1` | descartada | — |
| `tapa` | `1.0.0` | descartada | — |

### Historial de versiones

| Versión | Estado | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| `1.1.1` | publicada | 2026-12-09 | PATCH: tapa 1.1.1 con la versión grabada bajo el ala. |
| `1.1.0` | descartada | 2026-12-09 | MINOR: tapa 1.1.0 reconstruida desde las medidas del cuello del salero (la 1.0.x no entraba). |
| `1.0.1` | descartada | 2026-12-05 | PATCH: fix de malla de la pieza tapa; perfiles congelados en proceso/ (sin dependencias de lib/). |
| `1.0.0` | descartada | 2026-12-02 | Primera réplica. |

### Órdenes de impresión

| Orden | Estado | Contenido de este producto |
| :--- | :--- | :--- |
| [OI-002](../../ordenes/OI-002-tapa-salero/README_IMPRESION.md) | 🟧 Impreso · requiere ajuste | 1× tapa@1.0.0 |
| [OI-007](../../ordenes/OI-007-tapa-salero-v1.1/README_IMPRESION.md) | ⏳ Pendiente de impresión | 1× tapa@1.1.1 |

<!-- catalogo:fin -->
