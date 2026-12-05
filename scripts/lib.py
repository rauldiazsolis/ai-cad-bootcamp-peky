#!/usr/bin/env python3
"""Componentes de lib/ ↔ proyectos (METODO.md §4): importar una copia con origen y compararla.

Uso:
    python scripts/lib.py importar lib/electronica/esp32_c3.scad --proyecto control-bici [--destino comun]
        Copia el componente al proyecto (por omisión a comun/), registra el origen en la
        cabecera y en catalogo.json (proyectos[].importados) y reapunta el include de
        perfiles a la copia congelada del proyecto (proceso/perfiles.scad).
        Si ya existía una copia, la reemplaza (reimportar = adoptar una versión nueva).

    python scripts/lib.py diff --proyecto control-bici
        Compara cada copia importada contra su origen en lib/ (ignorando la cabecera y la
        ruta de perfiles): muestra si la copia fue adaptada y si lib/ tiene una versión
        más nueva.
"""

from __future__ import annotations

import argparse
import datetime
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import catalogo  # noqa: E402

RAIZ = catalogo.RAIZ
RE_VERSION = re.compile(r'^\s*version\s*=\s*"(\d+\.\d+\.\d+)"\s*;', re.M)
RE_PERFILES = re.compile(r"include <[^>]*perfiles\.scad>")
CABECERA = "// origen: {origen}@{version} (importado {fecha})\n// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).\n"


def version_de(texto: str) -> str:
    m = RE_VERSION.search(texto)
    if not m:
        sys.exit("El componente no declara `version = \"X.Y.Z\";` en /* [Hidden] */")
    return m.group(1)


def normalizar(texto: str) -> list[str]:
    """Quita la cabecera de origen y unifica la ruta de perfiles para comparar copia y origen."""
    lineas = [l for l in texto.splitlines() if not l.startswith("// origen: ") and "lib/ no se entera" not in l]
    return [RE_PERFILES.sub("include <perfiles.scad>", l) for l in lineas]


def cmd_importar(origen: str, proyecto: str, destino: str) -> int:
    cat = catalogo.cargar()
    pr = next((p for p in cat["proyectos"] if p["id"] == proyecto), None)
    if not pr:
        sys.exit(f"No existe el proyecto {proyecto}")
    src = RAIZ / origen
    if not src.exists() or not origen.startswith("lib/"):
        sys.exit(f"{origen}: debe ser un archivo de lib/")
    texto = src.read_text(encoding="utf-8")
    version = version_de(texto)
    comp = next((c for c in cat["componentes"] if c["scad"] == origen), None)
    if comp:
        est = next((v["estado"] for v in comp["versiones"] if v["version"] == version), None)
        if est == "deprecada":
            print(f"  ! {origen}@{version} está deprecada: revisar el reemplazo antes de usarla")

    carpeta = RAIZ / pr["carpeta"] / destino
    dst = carpeta / src.name
    perfiles = RAIZ / pr["carpeta"] / "proceso" / "perfiles.scad"
    if not perfiles.exists():
        sys.exit(f"El proyecto {proyecto} no tiene proceso/perfiles.scad (congelar perfiles primero)")
    rel_perfiles = Path(*[".."] * len(dst.parent.relative_to(perfiles.parent.parent).parts), "proceso", "perfiles.scad")

    fecha = datetime.date.today().isoformat()
    nuevo = RE_PERFILES.sub(f"include <{rel_perfiles.as_posix()}>", texto)
    nuevo = re.sub(r"^// ={10,}\n", lambda m: m.group(0) + CABECERA.format(origen=origen, version=version, fecha=fecha), nuevo, count=1)
    carpeta.mkdir(parents=True, exist_ok=True)
    reemplaza = dst.exists()
    dst.write_text(nuevo, encoding="utf-8")

    ruta = dst.relative_to(RAIZ).as_posix()
    imps = [i for i in pr.get("importados", []) if i["ruta"] != ruta]
    imps.append({"origen": origen, "version": version, "ruta": ruta, "fecha": fecha})
    pr["importados"] = imps
    catalogo.CATALOGO.write_text(json.dumps(cat, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"  {'↻ reimportado' if reemplaza else '+ importado'} {origen}@{version} → {ruta}")
    return 0


def cmd_diff(proyecto: str) -> int:
    cat = catalogo.cargar()
    pr = next((p for p in cat["proyectos"] if p["id"] == proyecto), None)
    if not pr:
        sys.exit(f"No existe el proyecto {proyecto}")
    for imp in pr.get("importados", []):
        if not imp["origen"].startswith("lib/"):
            continue
        copia = (RAIZ / imp["ruta"]).read_text(encoding="utf-8")
        actual = (RAIZ / imp["origen"]).read_text(encoding="utf-8")
        v_lib = version_de(actual)
        dif = list(difflib.unified_diff(normalizar(actual), normalizar(copia), "lib", "proyecto", lineterm="", n=1))
        estado = "adaptada en el proyecto" if dif else "igual al origen"
        nueva = f" · lib/ tiene {v_lib} (importada {imp['version']})" if catalogo.semver(v_lib) > catalogo.semver(imp["version"]) else ""
        print(f"  {imp['ruta']}: {estado}{nueva}")
        if dif and catalogo.semver(v_lib) == catalogo.semver(imp["version"]):
            for linea in dif[2:12]:
                print("      " + linea)
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pi = sub.add_parser("importar")
    pi.add_argument("origen")
    pi.add_argument("--proyecto", required=True)
    pi.add_argument("--destino", default="comun", help="carpeta dentro del proyecto (por omisión comun)")
    pd = sub.add_parser("diff")
    pd.add_argument("--proyecto", required=True)
    args = p.parse_args()
    if args.cmd == "importar":
        return cmd_importar(args.origen, args.proyecto, args.destino)
    return cmd_diff(args.proyecto)


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
