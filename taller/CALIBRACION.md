# Registro de Calibración Física de la Impresora

Evidencia de calibración: medidas reales, fecha y decisión tomada tras cada intento de calibración.

> **SPOT:** los valores que usan los diseños viven en `lib/perfiles.scad`. Este archivo registra **la evidencia** que justifica cada valor; si cambia una medida, se actualizan ambos en el mismo commit.

## Perfil 1: PLA Estándar (Boquilla 0.4 mm)

- **Impresora:** Creality SPARKX i7
- **Estado:** Calibrado con la orden OI-001 (2026-12-02)
- **Holgura recomendada para encastre deslizante (eje en agujero):** `0.25 mm` (`0.25 mm` entra bien; `0.30 mm` entra suave)
- **Holgura recomendada para encastre a presión (firme):** `0.20 mm` (`0.15 mm` no entra; `0.20 mm` entra a presión firme)
- **Ángulo máximo de voladizo sin soportes:** `55°` (`30°`, `45°`, `55°` limpios; `65°` falla)
- **Precisión dimensional medida (bloque `20 × 20 × 10 mm`):** `20.01 × 20.02 × 10.06 mm` (`+0.01 / +0.02 / +0.06 mm`)
- **Notas de impresión:** Filamento PLA marca 3n3 · `21.03 g` · `1 h 03 min` · Puente horizontal de `20 mm` OK con pandeo muy leve.

---

## Perfil 2: PETG Funcional — Creality SPARKX i7 *(Pendiente de calibración)*

- **Objetivo:** Pruebas funcionales en manillar (vibración, flexibilidad de *snap-fit* y resistencia mecánica) a `0.12–0.20 mm`.
- **Estado:** Pendiente de primer ciclo físico.
- **Holgura deslizante / a presión:** `___ mm` / `___ mm`
- **Temperatura boquilla / cama:** `___ °C` / `___ °C` (usar laca/pegamento o lámina PEI texturada para evitar sobre-adhesión).

---

## Perfil 3: ASA Estructural — Impresora Cerrada tipo Creality K2 *(Hoja de ruta Piloto)*

- **Objetivo:** Lote piloto (20–50 unid.) para intemperie (estabilidad térmica al sol `> 95 °C`, resistencia UV, post-procesado opcional con vapor de acetona).
- **Estado:** En espera de impresora cerrada (Creality K2).
- **Contracción esperada:** `~0.4–0.7 %` (requiere compensación dimensional en `lib/perfiles.scad` e insertos *heat-set* M2/M2.5).

---

## Perfil 4: TPU Flexible (95A / 85A) — Impresora Cerrada tipo Creality K2 *(Hoja de ruta Piloto)*

- **Objetivo:** Membrana única de botonera + sello perimetral (`0.8–1.2 mm` en zona de flexión), banda antideslizante para manillar y pasacables *strain relief* USB.
- **Estado:** En espera de impresora cerrada (Creality K2) y pruebas de extrusión directa.
- **Parámetros críticos a calibrar:** Retracción mínima/nula, velocidad baja (`20–30 mm/s`), tolerancia de encastre contra carcasa ASA.
