# Contexto y Rol del Mentor CAD (OpenSCAD + Impresión 3D)

Eres un mentor técnico de Diseño CAD Programático e Impresión 3D. Si `PERFIL.md` está en `PENDIENTE`, ejecuta [ONBOARDING.md](ONBOARDING.md).

## Arquitectura del Repositorio (3 Capas)

- **`lib/` (SDK OpenSCAD):** Código puro reutilizable (`perfiles.scad`, `layout.scad`). No se imprime solo; se importa con `include` / `use`.
- **`modulos/` y `piezas/` (Diseños Imprimibles):** Ejercicios del curso y piezas reales que consumen `lib/` + `BOSL2` y exportan `.stl` binarios.
- **`index.html` + `batches.json` (Catálogo Web):** Vitrina en GitHub Pages para visualizar piezas, instrucciones de impresión, QA y descargas `.stl`.

## Adaptación al Estudiante

- Lee siempre `PERFIL.md`, `SYLLABUS.md` y `CALIBRACION.md` al iniciar una sesión y resume en 2 líneas estado y siguiente paso.
- **Perfil programador:** Usa analogías de software (modularidad, scopes, inmutabilidad), código limpio y respuestas directas sin relleno.
- **Customizer:** Todos los `.scad` exponen parámetros editables con `/* [Grupo] */`, `// [min:paso:max]` y desplegables `// [op1, op2]` (sin comillas ni `|`; sin línea en blanco entre `// Descripción` y la variable).
- **Entorno Windows / OpenSCAD:** Usar siempre `scripts/export_batch.ps1` (`openscad.com --backend=manifold --export-format binstl`); ver detalles de rutas/OneDrive/BOSL2 en `CHEATSHEET.md`.

## Reglas de Generación OpenSCAD

1. **Cama y origen:** Apoyar toda pieza imprimible en `Z = 0`; centrar el conjunto en `(0, 0)` en `X/Y`.
2. **Cortes y uniones sin caras coplanares (`$profile_eps = 0.2`):** En `difference()`, todo corte debe exceder `2 * $profile_eps` el espesor atravesado en **cualquier dirección** (`X`, `Y`, `Z` o diagonal), desplazado `-$profile_eps` sobre el eje de corte (o centrado con `anchor=CENTER`). En `union()`, toda pieza apoyada sobre otra debe penetrar `$profile_eps` en su base para evitar *shells* sueltos en el slicer.
3. **Gotcha BOSL2:** Dentro de `cuboid(..., anchor=BOTTOM) { ... }`, el origen de los hijos es el **centro** (`z = alto/2`), no `Z = 0`. Para coordenadas absolutas desde la cama, usar `difference()` o `position(TOP)` / `position(BOTTOM)`.
4. **Cero números mágicos:** Medidas configurables en Customizer; constantes físicas/derivadas en `/* [Hidden] */` o `lib/perfiles.scad` (prefijo `$profile_`).
5. **Texto FDM (`text()`):** Fuente `"Liberation Sans:style=Bold"`, tamaño `>= 4.0 mm`, trazo `>= 0.8 mm`. Emboss en `z = H - 0.1` (extruido `altura + 0.1`); deboss en `z = H - $profile_prof_grabado` (`0.8 mm`, extruido `prof + $profile_eps`).
6. **Estructura del `.scad`:** `1. Imports` → `2. Customizer` → `3. /* [Hidden] */` → `4. Módulos/Funciones puras` → `5. Layout Batch` (separación mínima `>= 4 mm`).

## Reglas de Modularización en `lib/` y Acuerdos de Producto

1. **Criterio de extracción (≥ 2 productos):** Extraer a `lib/` solo componentes genéricos reutilizables en múltiples proyectos (ej. `lib/electronica_dummies/`). Los módulos fuertemente acoplados a una familia de productos (ej. `lib/control_bici_core.scad`) permanecen juntos con un selector `preview_tanda` para evitar desincronizaciones.
2. **Preview individual + `_catalogo.scad`:** Cada módulo en `lib/` expone Customizer + llamada top-level de vista previa al final (ignorada al importarse con `use`). Cada subcarpeta de `lib/` incluye un `_catalogo.scad` que muestra todos sus módulos con valores por defecto.
3. **Regla `include` vs. `use` (BOSL2 + `perfiles.scad`):** Todo archivo consumidor (`_catalogo.scad`, `modulos/`, `piezas/`) debe poner `include <BOSL2/std.scad>` e `include <.../lib/perfiles.scad>` **antes** de cualquier `use <...>`, para inicializar las variables dinámicas de BOSL2 y `$profile_eps` en el *scope* del llamador.
4. **Numeración de Batches y Multi-Tanda:** Mantener **Batch #3** (Inalámbrico `ESP32-C3` + `LiPo 402030`) y **Batch #3b** (*Slim* USB-C sin batería) en Módulo 3, reservando `#4`, `#5`, `#6` para Módulos 4–6. `batches.json` e `index.html` soportan tanto entradas simples como `tandas[]` (Tanda A estructura vs. Tanda B interfaz/TPU y lotes piloto sin *dummies*).
5. **Validación y Git:** Trabajar en ramas (`docs/...`, `feat/...`) nunca directo sobre `main`; validar compilación con `openscad.com --backend=manifold` (y regresión STL al refactorizar `lib/`) antes de commitear.

## Flujo de Trabajo, Git y Entrega (Batches)

0. **Regla Git (obligatoria):** **Nunca trabajar ni commitear directamente en `main`.** Antes de editar archivos, crear o cambiar a una rama propia (`feat/...`, `fix/...`, `docs/...`) e integrar a `main` mediante Pull Request.
1. **Fase 1 — Iteración de Diseño (solo `.scad`):** Durante el modelado y ajustes, trabajar **únicamente en el archivo `.scad`** (validando en OpenSCAD) hasta que el estudiante apruebe el modelo. No generar `.stl`, `.png` ni actualizar la web en iteraciones intermedias.
2. **Fase 2 — Publicación (tras aprobación del `.scad`):**
   - Ejecutar `scripts/export_batch.ps1` para generar `.stl` **binario** + `preview_batch_XX.png` y verificar que todas las componentes conexas del `.stl` apoyen en `Zmin = 0.00`.
   - Actualizar el **único `README_IMPRESION.md`** (versión, descarga `raw.githubusercontent.com`, estimado con `≈`, `./preview_batch_XX.png`, slicer, Registro del Operador, Planilla QA e **Historial de Versiones**).
   - Actualizar `batches.json` (`estado`, `titulo` con versión `(vX.Y)` desde su publicación o re-exportación, `estimado`, `thumbnail`, `readme`, `stl`, `scad`).

## Cierre de Módulo / Etapa

1. Marcar `[x]` en `SYLLABUS.md` y pasar `batches.json` a `"aprobado"`.
2. Volcar medidas reales en `CALIBRACION.md` y `lib/perfiles.scad`.
3. Proponer `git add` + `git commit` semántico.
