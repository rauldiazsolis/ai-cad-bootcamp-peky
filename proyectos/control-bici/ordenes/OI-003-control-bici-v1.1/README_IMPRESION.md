# OI-003 · Control remoto BLE (previo al versionado) — Orden de impresión: instrucciones y QA

> Orden histórica: el slicer rechazó la cama antes de que existiera el versionado. Se conserva como registro del intento; el STL no se conserva (versión descartada).

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-003` · Control remoto BLE (previo al versionado) |
| **Objetivo** | Primer prototipo físico del control: calce de electrónica, snap-fit y ergonomía. |
| **Estado** | ❌ Último intento fallido |
| **Notas** | STL no conservado (versión descartada); recuperable desde git en el commit 97a36a4. |

### Cama A · `OI-003-A`

| | |
| :--- | :--- |
| **Estado** | ❌ Último intento fallido |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | — |
| **Descarga** | — |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [control-bici](../../productos/control-bici/README.md) (producto completo) | `1.1.0` |

**Intentos**

| # | Fecha | Resultado | Real | Validación | Notas |
| ---: | :--- | :--- | :--- | :--- | :--- |
| 1 | 2026-12-03 | ❌ rechazo del slicer | — | — | Fecha aproximada (el fix es del 2026-12-03). El slicer o la impresora no procesó la placa: shells sueltos en Z = 3.20 mm. A partir de acá se adoptó el versionado. |

<!-- catalogo:fin -->

---

## Qué pasó

- El slicer (o la impresora) no procesó la placa: reportó *shells* sueltos en `Z = 3.20 mm`.
- Causa: uniones apoyadas sin penetración (pilares sobre el piso, labio sobre la tapa). Es la regla 2 de `CLAUDE.md` (`$profile_eps`), que se escribió a partir de este fallo.
- Corrección: versión `1.2.0` del producto (ver la ficha de [`control-bici`](../../productos/control-bici/README.md)).
- Lección de método: a partir de acá se adoptó el versionado y se agregó la verificación automática de mallas (`scripts/check_stl.py`).
