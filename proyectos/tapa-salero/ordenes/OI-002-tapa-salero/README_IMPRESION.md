# OI-002 · Tapa de salero "pokitín" — Orden de impresión: instrucciones y QA

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-002` · Tapa de salero "pokitín" |
| **Objetivo** | Primera réplica de la tapa: probar el encastre en el salero real. |
| **Estado** | 🟧 Impreso · requiere ajuste |

### Cama A · `OI-002-A`

| | |
| :--- | :--- |
| **Estado** | 🟧 Impreso · requiere ajuste |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | ≈ 5.5–6.5 g PLA (1.8–2.2 m) · ≈ 15–25 min |
| **Descarga** | [OI-002-A.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/proyectos/tapa-salero/ordenes/OI-002-tapa-salero/OI-002-A.stl) |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [tapa-salero](../../productos/tapa-salero/README.md) / `tapa` | `1.0.0` |

**Intentos**

| # | Fecha | Resultado | Real | Validación | Notas |
| ---: | :--- | :--- | :--- | :--- | :--- |
| 1 | 2026-12-03 | ✅ impreso | — | 🟧 ajustar — No entran en el salero. Se mide el cuello real (Ø 30.8–31.0 × 12.65) y se reconstruye la tapa como 1.1.0 (OI-007). | Impresión correcta según el operador. Se recibieron 2 tapas de camas distintas (rojo y azul, Ø 48.40, alturas 21 y 22 mm): no coinciden con OI-002-A.stl (50.12 × 20.00), así que el operador imprimió otro STL y les agregó soporte porque el interior de la cúpula salió con hilos. |

<!-- catalogo:fin -->

![Vista previa de la cama A](./OI-002-A.png)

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

> Al terminar (o si falla), enviar estos datos para registrar el intento de la cama en `catalogo.json`.

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 15–25 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 5.5–6.5 g (1.8–2.2 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (cúpula, marca, bordes)** | — | `_______________` |

---

## 3. Planilla de Control de Calidad (QA) — Al recibir la pieza

- **Fecha de recepción:** `____-__-__`
- **Veredicto de la cama:** `[ ] APROBADO (pieza final lista)` / `[ ] REQUIERE AJUSTE`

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
