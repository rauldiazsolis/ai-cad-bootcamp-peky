# OI-007 · Tapa de salero "pokitín" v1.1 — Orden de impresión: instrucciones y QA

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-007` · Tapa de salero "pokitín" v1.1 |
| **Objetivo** | Probar el encastre de la tapa 1.1.1 (reconstruida desde las medidas del cuello, con la versión grabada bajo el ala) en el salero real. |
| **Estado** | ⏳ Pendiente de impresión |

### Cama A · `OI-007-A`

| | |
| :--- | :--- |
| **Estado** | ⏳ Pendiente de impresión |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | ≈ 5.5–6.5 g PLA (1.8–2.2 m) · ≈ 20–30 min |
| **Descarga** | [OI-007-A.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/proyectos/tapa-salero/ordenes/OI-007-tapa-salero-v1.1/OI-007-A.stl) |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [tapa-salero](../../productos/tapa-salero/README.md) / `tapa` | `1.1.1` |

**Intentos**

_Sin intentos registrados._

<!-- catalogo:fin -->

![Vista previa de la cama A](./OI-007-A.png)

> **Imprimir solo este STL** (`OI-007-A.stl` o `OI-007-A.3mf`), 1 tapa. No usar STL de órdenes anteriores.
> La tapa lleva grabado **`v1.1.1`** bajo el ala (cara apoyada en la cama): no tapar esa cara con brim ni raft.

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.16 mm`
- **Paredes / Perímetros:** `3` líneas
- **Relleno (Infill):** `20%` (Gyroid o Grid)
- **Orientación:** tal como se importa (boca abajo, no rotar). Pieza apoyada en `Z = 0`.
- **Adherencia:** ninguna (solo Skirt).
- **Soportes: en árbol (*tree*), solo desde la cama, únicamente bajo el techo interior de la cúpula.**
  - Umbral de voladizo: `45°` · distancia Z superior: `0.2 mm` · que **no toquen la pared interior del tubo**.
  - Motivo: en la impresión anterior el techo interior salió con hilos. El tubo (Ø `31.18`, de `0` a `12.73 mm`) es la superficie de encastre: tiene que quedar limpio.

---

## 2. Registro del Operador (completar al terminar o si falla)

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 20–30 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 5.5–6.5 g (1.8–2.2 m) | `___ g` (`___ m`) |
| **Material / Color / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Soportes usados** | Árbol, solo cúpula interior | `_______________` |
| **Incidencias (techo interior, ala, marca)** | — | `_______________` |

---

## 3. Control de Calidad (QA) — Al recibir la pieza

### A. Medición con calibre

| Geometría | Nominal CAD | Medido Real | Desviación (Real − CAD) |
| :--- | :--- | :--- | :--- |
| **Diámetro interior del tubo** | `31.18 mm` | `_____ mm` | `_____ mm` |
| **Altura interior del tubo** (desde la boca) | `12.73 mm` | `_____ mm` | `_____ mm` |
| **Altura total** (base del ala → cima) | `20.00 mm` | `_____ mm` | `_____ mm` |
| **Vuelo del ala** (unión cono/ala → borde del cordón) | `5.30 mm` | `_____ mm` | `_____ mm` |
| **Diámetro total** | `47.25 mm` | `_____ mm` | `_____ mm` |

### B. Montaje en el salero (cuello `Ø 30.8–31.0 × 12.65 mm`)

| Prueba | Resultado |
| :--- | :--- |
| **Versión grabada bajo el ala** | `[ ] Se lee v1.1.1  [ ] Otra: ______  [ ] Ilegible` |
| **Calce sobre el cuello** | `[ ] No entra  [ ] Muy duro  [ ] Firme ideal  [ ] Flojo` |
| **Apoyo completo** (el ala toca el hombro del salero) | `[ ] Sí  [ ] Queda alta` |
| **Retención al invertir / agitar** | `[ ] Se sostiene firme  [ ] Se sale` |
