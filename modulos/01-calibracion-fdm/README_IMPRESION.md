# Instrucciones de Impresión — Batch #1 (Calibración FDM)

> **Descarga directa del STL:** [Descargar batch_01_calibracion.stl](https://raw.githubusercontent.com/rauldiazsolis/ai-cad-bootcamp-peky/main/modulos/01-calibracion-fdm/batch_01_calibracion.stl)

- **Archivo:** `batch_01_calibracion.stl` (~18–23 g PLA | ~35–55 min)
- **Impresora:** Creality SPARKX i7

## Parámetros para el Slicer (Creality Print / OrcaSlicer / PrusaSlicer)

- **Material:** PLA estándar
- **Boquilla:** 0.4 mm
- **Altura de capa:** `0.20 mm` (calidad estándar)
- **Paredes / Perímetros:** `3` líneas
- **Relleno (Infill):** `20%` (patrón Gyroid o Grid)
- **Soportes:** **DESACTIVADOS (NINGUNO)** — _Crítico: la torre de ángulos y el puente deben imprimirse al aire para medir el límite real de la impresora._
- **Detección por IA (Cámara SPARKX i7):** Desactivar temporalmente la **pausa automática por IA** (o dejar solo aviso). Los voladizos de `55°` y `65°` pueden soltar algún hilo leve por debajo de forma intencional para ver el límite de la máquina; no queremos que la impresora aborte sola antes de terminar.
- **Adherencia a cama (Brim / Raft):** **Ninguna** (usar solo Skirt si se desea purgar boquilla). Todas las piezas ya están apoyadas en `Z = 0` y tienen chaflán anti *elephant's foot*.
- **Orientación:** Tal como se importa el `.STL` (no rotar).

## Qué hacer al recibir las piezas

1. Probar el **perno de prueba** en los 6 agujeros (`10` = +0.10 mm ... `40` = +0.40 mm) para identificar:
   - Encastre **a presión** (firme, entra haciendo fuerza).
   - Encastre **deslizante** (entra suave sin juego excesivo).
2. Medir con el **calibre** el bloque `X>` (teórico `20.00 x 20.00 x 10.00 mm`) y el diámetro real del perno (teórico `8.00 mm`).
3. Inspeccionar por debajo los voladizos (`30`, `45`, `55`, `65`) y el puente de `20 mm` para anotar hasta qué ángulo imprime limpio sin soportes.

