# Método de Trabajo — Diseño CAD Programático + Fabricación FDM

> Documento normativo. Define **cómo** se diseña, versiona, fabrica y valida todo lo que vive en este repositorio.
> El aprendizaje (`SYLLABUS.md`) acompaña al método: los temas se estudian cuando un trabajo real los necesita.

---

## 1. Principios

1. **SPOT — Single Point of Truth.** Cada dato tiene **un único dueño**. Todo otro lugar donde aparezca es **derivado** (generado por script) o **verificado** (un script falla si difiere). Nunca se copia un dato a mano en dos lugares.
2. **Trazabilidad física.** Toda pieza impresa debe poder rastrearse hasta el código exacto que la generó: `intento → cama → orden → pieza@versión → tag git`.
3. **Inmutabilidad de lo publicado.** Una versión publicada o una cama enviada a imprimir no se modifican: se reemplazan por una versión u orden nueva.
4. **Reproducibilidad.** Cualquier versión conservada puede re-imprimirse; cualquier versión etiquetada puede re-exportarse desde git.
5. **Nada se descarta sin motivo.** Una versión se abandona por una razón escrita (error, revisión, medida real). Un intento fallido se registra aunque no cambie el diseño.

---

## 2. Vocabulario

| Entidad | Definición | Versionado | Ejemplo |
| :--- | :--- | :--- | :--- |
| **Componente** | Módulo reutilizable de `lib/` (dummy de electrónica, fijación, perfil). Puede tener STL de referencia; no necesariamente se imprime. | SemVer | `esp32-c3`, `poste-inserto-m2` |
| **Pieza** | Objeto imprimible individual que forma parte de un producto. | SemVer | `carcasa`, `tapa`, `keycap`, `montura` |
| **Producto** | Conjunto ensamblable de piezas. Declara qué versión de cada pieza (y componente) lo compone, como un `package.json`. | SemVer | `control-bici-slim` = `carcasa@1.0` + `tapa@1.0` + 3× `keycap@1.0` … |
| **Orden de impresión** | Pedido de fabricación: **qué** se quiere imprimir y **por qué** (objetivo: validar, producir). Tiene una o más camas. | ID secuencial (`OI-001`) | `OI-007`: control Slim completo, estructura en PETG + keycaps en TPU |
| **Cama** | **Una cama de impresión** dentro de una orden: un STL, un material/perfil, una impresora, enviada de una sola vez. Manifiesto inmutable `pieza@versión × cantidad`. | Letra dentro de la orden (`OI-007-A`) | `OI-007-B`: 3× `keycap@1.1` en TPU |
| **Intento** | Cada envío de una cama a imprimir, con fecha, resultado y motivo. | Número dentro de la cama (`OI-007-A#2`) | `OI-003-A#1 · ❌ slicer rechazó (shells sueltos)` |
| **Validación** | Prueba funcional de lo impreso (encastre, ergonomía, medidas con calibre). Se registra sobre el intento. | — | `OI-002-A#1 · ⏳ pendiente prueba en salero` |

**Reglas de relación:**
- Una cama puede mezclar piezas de distintos productos **si comparten material y parámetros de slicer**. Si no, van en camas distintas (de la misma orden o de otra).
- El contenido de una orden es la suma de sus camas (derivado, no se guarda dos veces).
- Un producto **no** es una orden: el producto define *qué se arma*; la orden define *qué se fabrica, para qué y en qué camas*.
- **Estados derivados:** el estado de una cama sale de su último intento (`pendiente`, `fallido`, `impreso`, `ajustar`, `validado`); el de la orden, de sus camas (`en-curso` si difieren).

---

## 3. Versionado (SemVer físico)

### 3.1 Qué significa cada número

| Cambio | Cuándo | Ejemplo |
| :--- | :--- | :--- |
| **MAJOR** `2.0.0` | Rompe compatibilidad: una pieza o hardware que encajaba deja de encajar. | Cambia el *snap-fit* de la carcasa; la tapa `1.x` ya no calza. |
| **MINOR** `1.3.0` | Cambia geometría manteniendo compatibilidad. | Rebaje en *keycaps*, refuerzos, estética. |
| **PATCH** `1.0.1` | **Ninguna medida funcional cambia.** | Fix de malla, refactor, comentarios, parámetros por defecto del Customizer sin efecto geométrico. |

