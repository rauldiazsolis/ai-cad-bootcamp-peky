# Instrucciones de Impresión y QA — Batch #3B Slim (Control Remoto USB-C sin Batería)

> **Descarga directa del STL:** [Descargar batch_03b_control_bici_slim.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/modulos/03-carcasas-ergonomia/batch_03b_control_bici_slim.stl)

- **Versión:** `v1.0` (`2026-12-04`)
- **Archivo:** `batch_03b_control_bici_slim.stl` (`101.4 × 96.4 × 32.0 mm`, 11 piezas: 7 reales + 4 *dummies* de prueba)
- **Impresora:** Creality SPARKX i7
- **Estimación previa:** ≈ 17–22 g PLA (5.7–7.3 m) | ≈ 35–50 min

![Vista previa del plato de impresión — Batch #3B Slim](./preview_batch_03b.png)

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.20 mm` (o `0.16 mm` para mayor suavidad en la pendiente de la tapa y *keycaps*)
- **Paredes / Perímetros:** `3` líneas
- **Relleno (Infill):** `20%` (Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _Todas las piezas apoyan planas en `Z = 0`._
- **Adherencia a cama (Brim / Raft):** Ninguna (solo Skirt estándar). Cama limpia a `60 °C`.
- **Orientación:** Tal como se importa el `.STL` (no rotar).

---

## 2. Guía de Ensamble de Prueba (con *dummies* incluidos)

1. **PCB + USB-C (verde):** Apoyar sobre los rieles bajos (`0.6 mm` sobre el piso) haciendo tope contra el tope frontal y alineado con el calado USB-C trasero.
2. **Bandeja + 3 switches (verde oliva + rojos):** Insertar los 3 *switches* en la bandeja y calzar la bandeja sobre los 4 pernos guía de los pilares.
3. **Tapa + *keycaps* (azul + naranjas):** Pasar los 3 *keycaps* desde abajo (el rebaje de `Ø 3.5 mm` en su base centra el vástago de cada *switch*) y presionar la tapa hasta que hagan *clic* los *snap-fit*.
4. **Montura al manillar (gris oscura):** Deslizar la carcasa sobre el riel cola de milano por el frente (`Y-`).

---

## 3. Registro del Operador (completar al laminar / terminar)

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 35–50 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 17–22 g (5.7–7.3 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (*snap-fit*, *keycaps*, pernos)** | — | `_______________` |

---

## 4. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `____-__-__`
- **Veredicto del Batch:** `[ ] APROBADO (carcasa slim validada)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Funcional y Ergonómica

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Centrado de *keycaps* sobre vástago** | El rebaje aloja el vástago `Ø 3 mm`, desliza libre y vuelve bien | `[ ] OK  [ ] Fallo` | |
| **Cierre *snap-fit* de tapa** | Entra con presión firme, hace *clic* y no se abre al agitar | `[ ] OK  [ ] Fallo` | |
| **Deslizamiento cola de milano** | Entra en la montura sin forzar ni quedar suelta | `[ ] OK  [ ] Fallo` | |
| **Calce de *dummies* (XIAO / SuperMini + USB-C)** | Sin holguras excesivas ni interferencia al cerrar la tapa | `[ ] OK  [ ] Fallo` | |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Ancho exterior carcasa** | `26.40 mm` | `_____ mm` | `_____ mm` |
| **Largo exterior carcasa** | `50.90 mm` | `_____ mm` | `_____ mm` |
| **Altura frente / atrás** | `10.50 / 15.00 mm` | `_____ / _____ mm` | `_____ mm` |

---

## 5. Historial de Versiones (Changelog)

| Versión | Fecha | Cambio |
| :--- | :--- | :--- |
| **`v1.0`** | `2026-12-04` | Lanzamiento inicial variante Slim USB-C (sin LiPo, altura `10.5–15.0 mm`) con *keycaps* centrados en vástago y 4 *dummies* de prueba. |

