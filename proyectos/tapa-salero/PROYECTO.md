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
| Tapa de salero "pokitín" | `1.0.1` (publicada) | [tapa-salero](productos/tapa-salero/README.md) |

### Órdenes de impresión

| Orden | Estado | Objetivo |
| :--- | :--- | :--- |
| [OI-002](ordenes/OI-002-tapa-salero/README_IMPRESION.md) | 🟦 Impreso · validación pendiente | Primera réplica de la tapa: probar el encastre en el salero real. |

<!-- catalogo:fin -->

## Requisitos

- Calzar sobre el cuello real del salero (`Ø 30.79 mm` con 5 relieves de `0.14 mm`), firme pero removible con la mano.
- Imprimible boca abajo sin soportes en PLA.

## Criterio de salida de EVT (para pasar a DVT)

- [ ] Probar la pieza impresa (OI-002) en el salero: calce y retención al invertirlo.
- [ ] Si calza mal, ajustar `saliente_relieve` u holgura y abrir una versión MINOR.
- [ ] Uso diario durante una semana sin aflojarse ni deformarse (DVT: uso real).

## Decisiones

- Doble pared con cámara de aire y cúpula Bézier G1 (detalle en la ficha de producto).
- 1.0.1: tubo y carcasa revolucionados como un solo perfil 2D para que la malla sea estanca.
