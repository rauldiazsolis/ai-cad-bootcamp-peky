# Programa y Checklist: CAD Programático con OpenSCAD + IA

## Estado Actual

- **Módulo activo:** Módulo 2 (Tapa de salero) y Módulo 3 (Control remoto BLE + variante Slim USB-C) — Pendientes de ciclo físico
- **Batches pendientes de impresión:** Batch #2 (`batch_02_tapa_salero.stl`), Batch #3 `v1.3` (`batch_03_control_bici.stl`) y Batch #3B Slim `v1.0` (`batch_03b_control_bici_slim.stl`)

---

## Módulo 0: Configuración de Entorno (`modulos/00-entorno/`)

- [x] Instalar OpenSCAD y configurar _Automatic Reload and Preview_ (modo visor acoplado al IDE).
- [x] Instalar la biblioteca **BOSL2** en la ruta de bibliotecas de OpenSCAD.
- [x] Crear y compilar `test_entorno.scad` usando primitivas de BOSL2, convención **Customizer** (`/* [Grupo] */`, `// [min:paso:max]`) y separación de constantes globales vs. módulos puros.
- [x] **Cierre Módulo 0:** Commit de entorno operativo en GitHub.

## Módulo 1: Fundamentos de OpenSCAD y Calibración Física (`modulos/01-calibracion-fdm/`)

- [x] Comprender primitivas, transformaciones (`translate`, `rotate`), operaciones booleanas (`union`, `difference`, `intersection`) y variables paramétricas.
- [x] Teoría aplicada: Propiedades del filamento base (PLA), contracción, voladizos a 45° y resistencia entre capas.
- [x] Programar **Batch #1 (`batch_01_calibracion.scad`)**: Peine de tolerancias (3–10 mm con holguras `+0.1` a `+0.4 mm`) + puente de voladizos.
- [x] Exportar `.stl` y redactar `README_IMPRESION.md` para el operador de impresión.
- [x] _[Ciclo Físico]_ Recibir piezas, medir con calibre y registrar resultados en `CALIBRACION.md`.
- [x] **Cierre Módulo 1:** Commit de calibración completada.

## Módulo 2: Ingeniería Inversa de Repuestos (`modulos/02-ingenieria-inversa/`)

- [x] Flujo de trabajo: Foto ortogonal de referencia + toma de medidas críticas con calibre.
- [x] Modularización (`module`) separando encastres exactos de geometría estética.
- [x] Programar **Batch #2**: Réplica de un repuesto real con 2 variantes de tolerancia.
- [ ] _[Ciclo Físico]_ Probar encastre real y ajustar variables si hace falta.
- [ ] **Cierre Módulo 2:** Commit de repuesto validado.

## Módulo 3: Carcasas Electrónicas y Ergonomía (`modulos/03-carcasas-ergonomia/`)

- [x] Uso de BOSL2 (`cuboid` con chaflanes/redondeos, _snap-fits_, postes para tornillos e insertos _heat-set_).
- [ ] Ciencia de materiales: Cuándo migrar de PLA a PETG, ASA (calor/UV exterior) o TPU (flexible). Elección de boquillas.
- [x] Programar **Batch #3**: Prototipo de carcasa ergonómica para microcontrolador / módulo de teclado (alojamiento de PCB, recorte USB-C, tapa a presión o tornillos).
- [ ] _[Ciclo Físico]_ Validar ergonomía, cierre de tapa y calce.
- [ ] **Cierre Módulo 3:** Commit de carcasa prototipo.

## Módulo 4: Mecanismos, Engranajes y Bibliotecas (`modulos/04-mecanismos/`)

- [ ] Integración de bibliotecas externas (engranajes involutos, roscas métricas, bisagras _print-in-place_).
- [ ] Programar **Batch #4**: Mecanismo articulado funcional o tren de engranajes simple.
- [ ] _[Ciclo Físico]_ Evaluar holguras móviles y fricción.
- [ ] **Cierre Módulo 4:** Commit de mecanismo funcional.

## Módulo 5: Matrices y Moldes para Vaciado (`modulos/05-moldes-vaciado/`)

- [ ] Diseño de moldes negativos de 2 mitades con `difference()`, llaves de alineación, bebederos y respiraderos.
- [ ] Programar **Batch #5**: Molde rígido para vaciado de silicona RTV (piezas flexibles/goma) o resina.
- [ ] _[Ciclo Físico]_ Realizar prueba de vaciado y desmolde.
- [ ] **Cierre Módulo 5:** Commit de matriz validada.

## Módulo 6: Fotogrametría Móvil + CAD Híbrido (`modulos/06-fotogrametria/`)

- [ ] Captura de superficie curva compleja con smartphone (Kiri Engine / Polycam) y escalado exacto.
- [ ] Importación de malla `.stl` en OpenSCAD (`import()`) y modelado paramétrico acoplado encima.
- [ ] Programar **Batch #6**: Adaptador curvo a medida sobre superficie escaneada.
- [ ] _[Ciclo Físico]_ Prueba de montaje final.
- [ ] **Cierre Módulo 6:** Commit de graduación del curso.
