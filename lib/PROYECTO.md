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
| `esp32-c3` | `1.0.0` | publicada | [esp32_c3.scad](electronica/esp32_c3.scad) |
| `lipo-402030` | `1.0.0` | publicada | [lipo_402030.scad](electronica/lipo_402030.scad) |
| `switch-6x6` | `1.0.0` | publicada | [switch_6x6.scad](electronica/switch_6x6.scad) |
| `fijaciones` | `1.0.0` | publicada | [fijaciones.scad](fijaciones/fijaciones.scad) |
| `carcasa-inclinada` | `1.0.0` | publicada | [carcasa_inclinada.scad](carcasas/carcasa_inclinada.scad) |
| `montura-manillar` | `1.0.0` | publicada | [montura_manillar.scad](fijaciones/montura_manillar.scad) |

<!-- catalogo:fin -->

## Qué es

Plantillas versionadas que los proyectos **importan** (copian con su origen) y adaptan libremente. Ningún proyecto usa `lib/` en vivo (METODO.md §4). Este proyecto tiene sus propias fases: un componente madura cuando se prueba en proyectos reales.

## Perfiles

`lib/perfiles.scad` es una copia congelada de `taller/perfiles.scad@1.0.0`, usada por los componentes para sus previews y STL de referencia.

## Criterio de salida de POC (para pasar a EVT)

- [ ] Componentes importados y probados en al menos un proyecto real (etapa 6b con control-bici).
- [ ] Fichas técnicas como dato en los componentes de electrónica (etapa 6c).
- [ ] Herramienta de importación y comparación contra el origen (etapa 6d).

## Candidatos

_Ninguno todavía._ Un proyecto propone un candidato en su catálogo con el motivo; este proyecto lo generaliza, lo valida y lo publica.
