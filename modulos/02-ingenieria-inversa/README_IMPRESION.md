# Instrucciones de Impresión y QA — Batch #2 (Tapa de Salero)

> **Descarga directa del STL:** [Descargar batch_02_tapa_salero.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/modulos/02-ingenieria-inversa/batch_02_tapa_salero.stl)

- **Archivo:** `batch_02_tapa_salero.stl` (`108.0 × 50.0 × 22.0 mm`)
- **Impresora:** Creality SPARKX i7
- **Estimación previa:** ≈ 13–17 g PLA (4.3–5.7 m) | ≈ 25–40 min

![Vista previa de la placa — Batch #2](./preview_batch_02.png)

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.16 mm` (recomendado para suavizar la cúpula superior; `0.20 mm` también funciona)
- **Paredes / Perímetros:** `3` líneas (da rigidez al ala y al encastre)
- **Relleno (Infill):** `20%` (Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _El techo interior tiene un chaflán cónico para cerrar al aire sin soportes._
- **Adherencia a cama (Brim / Raft):** Ninguna (solo Skirt estándar). Piezas apoyadas en `Z = 0`.
- **Orientación:** Tal como se importa el `.STL` (boca abajo, no rotar).

---

## 2. Registro del Operador (completar al laminar / terminar)

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 25–40 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 13–17 g (4.3–5.7 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (cierre techo, bordes)** | — | `_______________` |

---

## 3. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `____-__-__`
- **Veredicto del Batch:** `[ ] APROBADO (pieza final lista)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Visual y Funcional

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Cúpula superior** | Redondeo suave sin huecos ni escalones excesivos | `[ ] OK  [ ] Fallo` | |
| **Ala perimetral y cordón** | Borde redondo uniforme, sin despegues en `Z = 0` | `[ ] OK  [ ] Fallo` | |
| **Techo interior (sin soportes)** | Cierre limpio del cono interno y letra `A` / `B` legible | `[ ] OK  [ ] Fallo` | |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Diámetro ext. base cuerpo** | `37.20 mm` | `_____ mm` | `_____ mm` |
| **Altura total** | `22.00 mm` | `_____ mm` | `_____ mm` |
| **Diámetro int. Variante `A` (Firme)** | `31.22 mm` | `_____ mm` | `_____ mm` |
| **Diámetro int. Variante `B` (Suave)** | `31.50 mm` | `_____ mm` | `_____ mm` |

### C. Prueba de Montaje Real en el Salero (Cuello `30.79 mm` + 5 relieves)

| Variante | Calce sobre el cuello | Retención al dar vuelta | Elegida |
| :--- | :--- | :--- | :--- |
| **Variante `A` (`Ø 31.22 mm`)** | `[ ] No entra  [ ] Muy duro  [ ] Firme ideal  [ ] Flojo` | `[ ] Se sostiene  [ ] Se cae` | `[ ]` |
| **Variante `B` (`Ø 31.50 mm`)** | `[ ] No entra  [ ] Muy duro  [ ] Firme ideal  [ ] Flojo` | `[ ] Se sostiene  [ ] Se cae` | `[ ]` |

