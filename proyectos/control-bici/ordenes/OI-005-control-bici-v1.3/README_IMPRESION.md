# OI-005 · Control remoto BLE v1.3 (con dummies de ensamble) — Orden de impresión: instrucciones y QA

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Orden** | `OI-005` · Control remoto BLE v1.3 (con dummies de ensamble) |
| **Objetivo** | Prototipo 1.3: validar snap-fit, recorrido de botones con keycaps centrados, calce de dummies y ergonomía en la bici. |
| **Estado** | 🟧 Impreso · requiere ajuste |
| **Notas** | Los dummies de esta cama son los definidos dentro del .scad del producto (antes de 4b), no los componentes de lib/electronica: ESP32-C3 sin bloque de chip y switches con vástago de 1.2 mm. Cumplen la misma función de prueba de ensamble. |

### Cama A · `OI-005-A`

| | |
| :--- | :--- |
| **Estado** | 🟧 Impreso · requiere ajuste |
| **Impresora / perfil** | Creality SPARKX i7 · `PLA_04` |
| **Estimado** | ≈ 24–30 g PLA (8–10 m) · ≈ 45–65 min |
| **Descarga** | [OI-005-A.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/proyectos/control-bici/ordenes/OI-005-control-bici-v1.3/OI-005-A.stl) |

| Cant. | Elemento | Versión |
| ---: | :--- | :--- |
| 1 | [control-bici](../../productos/control-bici/README.md) / `carcasa` | `1.3.0` |
| 1 | [control-bici](../../productos/control-bici/README.md) / `tapa` | `1.3.0` |
| 1 | [control-bici](../../productos/control-bici/README.md) / `bandeja` | `1.3.0` |
| 3 | [control-bici](../../productos/control-bici/README.md) / `keycap` | `1.3.0` |
| 1 | [control-bici](../../productos/control-bici/README.md) / `montura` | `1.3.0` |
| 1 | componente `esp32-c3` | `1.0.0` |
| 1 | componente `lipo-402030` | `1.0.0` |
| 3 | componente `switch-6x6` | `1.0.0` |

**Intentos**

| # | Fecha | Resultado | Real | Validación | Notas |
| ---: | :--- | :--- | :--- | :--- | :--- |
| 1 | 2026-12-09 | ✅ impreso | — | 🟧 ajustar — OK: snap-fit tapa–carcasa, keycaps en la tapa y bandeja con los botones contra la tapa. Falla: los agujeros de la bandeja no entran en los pernos (pilares verticales en coordenadas de mundo, agujeros en el plano inclinado: quedan corridos). Falla grave: la LiPo se superpone con los rieles del PCB (bajan hasta el piso y ocupan ≈ 2 mm por lado del ancho de la batería). Observación: el USB-C del dummy no queda centrado en el calado y queda hundido dentro de la caja. scripts/interferencias.py sobre la 1.3.1 confirma ambas fallas y suma: vástago de los switches 0.2 mm dentro del keycap (pulsador precargado) y bandeja apoyada 0.05 mm sobre el ESP32. La 1.3 se descarta; sigue una variante nueva verificada con interferencias.py. | Fecha de registro (el operador no informó la de impresión). Impresión correcta. |

<!-- catalogo:fin -->

![Vista previa de la cama A](./OI-005-A.png)

---

## 1. Parámetros para el Slicer (Creality Print / OrcaSlicer)

- **Material:** PLA estándar (boquilla `0.4 mm`)
- **Altura de capa:** `0.20 mm` (o `0.16 mm` si querés mayor suavidad en la pendiente de la tapa y *keycaps*)
- **Paredes / Perímetros:** `3` líneas (la pared de `2.2 mm` se imprime prácticamente sólida)
- **Relleno (Infill):** `20%` (Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _Todas las piezas apoyan planas en `Z = 0`._
- **Adherencia a cama (Brim / Raft):** Ninguna (solo Skirt estándar). Piezas pequeñas (*keycaps* y *switches dummy*) tienen buena base; asegurá cama limpia a `60 °C`.
- **Orientación:** Tal como se importa el `.STL` (no rotar).

---

## 2. Guía de Ensamble de Prueba (con *dummies* incluidos)

1. **Batería LiPo (gris):** Colocar dentro de la carcasa entre los 3 topes del piso.
2. **PCB + USB-C (verde):** Apoyar sobre los rieles laterales haciendo tope contra los topes frontales y alineado con el calado USB-C trasero.
3. **Bandeja + 3 switches (verde oliva + rojos):** Insertar los 3 *switches* en los bolsillos de la bandeja (podés agregar una gomita/EVA debajo del *keycap* o del *switch* para probar el tacto) y calzar la bandeja sobre los 4 pernos guía de los pilares.
4. **Tapa + *keycaps* (azul + naranjas):** Pasar los 3 *keycaps* desde abajo por los orificios de la tapa y presionar la tapa hasta que hagan *clic* los *snap-fit* laterales.
5. **Montura al manillar (gris oscura):** Deslizar la carcasa sobre el riel cola de milano por el frente (`Y-`).

---

## 3. Registro del Operador (completar al laminar / terminar)

> Al terminar (o si falla), enviar estos datos para registrar el intento de la cama en `catalogo.json`.

| Dato | Estimado | Real (Slicer / Máquina) |
| :--- | :--- | :--- |
| **Tiempo de impresión** | ≈ 45–65 min | `___ h ___ min` |
| **Consumo de filamento** | ≈ 24–30 g (8–10 m) | `___ g` (`___ m`) |
| **Material / Marca / Temp.** | PLA 200–210 °C / cama 60 °C | `_______________` |
| **Incidencias (*snap-fit*, puentes, pernos)** | — | `_______________` |

---

## 4. Planilla de Control de Calidad (QA) — Al recibir las piezas

- **Fecha de recepción:** `____-__-__`
- **Veredicto de la cama:** `[ ] APROBADO (carcasa validada)` / `[ ] REQUIERE AJUSTE`

### A. Inspección Funcional y Ergonómica

| Prueba | Criterio de Evaluación | Resultado | Notas |
| :--- | :--- | :--- | :--- |
| **Cierre *snap-fit* de tapa** | Entra con presión firme, hace *clic* y no se abre al agitar | `[ ] OK  [ ] Fallo` | |
| **Deslizamiento cola de milano** | Entra en la montura sin forzar ni quedar suelta | `[ ] OK  [ ] Fallo` | |
| **Bandeja + *keycaps* + tacto** | Encastran los 4 pernos, los *keycaps* deslizan libremente sin trabarse | `[ ] OK  [ ] Fallo` | |
| **Calce de *dummies* (LiPo / ESP32-C3 / USB-C)** | Sin holguras excesivas ni interferencia al cerrar la tapa | `[ ] OK  [ ] Fallo` | |
| **Ergonomía en manillar** | Cómodo para accionar los 3 botones con el pulgar | `[ ] OK  [ ] Fallo` | |

### B. Medición Dimensional (Calibre / Pie de Rey)

| Geometría | Nominal CAD | Medido Real | Desviación (Real - CAD) |
| :--- | :--- | :--- | :--- |
| **Ancho exterior carcasa** | `28.40 mm` | `_____ mm` | `_____ mm` |
| **Largo exterior carcasa** | `50.40 mm` | `_____ mm` | `_____ mm` |
| **Diámetro orificio *keycap*** | `7.20 mm` | `_____ mm` | `_____ mm` |
| **Diámetro vástago *keycap*** | `6.70 mm` | `_____ mm` | `_____ mm` |
