#!/usr/bin/env python3
"""Herramientas de catalogo.json (fuente de verdad del estado de fabricación, METODO.md §6).

Modelo: proyecto (fases) → productos → piezas versionadas; orden de impresión → camas → intentos.

Uso:
    python scripts/catalogo.py validar [--stl] [--estricto]
        Valida referencias, archivos, versiones y consistencia de estados.
        --stl       además corre check_stl sobre los STL publicados y de camas.
        --estricto  los avisos también hacen fallar (para CI).

    python scripts/catalogo.py docs [--check]
        Regenera los bloques derivados (entre <!-- catalogo:inicio --> y
        <!-- catalogo:fin -->) de cada PROYECTO.md y README de producto y de orden.
        --check     no escribe; falla si algún bloque está desactualizado.

    python scripts/catalogo.py estado
        Resumen: versiones vigentes, órdenes y camas pendientes, validaciones abiertas.
"""

from __future__ import annotations

import argparse
import json
import os.path
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CATALOGO = RAIZ / "catalogo.json"

sys.path.insert(0, str(Path(__file__).resolve().parent))

ESTADOS_CON_STL = {"candidato", "publicada", "en-prueba", "validada", "obsoleta", "deprecada"}
ESTADOS_INACTIVOS = {"descartada", "obsoleta", "deprecada"}
RE_SEMVER = re.compile(r"^\d+\.\d+\.\d+$")
RE_VERSION_SCAD = re.compile(r'^\s*version(?:_([a-z0-9_]+))?\s*=\s*"(\d+\.\d+\.\d+)"\s*;', re.M)


def semver(v: str) -> tuple[int, int, int]:
    return tuple(int(x) for x in v.split("."))  # type: ignore[return-value]


def cargar() -> dict:
    return json.loads(CATALOGO.read_text(encoding="utf-8"))


# --------------------------------------------------------------------------- derivaciones (sin estado guardado)

def estado_cama(c: dict) -> str:
    """pendiente · fallido · impreso · ajustar · validado (derivado de los intentos)."""
    if not c["intentos"]:
        return "pendiente"
    ultimo = c["intentos"][-1]
    if ultimo["resultado"] != "impreso":
        return "fallido"
    val = ultimo.get("validacion", {}).get("estado", "pendiente")
    return {"ok": "validado", "ajustar": "ajustar"}.get(val, "impreso")


def estado_orden(o: dict) -> str:
    """Si todas las camas coinciden, ese estado; si no, `en-curso`."""
    estados = {estado_cama(c) for c in o["camas"]}
    return estados.pop() if len(estados) == 1 else "en-curso"


def contenido_orden(o: dict) -> list[dict]:
    """Contenido total de la orden = suma de sus camas (derivado, no se guarda)."""
    total: dict[tuple, dict] = {}
    for c in o["camas"]:
        for it in c["contenido"]:
            clave = (it.get("producto"), it.get("pieza"), it.get("componente"), it["version"])
            if clave in total:
                total[clave]["cantidad"] += it["cantidad"]
            else:
                total[clave] = dict(it)
    return list(total.values())


def version_vigente(versiones: list[dict]) -> dict | None:
    activas = [v for v in versiones if v["estado"] not in ESTADOS_INACTIVOS | {"borrador"}]
    return max(activas, key=lambda v: semver(v["version"])) if activas else None


FASES = ["POC", "EVT", "DVT", "PVT", "MP"]


def fase_actual(pr: dict) -> str:
    return pr["fases"][-1]["fase"]


def ficha_proyecto(pr: dict) -> str:
    return str(Path(pr["carpeta"]) / "PROYECTO.md")


