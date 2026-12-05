# Método de Trabajo — Diseño CAD Programático + Fabricación FDM

> Documento normativo. Define **cómo** se diseña, versiona, fabrica y valida todo lo que vive en este repositorio.
> El aprendizaje (`SYLLABUS.md`) acompaña al método: los temas se estudian cuando un trabajo real los necesita.
> Las secciones marcadas **(objetivo)** describen el modelo hacia el que migra el repositorio (§13).

---

## 1. Principios

1. **SPOT por proyecto.** Dentro de un proyecto, cada dato tiene **un único dueño**; todo otro lugar donde aparezca es **derivado** (generado por script) o **verificado** (un script falla si difiere). Entre proyectos la duplicación es deliberada y trazable (principio 6).
2. **Trazabilidad física.** Toda pieza impresa se rastrea hasta el código exacto que la generó: `intento → cama → orden → pieza@versión → tag git`, y cada componente importado hasta su origen: `componente local → lib/<componente>@versión`.
3. **Inmutabilidad de lo publicado.** Una versión publicada o una cama enviada a imprimir no se modifican: se reemplazan por una versión u orden nueva.
4. **Reproducibilidad.** Cualquier versión conservada puede re-imprimirse; cualquier versión etiquetada puede re-exportarse desde git **y da el mismo resultado**, haga lo que haga después la librería o el taller.
5. **Nada se descarta sin motivo.** Una versión se abandona por una razón escrita (error, revisión, medida real). Un intento fallido se registra aunque no cambie el diseño.
6. **Autonomía: sin dependencias vivas entre proyectos.** Un proyecto no importa código ni valores de otro "en vivo". Lo que necesita de `lib/` o del taller lo **copia** (vendoriza) con su origen registrado y desde ahí es suyo. Traer una mejora es una decisión explícita, con versión nueva y motivo. *Modelo de referencia: [shadcn/ui](https://ui.shadcn.com/docs) en desarrollo web.*

---

## 2. Vocabulario

| Entidad | Definición | Identificación | Ejemplo |
| :--- | :--- | :--- | :--- |
| **Proyecto** | Unidad de trabajo con objetivo propio que atraviesa fases (§3) hasta producción. Tipos: **producto**, **biblioteca**, **taller**. | `kebab-case` | `control-bici`, `lib-electronica`, `taller` |
| **Fase** | Etapa de madurez del proyecto, cerrada por una validación (§3.2). | POC · EVT · DVT · PVT · MP | `control-bici` en EVT |
| **Producto** | Algo que se arma y se entrega, dentro de un proyecto de producto. Un proyecto puede tener variantes. Declara qué versión de cada pieza lo compone. | SemVer | `control-bici-slim@1.0.1` |
| **Pieza** | Objeto imprimible individual de un producto. | SemVer | `carcasa`, `tapa`, `keycap` |
| **Componente** | Elemento reutilizable (mecánico, dummy de electrónica, fijación) desarrollado en un proyecto de biblioteca y **publicado en `lib/`** como plantilla versionada. | SemVer en `lib/` | `lib/electronica/esp32-c3@1.0.0` |
| **Componente importado** | Copia local de un componente de `lib/` dentro de un proyecto. Es del proyecto: se modifica sin afectar a nadie. | Origen registrado | `proyectos/control-bici/comun/esp32_c3.scad ← lib/…@1.0.0` |
| **Candidato** | Componente local que un proyecto propone generalizar y publicar en `lib/` (§4.3). | — | keycap con rebaje → candidato |
| **Orden de impresión** | Pedido de fabricación: **qué** se imprime y **por qué** (objetivo). Tiene una o más camas. | `OI-001` | `OI-007`: Slim en PETG + keycaps en TPU |
| **Cama** | Una cama de impresión: un STL, un perfil, una impresora, enviada de una sola vez. Manifiesto inmutable `pieza@versión × cantidad`. | `OI-007-A` | `OI-007-B`: 3× `keycap@1.1` en TPU |
| **Intento** | Cada envío de una cama a imprimir, con fecha, resultado y motivo. | `OI-007-A#2` | `OI-003-A#1 · rechazo del slicer` |
| **Validación** | Prueba funcional de lo impreso (encastre, ergonomía, medidas con calibre). Se registra sobre el intento. | — | `OI-002-A#1 · pendiente prueba en salero` |

**Reglas de relación:**
- Una cama puede mezclar piezas de distintos productos **si comparten material y parámetros de slicer**.
- El contenido de una orden es la suma de sus camas (derivado, no se guarda dos veces).
- Un producto **no** es una orden: el producto define *qué se arma*; la orden, *qué se fabrica, para qué y en qué camas*.
- **Estados derivados:** el de una cama sale de su último intento (`pendiente`, `fallido`, `impreso`, `ajustar`, `validado`); el de la orden, de sus camas (`en-curso` si difieren).

---

## 3. Proyectos y fases (objetivo)

### 3.1 Qué contiene un proyecto

```
PROYECTO ───────────────────────────────────────────────────────────────────
│  PROYECTO.md: objetivo, requisitos, fase actual, decisiones, riesgos
│
├── productos/            variantes que se entregan
│   └── <producto>/
│       ├── piezas        .scad propios del producto
│       ├── electronica   esquemático, PCB, BOM, firmware        (cuando exista)
│       └── ensamble      instrucciones, tornillería, insertos
├── comun/                componentes importados de lib/ y compartidos por las variantes
├── proceso/              perfiles congelados, utillajes, QA, costos y tiempos
└── ordenes/              órdenes de impresión → camas → intentos → validaciones
```

**Tipos de proyecto.** Todos siguen el mismo proceso y las mismas fases; cambia lo que entregan:

| Tipo | Entrega | Ejemplo |
| :--- | :--- | :--- |
| **Producto** | Algo que se arma y se usa (o se vende) | `control-bici`, `tapa-salero` |
| **Biblioteca** | Componentes publicados en `lib/` con versiones | `lib-electronica` (dummies), `lib-botoneras` (keycaps, bandejas) |
| **Taller** | Capacidad de fabricación: impresoras, materiales, perfiles calibrados, procedimientos | `taller` (calibración PLA/PETG, futura K2) |

### 3.2 Fases

Cada fase responde una pregunta y termina con una **validación de salida** (*gate*): si no se cumple, el proyecto no avanza.

```
 POC ──► EVT ──► DVT ──► PVT ──► MP
 idea    ingeniería  diseño   proceso  producción
```

| Fase | Pregunta | En un proyecto de producto | En una biblioteca | En el taller | Sale con |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **POC** | ¿La idea funciona? | Bocetos, dummies, primeras camas en PLA | Primer componente que resuelve un caso | Primera calibración | Arquitectura elegida |
| **EVT** | ¿La ingeniería funciona? | Encastres, electrónica real, firmware básico | Componente probado en un proyecto real | Perfil calibrado y medido | Diseño mecánico y electrónico estable |
| **DVT** | ¿Aguanta el uso real? | Material final (PETG/ASA), vibración, sol, lluvia | Probado en ≥ 2 proyectos y materiales | Perfiles para cada material en uso | **Diseño congelado** |
| **PVT** | ¿Se fabrica repetidamente? | Lote piloto (20–50 u.), utillajes, QA, costo por unidad | Publicación estable con fichas técnicas | Procedimientos y tiempos medidos | **Proceso validado** |
| **MP** | — | Serie, o inyección si el volumen lo justifica | Mantenimiento y deprecación | Operación | Producto + proceso en producción |

**Siglas** (la industria del hardware las usa en inglés; no están estandarizadas: algunas fuentes dicen *Verification* en lugar de *Validation*):

- **POC** — *Proof of Concept*: prueba de concepto.
- **EVT** — *Engineering Validation Test*: prueba de validación de ingeniería. Primer prototipo que junta "cómo se ve" y "cómo funciona".
- **DVT** — *Design Validation Test*: prueba de validación de diseño. Pruebas de estrés y uso prolongado; el diseño se congela.
- **PVT** — *Production Validation Test*: prueba de validación de producción. Se valida el proceso: rendimiento y velocidad de fabricación.
- **MP** — *Mass Production*: producción en serie.

Referencias: [Formlabs — Validation testing: POC, EVT, DVT, PVT y MP](https://formlabs.com/blog/validation-testing-product-development-poc-evt-dvt-pvt-mp/) · [Fictiv — EVT, DVT, PVT](https://www.fictiv.com/?p=1151).

**Fases y versiones.** La fase es del proyecto; la versión, de cada pieza o producto. Dentro de una fase hay muchas versiones; pasar de fase no cambia la versión por sí solo. Un cambio que rompe compatibilidad (MAJOR) suele marcar un salto de fase, pero no siempre.

---

## 4. Componentes: importar, adaptar, candidatear, publicar (objetivo)

### 4.1 El flujo

```
            ┌────────────────────── lib/ (plantillas publicadas) ──────────────────────┐
            │  esp32-c3@1.0.0   keycap@1.0.0   keycap@1.1.0   montura@1.0.0 (deprecada) │
            └──────┬──────────────────────────────────────────────▲────────────────────┘
        ① importar │ copia + origen                                │ ④ publicar versión
                   ▼                                               │   (proyecto de biblioteca)
   proyecto de producto                                            │
   ├── comun/keycap.scad  ← "origen: lib/botoneras/keycap@1.0.0"   │
   │        ② adaptar libremente (es del proyecto)                 │
   │        ③ candidatear: "este keycap con rebaje sirve a otros" ─┘
   └── productos/…  usan comun/ (dentro del proyecto, nunca lib/ en vivo)
```

1. **Importar.** Se copia el archivo del componente desde `lib/` al proyecto (`comun/` si lo comparten varias variantes; dentro del producto si es solo suyo). La cabecera registra el origen y el catálogo del proyecto lo lista (`importados`).
2. **Adaptar.** La copia es del proyecto: se modifica como cualquier pieza propia, con sus versiones. `lib/` no se entera.
3. **Candidatear.** Si una adaptación sirve a otros, el proyecto la propone como **candidato**: se anota en el catálogo con el motivo y el proyecto de biblioteca correspondiente la toma.
4. **Publicar.** El proyecto de biblioteca generaliza el candidato (firma explícita, ficha técnica, preview), lo valida con sus propias órdenes y lo publica en `lib/` como versión nueva. Los proyectos que ya tenían una copia **no cambian**; si quieren la mejora, la vuelven a importar (paso 1) con versión nueva y motivo.

### 4.2 Reglas

- **Ningún `use`/`include` de un proyecto apunta a `lib/` ni a otro proyecto.** Solo a BOSL2 (dependencia externa fijada) y a archivos del propio proyecto.
- **Perfiles congelados.** Las tolerancias que usa un producto se copian del taller a `proceso/perfiles.scad` del proyecto al importarlas. Recalibrar el taller no cambia una pieza publicada; adoptar la calibración nueva es una versión nueva con motivo.
- **Ficha técnica en el componente.** Las medidas físicas de un componente (PCB, batería, switch, conector) viven en su archivo como dato (`esp32_c3_specs()`), no como parámetros del Customizer del producto. El Customizer del producto expone **decisiones de diseño**, no hechos físicos.
- **Origen siempre visible.** Cabecera del archivo importado: `// origen: lib/<categoria>/<archivo>@X.Y.Z (importado AAAA-MM-DD)`, y una línea en el catálogo del proyecto. Una herramienta compara la copia contra su origen (`lib diff`, etapa 6).

### 4.3 Estados de un componente en `lib/`

```
candidato ──► publicada ──► deprecada (motivo + reemplazo)
```

- **Deprecar** no borra: la versión queda en `lib/` y en git para que su origen siga siendo rastreable. Importar una versión deprecada da aviso y sugiere el reemplazo. Las copias ya importadas no se tocan.

---

## 5. Versionado (SemVer físico)

### 5.1 Qué significa cada número

| Cambio | Cuándo | Ejemplo |
| :--- | :--- | :--- |
| **MAJOR** `2.0.0` | Rompe compatibilidad: una pieza o hardware que encajaba deja de encajar. | Cambia el *snap-fit* de la carcasa; la tapa `1.x` ya no calza. |
| **MINOR** `1.3.0` | Cambia geometría manteniendo compatibilidad. | Rebaje en *keycaps*, refuerzos, estética. |
| **PATCH** `1.0.1` | **Ninguna medida funcional cambia.** | Fix de malla, refactor, comentarios, parámetros del Customizer sin efecto geométrico. |

- **Producto:** sube MAJOR si alguna pieza sube MAJOR o cambia la interfaz con el usuario o el hardware; MINOR si alguna sube MINOR; PATCH si solo hay PATCH.
- **Componente en `lib/`:** mismas reglas, pensando en los proyectos que lo importan: agregar una ficha técnica sin cambiar geometría es MINOR; cambiar una cota de encastre es MAJOR.
- **Pre-1.0 (`0.x`):** diseño sin publicar. Lo previo a adoptar este método se registra como `0.x` sin STL.
- **Cuándo NO se versiona:** un intento fallido por causa externa (filamento, cama, corte de luz) se registra como intento; la versión cambia solo si la causa obliga a modificar el diseño.

### 5.2 Dónde vive la versión

- **Dueño:** el `.scad`, en `/* [Hidden] */` (`version_carcasa = "1.3.0";`).
- **STL:** `MAJOR.MINOR` en el nombre (`carcasa_v1.3.stl`). Un PATCH sobrescribe el STL con el mismo nombre.
- **La cama guarda el STL exacto que se envió a imprimir.** Es el registro inmutable aunque un PATCH reemplace el STL de la pieza.
- **Tags git al publicar:** `<id>/vX.Y.Z` para productos (`control-bici-slim/v1.0.1`) y `lib/<componente>/vX.Y.Z` para componentes.

### 5.3 Conservación de STL

- Se conservan los STL **referenciados** por el catálogo (incluidas versiones obsoletas que el operador todavía puede imprimir). Toda cama con intentos o enviada al operador conserva su STL.
- El resto se elimina del árbol y queda recuperable por su tag.

### 5.4 Estados de una versión

```
borrador ──► publicada ──► en-prueba ──► validada
                │              │
                └──────────────┴──► descartada (motivo)   ·   obsoleta (reemplazada, conservada)
```

| Estado | Significado |
| :--- | :--- |
| `borrador` | Solo `.scad`, sin STL ni web. |
| `candidato` | (Solo `lib/`) componente publicado para prueba en proyectos, todavía sin validar. |
| `publicada` | STL exportado y verificado (`check_stl`), tag creado. |
| `en-prueba` | Al menos un intento impreso; validación pendiente. |
| `validada` | Validación funcional OK. |
| `descartada` | Abandonada por un motivo registrado. |
| `obsoleta` | Reemplazada por una versión nueva, pero se conserva (posible re-impresión). |
| `deprecada` | (Solo `lib/`) no debe importarse más; se conserva para trazabilidad, con motivo y reemplazo. |

### 5.5 Resultados de un intento

| Resultado | Significado |
| :--- | :--- |
| `rechazo-slicer` | El slicer no procesó el STL. |
| `fallo-arranque` | No llegó a imprimir (adhesión, primera capa, máquina). |
| `fallo-parcial` | Quedó a medias (despegue, atasco, corte). Registrar altura aproximada. |
| `impreso` | Terminó; pasa a validación. |

---

## 6. Fuentes de verdad (mapa SPOT)

| Dato | Dueño | Derivado / verificado en |
| :--- | :--- | :--- |
| Geometría y versión de una pieza o componente | su `.scad` | STL (export), catálogo (verificado) |
| Medidas físicas de un componente (ficha técnica) | el `.scad` del componente (o su copia importada) | — |
| Proyectos, fases, productos, órdenes, camas, intentos, validaciones | `catalogo.json` | Web, bloques derivados de los README (`catalogo.py docs`) |
| Origen de un componente importado | cabecera del archivo + catálogo del proyecto | `lib diff` (etapa 6) |
| Tolerancias en uso por un producto | `proceso/perfiles.scad` del proyecto (copia congelada) | — |
| Tolerancias calibradas del taller | `taller/perfiles.scad` | Evidencia en `taller/CALIBRACION.md` |
| Perfil del estudiante y hardware | `PERFIL.md` | — |
| Progreso de aprendizaje | `SYLLABUS.md` | — |
| Reglas de trabajo | `METODO.md` | `CLAUDE.md` solo agrega reglas de agente y enlaza |

---

## 7. Estructura del repositorio (objetivo)

Un repositorio con varios proyectos adentro; cada proyecto puede pasar a su propio repositorio el día que haga falta.

```
.
├── METODO.md · CLAUDE.md · PERFIL.md · SYLLABUS.md · CHEATSHEET.md
├── catalogo.json                  # proyectos, fases, productos, componentes, órdenes
├── index.html                     # catálogo web (lee catalogo.json)
├── lib/                           # plantillas publicadas (no se importan en vivo)
│   └── <categoria>/<componente>.scad · stl/<componente>_vX.Y.stl
├── taller/                        # proyecto de taller
│   ├── CALIBRACION.md · perfiles.scad
│   └── calibracion-fdm/           # placa de calibración (producto del taller)
├── proyectos/
│   └── <proyecto>/
│       ├── PROYECTO.md            # objetivo, requisitos, fase, decisiones
│       ├── comun/                 # componentes importados y compartidos por las variantes
│       ├── productos/<producto>/  # .scad, README (ficha), preview, stl/
│       ├── proceso/               # perfiles congelados, utillajes, QA
│       └── ordenes/OI-XXX-<slug>/ # README_IMPRESION, OI-XXX-A.stl/.3mf/.png
├── ejercicios/                    # prácticas que no son proyecto
└── scripts/
```

**Convenciones de nombres:** IDs en `kebab-case`; `.scad` en `snake_case`; órdenes `OI-XXX` (numeración global) con camas por letra (`OI-XXX-A`).

---

## 8. Ciclo de una versión

Dentro de cualquier fase, cada cambio recorre el mismo ciclo:

| Paso | Entrada | Trabajo | Salida (Definition of Done) |
| :--- | :--- | :--- | :--- |
| **1. Diseño** | Necesidad o medida real | Iterar solo en `.scad` | El estudiante aprueba el modelo en OpenSCAD. Estado `borrador`. |
| **2. Publicación** | `.scad` aprobado | Subir versión, exportar STL, `check_stl`, actualizar el catálogo, tag | STL binario estanco, todas las componentes en `Zmin = 0`. Estado `publicada`. |
| **3. Orden** | Piezas publicadas + objetivo | Repartir piezas en camas por material; `python scripts/orden.py generar OI-XXX`; `README_IMPRESION.md` | Orden con sus camas generadas y registradas. |
| **4. Intento** | Cama enviada | El operador imprime y completa el registro | Intento registrado con resultado y motivo. |
| **5. Validación** | Intento `impreso` | Medir, probar encastre y ergonomía | `validada`, o versión nueva con motivo. Medidas al taller si aplica. |

Cuando las validaciones cumplen el criterio de salida de la fase (§3.2), el proyecto **cambia de fase**: se registra en el catálogo con fecha y evidencia.

---

## 9. Herramientas y verificación automática

| Herramienta | Verifica |
| :--- | :--- |
| `scripts/export.py` (atajo `export.ps1`) | Exporta Binary STL multiplataforma (Manifold si está disponible) y corre `check_stl`. `--solo-preview` genera la imagen del producto. |
| `scripts/check_stl.py check` | STL binario, malla estanca (cada arista en exactamente 2 caras), toda componente conexa en `Zmin = 0.00 ± 0.01 mm`. Caras degeneradas: aviso. |
| `scripts/check_stl.py compare` | Regresión: igual cantidad de componentes, bounding box `± 0.05 mm`, volumen total y por componente `± 0.5 %`, y secciones horizontales cada `0.5 mm` (área `± 0.5 %`, contorno XY `± 0.05 mm`, tolerancia vertical `± 0.01 mm`). `--tol-xy` acepta explícitamente una diferencia conocida, que se registra en las notas de la versión. |
| `scripts/catalogo.py validar [--stl]` | IDs únicos, archivos existentes, SemVer y orden, composiciones y contenidos de cama válidos, numeración de intentos, versión del `.scad` = catálogo, estados coherentes con los intentos. Con `--stl`: `check_stl` sobre STL publicados y camas pendientes (error); cama con intentos = registro histórico (aviso). |
| `scripts/catalogo.py docs` | Regenera los bloques derivados de cada README (entre `<!-- catalogo:inicio -->` y `<!-- catalogo:fin -->`). |
| `scripts/orden.py plan / generar` | Acomoda cada cama en la cama útil de la impresora, centrada, con la separación de la cama; escribe `OI-XXX-A.stl` (registro), `.3mf` (objetos con nombre) y `.png`. No sobrescribe una cama con STL o intentos. |
| CI (`.github/workflows/verificar.yml`) | `catalogo.py validar --stl` y `docs --check` en cada Pull Request. |
| `scripts/lib.py importar <lib/…> --proyecto <id>` | Copia un componente al proyecto (por omisión a `comun/`) con cabecera de origen, reapunta sus perfiles a `proceso/perfiles.scad` y lo registra en `importados`. Reimportar = adoptar una versión nueva. |
| `scripts/lib.py diff --proyecto <id>` | Por cada copia: si sigue igual al origen o fue adaptada (con el diff), y si `lib/` tiene una versión más nueva. |
| `scripts/lib.py publicar <ruta> --categoria <c> --motivo …` | Publica un componente autocontenido de un proyecto en `lib/<c>/` (cabecera "publicado desde", perfiles de `lib`, STL con `check_stl`), lo registra (estado `candidato` o `publicada`) y marca el candidato como publicado. La versión debe crecer. |
| `scripts/lib.py deprecar <lib/…> --version X --motivo … [--reemplazo Y]` | Marca la versión como deprecada (no se borra) y lista los proyectos que la usan; importarla da aviso. |

---

## 10. Git

- **Nunca** se trabaja ni commitea en `main`. Todo entra por Pull Request desde una rama propia. **Mergear a `main` publica** (GitHub Pages): el operador ve el cambio.
- **Ramas:** `feat/<id>-<desc>`, `fix/<id>-<desc>`, `docs/<desc>`, `refactor/<desc>`, `chore/<desc>`.
- **Commits:** [Conventional Commits](https://www.conventionalcommits.org/) con el ID como *scope*: `feat(control-bici-slim): …`, `fix(tapa-salero): …`, `docs(metodo): …`.
- **Tags:** uno por versión publicada (§5.2), creados al mergear la publicación.
- **PR — checklist mínimo:**
  - [ ] `check_stl` OK en todo STL nuevo o modificado.
  - [ ] Versión del `.scad` = versión en el catálogo = nombre del STL.
  - [ ] Refactor sin cambio funcional → regresión geométrica igual a la versión anterior.
  - [ ] Ningún dato duplicado a mano dentro del proyecto (SPOT) y ningún `use` a `lib/` u otro proyecto (autonomía).

---

## 11. Reglas de código OpenSCAD compartido

1. **Firma explícita:** los módulos reutilizables reciben todo por argumento; no leen variables globales del archivo que los usa. Cuando varias piezas comparten muchas cotas derivadas, se agrupan en un **struct** inmutable (BOSL2 `struct_set` / `struct_val`) creado por una función pura, p. ej. `carcasa_geom()`.
2. **`include` antes de `use`:** todo archivo pone `include <BOSL2/std.scad>` y el `include` de sus perfiles antes de cualquier `use <…>`.
3. **Preview individual:** cada componente tiene Customizer y una llamada de vista previa al final (ignorada al usarse con `use`). Cada categoría de `lib/` tiene `_catalogo.scad`.
4. **Solo geometría:** el `.scad` de un producto define parámetros, piezas (`vista = pieza`) y ensamble (`vista = ensamblado`). La disposición en la cama la arma la orden de impresión.
5. **Customizer = decisiones de diseño.** Hechos físicos de componentes (medidas de PCB, batería, switch) y constantes van en `/* [Hidden] */` o en la ficha técnica del componente (§4.2).

---

## 12. Rol del aprendizaje

- El trabajo real manda; el `SYLLABUS.md` es un mapa de temas, no una secuencia obligatoria.
- Cuando un trabajo necesita un tema nuevo, el mentor lo explica **en ese momento**, con el mínimo necesario, y lo registra en el `SYLLABUS.md` indicando el proyecto donde se aplicó.

---

## 13. Estado de migración (temporal)

> Esta sección se elimina cuando la migración termine. Todo ocurre en la rama `refactor/orden-repo`; `main` no se toca hasta la aprobación final.

1. ✅ Método y reglas.
2. ✅ SPOT y herramientas: `catalogo.json` (+ esquema), `export.py`, `check_stl`, `catalogo.py`, CI.
3. ✅ Migración a `productos/`, `ordenes/`, `lib/`, `ejercicios/`; STL por pieza y por componente; fichas; `tapa-salero` 1.0.1.
4. ✅ Órdenes con camas (4a), `.scad` solo geometría con `control-bici` 1.3.1 y slim 1.0.1 (4b), generador de camas con STL + 3MF (4c).
5. ✅ Web sobre `catalogo.json`.
6. ⏳ **Proyectos, fases y componentes autónomos** (este documento, §3–§4 y §7):
   - ✅ 6a. Catálogo con proyectos y fases; `taller/` (calibración, perfiles fuente y OI-001); `proyectos/control-bici` y `proyectos/tapa-salero` con `PROYECTO.md`, productos y órdenes; `lib/` como proyecto con copia congelada de perfiles; validación de enlaces relativos.
   - ✅ 6b. Vendorizado: `control-bici` importa a `comun/` carcasa inclinada (con keycap), montura, fijaciones y dummies; `control-bici` y `tapa-salero` congelan perfiles en `proceso/`; cero `include`/`use` fuera del proyecto (chequeo de autonomía en `validar`). Regresión pieza por pieza y de ensamble: idéntica. Entra en las versiones 1.3.1 / 1.0.1 aún no publicadas fuera de la rama.
   - ✅ 6c. Fichas técnicas como dato en `lib/electronica` 1.1.0 (MINOR) reimportadas a `comun/`; Customizer de los controles con desplegables de componentes y holguras del USB-C; keycap separado como primer candidato a `lib/`. Regresión idéntica.
   - ✅ 6d. `scripts/lib.py` completo (`importar`, `diff`, `publicar`, `deprecar`) y verificación de autonomía en `validar`. `publicar`/`deprecar` probados sobre una copia; el keycap sigue como candidato hasta generalizarlo y validarlo.
   - ✅ 6e. Web: entrada por proyectos con tablero de fases (siglas y referencias al pie), vista de proyecto (fases, productos, órdenes, componentes importados, candidatos y `PROYECTO.md`), biblioteca con candidatos; producto con ruta proyecto → producto.
   - ✅ 6f. UX/UI y móvil: barra compacta y no fija en teléfonos con navegación deslizable, tablero de fases como lista con barra de segmentos, fichas clave/valor en una columna, panel "Qué sigue" (imprimir, validar, revisar; solo lo vigente), índice de secciones en documentos largos. Visor 3D y Markdown probados con las librerías servidas localmente.

Al mergear la rama se crean los tags de versión y se elimina esta sección.
