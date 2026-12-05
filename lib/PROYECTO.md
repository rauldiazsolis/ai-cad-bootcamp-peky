# Proyecto lib — Biblioteca de componentes

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Proyecto** | `lib` · Biblioteca de componentes (biblioteca) |
| **Objetivo** | Plantillas reutilizables (dummies de electrónica, fijaciones, carcasas, botoneras) que los proyectos importan y adaptan. |
| **Fase actual** | **POC** desde 2026-12-04 |

### Fases

| Fase | Desde | Evidencia |
| :--- | :--- | :--- |
| POC | 2026-12-04 | Primeros componentes extraídos de control-bici; todavía sin probar en un segundo proyecto. |

### Componentes publicados

| Componente | Versión | Estado | Fuente |
| :--- | :--- | :--- | :--- |
| `esp32-c3` | `1.1.0` | publicada | [esp32_c3.scad](electronica/esp32_c3.scad) |
| `lipo-402030` | `1.1.0` | publicada | [lipo_402030.scad](electronica/lipo_402030.scad) |
| `switch-6x6` | `1.1.0` | publicada | [switch_6x6.scad](electronica/switch_6x6.scad) |
| `fijaciones` | `1.0.0` | publicada | [fijaciones.scad](fijaciones/fijaciones.scad) |
| `carcasa-inclinada` | `1.0.0` | publicada | [carcasa_inclinada.scad](carcasas/carcasa_inclinada.scad) |
| `montura-manillar` | `1.0.0` | publicada | [montura_manillar.scad](fijaciones/montura_manillar.scad) |

### Candidatos propuestos por proyectos

| Candidato | Proyecto | Fecha | Motivo |
| :--- | :--- | :--- | :--- |
| [keycap.scad](../proyectos/control-bici/comun/keycap.scad) | control-bici | 2026-12-05 | Keycap con ala anti-escape y rebaje ciego que centra el vástago del switch: sirve a cualquier botonera con pulsadores 6×6. Generalizar sus medidas desde la ficha del switch. Decisión (2026-12-05): generalizar y publicar después de imprimir y validar la 1.3 (OI-005). |

<!-- catalogo:fin -->

## Qué es

Plantillas versionadas que los proyectos **importan** (copian con su origen) y adaptan libremente. Ningún proyecto usa `lib/` en vivo (METODO.md §4). Este proyecto tiene sus propias fases: un componente madura cuando se prueba en proyectos reales.

## Perfiles

`lib/perfiles.scad` es una copia congelada de `taller/perfiles.scad@1.0.0`, usada por los componentes para sus previews y STL de referencia.

## Criterio de salida de POC (para pasar a EVT)

- [ ] Componentes importados y probados en al menos un proyecto real (etapa 6b con control-bici).
- [x] Fichas técnicas como dato en los componentes de electrónica (1.1.0).
- [x] Herramienta de importación y comparación contra el origen (`scripts/lib.py`).

## Candidatos

Un proyecto propone un candidato en su catálogo (`candidatos`) con el motivo; este proyecto lo generaliza, lo valida con sus propias órdenes y lo publica. La lista actual está en el bloque de arriba.
