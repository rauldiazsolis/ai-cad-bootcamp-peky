#!/usr/bin/env python3
"""Componentes de lib/ ↔ proyectos (METODO.md §4): importar una copia con origen y compararla.

Uso:
    python scripts/lib.py importar lib/electronica/esp32_c3.scad --proyecto control-bici [--destino comun]
        Copia el componente al proyecto (por omisión a comun/), registra el origen en la
        cabecera y en catalogo.json (proyectos[].importados) y reapunta el include de
        perfiles a la copia congelada del proyecto (proceso/perfiles.scad).
        Si ya existía una copia, la reemplaza (reimportar = adoptar una versión nueva).

    python scripts/lib.py publicar proyectos/control-bici/comun/keycap.scad --categoria botoneras \
            --version 1.0.0 --motivo "…" [--id keycap] [--estado candidato]
        Publica un componente de un proyecto en lib/<categoria>/ (cabecera "publicado desde",
        perfiles de lib, STL de referencia) y lo registra en el catálogo. Si venía de la lista
        de candidatos, lo marca como publicado. Lo publicado no se pisa: la versión debe crecer.

    python scripts/lib.py deprecar lib/electronica/esp32_c3.scad --version 1.0.0 \
            --motivo "…" [--reemplazo 1.1.0]
        Marca una versión como deprecada (no se borra; importarla da aviso).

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
            nota = next((v.get("notas", "") for v in comp["versiones"] if v["version"] == version), "")
            print(f"  ! {origen}@{version} está deprecada. {nota}")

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


def _guardar(cat: dict) -> None:
    catalogo.CATALOGO.write_text(json.dumps(cat, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def cmd_publicar(ruta: str, categoria: str, version: str | None, motivo: str, cid: str | None, estado: str) -> int:
    import subprocess
    cat = catalogo.cargar()
    src = RAIZ / ruta
    if not src.exists():
        sys.exit(f"No existe {ruta}")
    pr = next((p for p in cat["proyectos"] if ruta.startswith(p["carpeta"] + "/")), None)
    if not pr or pr["tipo"] == "biblioteca":
        sys.exit("Se publica desde un proyecto de producto o de taller")
    texto = src.read_text(encoding="utf-8")
    externos = [m for m in catalogo.RE_INCLUDE.findall(texto) if not m.startswith("BOSL2/") and not m.endswith("perfiles.scad")]
    if externos:
        sys.exit(f"El componente debe ser autocontenido; incluye: {', '.join(externos)}")
    version = version or version_de(texto)
    cid = cid or src.stem.replace("_", "-")
    destino = RAIZ / "lib" / categoria / src.name
    comp = next((c for c in cat["componentes"] if c["id"] == cid), None)
    if comp and catalogo.semver(version) <= catalogo.semver(comp["versiones"][-1]["version"]):
        sys.exit(f"lib/ ya tiene {cid}@{comp['versiones'][-1]['version']}: la versión publicada debe ser mayor")

    fecha = datetime.date.today().isoformat()
    lineas = [l for l in texto.splitlines(keepends=True) if not l.startswith("// origen: ") and "lib/ no se entera" not in l]
    nuevo = "".join(lineas)
    nuevo = RE_PERFILES.sub("include <../perfiles.scad>", nuevo)
    nuevo = RE_VERSION.sub(f'version = "{version}";', nuevo, count=1) if RE_VERSION.search(nuevo) else nuevo
    nuevo = re.sub(r"^// ={10,}\n", lambda m: m.group(0) + f"// publicado desde {ruta} (proyecto {pr['id']}) el {fecha}\n", nuevo, count=1)
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(nuevo, encoding="utf-8")

    mayor, menor, _ = catalogo.semver(version)
    stl = RAIZ / "lib" / categoria / "stl" / f"{cid}_v{mayor}.{menor}.stl"
    stl.parent.mkdir(parents=True, exist_ok=True)
    r = subprocess.run([sys.executable, str(Path(__file__).parent / "export.py"), str(destino), "-o", str(stl)])
    if r.returncode != 0:
        sys.exit("El export o check_stl falló: no se registra la publicación")

    entrada = {"version": version, "estado": estado, "fecha": fecha, "motivo": motivo, "stl": stl.relative_to(RAIZ).as_posix()}
    if comp:
        comp["versiones"].append(entrada)
        comp["scad"] = destino.relative_to(RAIZ).as_posix()
    else:
        cat["componentes"].append({"id": cid, "nombre": cid, "categoria": categoria,
                                   "scad": destino.relative_to(RAIZ).as_posix(), "versiones": [entrada]})
    for cand in pr.get("candidatos", []):
        if cand["ruta"] == ruta:
            cand["publicado_como"] = f"{destino.relative_to(RAIZ).as_posix()}@{version}"
    _guardar(cat)
    print(f"  + publicado {destino.relative_to(RAIZ)}@{version} ({estado})")
    return 0


def cmd_deprecar(origen: str, version: str, motivo: str, reemplazo: str | None) -> int:
    cat = catalogo.cargar()
    comp = next((c for c in cat["componentes"] if c["scad"] == origen), None)
    if not comp:
        sys.exit(f"{origen} no es un componente del catálogo")
    v = next((x for x in comp["versiones"] if x["version"] == version), None)
    if not v:
        sys.exit(f"{comp['id']} no tiene la versión {version}")
    v["estado"] = "deprecada"
    v["notas"] = f"Deprecada: {motivo}" + (f" Reemplazo: {reemplazo}." if reemplazo else "")
    _guardar(cat)
    usos = [(p["id"], i["ruta"]) for p in cat["proyectos"] for i in p.get("importados", [])
            if i["origen"] == origen and i["version"] == version]
    print(f"  ⊘ {comp['id']}@{version} deprecada" + (f" (reemplazo {reemplazo})" if reemplazo else ""))
    for pid, ruta in usos:
        print(f"    ! {pid} la usa en {ruta}: sigue funcionando; reimportar cuando decida")
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pi = sub.add_parser("importar")
    pi.add_argument("origen")
    pi.add_argument("--proyecto", required=True)
    pi.add_argument("--destino", default="comun", help="carpeta dentro del proyecto (por omisión comun)")
    pp = sub.add_parser("publicar")
    pp.add_argument("ruta")
    pp.add_argument("--categoria", required=True)
    pp.add_argument("--version")
    pp.add_argument("--motivo", required=True)
    pp.add_argument("--id", dest="cid")
    pp.add_argument("--estado", default="publicada", choices=["candidato", "publicada"])
    pk = sub.add_parser("deprecar")
    pk.add_argument("origen")
    pk.add_argument("--version", required=True)
    pk.add_argument("--motivo", required=True)
    pk.add_argument("--reemplazo")
    pd = sub.add_parser("diff")
    pd.add_argument("--proyecto", required=True)
    args = p.parse_args()
    if args.cmd == "importar":
        return cmd_importar(args.origen, args.proyecto, args.destino)
    if args.cmd == "publicar":
        return cmd_publicar(args.ruta, args.categoria, args.version, args.motivo, args.cid, args.estado)
    if args.cmd == "deprecar":
        return cmd_deprecar(args.origen, args.version, args.motivo, args.reemplazo)
    return cmd_diff(args.proyecto)


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
