# OI-006 · Control remoto Slim USB-C v1.0 (con dummies de ensamble) — Orden de impresión: instrucciones y QA

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-006` · Control remoto Slim USB-C v1.0 (con dummies de ensamble) |
| **Objetivo** | Prototipo Slim 1.0: validar el perfil delgado, el calce del ESP32-C3 y el acceso al USB-C. |
| **Estado** | 🟧 Impreso · requiere ajuste |
| **Notas** | Los dummies de esta cama son los definidos dentro del .scad del producto (antes de 4b), no los componentes de lib/electronica: ESP32-C3 sin bloque de chip y switches con vástago de 1.2 mm. Cumplen la misma función de prueba de ensamble. |

### Cama A · `OI-006-A`

| | |
| :--- | :--- |
| **Estado** | 🟧 Impreso · requiere ajuste |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | ≈ 17–22 g PLA (5.7–7.3 m) · ≈ 35–50 min |
| **Descarga** | [OI-006-A.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/proyectos/control-bici/ordenes/OI-006-control-bici-slim-v1.0/OI-006-A.stl) |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [control-bici-slim](../../productos/control-bici-slim/README.md) / `carcasa` | `1.0.0` |
| 1 | [control-bici-slim](../../productos/control-bici-slim/README.md) / `tapa` | `1.0.0` |
| 1 | [control-bici-slim](../../productos/control-bici-slim/README.md) / `bandeja` | `1.0.0` |
| 3 | [control-bici-slim](../../productos/control-bici-slim/README.md) / `keycap` | `1.0.0` |
| 1 | [control-bici-slim](../../productos/control-bici-slim/README.md) / `montura` | `1.0.0` |
| 1 | componente `esp32-c3` | `1.0.0` |
| 3 | componente `switch-6x6` | `1.0.0` |

**Intentos**

| # | Fecha | Resultado | Real | Validación | Notas |
| ---: | :--- | :--- | :--- | :--- | :--- |
| 1 | 2026-12-09 | ✅ impreso | — | 🟧 ajustar — OK: snap-fit tapa–carcasa, keycaps en la tapa y bandeja con los botones contra la tapa. Falla: los agujeros de la bandeja no entran en los pernos (misma causa que OI-005). Observación: el USB-C del dummy no queda centrado en el calado y queda hundido dentro de la caja. scripts/interferencias.py sobre la 1.0.1 suma choques que el dummy impreso (sin bloque de componentes) no mostró: bandeja ≈ 1 mm dentro de los componentes del ESP32, switch 3 sobre el ESP32, PCB 0.13 mm más ancho que su alojamiento y vástago 0.2 mm dentro del keycap. La Slim 1.0 se descarta; sigue una variante nueva verificada con interferencias.py. | Fecha de registro (el operador no informó la de impresión). Impresión correcta. |

<!-- catalogo:fin -->

![Vista previa de la cama A](./OI-006-A.png)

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

> Al terminar (o si falla), enviar estos datos para registrar el intento de la cama en `catalogo.json`.

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 35–50 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 17–22 g (5.7–7.3 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (*snap-fit*, *keycaps*, pernos)** | — | `_______________` |

---

## 4. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `____-__-__`
- **Veredicto de la cama:** `[ ] APROBADO (carcasa slim validada)` / `[ ] REQUIERE AJUSTE`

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
