# Instrucciones de Impresión y QA — Batch #1 (Calibración FDM)

> **Descarga directa del STL:** [Descargar batch_01_calibracion.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/modulos/01-calibracion-fdm/batch_01_calibracion.stl)

- **Archivo:** `batch_01_calibracion.stl`
- **Impresora:** Creality SPARKX i7
- **Estimación previa:** ≈ 18–23 g PLA (6–7.7 m) | ≈ 35–55 min

![Vista previa de la placa — Batch #1](./preview_batch_01.png)

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.20 mm` (calidad estándar)
- **Paredes / Perímetros:** `3` líneas
- **Relleno (Infill):** `20%` (patrón Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _Crítico: la torre de ángulos y el puente deben imprimirse al aire para medir el límite real de la impresora._
- **Detección por IA (Cámara SPARKX i7):** Desactivar temporalmente la **pausa automática por IA** (o dejar solo aviso). Los voladizos de `55°` y `65°` pueden soltar algún hilo leve por debajo de forma intencional; no queremos que la máquina aborte sola antes de terminar.
- **Adherencia a cama (Brim / Raft):** **Ninguna** (usar solo Skirt estándar). Todas las piezas ya están apoyadas en `Z = 0` y tienen chaflán anti *elephant's foot*.
- **Orientación:** Tal como se importa el `.STL` (no rotar).

---

## 2. Registro del Operador (completar al laminar / terminar)

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 35–55 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 18–23 g (6–7.7 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (IA, despegue, hilos)** | — | `_______________` |

---

## 3. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `____-__-__`
- **Veredicto del Batch:** `[ ] APROBADO (pasa a CALIBRACION.md)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Visual y Funcional

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Adherencia primera capa** | Sin *warping* ni *elephant's foot* severo | `[ ] OK  [ ] Fallo` | |
| **Legibilidad de etiquetas** | Números `10..40`, `X>` y ángulos legibles | `[ ] OK  [ ] Fallo` | |
| **Puente horizontal (20 mm)** | Hilos inferiores aceptables sin colapso | `[ ] OK  [ ] Fallo` | |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Bloque `X>` — Eje X** | `20.00 mm` | `_____ mm` | `_____ mm` |
| **Bloque `X>` — Eje Y** | `20.00 mm` | `_____ mm` | `_____ mm` |
| **Bloque `X>` — Eje Z** | `10.00 mm` | `_____ mm` | `_____ mm` |
| **Perno de prueba (Ø)** | `8.00 mm` | `_____ mm` | `_____ mm` |

### C. Prueba de Encastres (Perno Ø 8.00 mm vs. Peine)

| Agujero | Holgura CAD | Encastre |
| :--- | :--- | :--- |
| **`10`** | `+0.10 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |
| **`15`** | `+0.15 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |
| **`20`** | `+0.20 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |
| **`25`** | `+0.25 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |
| **`30`** | `+0.30 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |
| **`40`** | `+0.40 mm` | `[ ] No entra  [ ] A presión  [ ] Deslizante  [ ] Suelto` |

### D. Límite de Voladizos (Sin Soportes)

| Ángulo | Calidad cara inferior |
| :--- | :--- |
| **`30°`** | `[ ] Limpio  [ ] Leve caída  [ ] Fallo` |
| **`45°`** | `[ ] Limpio  [ ] Leve caída  [ ] Fallo` |
| **`55°`** | `[ ] Limpio  [ ] Leve caída  [ ] Fallo` |
| **`65°`** | `[ ] Limpio  [ ] Leve caída  [ ] Fallo` |
