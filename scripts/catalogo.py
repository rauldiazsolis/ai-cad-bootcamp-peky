#!/usr/bin/env python3
"""Herramientas de catalogo.json (fuente de verdad del estado de fabricación, METODO.md §4).

Uso:
    python scripts/catalogo.py validar [--stl] [--estricto]
        Valida referencias, archivos, versiones y consistencia de estados.
        --stl       además corre check_stl sobre cada STL referenciado.
        --estricto  los avisos también hacen fallar (para CI).

    python scripts/catalogo.py web [--check]
        Genera batches.json (formato de la web actual) desde catalogo.json.
        --check     no escribe; falla si batches.json está desactualizado.

    python scripts/catalogo.py estado
        Resumen: versiones vigentes, batches pendientes y validaciones abiertas.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CATALOGO = RAIZ / "catalogo.json"
BATCHES_WEB = RAIZ / "batches.json"

sys.path.insert(0, str(Path(__file__).resolve().parent))

ESTADOS_CON_STL = {"publicada", "en-prueba", "validada", "obsoleta"}
ESTADOS_INACTIVOS = {"descartada", "obsoleta"}
RE_SEMVER = re.compile(r"^\d+\.\d+\.\d+$")
RE_VERSION_SCAD = re.compile(r'^\s*version(?:_([a-z0-9_]+))?\s*=\s*"(\d+\.\d+\.\d+)"\s*;', re.M)


def semver(v: str) -> tuple[int, int, int]:
    return tuple(int(x) for x in v.split("."))  # type: ignore[return-value]


def cargar() -> dict:
    return json.loads(CATALOGO.read_text(encoding="utf-8"))


# --------------------------------------------------------------------------- derivaciones (sin estado guardado)

def estado_batch(b: dict) -> str:
    """pendiente · fallido · impreso · validado · ajustar (derivado de los intentos)."""
    if not b["intentos"]:
        return "pendiente"
    ultimo = b["intentos"][-1]
    if ultimo["resultado"] != "impreso":
        return "fallido"
    val = ultimo.get("validacion", {}).get("estado", "pendiente")
    return {"ok": "validado", "ajustar": "ajustar"}.get(val, "impreso")


def version_vigente(versiones: list[dict]) -> dict | None:
    activas = [v for v in versiones if v["estado"] not in ESTADOS_INACTIVOS | {"borrador"}]
    return max(activas, key=lambda v: semver(v["version"])) if activas else None


# --------------------------------------------------------------------------- validación

class Validador:
    def __init__(self) -> None:
        self.errores: list[str] = []
        self.avisos: list[str] = []

    def error(self, msg: str) -> None:
        self.errores.append(msg)

    def aviso(self, msg: str) -> None:
        self.avisos.append(msg)

    def archivo(self, ruta: str | None, donde: str) -> None:
        if ruta and not (RAIZ / ruta).exists():
            self.error(f"{donde}: no existe '{ruta}'")

    def unicos(self, items: list[dict], clave: str, donde: str) -> None:
        vistos = set()
        for it in items:
            if it[clave] in vistos:
                self.error(f"{donde}: '{it[clave]}' duplicado")
            vistos.add(it[clave])

    def versiones(self, versiones: list[dict], donde: str, lleva_stl: bool = True) -> None:
        nums = [v["version"] for v in versiones]
        for n in nums:
            if not RE_SEMVER.match(n):
                self.error(f"{donde}: versión inválida '{n}'")
                return
        if len(set(nums)) != len(nums):
            self.error(f"{donde}: versiones duplicadas")
        if nums != sorted(nums, key=semver):
            self.error(f"{donde}: versiones fuera de orden ascendente")
        for v in versiones:
            if "stl" in v:
                self.archivo(v["stl"], f"{donde}@{v['version']}")
                if v["estado"] not in ESTADOS_CON_STL:
                    self.aviso(f"{donde}@{v['version']}: estado '{v['estado']}' no debería tener STL")
                if v.get("stl"):
                    m = re.search(r"_v(\d+)\.(\d+)\.stl$", v["stl"])
                    mayor, menor, _ = semver(v["version"])
                    if m and (int(m[1]), int(m[2])) != (mayor, menor):
                        self.error(f"{donde}@{v['version']}: el nombre del STL no coincide con la versión")
            elif lleva_stl and v["estado"] in ESTADOS_CON_STL - {"obsoleta"}:
                self.aviso(f"{donde}@{v['version']}: '{v['estado']}' sin STL propio (pendiente de la migración, etapa 3)")

    def version_en_scad(self, scad: str, esperadas: dict[str | None, str], donde: str) -> None:
        """esperadas: {None: versión de producto/componente, 'pieza': versión de pieza}."""
        ruta = RAIZ / scad
        if not ruta.exists():
            return
        declaradas = {(m[1] or None): m[2] for m in RE_VERSION_SCAD.finditer(ruta.read_text(encoding="utf-8"))}
        if not declaradas:
            self.aviso(f"{donde}: '{scad}' no declara versión en /* [Hidden] */ (pendiente, etapa 4)")
            return
        for clave, esperada in esperadas.items():
            if clave in declaradas and declaradas[clave] != esperada:
                nombre = f"version_{clave}" if clave else "version"
                self.error(f"{donde}: {scad} declara {nombre} = {declaradas[clave]}, el catálogo dice {esperada}")


def validar(cat: dict, con_stl: bool) -> Validador:
    v = Validador()
    impresoras = {i["id"]: i for i in cat["impresoras"]}
    componentes = {c["id"]: c for c in cat["componentes"]}
    productos = {p["id"]: p for p in cat["productos"]}

    v.unicos(cat["impresoras"], "id", "impresoras")
    v.unicos(cat["componentes"], "id", "componentes")
    v.unicos(cat["productos"], "id", "productos")
    v.unicos(cat["batches"], "id", "batches")

    for c in cat["componentes"]:
        donde = f"componente {c['id']}"
        v.archivo(c["scad"], donde)
        v.versiones(c["versiones"], donde)
        vig = version_vigente(c["versiones"]) or c["versiones"][-1]
        v.version_en_scad(c["scad"], {None: vig["version"]}, donde)

    for p in cat["productos"]:
        donde = f"producto {p['id']}"
        v.archivo(p["scad"], donde)
        v.unicos(p["piezas"], "id", f"{donde} piezas")
        piezas = {pz["id"]: pz for pz in p["piezas"]}
        for pz in p["piezas"]:
            v.versiones(pz["versiones"], f"{donde}/{pz['id']}")
        v.versiones(p["versiones"], donde, lleva_stl=False)  # el producto es una composición
        for ver in p["versiones"]:
            v.archivo(ver.get("scad"), f"{donde}@{ver['version']}")
            for pieza, vp in ver.get("composicion", {}).items():
                if pieza not in piezas:
                    v.error(f"{donde}@{ver['version']}: la composición usa la pieza inexistente '{pieza}'")
                elif vp not in {x["version"] for x in piezas[pieza]["versiones"]}:
                    v.error(f"{donde}@{ver['version']}: {pieza}@{vp} no existe")
            if ver["estado"] not in ESTADOS_INACTIVOS | {"borrador"} and "composicion" not in ver:
                v.aviso(f"{donde}@{ver['version']}: versión activa sin composición")
        vig = version_vigente(p["versiones"])
        if vig:
            esperadas: dict[str | None, str] = {None: vig["version"]}
            for pieza, vp in vig.get("composicion", {}).items():
                esperadas[pieza] = vp
            v.version_en_scad(p["scad"], esperadas, donde)

    # estado esperado de cada versión según intentos
    esperado: dict[tuple, str] = {}
    for b in cat["batches"]:
        donde = f"batch {b['id']}"
        imp = impresoras.get(b["impresora"])
        if not imp:
            v.error(f"{donde}: impresora '{b['impresora']}' inexistente")
        elif b["perfil"] not in imp["perfiles"]:
            v.aviso(f"{donde}: perfil {b['perfil']} no figura en {imp['id']}")
        if b["stl"] is None and not b.get("notas"):
            v.error(f"{donde}: sin STL y sin nota que explique dónde está")
        for clave in ("stl", "preview", "readme"):
            v.archivo(b.get(clave), donde)

        for item in b["contenido"]:
            if "componente" in item:
                c = componentes.get(item["componente"])
                if not c:
                    v.error(f"{donde}: componente '{item['componente']}' inexistente")
                elif item["version"] not in {x["version"] for x in c["versiones"]}:
                    v.error(f"{donde}: {item['componente']}@{item['version']} no existe")
                continue
            p = productos.get(item["producto"])
            if not p:
                v.error(f"{donde}: producto '{item['producto']}' inexistente")
                continue
            if "pieza" in item:
                pz = next((x for x in p["piezas"] if x["id"] == item["pieza"]), None)
                if not pz:
                    v.error(f"{donde}: pieza '{item['producto']}/{item['pieza']}' inexistente")
                    continue
                vers = {x["version"] for x in pz["versiones"]}
                clave_ver = (p["id"], item["pieza"], item["version"])
            else:
                vers = {x["version"] for x in p["versiones"]}
                clave_ver = (p["id"], None, item["version"])
            if item["version"] not in vers:
                v.error(f"{donde}: {item['producto']}/{item.get('pieza', '*')}@{item['version']} no existe")
            eb = estado_batch(b)
            if eb == "validado":
                esperado[clave_ver] = "validada"
            elif eb in ("impreso", "ajustar") and esperado.get(clave_ver) != "validada":
                esperado[clave_ver] = "en-prueba"

        for i, it in enumerate(b["intentos"], start=1):
            if it["n"] != i:
                v.error(f"{donde}: intentos deben numerarse 1..n (encontrado #{it['n']} en posición {i})")
            if "validacion" in it and it["resultado"] != "impreso":
                v.error(f"{donde}#{it['n']}: validación sobre un intento no impreso")
            if it["fecha"] is None:
                v.aviso(f"{donde}#{it['n']}: fecha no registrada")

        if con_stl and b.get("stl"):
            import check_stl
            print(f"— check_stl {b['id']}")
            if check_stl.cmd_check([RAIZ / b["stl"]]):
                v.error(f"{donde}: el STL no pasa check_stl")

    for (pid, pieza, ver), est in esperado.items():
        p = productos[pid]
        lista = next(x for x in p["piezas"] if x["id"] == pieza)["versiones"] if pieza else p["versiones"]
        real = next(x["estado"] for x in lista if x["version"] == ver)
        if real in ESTADOS_INACTIVOS:
            continue
        orden = ["borrador", "publicada", "en-prueba", "validada"]
        if orden.index(real) < orden.index(est):
            v.aviso(f"{pid}/{pieza or '*'}@{ver}: estado '{real}', según los intentos debería ser '{est}'")
    return v


# --------------------------------------------------------------------------- web (formato legado batches.json)

ESTADO_WEB = {"pendiente": "pendiente", "fallido": "pendiente", "impreso": "impreso",
              "ajustar": "impreso", "validado": "aprobado"}


def _rango(r: list[float]) -> str:
    fmt = lambda x: f"{x:g}"  # noqa: E731
    return fmt(r[0]) if r[0] == r[1] else f"{fmt(r[0])}–{fmt(r[1])}"


def generar_web(cat: dict) -> dict:
    productos = {p["id"]: p for p in cat["productos"]}
    imp = {i["id"]: i for i in cat["impresoras"]}
    batches = []
    for b in cat["batches"]:
        if not (b.get("stl") and b.get("readme")):
            continue  # la web actual solo muestra batches descargables
        pid = next(x["producto"] for x in b["contenido"] if "producto" in x)
        p = productos[pid]
        e = b.get("estimado", {})
        material = b["perfil"].split("_")[0]
        partes = []
        if "gramos" in e:
            partes.append(f"≈ {_rango(e['gramos'])} g {material}" + (f" ({_rango(e['metros'])} m)" if "metros" in e else ""))
        if "minutos" in e:
            partes.append(f"≈ {_rango(e['minutos'])} min")
        batches.append({
            "id": b["id"].lower(),
            "modulo": f"{b['id']} · {p['nombre']}",
            "titulo": b["titulo"],
            "descripcion": p["descripcion"],
            "estado": ESTADO_WEB[estado_batch(b)],
            "estimado": " · ".join(partes),
            "thumbnail": b.get("preview", ""),
            "readme": b["readme"],
            "stl": b["stl"],
            "scad": p["scad"],
        })
    impresora = imp[cat["batches"][0]["impresora"]]["nombre"] if cat["batches"] else ""
    return {
        "_generado": "Archivo DERIVADO de catalogo.json por scripts/catalogo.py web. No editar a mano.",
        "curso": cat["meta"]["titulo"],
        "impresora": impresora,
        "batches": batches,
    }


# --------------------------------------------------------------------------- estado

def resumen(cat: dict) -> None:
    print("Versiones vigentes")
    for p in cat["productos"]:
        vig = version_vigente(p["versiones"])
        borr = [x["version"] for x in p["versiones"] if x["estado"] == "borrador"]
        txt = f"{vig['version']} ({vig['estado']})" if vig else "—"
        print(f"  {p['id']:<20} {txt}" + (f" · borrador {', '.join(borr)}" if borr else ""))
    print("\nBatches")
    for b in cat["batches"]:
        print(f"  {b['id']}  {estado_batch(b):<10} {b['titulo']}")
    abiertas = [(b["id"], it) for b in cat["batches"] for it in b["intentos"]
                if it.get("validacion", {}).get("estado") == "pendiente"]
    if abiertas:
        print("\nValidaciones pendientes")
        for bid, it in abiertas:
            print(f"  {bid}#{it['n']}: {it['validacion'].get('notas', '')}")


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pv = sub.add_parser("validar")
    pv.add_argument("--stl", action="store_true")
    pv.add_argument("--estricto", action="store_true")
    pw = sub.add_parser("web")
    pw.add_argument("--check", action="store_true")
    sub.add_parser("estado")
    args = p.parse_args()
    cat = cargar()

    if args.cmd == "validar":
        v = validar(cat, args.stl)
        for a in v.avisos:
            print(f"  ! {a}")
        for e in v.errores:
            print(f"  ✗ {e}")
        print(f"\n{len(v.errores)} errores · {len(v.avisos)} avisos")
        return 1 if v.errores or (args.estricto and v.avisos) else 0

    if args.cmd == "web":
        nuevo = json.dumps(generar_web(cat), ensure_ascii=False, indent=2) + "\n"
        if args.check:
            actual = BATCHES_WEB.read_text(encoding="utf-8") if BATCHES_WEB.exists() else ""
            if actual != nuevo:
                print("batches.json está desactualizado: correr `python scripts/catalogo.py web`")
                return 1
            print("batches.json al día")
            return 0
        BATCHES_WEB.write_text(nuevo, encoding="utf-8")
        print(f"Escrito {BATCHES_WEB.relative_to(RAIZ)} ({len(generar_web(cat)['batches'])} batches)")
        return 0

    resumen(cat)
    return 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