def ficha_producto(p: dict) -> str:
    return str(Path(p["scad"]).parent / "README.md")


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
                m = re.search(r"_v(\d+)\.(\d+)\.stl$", v["stl"])
                mayor, menor, _ = semver(v["version"])
                if m and (int(m[1]), int(m[2])) != (mayor, menor):
                    self.error(f"{donde}@{v['version']}: el nombre del STL no coincide con la versión")
            elif lleva_stl and v["estado"] in ESTADOS_CON_STL - {"obsoleta"} and not any(
                    "stl" in w and semver(w["version"])[:2] == semver(v["version"])[:2]
                    and semver(w["version"]) > semver(v["version"]) for w in versiones):
                # Sin aviso si un PATCH posterior ya ocupa el mismo STL vMAJOR.MINOR.
                self.aviso(f"{donde}@{v['version']}: '{v['estado']}' sin STL propio")

    def version_en_scad(self, scad: str, esperadas: dict[str | None, str], donde: str) -> None:
        """esperadas: {None: versión de producto/componente, 'pieza': versión de pieza}."""
        ruta = RAIZ / scad
        if not ruta.exists():
            return
        declaradas = {(m[1] or None): m[2] for m in RE_VERSION_SCAD.finditer(ruta.read_text(encoding="utf-8"))}
        if not declaradas:
            self.aviso(f"{donde}: '{scad}' no declara versión en /* [Hidden] */")
            return
        for clave, esperada in esperadas.items():
            if clave in declaradas and declaradas[clave] != esperada:
                nombre = f"version_{clave}" if clave else "version"
                self.error(f"{donde}: {scad} declara {nombre} = {declaradas[clave]}, el catálogo dice {esperada}")


def _validar_item(v: Validador, item: dict, donde: str, productos: dict, componentes: dict) -> tuple | None:
    """Valida una línea de contenido; devuelve la clave (producto, pieza|None, versión) si es de producto."""
    if "componente" in item:
        c = componentes.get(item["componente"])
        if not c:
            v.error(f"{donde}: componente '{item['componente']}' inexistente")
        elif item["version"] not in {x["version"] for x in c["versiones"]}:
            v.error(f"{donde}: {item['componente']}@{item['version']} no existe")
        return None
    p = productos.get(item["producto"])
    if not p:
        v.error(f"{donde}: producto '{item['producto']}' inexistente")
        return None
    if "pieza" in item:
        pz = next((x for x in p["piezas"] if x["id"] == item["pieza"]), None)
        if not pz:
            v.error(f"{donde}: pieza '{item['producto']}/{item['pieza']}' inexistente")
            return None
        vers = {x["version"] for x in pz["versiones"]}
    else:
        vers = {x["version"] for x in p["versiones"]}
    if item["version"] not in vers:
        v.error(f"{donde}: {item['producto']}/{item.get('pieza', '*')}@{item['version']} no existe")
        return None
    return (p["id"], item.get("pieza"), item["version"])


RE_INCLUDE = re.compile(r"^\s*(?:include|use)\s*<([^>]+)>", re.M)


def _validar_autonomia(v: Validador, cat: dict) -> None:
    """Ningún .scad de un proyecto incluye algo fuera de su carpeta (salvo BOSL2). METODO.md §4.2."""
    for pr in cat["proyectos"]:
        base = (RAIZ / pr["carpeta"]).resolve()
        for scad in sorted(base.rglob("*.scad")):
            for m in RE_INCLUDE.finditer(scad.read_text(encoding="utf-8")):
                ref = m.group(1)
                if ref.startswith("BOSL2/"):
                    continue
                destino = (scad.parent / ref).resolve()
                if base not in destino.parents:
                    v.error(f"autonomía: {scad.relative_to(RAIZ)} incluye '{ref}', fuera del proyecto {pr['id']}")


