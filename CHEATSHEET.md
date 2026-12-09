# Cheat Sheet: OpenSCAD + BOSL2 + Impresión 3D

Referencia rápida viva del curso. Se actualiza al cierre de cada módulo con comandos, patrones de código y reglas físicas validadas.

---

## 1. Setup e Instalación (Windows 11)

### Instalar OpenSCAD (Nightly con backend Manifold)
```powershell
winget install OpenSCAD.OpenSCAD.Nightly
```

### Instalar biblioteca BOSL2
```powershell
# Usar GetFolderPath('MyDocuments') resuelve automáticamente OneDrive / "Documentos"
$libDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) "OpenSCAD\libraries"
New-Item -ItemType Directory -Force -Path $libDir | Out-Null
git clone --depth 1 https://github.com/BelfrySCAD/BOSL2.git "$libDir\BOSL2"
```
_(En OpenSCAD puedes verificar la ruta exacta desde `File` → `Show Library Folder...`)_

### Configuración de OpenSCAD como visor acoplado al IDE
- **Hot-reload al guardar (`Ctrl+S`):** `Design` → `Automatic Reload and Preview`
- **Ocultar editor interno:** `Window` → `Hide Editor`
- **Panel de parámetros visuales:** `Window` → `Customizer`
- **Backend rápido:** `Edit` → `Preferences` → `Advanced` → `3D Rendering` → `Backend: Manifold`

### Atajos útiles en OpenSCAD
| Atajo | Acción |
| :--- | :--- |
| `F5` | Preview rápido (OpenCSG) |
| `F6` | Render completo (CGAL / Manifold — necesario antes de exportar `.stl`) |
| `F7` | Exportar a `.STL` *(usar **Binary STL** para archivos livianos y descarga directa en GitHub)* |

### Herramientas del repositorio (`scripts/`, requieren Python 3.9+)
```powershell
winget install Python.Python.3.12   # una sola vez
```

| Comando | Para qué |
| :--- | :--- |
| `python scripts/export.py <archivo.scad> [-o salida.stl] [-D var=valor] [--preview p.png]` | Exporta Binary STL (Manifold si está disponible), genera preview y corre `check_stl`. Busca OpenSCAD en `OPENSCAD`, rutas habituales o `PATH`. |
| `.\scripts\export.ps1 -ScadPath … [-Perfiles @(…)] [-PreviewPath …]` | Atajo PowerShell de `export.py`. |
| `python scripts/check_stl.py check <stl…>` | Malla estanca, binaria y toda componente en `Zmin = 0`. |
| `python scripts/check_stl.py compare <antes.stl> <después.stl> [--paso 0.1] [--tol-xy …]` | Regresión geométrica (componentes, volumen, bounding box y secciones en Z). |
| `python scripts/catalogo.py validar [--stl]` | Referencias, versiones y estados de `catalogo.json`. |
| `python scripts/catalogo.py estado` | Versiones vigentes, órdenes y camas pendientes, validaciones abiertas. |
| `python scripts/lib.py importar lib/electronica/esp32_c3.scad --proyecto control-bici` | Importa (o reimporta) un componente al proyecto con su origen. |
| `python scripts/lib.py diff --proyecto control-bici` | Qué copias fueron adaptadas y cuáles tienen versión nueva en `lib/`. |
| `python scripts/lib.py publicar <ruta> --categoria <c> --motivo "…" [--estado candidato]` | Publica un componente de un proyecto en `lib/`. |
| `python scripts/lib.py deprecar <lib/…> --version X --motivo "…" [--reemplazo Y]` | Depreca una versión de `lib/`. |
| `python scripts/orden.py plan OI-007` | Muestra cómo se acomodaría cada cama de la orden. |
| `python scripts/orden.py generar OI-007 [--cama A]` | Genera `OI-007-A.stl`, `.3mf` y `.png` en la carpeta de la orden. |
| `python scripts/catalogo.py docs` | Regenera los bloques derivados de los README de órdenes y productos. |
| `python scripts/export.py <producto.scad> -D vista=pieza -D pieza=tapa -o …/stl/tapa_v1.3.stl` | Exportar una pieza individual de un producto multi-pieza. |

### Exportación Binary STL directa (sin scripts)
```powershell
& "C:\Program Files\OpenSCAD (Nightly)\openscad.com" --backend=manifold --export-format binstl -o modelo.stl modelo.scad
```

