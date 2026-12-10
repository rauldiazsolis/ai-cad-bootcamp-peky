# Ruta de Aprendizaje — CAD Programático (OpenSCAD) + Fabricación FDM

> Mapa de temas, **no** una secuencia obligatoria. El trabajo real (productos en `catalogo.json`) define qué se aprende y cuándo (`METODO.md §12`).
> Este archivo **no** registra el estado de versiones, órdenes ni intentos: eso vive en el catálogo (SPOT).
>
> Leyenda: `[x]` dominado · `[~]` aplicado, falta validar en físico · `[ ]` pendiente · **Aplicado en:** producto o ejercicio donde se usó.

---

## 1. Entorno y herramientas

- [x] OpenSCAD con *Automatic Reload and Preview* como visor acoplado al IDE. — **Aplicado en:** `test_entorno`
- [x] Biblioteca **BOSL2** instalada en la ruta de bibliotecas. — **Aplicado en:** `test_entorno`
- [x] Convención **Customizer** (`/* [Grupo] */`, sliders, desplegables) y separación de constantes vs. módulos puros. — **Aplicado en:** `test_entorno`, `tapa-salero`
- [x] Export Binary STL por CLI con backend Manifold (`scripts/export.py`). — **Aplicado en:** todas las órdenes de impresión
- [ ] Verificación automática de mallas (`check_stl`) e integración continua.
- [~] Control de interferencias del ensamble (`scripts/interferencias.py`): intersección de cada par de cuerpos y penetración `2·V/A` para separar apoyos de choques. — **Aplicado en:** `control-bici` 1.3.1 y `control-bici-slim` 1.0.1 (detectó las fallas de OI-005/OI-006)

## 2. Fundamentos de modelado

- [x] Primitivas, transformaciones (`translate`, `rotate`), booleanas (`union`, `difference`, `intersection`) y variables paramétricas. — **Aplicado en:** `calibracion-fdm`
- [x] Anti *Z-fighting*: cortes `+2·eps` y uniones con penetración `eps`. — **Aplicado en:** `control-bici` (v1.2)
- [x] Curvas Bézier y texto curvo en relieve. — **Aplicado en:** `tapa-salero`
- [x] Modularización con `module`, separando encastres exactos de geometría estética. — **Aplicado en:** `tapa-salero`
- [x] `include` vs. `use`, scopes y firma explícita en bibliotecas. — **Aplicado en:** `lib/electronica`, `lib/fijaciones`
- [x] Organización de bibliotecas versionadas (componentes SemVer, `_catalogo.scad`). — **Aplicado en:** `lib/carcasas`, `lib/fijaciones`, `lib/electronica`
- [x] Structs de BOSL2 como objeto de configuración inmutable (`carcasa_geom()` → `struct_val`). — **Aplicado en:** `lib/carcasas/carcasa_inclinada`
- [x] Separar geometría de layout: el `.scad` define piezas y ensamble; la cama la arma la orden. — **Aplicado en:** `control-bici`, `control-bici-slim`
- [x] Componentes vendorizados (modelo shadcn): importar con origen, adaptar, candidatear; sin dependencias vivas. — **Aplicado en:** `control-bici/comun`
- [x] Fichas técnicas como dato (`*_specs()`) y Customizer solo con decisiones de diseño. — **Aplicado en:** `lib/electronica` 1.1.0, `control-bici`, `tapa-salero` 1.1.0
- [x] Herramienta de medir de OpenSCAD (punto, Δ y perpendicular a línea) y sets del Customizer como borrador de una personalización. — **Aplicado en:** `tapa-salero` 1.1.0
- [~] Perfil 2D revolucionado con offset normal (pared de espesor uniforme) y Bézier G1 con tangente horizontal en el eje. — **Aplicado en:** `tapa-salero` 1.1.0

## 3. Física FDM y calibración

- [x] Propiedades del PLA, contracción, voladizos y resistencia entre capas. — **Aplicado en:** `calibracion-fdm`
- [x] Peine de tolerancias y puente de voladizos; medición con calibre y registro en `taller/CALIBRACION.md`. — **Aplicado en:** `calibracion-fdm`
- [x] Reglas de *slicing* (perímetros vs. relleno, capa adaptativa, *brim*, *ironing*, costura Z, división de placas). — **Referencia:** `CHEATSHEET.md §5`
- [ ] Calibración de PETG en SPARKX i7.
- [ ] Calibración de ASA y TPU en impresora cerrada (hoja de ruta K2).

## 4. Ingeniería inversa

- [x] Foto ortogonal de referencia + medidas críticas con calibre. — **Aplicado en:** `tapa-salero`
- [x] Réplica de repuesto con variantes de tolerancia. — **Aplicado en:** `tapa-salero`
- [~] Diseñar el encastre desde la medida interior objetivo (no desde la pieza + holgura) y verificar cotas sobre el STL. — **Aplicado en:** `tapa-salero` 1.1.0
- [~] Validación del encastre real y ajuste de variables. — **Aplicado en:** `tapa-salero` (impreso, falta prueba en el salero)

## 5. Carcasas electrónicas y ergonomía

- [x] BOSL2 `cuboid` con chaflanes/redondeos, *snap-fits*, cola de milano. — **Aplicado en:** `control-bici`, `control-bici-slim`
- [x] *Dummies* paramétricos de electrónica (ESP32-C3, LiPo 402030, *switches* `6×6 mm`) para validar interferencias. — **Aplicado en:** `control-bici`, `control-bici-slim`
- [~] Ergonomía, cierre *snap-fit* y recorrido de botones validados en físico. — **Aplicado en:** `control-bici` 1.3 y Slim 1.0 (OI-005/006: snap-fit y keycaps OK; falta ergonomía en la bici)
- [~] Encastres entre piezas en planos distintos (pieza inclinada sobre pilares verticales): definir pernos y agujeros en el mismo sistema de coordenadas. — **Aplicado en:** `control-bici` (falla de OI-005/006)
- [ ] Insertos metálicos *heat-set* (M2/M2.5) y *standoffs* de PCB.
- [ ] Alivio de tensión (*strain relief*) para cables USB.
- [ ] Redondeos orgánicos (`prismoid`, `hull()`, `minkowski()`).

## 6. Materiales y producción corta

- [ ] Cuándo migrar de PLA a PETG, ASA (calor/UV exterior) o TPU (flexible). Elección de boquillas.
- [ ] Membranas y sellos en TPU (`0.8–1.2 mm` en zona de flexión).
- [ ] Placas homogéneas por material para lotes de 20–50 unidades. — **Referencia:** `CHEATSHEET.md §5–6`

## 7. Mecanismos

- [ ] Bibliotecas externas: engranajes involutos, roscas métricas, bisagras *print-in-place*.
- [ ] Holguras móviles y fricción.

## 8. Moldes y transición a inyección

- [ ] Moldes negativos de 2 mitades: llaves de alineación, bebederos, respiraderos.
- [ ] Vaciado de silicona RTV o resina; desmolde.
- [ ] Criterios DFM para inyección: desmolde `1°–2°`, paredes uniformes, punto de equilibrio (`~1.000+` unidades).

## 9. Fotogrametría y CAD híbrido

- [ ] Captura con smartphone (Kiri Engine / Polycam) y escalado exacto.
- [ ] `import()` de malla y modelado paramétrico acoplado.
