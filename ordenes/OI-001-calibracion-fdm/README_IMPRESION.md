# OI-001 · Calibración FDM PLA — Orden de impresión: instrucciones y QA

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-001` · Calibración FDM PLA |
| **Objetivo** | Calibrar holguras, precisión dimensional, voladizos y puentes de PLA en la SPARKX i7. |
| **Estado** | ✅ Validado |

### Cama A · `OI-001-A`

| | |
| :--- | :--- |
| **Estado** | ✅ Validado |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | ≈ 18–23 g PLA (6–7.7 m) · ≈ 35–55 min |
| **Descarga** | [OI-001-A.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/ordenes/OI-001-calibracion-fdm/OI-001-A.stl) |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [calibracion-fdm](../../productos/calibracion-fdm/README.md) / `placa` | `1.0.0` |

**Intentos**

| # | Fecha | Resultado | Real | Validación | Notas |
| ---: | :--- | :--- | :--- | :--- | :--- |
| 1 | 2026-12-02 | ✅ impreso | 21.03 g · 63 min | ✅ OK — Medidas volcadas a CALIBRACION.md (perfil PLA_04). | PLA 3n3. Puente de 20 mm con pandeo muy leve. |

<!-- catalogo:fin -->

![Vista previa de la cama A](./OI-001-A.png)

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

> Al terminar (o si falla), enviar estos datos para registrar el intento de la cama en `catalogo.json`.

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 35–55 min | `1 h 03 min` |
| **Consumo de filamento** | ≈ 18–23 g (6–7.7 m) | `21.03 g` |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `PLA marca 3n3` |
| **Incidencias (IA, despegue, hilos)** | — | `Ninguna (puente con pandeo muy leve)` |

---

## 3. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `2026-12-02`
- **Veredicto de la cama:** `[x] APROBADO (pasa a CALIBRACION.md)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Visual y Funcional

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Adherencia primera capa** | Sin *warping* ni *elephant's foot* severo | `[x] OK  [ ] Fallo` | |
| **Legibilidad de etiquetas** | Números `10..40`, `X>` y ángulos legibles | `[x] OK  [ ] Fallo` | |
| **Puente horizontal (20 mm)** | Hilos inferiores aceptables sin colapso | `[x] OK  [ ] Fallo` | Pandeo muy leve |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Bloque `X>` — Eje X** | `20.00 mm` | `20.01 mm` | `+0.01 mm` |
| **Bloque `X>` — Eje Y** | `20.00 mm` | `20.02 mm` | `+0.02 mm` |
| **Bloque `X>` — Eje Z** | `10.00 mm` | `10.06 mm` | `+0.06 mm` |
| **Perno de prueba (Ø)** | `8.00 mm` | `—` | `—` |

### C. Prueba de Encastres (Perno Ø 8.00 mm vs. Peine)

| Agujero | Holgura CAD | Encastre |
| :--- | :--- | :--- |
| **`10`** | `+0.10 mm` | `[x] No entra` |
| **`15`** | `+0.15 mm` | `[x] No entra` |
| **`20`** | `+0.20 mm` | `[x] A presión` |
| **`25`** | `+0.25 mm` | `[x] Deslizante (entra bien)` |
| **`30`** | `+0.30 mm` | `[x] Deslizante suave` |
| **`40`** | `+0.40 mm` | `[x] Suelto` |

### D. Límite de Voladizos (Sin Soportes)

| Ángulo | Calidad cara inferior |
| :--- | :--- |
| **`30°`** | `[x] Limpio` |
| **`45°`** | `[x] Limpio` |
| **`55°`** | `[x] Limpio` |
| **`65°`** | `[x] Fallo` |
