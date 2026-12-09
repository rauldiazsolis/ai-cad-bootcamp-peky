# Proyecto tapa-salero

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Proyecto** | `tapa-salero` · Repuesto: tapa de salero (producto) |
| **Objetivo** | Reemplazar la tapa original de un salero con una réplica medida con calibre que calce sobre el cuello real. |
| **Fase actual** | **EVT** desde 2026-12-03 |

### Fases

| Fase | Desde | Evidencia |
| :--- | :--- | :--- |
| POC | 2026-12-02 | Medición del original y réplica paramétrica. |
| EVT | 2026-12-03 | Primera impresión correcta (OI-002); falta probar el encastre en el salero. |

### Productos

| Producto | Versión vigente | Ficha |
| :--- | :--- | :--- |
| Tapa de salero "pokitín" | `1.1.1` (publicada) | [tapa-salero](productos/tapa-salero/README.md) |

### Órdenes de impresión

| Orden | Estado | Objetivo |
| :--- | :--- | :--- |
| [OI-002](ordenes/OI-002-tapa-salero/README_IMPRESION.md) | 🟧 Impreso · requiere ajuste | Primera réplica de la tapa: probar el encastre en el salero real. |
| [OI-007](ordenes/OI-007-tapa-salero-v1.1/README_IMPRESION.md) | ⏳ Pendiente de impresión | Probar el encastre de la tapa 1.1.1 (reconstruida desde las medidas del cuello, con la versión grabada bajo el ala) en el salero real. |

<!-- catalogo:fin -->

## Requisitos

- Calzar sobre el cuello real del salero (`Ø 30.8–31.0 × 12.65 mm`), firme pero removible con la mano.
- Imprimible boca abajo en PLA; el tubo de encastre sin soportes.

## Criterio de salida de EVT (para pasar a DVT)

- [x] Probar la pieza impresa (OI-002) en el salero: **no entra** (2026-12-09) → se reconstruye como 1.1.0.
- [ ] Probar la 1.1.1 (OI-007) en el salero: calce y retención al invertirlo.
- [ ] Si calza mal, ajustar `d_int_tubo` y abrir una versión nueva con el motivo.
- [ ] Uso diario durante una semana sin aflojarse ni deformarse (DVT: uso real).

## Decisiones

- Doble pared con cámara de aire y cúpula Bézier G1 (detalle en la ficha de producto).
- 1.0.1: tubo y carcasa revolucionados como un solo perfil 2D para que la malla sea estanca.
- 1.1.0 (2026-12-09): el tubo se define por su medida interior (Ø 31.18 × 12.73) desde el cuello medido; ala medida desde la unión visible cono/ala; cima más plana; Customizer reducido a decisiones de diseño.
- 1.1.1 (2026-12-09): versión grabada bajo el ala para identificar cada pieza impresa (regla recomendada del repo).

## Riesgos y pendientes

- El techo interior de la cúpula hace hilos sin soporte: la OI-007 pide soporte en árbol solo ahí. Si el soporte deja marcas que molesten, evaluar un techo interior cónico autoportante (≥ 45°).
- En la OI-002 el operador imprimió un STL distinto al de la orden: la OI-007 aclara "imprimir solo este STL".