def validar(cat: dict, con_stl: bool) -> Validador:
    v = Validador()
    impresoras = {i["id"]: i for i in cat["impresoras"]}
    componentes = {c["id"]: c for c in cat["componentes"]}
    productos = {p["id"]: p for p in cat["productos"]}

    proyectos = {pr["id"]: pr for pr in cat["proyectos"]}
    v.unicos(cat["proyectos"], "id", "proyectos")
    for pr in cat["proyectos"]:
        donde = f"proyecto {pr['id']}"
        v.archivo(pr["carpeta"], donde)
        v.archivo(ficha_proyecto(pr), donde)
        idx = [FASES.index(f["fase"]) for f in pr["fases"]]
        if idx != sorted(idx) or len(set(idx)) != len(idx):
            v.error(f"{donde}: las fases deben avanzar sin repetirse ({', '.join(f['fase'] for f in pr['fases'])})")
        fechas = [f["desde"] for f in pr["fases"]]
        if fechas != sorted(fechas):
            v.error(f"{donde}: fechas de fase fuera de orden")
    for pr in cat["proyectos"]:
        for imp in pr.get("importados", []):
            donde = f"proyecto {pr['id']}: importado {imp['ruta']}"
            v.archivo(imp["origen"], donde)
            v.archivo(imp["ruta"], donde)
            if not imp["ruta"].startswith(pr["carpeta"] + "/"):
                v.error(f"{donde}: la copia debe estar dentro de la carpeta del proyecto")
            ruta = RAIZ / imp["ruta"]
            if ruta.exists() and f"origen: {imp['origen']}@{imp['version']}" not in ruta.read_text(encoding="utf-8"):
                v.error(f"{donde}: la cabecera no registra 'origen: {imp['origen']}@{imp['version']}'")
        for cand in pr.get("candidatos", []):
            v.archivo(cand["ruta"], f"proyecto {pr['id']}: candidato")
    _validar_autonomia(v, cat)

    for p in cat["productos"]:
        if p["proyecto"] not in proyectos:
            v.error(f"producto {p['id']}: proyecto '{p['proyecto']}' inexistente")
        elif not p["scad"].startswith(proyectos[p["proyecto"]]["carpeta"] + "/"):
            v.error(f"producto {p['id']}: su .scad no está dentro de la carpeta del proyecto {p['proyecto']}")

    v.unicos(cat["impresoras"], "id", "impresoras")
    v.unicos(cat["componentes"], "id", "componentes")
    v.unicos(cat["productos"], "id", "productos")
    v.unicos(cat["ordenes"], "id", "órdenes")

    for c in cat["componentes"]:
        donde = f"componente {c['id']}"
        v.archivo(c["scad"], donde)
        v.versiones(c["versiones"], donde)
        vig = version_vigente(c["versiones"]) or c["versiones"][-1]
        v.version_en_scad(c["scad"], {None: vig["version"]}, donde)

    for p in cat["productos"]:
        donde = f"producto {p['id']}"
        v.archivo(p["scad"], donde)
        v.archivo(p.get("preview"), donde)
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
            esperadas.update(vig.get("composicion", {}))
            v.version_en_scad(p["scad"], esperadas, donde)

    esperado: dict[tuple, str] = {}  # estado esperado de cada versión según los intentos
    for o in cat["ordenes"]:
        donde_o = f"orden {o['id']}"
        v.archivo(o.get("readme"), donde_o)
        if not o["camas"]:
            v.error(f"{donde_o}: sin camas")
        v.unicos(o["camas"], "id", f"{donde_o} camas")
        for c in o["camas"]:
            donde = f"{o['id']}-{c['id']}"
            imp = impresoras.get(c["impresora"])
            if not imp:
                v.error(f"{donde}: impresora '{c['impresora']}' inexistente")
            elif c["perfil"] not in imp["perfiles"]:
                v.aviso(f"{donde}: perfil {c['perfil']} no figura en {imp['id']}")
            if c["stl"] is None and not o.get("notas"):
                v.error(f"{donde}: sin STL y sin nota en la orden que explique dónde está")
            for clave in ("stl", "3mf", "preview"):
                v.archivo(c.get(clave), donde)

            ec = estado_cama(c)
            for item in c["contenido"]:
                clave_ver = _validar_item(v, item, donde, productos, componentes)
                if not clave_ver:
                    continue
                if ec == "validado":
                    esperado[clave_ver] = "validada"
                elif ec in ("impreso", "ajustar") and esperado.get(clave_ver) != "validada":
                    esperado[clave_ver] = "en-prueba"

            for i, it in enumerate(c["intentos"], start=1):
                if it["n"] != i:
                    v.error(f"{donde}: intentos deben numerarse 1..n (encontrado #{it['n']} en posición {i})")
                if "validacion" in it and it["resultado"] != "impreso":
                    v.error(f"{donde}#{it['n']}: validación sobre un intento no impreso")
                if it["fecha"] is None:
                    v.aviso(f"{donde}#{it['n']}: fecha no registrada")

            if con_stl and c.get("stl") and (RAIZ / c["stl"]).exists():
                import check_stl
                print(f"— check_stl {donde}")
                if check_stl.cmd_check([RAIZ / c["stl"]]):
                    if c["intentos"]:
                        # Registro histórico inmutable: lo que se imprimió no se corrige.
                        v.aviso(f"{donde}: el STL (registro histórico) no pasa check_stl")
                    else:
                        v.error(f"{donde}: el STL no pasa check_stl y la cama está pendiente de imprimir")

    if con_stl:
        import check_stl
        publicados = [x for c in cat["componentes"] for x in c["versiones"] if x.get("stl")]
        publicados += [x for p in cat["productos"] for pz in p["piezas"] for x in pz["versiones"] if x.get("stl")]
        for x in publicados:
            ruta = RAIZ / x["stl"]
            if ruta.exists() and check_stl.cmd_check([ruta]):
                v.error(f"{x['stl']}: STL publicado que no pasa check_stl")

    # Enlaces relativos de toda la documentación (mover carpetas los rompe)
    for md in sorted(RAIZ.rglob("*.md")):
        if ".git" in md.parts:
            continue
        for m in re.finditer(r"\]\(([^)\s]+)\)", md.read_text(encoding="utf-8")):
            destino = m.group(1).split("#")[0]
            if destino and not re.match(r"^(https?:|mailto:)", destino) and not (md.parent / destino).exists():
                v.error(f"{md.relative_to(RAIZ)}: enlace roto '{m.group(1)}'")

    orden_estados = ["borrador", "publicada", "en-prueba", "validada"]
    for (pid, pieza, ver), est in esperado.items():
        p = productos[pid]
        lista = next(x for x in p["piezas"] if x["id"] == pieza)["versiones"] if pieza else p["versiones"]
        real = next(x["estado"] for x in lista if x["version"] == ver)
        if real not in ESTADOS_INACTIVOS and orden_estados.index(real) < orden_estados.index(est):
            v.aviso(f"{pid}/{pieza or '*'}@{ver}: estado '{real}', según los intentos debería ser '{est}'")
    return v