---

## 2. Arquitectura y Convenciones `.scad`

### Modelo mental para programadores
- **Inmutabilidad:** Las variables no mutan en runtime; si reasignas una variable en el mismo scope, gana la última asignación en tiempo de compilación (comportamiento de última definición). Usa `let()` o scopes dentro de `module` para valores locales.
- **`include` vs `use`:**
  - `include <BOSL2/std.scad>`: importa módulos, funciones **y** ejecuta/expone variables de nivel superior (requerido por BOSL2).
  - `use <archivo.scad>`: importa solo `module` y `function` (equivalente a importar librerías puras sin side-effects).
- **Resolución de curvas (`$fn`, `$fa`, `$fs`):** Variables especiales dinámicas (*dynamic scoping*). Define `$fn = 64;` globalmente o por módulo para evitar cilindros poligonales.

### Estructura estándar compatible con Customizer
```openscad
include <BOSL2/std.scad>

/* [Dimensiones Principales] */
ancho = 40; // [10:1:100]
alto  = 20; // [5:0.5:80]

/* [Calidad de Malla] */
$fn = 64;   // [16:8:128]

/* [Hidden] */
// Variables calculadas o internas que no deben aparecer en Customizer
mitad_ancho = ancho / 2;
```
- `/* [Nombre Grupo] */`: crea una pestaña/sección colapsable en el Customizer.
- `// [min:paso:max]`: genera un slider numérico.
- `/* [Hidden] */`: oculta constantes derivadas del panel visual.
- **Qué va en el Customizer:** solo decisiones de diseño (las que vas a retocar). Hechos medidos, espesores de proceso y ajustes finos van en `[Hidden]`.

### Guardar una personalización (sets del Customizer)
1. Retocá los parámetros en el Customizer.
2. Botón **`+`** → poné un nombre (p. ej. `ala-5.1`). OpenSCAD guarda el set en `<archivo>.json` al lado del `.scad`.
3. Decile a Claude `tomá el set ala-5.1`: vuelca esos valores como defaults del `.scad`, borra el set y verifica cotas. Con `aprobado` se publica y se arma la orden.
- El `.json` es un borrador: lo que se exporta sale siempre de los defaults del `.scad` (un solo dueño).
- Exportar un set sin volcarlo (solo para probar): `openscad -p archivo.json -P <set> -o prueba.stl archivo.scad`.

---

## 3. Primitivas, Transformaciones y Booleanas (Módulo 1)

### Primitivas BOSL2 (preferidas sobre nativas)
- `cuboid([x, y, z], rounding=r, chamfer=c, edges=..., anchor=BOTTOM)`: reemplazo ergonómico de `cube()` con chaflanes/redondeos nativos y anclaje explícito (`CENTER`, `BOTTOM`, `TOP`, `LEFT`, `RIGHT`, `FRONT`, `BACK`).
- `cyl(h=..., d=..., chamfer1=..., chamfer2=..., anchor=BOTTOM)`: reemplazo de `cylinder()` con chaflanes en base/tapa para evitar *elephant's foot*.
- `text(str(...), size=..., halign="center", valign="center")`: texto 2D; requiere `linear_extrude(height=...)` para pasar a 3D.

### Transformaciones (Decorators del árbol CSG)
- En OpenSCAD, `translate([x, y, z])` y `rotate([rx, ry, rz])` envuelven a sus nodos hijos. Se aplican **de adentro hacia afuera** (el nodo más cercano al hijo actúa primero).
- Ejemplo: `translate([10, 0, 0]) rotate([0, 0, 45]) cuboid(...)` primero rota sobre el origen, luego traslada.

### Booleanas (Operadores de Conjuntos)
- **Nativo:** `union()`, `difference()` (el **primer** hijo es la base; los siguientes se restan), `intersection()`.
- **BOSL2 declarativo:** `diff() { base(); tag("remove") resta(); }` — evita anidar `difference()` profundos.
  - ⚠️ **Gotcha de scope/origen en BOSL2:** Dentro de `cuboid(..., anchor=BOTTOM) { ... }`, el origen local `(0,0,0)` de los hijos es el **centro** del cuboid (`z = alto/2`), no la base. Para coordenadas absolutas desde `Z = 0`, usa `difference()` clásico o `position(TOP)` / `position(BOTTOM)` en BOSL2.