- **Producto:** sube MAJOR si alguna pieza sube MAJOR o cambia la interfaz con el usuario/hardware; MINOR si alguna sube MINOR; PATCH si solo hay PATCH.
- **Pre-1.0 (`0.x`):** diseño sin publicar. Lo previo a adoptar este método se registra como `0.x` sin STL.
- **Cuándo NO se versiona:** un intento fallido por causa externa (filamento, cama, corte de luz) no cambia la versión; se registra como intento. Solo cambia si la causa obliga a modificar el diseño.

### 3.2 Dónde vive la versión (SPOT)

- **Dueño:** el `.scad`, en `/* [Hidden] */`:
  ```openscad
  /* [Hidden] */
  version_carcasa = "1.3.0";
  ```
- **Nombre de archivo STL:** `MAJOR.MINOR` → `carcasa_v1.3.stl`. Un PATCH sobrescribe el STL con el mismo nombre (por definición no cambia nada funcional).
- **La cama guarda el STL exacto que se envió a imprimir** (`ordenes/OI-XXX-<slug>/OI-XXX-A.stl`). Es el registro inmutable: aunque un PATCH reemplace el STL de la pieza, la cama conserva lo que realmente se imprimió.
- **Tag git al publicar:** `<id>/v<MAJOR.MINOR.PATCH>` → `control-bici-slim/v1.0.0`, `tapa-salero/v1.0.1`.

### 3.3 Conservación de STL

- Se conservan en el árbol los STL **referenciados** por un producto o una cama del catálogo (incluidas versiones obsoletas que el operador todavía puede imprimir). Toda cama con intentos o enviada al operador conserva su STL.
- El resto se elimina del árbol y queda recuperable por su **tag git**.

### 3.4 Estados de una versión

```
borrador ──► publicada ──► en-prueba ──► validada
                │              │
                └──────────────┴──► descartada (motivo)   ·   obsoleta (reemplazada, conservada)
```

| Estado | Significado |
| :--- | :--- |
| `borrador` | Fase 1: solo `.scad`, sin STL ni web. |
| `publicada` | STL exportado y verificado (`check_stl`), tag creado. |
| `en-prueba` | Al menos un intento impreso; validación pendiente. |
| `validada` | Validación funcional OK. |
| `descartada` | Abandonada por un motivo registrado. |
| `obsoleta` | Reemplazada por una versión nueva, pero se conserva (posible re-impresión). |

### 3.5 Resultados de un intento

| Resultado | Significado |
| :--- | :--- |
| `rechazo-slicer` | El slicer no procesó el STL. |
| `fallo-arranque` | No llegó a imprimir (adhesión, primera capa, máquina). |
| `fallo-parcial` | Quedó a medias (despegue, atasco, corte). Registrar altura/capa aproximada. |
| `impreso` | Terminó; pasa a validación. |

---

## 4. Fuentes de verdad (mapa SPOT)

| Dato | Dueño | Derivado / verificado en |
| :--- | :--- | :--- |
| Geometría y versión de una pieza/componente | `.scad` | STL (export), `catalogo.json` (verificado) |
| Composición de productos, órdenes, camas, intentos, validaciones, estados | `catalogo.json` | Web, bloques derivados de los `README` de órdenes y productos (`catalogo.py docs`) |
| Valores de tolerancia en uso | `lib/perfiles.scad` | — |
| Evidencia de calibración (medidas, fecha, decisión) | `CALIBRACION.md` | Cita el valor de `lib/perfiles.scad` |
| Perfil del estudiante y hardware | `PERFIL.md` | — |
| Progreso de aprendizaje | `SYLLABUS.md` | — (no repite estado de órdenes: enlaza al catálogo) |
| Reglas de trabajo | `METODO.md` | `CLAUDE.md` solo agrega reglas de agente y enlaza |

---

## 5. Estructura del repositorio