# --------------------------------------------------------------------------- formato común

ICONO_ESTADO = {"pendiente": "⏳ Pendiente de impresión", "fallido": "❌ Último intento fallido",
                "impreso": "🟦 Impreso · validación pendiente", "ajustar": "🟧 Impreso · requiere ajuste",
                "validado": "✅ Validado", "en-curso": "🔄 En curso (camas en distintos estados)"}
ICONO_RESULTADO = {"rechazo-slicer": "❌ rechazo del slicer", "fallo-arranque": "❌ no arrancó",
                   "fallo-parcial": "⚠️ quedó a medias", "impreso": "✅ impreso"}
ICONO_VALIDACION = {"pendiente": "⏳ pendiente", "ok": "✅ OK", "ajustar": "🟧 ajustar"}


def _rango(r: list[float]) -> str:
    fmt = lambda x: f"{x:g}"  # noqa: E731
    return fmt(r[0]) if r[0] == r[1] else f"{fmt(r[0])}–{fmt(r[1])}"


def _estimado_txt(c: dict) -> str:
    e = c.get("estimado", {})
    material = c["perfil"].split("_")[0]
    partes = []
    if "gramos" in e:
        partes.append(f"≈ {_rango(e['gramos'])} g {material}" + (f" ({_rango(e['metros'])} m)" if "metros" in e else ""))
    if "minutos" in e:
        partes.append(f"≈ {_rango(e['minutos'])} min")
    return " · ".join(partes) or "—"