- **Regla anti Z-fighting:** En `difference()` / `diff()`, el corte excede `2 * $profile_eps` (`0.4 mm`) el espesor atravesado, desplazado `-$profile_eps`; en `union()`, la pieza apoyada penetra `$profile_eps`. Regla completa en `CLAUDE.md` (regla 2).

---

## 4. Reglas Físicas FDM — PLA 0.4 mm

- **Anisotropía:** Alta resistencia a tracción en el plano `X/Y` (filamento continuo); menor resistencia en `Z` (adhesión entre capas). Orienta los esfuerzos paralelos a la cama.
- **Contracción de agujeros:** Los orificios impresos tienden a cerrar `~0.1–0.2 mm` respecto al CAD por aplastamiento del perímetro. Se compensa con `holgura` calibrada (`CALIBRACION.md`).
- **Voladizos (*Overhangs*):** Regla segura `≤ 45°` respecto a la vertical sin soportes.
- **Elephant's foot:** La primera capa se aplasta contra la cama caliente. Agrega un chaflán inferior (`chamfer1=0.4`) en piezas que deban encastrar desde abajo.

---

## 5. Reglas de Slicing y Lotes Cortos

### Separación de camas por función y acabado

Una cama lleva un solo material y parámetros de slicer (`METODO.md §2`); por eso estructura e interfaz van en camas separadas (pueden ser de la misma orden).

| Tipo de cama | Uso | Altura de capa | Paredes / Relleno | Acabado y Adherencia |
| :--- | :--- | :--- | :--- | :--- |
| **Estructura** | Carcasas base, monturas, soportes | `0.20 mm` | `3–4` perímetros (priorizar paredes) · `25–30 %` relleno | Orientar esfuerzos en plano `X/Y`; sin *ironing* |
| **Interfaz / Estética** | Tapas, *keycaps*, membranas, frentes | `0.12 mm` (o capa adaptativa) | `3` perímetros · `20–25 %` relleno | *Ironing* en caras planas superiores · Costura Z alineada/trasera · **Brim `4–5 mm`** en piezas `< 15 mm` con `10 mm` de separación |

### Producción en serie corta (20–50 unid., sin *dummies*)
- **Placas homogéneas por color/material:** Agrupar `8–10` carcasas por cama o grillas de `~50` piezas pequeñas en un solo color/material por cama para eliminar purgas, estabilizar retracciones y mejorar el enfriamiento entre capas.
- **Separación mínima en cama:** `≥ 4 mm` en prototipos generales; `≥ 10 mm` cuando se activa **Brim `4–5 mm`** en piezas pequeñas.

---

## 6. Hoja de Ruta de Materiales, Electrónica y DFM (Módulos 3 y 5)

| Fase | Impresora | Material | Aplicación en Producto |
| :--- | :--- | :--- | :--- |
| **Prototipado rápido** | Creality SPARKX i7 | **PLA** (`0.20 mm`) | Geometría, ergonomía y calce con *dummies* electrónicos |
| **Prototipo funcional** | Creality SPARKX i7 | **PETG** (`0.12–0.20 mm`) | Pruebas de vibración en manillar, flexibilidad *snap-fit* y resistencia mecánica |
| **Lote piloto (20–50 u.)** | Cerrada (tipo Creality K2) | **ASA** | Carcasas definitivas: estabilidad térmica al sol (`> 95 °C`), resistencia UV y suavizado opcional con vapor de acetona |
| **Lote piloto (20–50 u.)** | Cerrada (tipo Creality K2) | **TPU (95A / 85A)** | Membrana única (`0.8–1.2 mm` zona de flexión sobre *switches* + labio estanco), *strain relief* USB y banda antideslizante |

- **Electrónica y fijación:** Usar *dummies* paramétricos (`ESP32-C3`, `LiPo 402030`, *switches* `6×6 mm`, USB-C) para validar interferencias; preferir **insertos metálicos roscados (*heat-set* M2/M2.5)** sobre rosca directa en plástico para mantenimiento repetido.
- **Transición a matricería / inyección (Módulo 5):** Ángulos de desmolde `1°–2°`, espesores de pared uniformes (evitar rechupes en nervios gruesos) y punto de equilibrio económico a partir de `~1.000+` unidades.