```
.
├── METODO.md                 # Este documento (normativo)
├── CLAUDE.md                 # Reglas del agente / mentor
├── PERFIL.md · SYLLABUS.md · CALIBRACION.md · CHEATSHEET.md
├── catalogo.json             # SPOT de productos, órdenes, camas, intentos
├── index.html                # Catálogo web: productos, órdenes, componentes y docs (lee catalogo.json)
├── lib/                      # Componentes (SDK)
│   ├── perfiles.scad
│   ├── control_bici_core.scad  # Core v2 compartido por 2 productos (borrador)
│   └── <categoria>/          # carcasas/, electronica/, fijaciones/
│       ├── _catalogo.scad    # Vista de todos los componentes de la categoría
│       ├── <componente>.scad
│       └── stl/<componente>_vX.Y.stl
├── productos/
│   └── <producto>/
│       ├── README.md         # Ficha: propósito, decisiones, medidas, historia
│       ├── preview.png       # Vista de ensamble (export.py --solo-preview)
│       ├── <producto>.scad   # Fuente (una o varias piezas)
│       └── stl/<pieza>_vX.Y.stl
├── ordenes/
│   └── OI-XXX-<slug>/
│       ├── README_IMPRESION.md   # Objetivo, instrucciones al operador por cama + registro de intentos
│       ├── OI-XXX-A.stl          # Cama A (STL exacto enviado)
│       ├── OI-XXX-A.3mf          # Cama A como proyecto de slicer (objetos con nombre)
│       └── OI-XXX-A.png          # Preview de la cama A
├── ejercicios/               # Prácticas de aprendizaje que no son producto (test_entorno)
└── scripts/                  # Export, verificación de STL y del catálogo
```

**Convenciones de nombres:** IDs en `kebab-case` (`control-bici-slim`); archivos `.scad` en `snake_case` permitido por OpenSCAD; órdenes `OI-XXX` con 3 dígitos y camas con letra (`OI-XXX-A`).

---

## 6. Ciclo de vida

| Fase | Entrada | Trabajo | Salida (Definition of Done) |
| :--- | :--- | :--- | :--- |
| **1. Diseño** | Necesidad / medida real | Iterar solo en `.scad` | El estudiante aprueba el modelo en OpenSCAD. Estado `borrador`. |
| **2. Publicación** | `.scad` aprobado | Subir versión, exportar STL, `check_stl`, actualizar `catalogo.json`, tag | STL binario estanco, sin *shells* sueltos, todas las componentes en `Zmin = 0`. Estado `publicada`. |
| **3. Orden** | Piezas publicadas + objetivo | Definir objetivo y repartir piezas en camas por material en `catalogo.json`; `python scripts/orden.py generar OI-XXX` acomoda cada cama y escribe STL + 3MF + preview; `README_IMPRESION.md` | Orden `OI-XXX` con sus camas generadas y registradas. |
| **4. Intento** | Cama enviada | Operador imprime y completa el registro | Intento registrado en la cama con resultado y motivo. |
| **5. Validación** | Intento `impreso` | Medir, probar encastre/ergonomía | `validada`, o nueva versión con motivo. Medidas a `CALIBRACION.md` si aplica. |

---

## 7. Herramientas y verificación automática

| Herramienta | Verifica |
| :--- | :--- |
| `scripts/export.py` (atajo `export.ps1`) | Exporta Binary STL multiplataforma (Manifold si está disponible) y corre `check_stl`. |
| `scripts/check_stl.py check` | STL binario, malla estanca (cada arista en exactamente 2 caras), toda componente conexa en `Zmin = 0.00 ± 0.01 mm`. Caras degeneradas: aviso. |
| `scripts/check_stl.py compare` | Regresión: igual cantidad de componentes, bounding box `± 0.05 mm`, volumen total y por componente `± 0.5 %`, y secciones horizontales cada `0.5 mm` (área `± 0.5 %`, contorno XY `± 0.05 mm`, tolerancia vertical `± 0.01 mm`). `--tol-xy` acepta explícitamente una diferencia conocida, que se registra en las notas de la versión. |
| `scripts/catalogo.py validar` | Unicidad de IDs, archivos existentes, SemVer y orden, composiciones y contenidos de cama válidos, numeración de intentos, versión del `.scad` = catálogo, estado de versiones coherente con los intentos. |
| `scripts/orden.py plan / generar` | Acomoda cada cama de una orden en la cama útil de la impresora (`cama_mm` − `margen_cama_mm`, separación por cama, por omisión 4 mm), centrada en (0, 0), y escribe `OI-XXX-A.stl` (registro), `OI-XXX-A.3mf` (un objeto con nombre por pieza, abre en cualquier slicer) y `OI-XXX-A.png`. No sobrescribe una cama con STL o intentos. |
| `scripts/catalogo.py docs` | Regenera los bloques derivados de cada README de orden y de producto (entre `<!-- catalogo:inicio -->` y `<!-- catalogo:fin -->`). El resto del README es texto escrito a mano. |
| `scripts/catalogo.py validar --stl` | Corre `check_stl` sobre todo STL publicado (piezas, componentes) y de camas pendientes: si falla, error. El STL de una cama con intentos es registro histórico inmutable: si falla, solo aviso. |
| CI (`.github/workflows/verificar.yml`) | Corre `catalogo.py validar --stl` y `docs --check` en cada Pull Request. |