def _raw(cat: dict, ruta: str) -> str:
    return f"https://raw.githubusercontent.com/{cat['meta']['repo']}/{cat['meta']['rama_publicada']}/{ruta}"


def _rel(desde: str, hacia: str) -> str:
    return os.path.relpath(hacia, os.path.dirname(desde)).replace("\\", "/")


def _md(texto: str | None) -> str:
    return (texto or "—").replace("|", "\\|").replace("\n", " ")


# --------------------------------------------------------------------------- docs (bloques derivados en README)

MARCA_INI = "<!-- catalogo:inicio · bloque generado por `python scripts/catalogo.py docs` · no editar a mano -->"
MARCA_FIN = "<!-- catalogo:fin -->"


def _tabla_contenido(items: list[dict], destino: str, productos: dict) -> list[str]:
    out = ["| Cant. | Elemento | Versión |", "| ---: | :--- | :--- |"]
    for it in items:
        if "componente" in it:
            nombre = f"componente `{it['componente']}`"
        else:
            p = productos[it["producto"]]
            nombre = f"[{p['id']}]({_rel(destino, ficha_producto(p))})" + (
                f" / `{it['pieza']}`" if "pieza" in it else " (producto completo)")
        out.append(f"| {it['cantidad']} | {nombre} | `{it['version']}` |")
    return out


def bloque_orden(cat: dict, o: dict) -> str:
    imp = {i["id"]: i for i in cat["impresoras"]}
    productos = {p["id"]: p for p in cat["productos"]}
    destino = o["readme"]
    out = ["| | |", "| :--- | :--- |",
           f"| **Orden** | `{o['id']}` · {_md(o['titulo'])} |",
           f"| **Objetivo** | {_md(o['objetivo'])} |",
           f"| **Estado** | {ICONO_ESTADO[estado_orden(o)]} |"]
    if o.get("notas"):
        out.append(f"| **Notas** | {_md(o['notas'])} |")
    for c in o["camas"]:
        cid = f"{o['id']}-{c['id']}"
        descarga = f"[{Path(c['stl']).name}]({_raw(cat, c['stl'])})" if c.get("stl") else "—"
        out += ["", f"### Cama {c['id']} · `{cid}`", "",
                "| | |", "| :--- | :--- |",
                f"| **Estado** | {ICONO_ESTADO[estado_cama(c)]} |",
                f"| **Impresora / perfil** | {imp[c['impresora']]['nombre']} · `{c['perfil']}` |",
                f"| **Estimado** | {_estimado_txt(c)} |",
                f"| **Descarga** | {descarga} |", ""]
        out += _tabla_contenido(c["contenido"], destino, productos)
        out += ["", "**Intentos**", ""]
        if not c["intentos"]:
            out.append("_Sin intentos registrados._")
            continue
        out += ["| # | Fecha | Resultado | Real | Validación | Notas |", "| ---: | :--- | :--- | :--- | :--- | :--- |"]
        for it in c["intentos"]:
            real = it.get("real", {})
            real_txt = " · ".join(f"{val:g} {'min' if k == 'minutos' else k[0]}" for k, val in real.items()) or "—"
            val = it.get("validacion")
            val_txt = (ICONO_VALIDACION[val["estado"]] + (f" — {_md(val.get('notas'))}" if val.get("notas") else "")) if val else "—"
            out.append(f"| {it['n']} | {it['fecha'] or '—'} | {ICONO_RESULTADO[it['resultado']]} | {real_txt} | {val_txt} | {_md(it.get('notas'))} |")
    return "\n".join(out)


