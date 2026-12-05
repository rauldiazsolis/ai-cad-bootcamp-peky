# Proyecto control-bici

<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->

| | |
| :--- | :--- |
| **Proyecto** | `control-bici` · Control remoto para manillar de bicicleta (producto) |
| **Objetivo** | Botonera de 3 botones para controlar el celular desde el manillar, en dos variantes (con batería BLE y Slim USB-C), hasta un lote piloto en ASA + TPU. |
| **Fase actual** | **EVT** desde 2026-12-03 |

### Fases

| Fase | Desde | Evidencia |
| :--- | :--- | :--- |
| POC | 2026-12-02 | Diseño inicial (pasos 1–4 en git) y primera cama, rechazada por el slicer (OI-003). |
| EVT | 2026-12-03 | Primera versión numerada con la malla corregida (1.2) enviada al operador (OI-004). |

### Productos

| Producto | Versión vigente | Ficha |
| :--- | :--- | :--- |
| Control remoto BLE para manillar (con batería) | `1.3.1` (publicada) | [control-bici](productos/control-bici/README.md) |
| Control remoto Slim USB-C (sin batería) | `1.0.1` (publicada) | [control-bici-slim](productos/control-bici-slim/README.md) |

### Órdenes de impresión

| Orden | Estado | Objetivo |
| :--- | :--- | :--- |
| [OI-003](ordenes/OI-003-control-bici-v1.1/README_IMPRESION.md) | ❌ Último intento fallido | Primer prototipo físico del control: calce de electrónica, snap-fit y ergonomía. |
| [OI-004](ordenes/OI-004-control-bici-v1.2/README_IMPRESION.md) | ⏳ Pendiente de impresión | Prototipo del control con la malla corregida (1.2). |
| [OI-005](ordenes/OI-005-control-bici-v1.3/README_IMPRESION.md) | ⏳ Pendiente de impresión | Prototipo 1.3: validar snap-fit, recorrido de botones con keycaps centrados, calce de dummies y ergonomía en la bici. |
| [OI-006](ordenes/OI-006-control-bici-slim-v1.0/README_IMPRESION.md) | ⏳ Pendiente de impresión | Prototipo Slim 1.0: validar el perfil delgado, el calce del ESP32-C3 y el acceso al USB-C. |

<!-- catalogo:fin -->

## Requisitos

- Tres botones accionables con el pulgar sin soltar el puño.
- Montaje y desmontaje sin herramientas (cola de milano sobre una montura fija al manillar).
- Dos variantes: **con batería** (ESP32-C3 SuperMini + LiPo 402030, BLE) y **Slim** (sin batería, USB-C OTG del celular).
- Uso exterior a mediano plazo: material final resistente a sol y lluvia (ASA + sellos en TPU).

## Criterio de salida de EVT (para pasar a DVT)

- [ ] Imprimir y armar la 1.3 (OI-005) y la Slim 1.0 (OI-006) con los dummies.
- [ ] *Snap-fit* de la tapa: entra con presión, hace clic y no se abre al agitar.
- [ ] Recorrido de los 3 botones con keycaps centrados, sin trabarse.
- [ ] Cola de milano: entra sin forzar y no queda suelta (unificar la montura entre variantes, ver deuda).
- [ ] Electrónica real adentro: ESP32-C3 conectado y respondiendo por BLE o USB.
- [ ] Prueba de ergonomía montado en la bici.

## Decisiones

- Inclinación ergonómica hacia el ciclista y botonera desplazada hacia atrás (detalle en las fichas de producto).
- Las dos variantes comparten los componentes de [`comun/`](comun/), importados de `lib/@1.0.0` (lista en el catálogo, campo `importados`). Se adaptan acá sin afectar a `lib/`; lo que sirva a otros proyectos se propone como candidato.
- Perfiles congelados en [`proceso/perfiles.scad`](proceso/perfiles.scad) (`taller/perfiles.scad@1.0.0`).
- El rediseño v2 (`v2/control_bici_core.scad`: insertos M2, membrana TPU, lote piloto) queda en borrador hasta validar EVT.

## Riesgos y pendientes

- **Montura distinta entre variantes** (juego del riel `0.15` / `0.05 mm`): unificar después de probar el encastre real.
- Las camas OI-005 y OI-006 imprimen dummies definidos dentro del `.scad` viejo, no los de `lib/`.
- Electrónica y firmware todavía no forman parte del repositorio (carpeta `electronica/` cuando haya PCB o cableado definido).
