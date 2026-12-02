# Instrucciones de Impresión y QA — Batch #2 (Tapa de Salero)

> **Descarga directa del STL:** [Descargar batch_02_tapa_salero.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/modulos/02-ingenieria-inversa/batch_02_tapa_salero.stl)

- **Archivo:** `batch_02_tapa_salero.stl` (`50.1 × 50.1 × 20.0 mm`)
- **Impresora:** Creality SPARKX i7
- **Estimación previa:** ≈ 5.5–6.5 g PLA (1.8–2.2 m) | ≈ 15–25 min

![Vista previa de la pieza — Batch #2](./preview_batch_02.png)

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.16 mm` (recomendado para suavizar la cúpula y el relieve `"pokitín"`)
- **Paredes / Perímetros:** `3` líneas (genera paredes sólidas en el tubo y la carcasa de `1.0 mm`)
- **Relleno (Infill):** `20%` (Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _La cúpula cierra en arco continuo sin puentes planos._
- **Adherencia a cama (Brim / Raft):** Ninguna (solo Skirt estándar). Pieza apoyada en `Z = 0`.
- **Orientación:** Tal como se importa el `.STL` (boca abajo, no rotar).

---

## 2. Registro del Operador (completar al laminar / terminar)

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 15–25 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 5.5–6.5 g (1.8–2.2 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (cúpula, marca, bordes)** | — | `_______________` |

---

## 3. Planilla de Control de Calidad (QA) — Al recibir la pieza

- **Fecha de recepción:** `____-__-__`
- **Veredicto del Batch:** `[ ] APROBADO (pieza final lista)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Visual y Funcional

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Cúpula y relieve `"pokitín"`** | Transición suave sin escalones, letras legibles sin hilos | `[ ] OK  [ ] Fallo` | |
| **Ala perimetral y cordón** | Borde redondo uniforme en `Z = 0`, sin *warping* | `[ ] OK  [ ] Fallo` | |
| **Interior (cámara y tubo)** | Tubo limpio sin rebaba en la entrada | `[ ] OK  [ ] Fallo` | |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Diámetro ext. base cuerpo** | `37.32 mm` | `_____ mm` | `_____ mm` |
| **Altura total** | `20.00 mm` | `_____ mm` | `_____ mm` |
| **Diámetro int. tubo tapón** | `31.32 mm` | `_____ mm` | `_____ mm` |

### C. Prueba de Montaje Real en el Salero (`Ø 30.79 mm` + 5 relieves)

| Prueba | Resultado |
| :--- | :--- |
| **Calce sobre el cuello** | `[ ] No entra  [ ] Muy duro  [ ] Firme ideal  [ ] Flojo` |
| **Retención al invertir / agitar** | `[ ] Se sostiene firme  [ ] Se sale` |
