# 🛠️ AI CAD Bootcamp: OpenSCAD + Impresión 3D

Un entorno de aprendizaje práctico, modular y versionado en Git para dominar el **Diseño CAD Programático con OpenSCAD** asistido por agentes de IA (**Claude Code**, **Gemini**, **GPT**) dentro de un IDE moderno.

Diseñado para adaptarse automáticamente tanto a **programadores** como a **principiantes sin experiencia en código**, optimizando las pruebas físicas mediante ciclos de impresión agrupados (_Batch-Driven Learning_).

---

## 🧠 ¿Cómo funciona este repositorio?

Este proyecto funciona como una máquina de estados impulsada por archivos Markdown que tu asistente de IA lee y actualiza en cada sesión:

- **`CLAUDE.md`**: Contiene las reglas del mentor, el protocolo de adaptación pedagógica y las instrucciones para cerrar etapas con commits semánticos.
- **`PERFIL.md`**: Define tu experiencia técnica, software, impresora 3D y logística de impresión.
- **`SYLLABUS.md`**: Checklist interactivo del curso (desde la configuración inicial hasta moldes para vaciado y fotogrametría híbrida).
- **`CALIBRACION.md`**: Base de conocimiento física donde se registran las tolerancias reales medidas con calibre tras cada tanda de impresión.

---

## 🚀 Cómo empezar (en 3 pasos)

### 1. Crea tu repositorio desde esta plantilla

Haz clic en **"Use this template"** -> **"Create a new repository"** en GitHub y clónalo en tu computadora:

```bash
git clone https://github.com
cd ai-cad-bootcamp
```

### 2. Abre el proyecto en tu IDE con agente IA

Abre la carpeta en tu editor favorito (ej. **Antigravity IDE**, **VS Code** con Claude Code, **Cursor**, etc.) e inicia una sesión con el asistente.

### 3. Inicia tu Onboarding

Escribe el siguiente prompt en el chat de tu IDE:

> _"Lee `CLAUDE.md` y `PERFIL.md`. Hagamos mi onboarding para configurar mi perfil y adaptar el programa del curso."_

La IA te hará 5 preguntas breves, completará tu `PERFIL.md`, ajustará el `SYLLABUS.md` a tus objetivos reales y te guiará paso a paso desde el **Módulo 0**.

---

## 🔄 Flujo de trabajo en cada sesión

1. **Al iniciar:** Dile a la IA _"Leamos el estado del curso y continuemos"_.
2. **Durante el módulo:** Escribe código paramétrico `.scad` junto con la IA, previsualiza en tiempo real en **OpenSCAD** y exporta tus placas `.STL`.
3. **Al terminar el día o enviar piezas a imprimir:** Dile _"Cerremos esta etapa"_. La IA marcará los avances en `SYLLABUS.md`, actualizará `CALIBRACION.md` si evaluaste piezas físicas y te dará el comando `git commit` exacto para guardar tu progreso.

---

## 📦 Contenido del Programa Base

- **Módulo 0:** Configuración de entorno (IDE + OpenSCAD en modo visor + biblioteca **BOSL2**).
- **Módulo 1:** Sintaxis OpenSCAD, reglas de diseño FDM y placa de calibración de tolerancias.
- **Módulo 2:** Ingeniería inversa de repuestos (foto de referencia + medidas con calibre).
- **Módulo 3:** Carcasas electrónicas, encastres _snap-fit_, ergonomía y ciencia de materiales (PLA, PETG, ASA, TPU).
- **Módulo 4:** Mecanismos articulados, engranajes y uso de bibliotecas estándar.
- **Módulo 5:** Matrices y moldes negativos de 2 partes para vaciado (silicona RTV / resina).
- **Módulo 6:** Fotogrametría móvil + modelado híbrido sobre mallas escaneadas.
