#!/usr/bin/env python3
"""Exporta un .scad a Binary STL (+ preview PNG opcional) y verifica el resultado.

Multiplataforma (Windows / Linux / macOS). Busca OpenSCAD en este orden:
    1. --openscad <ruta>
    2. variable de entorno OPENSCAD
    3. rutas de instalación habituales (Nightly primero)
    4. PATH (openscad.com / openscad)

Usa el backend Manifold si la versión instalada lo soporta.

Ejemplos:
    python scripts/export.py proyectos/tapa-salero/productos/tapa-salero/tapa_salero.scad -o …/stl/tapa_v1.0.stl
    python scripts/export.py pieza.scad -o salida.stl -D perfil_material=PETG_04 --preview preview.png
"""

from __future__ import annotations

import argparse
import os
import platform
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_stl  # noqa: E402

RUTAS_HABITUALES = {
    "Windows": [
        r"C:\Program Files\OpenSCAD (Nightly)\openscad.com",
        r"C:\Program Files\OpenSCAD\openscad.com",
    ],
    "Darwin": [
        "/Applications/OpenSCAD (Nightly).app/Contents/MacOS/OpenSCAD",
        "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD",
    ],
    "Linux": [],
}

# Cámara del preview: translate x,y,z · rot x,y,z · distancia
CAMARA_PREVIEW = "0,0,0,55,0,25,240"
TAMANO_PREVIEW = "1200,720"


def encontrar_openscad(explicita: str | None) -> str:
    candidatos = [explicita, os.environ.get("OPENSCAD")]
    candidatos += RUTAS_HABITUALES.get(platform.system(), [])
    candidatos += [shutil.which("openscad.com"), shutil.which("openscad")]
    for c in candidatos:
        if c and Path(c).exists():
            return c
    sys.exit("No se encontró OpenSCAD. Instalarlo o definir la variable OPENSCAD (ver CHEATSHEET.md §1).")


def soporta_manifold(openscad: str) -> bool:
    salida = subprocess.run([openscad, "--help"], capture_output=True, text=True)
    return "--backend" in (salida.stdout + salida.stderr)


def ejecutar(cmd: list[str], necesita_display: bool = False) -> None:
    if necesita_display and platform.system() == "Linux" and not os.environ.get("DISPLAY"):
        xvfb = shutil.which("xvfb-run")
        if xvfb:
            cmd = [xvfb, "-a"] + cmd
    print("$ " + " ".join(cmd))
    r = subprocess.run(cmd)
    if r.returncode != 0:
        sys.exit(f"OpenSCAD terminó con código {r.returncode}")


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("scad", type=Path)
    p.add_argument("-o", "--output", type=Path, help="STL de salida (por defecto, junto al .scad con el mismo nombre)")
    p.add_argument("-D", dest="defines", action="append", default=[], metavar="VAR=VALOR",
                   help="sobrescribir una variable (repetible). Los textos van sin comillas: -D perfil_material=PLA_04")
    p.add_argument("--preview", type=Path, help="generar además un PNG de vista previa")
    p.add_argument("--openscad", help="ruta al ejecutable de OpenSCAD")
    p.add_argument("--no-check", action="store_true", help="omitir la verificación del STL")
    p.add_argument("--solo-preview", action="store_true", help="generar solo el PNG (sin STL), p. ej. la imagen del producto")
    args = p.parse_args()

    if not args.scad.exists():
        sys.exit(f"No existe {args.scad}")
    openscad = encontrar_openscad(args.openscad)
    backend = ["--backend=manifold"] if soporta_manifold(openscad) else []
    if not backend:
        print("Aviso: esta versión de OpenSCAD no soporta Manifold; se usa CGAL (más lento, misma geometría).")

    defines = []
    for d in args.defines:
        var, _, valor = d.partition("=")
        es_numero = valor.replace(".", "", 1).lstrip("-").isdigit() or valor in ("true", "false")
        defines += ["-D", f"{var}={valor}" if es_numero else f'{var}="{valor}"']

    salida = args.output or args.scad.with_suffix(".stl")
    if args.solo_preview and not args.preview:
        sys.exit("--solo-preview requiere --preview <archivo.png>")
    if not args.solo_preview:
        ejecutar([openscad, *backend, "--export-format", "binstl", *defines, "-o", str(salida), str(args.scad)])

    if args.preview:
        ejecutar([openscad, *backend, *defines, f"--imgsize={TAMANO_PREVIEW}", "--autocenter", "--viewall",
                  f"--camera={CAMARA_PREVIEW}", "--projection=p", "--colorscheme=Cornfield",
                  "-o", str(args.preview), str(args.scad)], necesita_display=True)

    if args.no_check or args.solo_preview:
        return 0
    return check_stl.cmd_check([salida])


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