def bloque_producto(cat: dict, p: dict) -> str:
    destino = ficha_producto(p)
    vig = version_vigente(p["versiones"])
    out = [f"**Versión vigente:** `{vig['version']}` ({vig['estado']})" if vig else "**Versión vigente:** —", "",
           "### Piezas", "", "| Pieza | Versión | Estado | STL |", "| :--- | :--- | :--- | :--- |"]
    for pz in p["piezas"]:
        for v in reversed(pz["versiones"]):
            stl = f"[{Path(v['stl']).name}]({_rel(destino, v['stl'])})" if v.get("stl") else "—"
            out.append(f"| `{pz['id']}` | `{v['version']}` | {v['estado']} | {stl} |")
    out += ["", "### Historial de versiones", "", "| Versión | Estado | Fecha | Motivo |", "| :--- | :--- | :--- | :--- |"]
    for v in reversed(p["versiones"]):
        out.append(f"| `{v['version']}` | {v['estado']} | {v['fecha']} | {_md(v['motivo'])} |")
    out += ["", "### Órdenes de impresión", "", "| Orden | Estado | Contenido de este producto |", "| :--- | :--- | :--- |"]
    for o in cat["ordenes"]:
        items = [it for it in contenido_orden(o) if it.get("producto") == p["id"]]
        if not items:
            continue
        cont = ", ".join(f"{it['cantidad']}× {it.get('pieza', 'producto')}@{it['version']}" for it in items)
        enlace = f"[{o['id']}]({_rel(destino, o['readme'])})" if o.get("readme") else o["id"]
        out.append(f"| {enlace} | {ICONO_ESTADO[estado_orden(o)]} | {cont} |")
    return "\n".join(out)


def bloque_proyecto(cat: dict, pr: dict) -> str:
    destino = ficha_proyecto(pr)
    out = ["| | |", "| :--- | :--- |",
           f"| **Proyecto** | `{pr['id']}` · {_md(pr['nombre'])} ({pr['tipo']}) |",
           f"| **Objetivo** | {_md(pr['objetivo'])} |",
           f"| **Fase actual** | **{fase_actual(pr)}** desde {pr['fases'][-1]['desde']} |",
           "", "### Fases", "", "| Fase | Desde | Evidencia |", "| :--- | :--- | :--- |"]
    out += [f"| {f['fase']} | {f['desde']} | {_md(f['evidencia'])} |" for f in pr["fases"]]
    prods = [p for p in cat["productos"] if p["proyecto"] == pr["id"]]
    if prods:
        out += ["", "### Productos", "", "| Producto | Versión vigente | Ficha |", "| :--- | :--- | :--- |"]
        for p in prods:
            vig = version_vigente(p["versiones"])
            out.append(f"| {_md(p['nombre'])} | " + (f"`{vig['version']}` ({vig['estado']})" if vig else "—")
                       + f" | [{p['id']}]({_rel(destino, ficha_producto(p))}) |")
    if pr["tipo"] == "biblioteca":
        out += ["", "### Componentes publicados", "", "| Componente | Versión | Estado | Fuente |", "| :--- | :--- | :--- | :--- |"]
        for c in cat["componentes"]:
            u = c["versiones"][-1]
            out.append(f"| `{c['id']}` | `{u['version']}` | {u['estado']} | [{Path(c['scad']).name}]({_rel(destino, c['scad'])}) |")
    if pr["tipo"] == "biblioteca":
        cands = [(p, c) for p in cat["proyectos"] for c in p.get("candidatos", [])]
        out += ["", "### Candidatos propuestos por proyectos", ""]
        if cands:
            out += ["| Candidato | Proyecto | Fecha | Motivo |", "| :--- | :--- | :--- | :--- |"]
            out += [f"| [{Path(c['ruta']).name}]({_rel(destino, c['ruta'])}) | {p['id']} | {c['fecha']} | {_md(c['motivo'])} |" for p, c in cands]
        else:
            out.append("_Ninguno._")
    if pr.get("candidatos") and pr["tipo"] != "biblioteca":
        out += ["", "### Candidatos a lib/", ""]
        out += [f"- [{Path(c['ruta']).name}]({_rel(destino, c['ruta'])}) ({c['fecha']}): {_md(c['motivo'])}" for c in pr["candidatos"]]
    ords = [o for o in cat["ordenes"] if o.get("readme", "").startswith(pr["carpeta"] + "/")]
    if ords:
        out += ["", "### Órdenes de impresión", "", "| Orden | Estado | Objetivo |", "| :--- | :--- | :--- |"]
        out += [f"| [{o['id']}]({_rel(destino, o['readme'])}) | {ICONO_ESTADO[estado_orden(o)]} | {_md(o['objetivo'])} |" for o in ords]
    return "\n".join(out)


