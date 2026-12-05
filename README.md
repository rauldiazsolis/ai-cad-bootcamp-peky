# AI CAD Bootcamp — Diseño CAD Programático + Fabricación FDM

Repositorio de trabajo para diseñar, versionar, fabricar y validar piezas reales con **OpenSCAD + BOSL2**, asistido por agentes de IA (Claude Code, Gemini, etc.). Nació como curso y evolucionó a **método de trabajo**: los productos reales mandan y el aprendizaje se intercala cuando hace falta.

**Catálogo web:** [rauldiazsolis.github.io/ai-cad-bootcamp-peky](https://rauldiazsolis.github.io/ai-cad-bootcamp-peky/)

---

## Cómo está organizado

| Documento | Rol |
| :--- | :--- |
| [`METODO.md`](METODO.md) | **Normativo.** Vocabulario (componente, pieza, producto, orden de impresión, cama, intento), SemVer físico, fuentes de verdad (SPOT), ciclo de vida, Git. |
| [`CLAUDE.md`](CLAUDE.md) | Reglas del agente mentor y reglas de generación OpenSCAD. |
| [`PERFIL.md`](PERFIL.md) | Experiencia, entorno, impresora y logística del estudiante. |
| [`taller/CALIBRACION.md`](taller/CALIBRACION.md) | Evidencia de calibración física por material e impresora. |
| [`SYLLABUS.md`](SYLLABUS.md) | Mapa de temas de aprendizaje y dónde se aplicó cada uno. |
| [`CHEATSHEET.md`](CHEATSHEET.md) | Referencia rápida: instalación, convenciones `.scad`, reglas FDM y de *slicing*. |

Proyectos y fases: [`METODO.md §3`](METODO.md#3-proyectos-y-fases-objetivo). Componentes (importar, adaptar, candidatear, publicar): [`§4`](METODO.md#4-componentes-importar-adaptar-candidatear-publicar-objetivo). Fuentes de verdad y estructura: [`§6–7`](METODO.md#6-fuentes-de-verdad-mapa-spot).

---

## Ciclo de trabajo

```
Diseño (.scad) ─► Publicación (STL + versión + tag) ─► Orden (camas) ─► Intento ─► Validación
       ▲                                                                                        │
       └──────────────────────────── nueva versión con motivo ◄─────────────────────────────────┘
```

Cada paso tiene su *Definition of Done* en [`METODO.md §8`](METODO.md#8-ciclo-de-una-versión).

---

## Usar este repositorio como plantilla

1. **Crear el repositorio:** en GitHub, *Use this template* → *Create a new repository*, y clonarlo:
   ```bash
   git clone https://github.com/<tu-usuario>/<tu-repo>.git
   cd <tu-repo>
   ```
2. **Abrir en el IDE con agente** (Claude Code, Antigravity, VS Code, Cursor…).
3. **Onboarding:** pedir al agente
   > _"Lee `CLAUDE.md` y hagamos mi onboarding."_

   El agente completa `PERFIL.md`, presenta el método y adapta la ruta de aprendizaje.

### En cada sesión

- **Al iniciar:** _"Leamos el estado y continuemos."_ El agente resume versiones en prueba, órdenes pendientes y siguiente paso.
- **Al recibir piezas impresas:** informar el resultado del intento; el agente lo registra, vuelca medidas a `taller/CALIBRACION.md` y abre una nueva versión si corresponde.
- **Siempre en ramas:** nada se commitea en `main`; todo entra por Pull Request.

---

## Requisitos

- [OpenSCAD](https://openscad.org/) (Nightly, backend Manifold) + [BOSL2](https://github.com/BelfrySCAD/BOSL2) — instalación en [`CHEATSHEET.md §1`](CHEATSHEET.md).
- Python 3.9+ para las herramientas de `scripts/` (sin dependencias externas).
- Calibre (pie de rey) y una impresora FDM (propia o con operador externo).
