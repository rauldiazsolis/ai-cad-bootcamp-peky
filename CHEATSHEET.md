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
| `F7` | Exportar a `.STL` |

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

---

## 3. Primitivas y BOSL2 _(Se irá completando desde Módulo 0–1)_

- `cuboid([x, y, z], rounding=r, edges=...)`: reemplazo ergonómico de `cube()` con chaflanes/redondeos nativos y centrado por defecto (`anchor=CENTER`).
- `cyl(h=..., d=..., chamfer=...)`: reemplazo de `cylinder()` con chaflanes en tapas para evitar *elephant's foot*.