def documentos(cat: dict) -> dict[Path, str]:
    docs = {RAIZ / o["readme"]: bloque_orden(cat, o) for o in cat["ordenes"] if o.get("readme")}
    docs.update({RAIZ / ficha_producto(p): bloque_producto(cat, p) for p in cat["productos"]})
    docs.update({RAIZ / ficha_proyecto(pr): bloque_proyecto(cat, pr) for pr in cat["proyectos"]})
    return docs


def aplicar_bloque(texto: str, bloque: str) -> str | None:
    if MARCA_FIN not in texto or "<!-- catalogo:inicio" not in texto:
        return None
    ini = texto.index("<!-- catalogo:inicio")
    fin = texto.index(MARCA_FIN) + len(MARCA_FIN)
    return texto[:ini] + MARCA_INI + "\n\n" + bloque + "\n\n" + MARCA_FIN + texto[fin:]


# --------------------------------------------------------------------------- estado

def resumen(cat: dict) -> None:
    print("Proyectos")
    for pr in cat["proyectos"]:
        print(f"  {pr['id']:<20} {fase_actual(pr):<4} ({pr['tipo']}) desde {pr['fases'][-1]['desde']}")
    print("\nVersiones vigentes")
    for p in cat["productos"]:
        vig = version_vigente(p["versiones"])
        borr = [x["version"] for x in p["versiones"] if x["estado"] == "borrador"]
        txt = f"{vig['version']} ({vig['estado']})" if vig else "—"
        print(f"  {p['id']:<20} {txt}" + (f" · borrador {', '.join(borr)}" if borr else ""))
    print("\nÓrdenes de impresión")
    for o in cat["ordenes"]:
        camas = " ".join(f"{c['id']}:{estado_cama(c)}" for c in o["camas"])
        print(f"  {o['id']}  {estado_orden(o):<10} [{camas}]  {o['titulo']}")
    abiertas = [(f"{o['id']}-{c['id']}", it) for o in cat["ordenes"] for c in o["camas"] for it in c["intentos"]
                if it.get("validacion", {}).get("estado") == "pendiente"]
    if abiertas:
        print("\nValidaciones pendientes")
        for cid, it in abiertas:
            print(f"  {cid}#{it['n']}: {it['validacion'].get('notas', '')}")


# --------------------------------------------------------------------------- CLI

def _cmd_docs(cat: dict, check: bool) -> int:
    desactualizados = 0
    for ruta, bloque in documentos(cat).items():
        nombre = ruta.relative_to(RAIZ)
        if not ruta.exists():
            print(f"  ✗ falta {nombre}")
            desactualizados += 1
            continue
        actual = ruta.read_text(encoding="utf-8")
        nuevo = aplicar_bloque(actual, bloque)
        if nuevo is None:
            print(f"  ✗ {nombre}: sin marcas <!-- catalogo:inicio --> / <!-- catalogo:fin -->")
            desactualizados += 1
        elif nuevo != actual:
            desactualizados += 1
            if check:
                print(f"  ✗ {nombre} desactualizado")
            else:
                ruta.write_text(nuevo, encoding="utf-8")
                print(f"  ✎ {nombre}")
    if check:
        print("docs al día" if not desactualizados else "correr `python scripts/catalogo.py docs`")
        return 1 if desactualizados else 0
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pv = sub.add_parser("validar")
    pv.add_argument("--stl", action="store_true")
    pv.add_argument("--estricto", action="store_true")
    pd = sub.add_parser("docs")
    pd.add_argument("--check", action="store_true")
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

    if args.cmd == "docs":
        return _cmd_docs(cat, args.check)

    resumen(cat)
    return 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
