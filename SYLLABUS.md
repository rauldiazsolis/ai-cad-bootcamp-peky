# Programa y Checklist: CAD Programático con OpenSCAD + IA

## Estado Actual

- **Módulo activo:** Módulo 2 (Tapa de salero) y Módulo 3 · Etapa 1 (Familia Control Remoto Bici: Batch #3 y #3b) — Pendientes de ciclo físico en SPARKX i7
- **Batches pendientes de impresión:** Batch #2 (`batch_02_tapa_salero.stl`), Batch #3 (`batch_03_control_bici.stl` v1.3) y Batch #3b (`batch_03b_control_bici_slim.stl` v1.0)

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
- [x] Exportar `.stl` y redactar `README_IMPRESION.md` para el operador de impresión (reglas de *slicing* en `CHEATSHEET.md`: perímetros vs. relleno, capa adaptativa, *brim*, *ironing*, costura Z y división de placas).
- [x] _[Ciclo Físico]_ Recibir piezas, medir con calibre y registrar resultados en `CALIBRACION.md`.
- [x] **Cierre Módulo 1:** Commit de calibración completada.

## Módulo 2: Ingeniería Inversa de Repuestos (`modulos/02-ingenieria-inversa/`)

- [x] Flujo de trabajo: Foto ortogonal de referencia + toma de medidas críticas con calibre.
- [x] Modularización (`module`) separando encastres exactos de geometría estética.
- [x] Programar **Batch #2**: Réplica de un repuesto real con 2 variantes de tolerancia.
- [ ] _[Ciclo Físico]_ Probar encastre real y ajustar variables si hace falta.
- [ ] **Cierre Módulo 2:** Commit de repuesto validado.

## Módulo 3: Carcasas Electrónicas, Ergonomía y Producto Real (`modulos/03-carcasas-ergonomia/`)

Desarrollo en paralelo de dos productos sobre arquitectura paramétrica compartida: **Batch #3 (Control Remoto Inalámbrico BLE)** con ESP32-C3 SuperMini + LiPo 402030 (recarga USB-C) y **Batch #3b (Control Remoto *Slim* USB-C)** sin batería interna.

### Etapa 1 — Prototipado Rápido en PLA (`v1.x` · Creality SPARKX i7)
- [x] Uso de BOSL2 (`cuboid` con chaflanes/redondeos, _snap-fits_, cola de milano) y *dummies* paramétricos de electrónica (ESP32-C3, LiPo 402030, *switches* `6×6 mm`).
- [x] Programar **Batch #3 (`v1.3`)** y **Batch #3b (`v1.0`)**: carcasas inclinadas, bandeja porta-*switches*, *keycaps* centrados y montura de manillar.
- [ ] _[Ciclo Físico PLA]_ Validar ergonomía, cierre *snap-fit*, calce de *dummies* y recorrido de botones en `0.20 mm`.

### Etapa 2 — Rediseño Orgánico, Materiales y Lote Piloto (`v2.0` · 20–50 unid.)
- [ ] **Arquitectura compartida (`lib/`):** Unificar *core* paramétrico entre Batch #3 (Batería) y #3b (*Slim* USB), sumando *standoffs* de PCB y canal/pasacables de alivio de tensión (*strain relief*) USB en #3b.
- [ ] **Estética orgánica y fijación:** Redondeos orgánicos con `BOSL2` (`cuboid`/`prismoid` o `hull()`/`minkowski()`), insertos metálicos roscados (*heat-set inserts* M2/M2.5) y banda antideslizante en TPU/silicona para manillar (#3).
- [ ] **Membrana única en TPU:** Reemplazar tapa + *keycaps* sueltos por una sola pieza superior de TPU (`0.8–1.2 mm` sobre *switches*, relieves táctiles y labio perimetral estanco).
- [ ] **Ciencia de materiales y tandas:** Pruebas funcionales en **PETG** (`0.12–0.20 mm`, SPARKX i7) → Lote piloto (20–50 unid., sin *dummies*) en **ASA** + **TPU 95A/85A** (impresora cerrada tipo Creality K2), separando Tanda A (estructura) y Tanda B (interfaz/estética) en placas homogéneas.
- [ ] **Cierre Módulo 3:** Commit de familia de productos validada.

## Módulo 4: Mecanismos, Engranajes y Bibliotecas (`modulos/04-mecanismos/`)

- [ ] Integración de bibliotecas externas (engranajes involutos, roscas métricas, bisagras _print-in-place_).
- [ ] Programar **Batch #4**: Mecanismo articulado funcional o tren de engranajes simple.
- [ ] _[Ciclo Físico]_ Evaluar holguras móviles y fricción.
- [ ] **Cierre Módulo 4:** Commit de mecanismo funcional.

## Módulo 5: Matrices y Moldes para Vaciado (`modulos/05-moldes-vaciado/`)

- [ ] Diseño de moldes negativos de 2 mitades con `difference()`, llaves de alineación, bebederos y respiraderos.
- [ ] Criterios de transición a matricería e inyección industrial: ángulos de desmolde (`1°–2°`), espesores de pared uniformes y punto de equilibrio económico (`~1.000+` unidades).
- [ ] Programar **Batch #5**: Molde rígido para vaciado de silicona RTV (piezas flexibles/goma) o resina.
- [ ] _[Ciclo Físico]_ Realizar prueba de vaciado y desmolde.
- [ ] **Cierre Módulo 5:** Commit de matriz validada.

## Módulo 6: Fotogrametría Móvil + CAD Híbrido (`modulos/06-fotogrametria/`)

- [ ] Captura de superficie curva compleja con smartphone (Kiri Engine / Polycam) y escalado exacto.
- [ ] Importación de malla `.stl` en OpenSCAD (`import()`) y modelado paramétrico acoplado encima.
- [ ] Programar **Batch #6**: Adaptador curvo a medida sobre superficie escaneada.
- [ ] _[Ciclo Físico]_ Prueba de montaje final.
- [ ] **Cierre Módulo 6:** Commit de graduación del curso.
