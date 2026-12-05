# Proyecto taller

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Proyecto** | `taller` · Taller de fabricación (taller) |
| **Objetivo** | Capacidad de fabricación confiable: impresoras, materiales y perfiles calibrados con evidencia medida. |
| **Fase actual** | **EVT** desde 2026-12-02 |

### Fases

| Fase | Desde | Evidencia |
| :--- | :--- | :--- |
| POC | 2026-12-01 | Entorno OpenSCAD + BOSL2 y primera placa de calibración. |
| EVT | 2026-12-02 | PLA calibrado en la SPARKX i7 (OI-001). PETG pendiente. |

### Productos

| Producto | Versión vigente | Ficha |
| :--- | :--- | :--- |
| Placa de calibración FDM | `1.0.0` (validada) | [calibracion-fdm](calibracion-fdm/README.md) |

### Órdenes de impresión

| Orden | Estado | Objetivo |
| :--- | :--- | :--- |
| [OI-001](ordenes/OI-001-calibracion-fdm/README_IMPRESION.md) | ✅ Validado | Calibrar holguras, precisión dimensional, voladizos y puentes de PLA en la SPARKX i7. |

<!-- catalogo:fin -->

## Alcance

- **Impresoras:** Creality SPARKX i7 (abierta). Futura impresora cerrada tipo Creality K2 para ASA y TPU.
- **Perfiles:** [`perfiles.scad`](perfiles.scad) es la fuente de las tolerancias calibradas; la evidencia está en [`CALIBRACION.md`](CALIBRACION.md).
- **Calibración:** la placa [`calibracion-fdm`](calibracion-fdm/README.md) es un producto del taller.

## Cómo consumen los proyectos el taller

Los proyectos **no** incluyen `taller/perfiles.scad` en vivo: importan una copia congelada a su carpeta `proceso/` (METODO.md §4.2). Recalibrar no cambia piezas publicadas; adoptar la calibración nueva es una versión nueva del proyecto.

## Criterio de salida de EVT (para pasar a DVT)

- [x] PLA calibrado en la SPARKX i7 (OI-001).
- [ ] PETG calibrado en la SPARKX i7 (perfil `PETG_04`, hoy estimado).
- [ ] Perfiles medidos para cada material que use un proyecto en DVT.

## Pendientes

- Calibrar ASA y TPU cuando llegue la impresora cerrada.
- La placa de calibración tiene deuda (etiquetas de `3.5 mm`, números mágicos): corregir en su próxima versión MINOR.