Los **estados de cama y de orden** no se guardan: se derivan de los intentos (§2).

---

## 8. Git

- **Nunca** se trabaja ni commitea en `main`. Todo entra por Pull Request desde una rama propia.
- **Ramas:** `feat/<id>-<desc>`, `fix/<id>-<desc>`, `docs/<desc>`, `refactor/<desc>`, `chore/<desc>`.
- **Commits:** [Conventional Commits](https://www.conventionalcommits.org/) con el ID como *scope*: `feat(control-bici-slim): ...`, `fix(tapa-salero): ...`, `docs(metodo): ...`.
- **Tags:** uno por versión publicada (`<id>/vX.Y.Z`), creados al mergear la publicación.
- **PR — checklist mínimo:**
  - [ ] `check_stl` OK en todo STL nuevo o modificado.
  - [ ] Versión del `.scad` = versión en `catalogo.json` = nombre del STL.
  - [ ] Refactor sin cambio funcional → regresión geométrica (volumen, bounding box, componentes conexas) igual a la versión anterior.
  - [ ] Ningún dato duplicado a mano (SPOT).

---

## 9. Reglas de modularización (`lib/`)

1. **Criterio de extracción:** un módulo pasa a `lib/` cuando lo usan **≥ 2 productos**. Antes, vive en el producto.
2. **Firma explícita:** los módulos de `lib/` reciben todo por argumento; no leen variables globales del archivo que los importa (con `use`, el Customizer del consumidor no pisa las globales de la biblioteca). Cuando varias piezas comparten muchas cotas derivadas, se agrupan en un **struct** inmutable (BOSL2 `struct_set` / `struct_val`) creado por una función pura, p. ej. `carcasa_geom()`.
3. **`include` antes de `use`:** todo consumidor pone `include <BOSL2/std.scad>` e `include <…/lib/perfiles.scad>` antes de cualquier `use <…>`.
4. **Preview individual:** cada archivo de `lib/` tiene Customizer y una llamada de vista previa al final (ignorada al importarse con `use`). Cada categoría tiene `_catalogo.scad`.
5. **Solo geometría:** el `.scad` de un producto define parámetros, piezas (`vista = pieza`) y ensamble (`vista = ensamblado`). La disposición en la cama no vive en el `.scad`: la arma la orden de impresión.

---

## 10. Rol del aprendizaje

- El trabajo real manda; el `SYLLABUS.md` es un mapa de temas, no una secuencia obligatoria.
- Cuando un trabajo necesita un tema nuevo, el mentor lo explica **en ese momento**, con el mínimo necesario, y lo registra en el `SYLLABUS.md` indicando en qué producto se aplicó.

---

## 11. Estado de migración (temporal)

> Esta sección se elimina cuando la migración termine.

Migración desde la estructura de curso (`modulos/`, "Batch #N" por módulo, luego `batches/`) en la rama `refactor/orden-repo`:

1. ✅ Método y reglas (este documento).
2. ✅ SPOT y herramientas: `catalogo.json` (+ esquema), `export.py`, `check_stl`, `catalogo.py`, CI.
3. ✅ Migración a `productos/`, `ordenes/`, `lib/`, `ejercicios/`; STL por pieza y por componente; fichas de producto; `tapa-salero` 1.0.1. Tags pendientes hasta el merge.
4. Órdenes de impresión y `.scad` solo geometría:
   - ✅ 4a. Batch → orden de impresión con camas (`OI-XXX-A`).
   - ✅ 4b. `.scad` solo geometría: `control-bici` 1.3.1 y `control-bici-slim` 1.0.1 con `lib/carcasas` y `lib/fijaciones/montura_manillar`; regresión pieza por pieza (solo cambia la pestaña snap-fit).
   - ✅ 4c. Generador de camas (`scripts/orden.py`): acomodo automático compacto, STL + 3MF + preview; regresión contra OI-005/006 (mismas piezas y volúmenes).
5. ✅ Web sobre `catalogo.json`: portada de productos con línea de tiempo, fichas, órdenes con camas, componentes y docs; `batches.json` eliminado.

Al mergear la rama se crean los tags de versión y se elimina esta sección.
