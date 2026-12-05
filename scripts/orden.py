#!/usr/bin/env python3
"""Genera las camas de una orden de impresión desde catalogo.json (METODO.md §6, fase 3).

Para cada cama: toma el STL publicado de cada pieza/componente del contenido,
acomoda las copias en la cama de la impresora (separación mínima, margen,
centrado en (0, 0)) y escribe:
    OI-XXX-A.stl   placa completa (Binary STL, registro inmutable)
    OI-XXX-A.3mf   proyecto con cada pieza como objeto con nombre (se abre en cualquier slicer)
    OI-XXX-A.png   preview (requiere OpenSCAD)

Uso:
    python scripts/orden.py generar OI-007 [--cama A] [--salida DIR] [--sin-preview] [--forzar]
    python scripts/orden.py plan OI-007          # solo muestra el acomodo, no escribe

Una cama que ya tiene intentos o STL es un registro inmutable: no se sobrescribe
salvo --forzar (o escribiendo en otra carpeta con --salida).
"""

from __future__ import annotations

import argparse
import json
import math
import struct
import subprocess
import sys
import tempfile
import zipfile
from dataclasses import dataclass, field
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).resolve().parent))
import catalogo  # noqa: E402
import check_stl  # noqa: E402

RAIZ = catalogo.RAIZ
SEPARACION_DEFECTO = 4.0  # mm, METODO.md §6 / CLAUDE.md regla 6
COLORES = ["Gold", "SteelBlue", "OliveDrab", "OrangeRed", "DimGray", "MediumPurple", "Teal", "Sienna"]


# --------------------------------------------------------------------------- geometría

Tri = tuple[tuple[float, float, float], tuple[float, float, float], tuple[float, float, float]]


@dataclass
class Pieza:
    etiqueta: str            # producto/pieza@versión o componente@versión
    stl: Path
    tris: list[Tri]          # normalizados: bbox XY centrado en (0, 0), Zmin = 0
    dx: float
    dy: float
    dz: float
    volumen: float


@dataclass
class Colocada:
    pieza: Pieza
    copia: int
    x: float
    y: float
    rotada: bool              # 90° alrededor de Z

    @property
    def ancho(self) -> float:
        return self.pieza.dy if self.rotada else self.pieza.dx

    @property
    def fondo(self) -> float:
        return self.pieza.dx if self.rotada else self.pieza.dy


@dataclass
class Plan:
    orden: dict
    cama: dict
    impresora: dict
    separacion: float
    colocadas: list[Colocada] = field(default_factory=list)


def normalizar(tris: list[Tri]) -> tuple[list[Tri], float, float, float]:
    xs = [v[0] for t in tris for v in t]
    ys = [v[1] for t in tris for v in t]
    zs = [v[2] for t in tris for v in t]
    cx, cy, z0 = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
    out = [tuple((v[0] - cx, v[1] - cy, v[2] - z0) for v in t) for t in tris]
    return out, max(xs) - min(xs), max(ys) - min(ys), max(zs) - z0  # type: ignore[return-value]


def transformar(tris: list[Tri], x: float, y: float, rotada: bool) -> list[Tri]:
    if rotada:
        return [tuple((-v[1] + x, v[0] + y, v[2]) for v in t) for t in tris]  # type: ignore[misc]
    return [tuple((v[0] + x, v[1] + y, v[2]) for v in t) for t in tris]  # type: ignore[misc]


# --------------------------------------------------------------------------- resolución de STL

def _stl_de_version(versiones: list[dict], version: str) -> str | None:
    """STL de la versión, o del PATCH que ocupa el mismo archivo vMAJOR.MINOR (METODO.md §3.2)."""
    mm = catalogo.semver(version)[:2]
    for v in sorted(versiones, key=lambda v: catalogo.semver(v["version"]), reverse=True):
        if catalogo.semver(v["version"])[:2] == mm and v.get("stl"):
            return v["stl"]
    return None


def resolver(cat: dict, item: dict) -> tuple[str, str]:
    """(etiqueta, ruta STL) de una línea de contenido."""
    if "componente" in item:
        comp = next(c for c in cat["componentes"] if c["id"] == item["componente"])
        etiqueta, stl = f"{comp['id']}@{item['version']}", _stl_de_version(comp["versiones"], item["version"])
    else:
        prod = next(p for p in cat["productos"] if p["id"] == item["producto"])
        if "pieza" not in item:
            raise SystemExit(f"{item['producto']}@{item['version']}: la línea es un producto completo, sin piezas; no se puede generar")
        pz = next(x for x in prod["piezas"] if x["id"] == item["pieza"])
        etiqueta, stl = f"{prod['id']}/{pz['id']}@{item['version']}", _stl_de_version(pz["versiones"], item["version"])
    if not stl:
        raise SystemExit(f"{etiqueta}: no hay STL publicado para esa versión (MAJOR.MINOR)")
    return etiqueta, stl


# --------------------------------------------------------------------------- acomodo

def acomodar(piezas: list[tuple[Pieza, int]], util_x: float, util_y: float, sep: float) -> list[Colocada]:
    """Estantes (shelf packing) compactos: prueba varios anchos de fila y se queda con el acomodo
    más cuadrado (menor lado mayor, luego menor área). Conjunto centrado en (0, 0)."""
    copias = [(p, i) for p, n in piezas for i in range(n)]
    copias.sort(key=lambda c: (-max(c[0].dx, c[0].dy), -min(c[0].dx, c[0].dy), c[0].etiqueta))
    minimo = max(min(p.dx, p.dy) for p, _ in copias)
    mejor, error = None, None
    for k in range(25):
        ancho = minimo + (util_x - minimo) * k / 24
        try:
            cols = _estantes(copias, ancho, util_y, sep)
        except SystemExit as e:
            error = e
            continue
        w = max(c.x + c.ancho / 2 for c in cols)
        h = max(c.y + c.fondo / 2 for c in cols)
        clave = (max(w, h), w * h)
        if mejor is None or clave < mejor[0]:
            mejor = (clave, cols)
    if mejor is None:
        raise error or SystemExit("No se pudo acomodar la cama")
    colocadas = mejor[1]
    _centrar(colocadas)
    return colocadas


def _estantes(copias: list[tuple[Pieza, int]], util_x: float, util_y: float, sep: float) -> list[Colocada]:

    colocadas: list[Colocada] = []
    x = y = alto_fila = 0.0
    for p, i in copias:
        rotada = p.dy > p.dx
        c = Colocada(p, i, 0, 0, rotada)
        if c.ancho > util_x or c.fondo > util_y:
            c.rotada = not rotada
            if c.ancho > util_x or c.fondo > util_y:
                raise SystemExit(f"{p.etiqueta} ({p.dx:.1f} × {p.dy:.1f} mm) no entra en la cama útil {util_x:.0f} × {util_y:.0f} mm")
        if x > 0 and x + c.ancho > util_x:          # nueva fila
            y += alto_fila + sep
            x = alto_fila = 0.0
        if y + c.fondo > util_y:
            raise SystemExit(f"La cama no alcanza: falta lugar para {p.etiqueta} #{i + 1}. Dividir en otra cama.")
        c.x, c.y = x + c.ancho / 2, y + c.fondo / 2
        colocadas.append(c)
        x += c.ancho + sep
        alto_fila = max(alto_fila, c.fondo)

    return colocadas


def _centrar(colocadas: list[Colocada]) -> None:
    x0 = min(c.x - c.ancho / 2 for c in colocadas)
    x1 = max(c.x + c.ancho / 2 for c in colocadas)
    y0 = min(c.y - c.fondo / 2 for c in colocadas)
    y1 = max(c.y + c.fondo / 2 for c in colocadas)
    for c in colocadas:
        c.x -= (x0 + x1) / 2
        c.y -= (y0 + y1) / 2


def planificar(cat: dict, orden: dict, cama: dict) -> Plan:
    impresora = next(i for i in cat["impresoras"] if i["id"] == cama["impresora"])
    sep = cama.get("separacion_mm", SEPARACION_DEFECTO)
    margen = impresora["margen_cama_mm"]
    util_x, util_y, alto_max = impresora["cama_mm"][0] - 2 * margen, impresora["cama_mm"][1] - 2 * margen, impresora["cama_mm"][2]

    cache: dict[str, Pieza] = {}
    lista: list[tuple[Pieza, int]] = []
    for item in cama["contenido"]:
        etiqueta, ruta = resolver(cat, item)
        if ruta not in cache:
            tris, dx, dy, dz = normalizar(check_stl.leer_stl(RAIZ / ruta)[0])
            if dz > alto_max:
                raise SystemExit(f"{etiqueta}: {dz:.1f} mm de alto supera los {alto_max} mm de la impresora")
            vol = abs(sum(check_stl._vol_signado(*t) for t in tris))
            cache[ruta] = Pieza(etiqueta, RAIZ / ruta, tris, dx, dy, dz, vol)
        lista.append((cache[ruta], item["cantidad"]))
    plan = Plan(orden, cama, impresora, sep)
    plan.colocadas = acomodar(lista, util_x, util_y, sep)
    return plan


# --------------------------------------------------------------------------- salidas

def escribir_stl(plan: Plan, ruta: Path) -> None:
    tris = [t for c in plan.colocadas for t in transformar(c.pieza.tris, c.x, c.y, c.rotada)]
    titulo = f"{plan.orden['id']}-{plan.cama['id']} generado por scripts/orden.py".encode()[:80]
    with open(ruta, "wb") as f:
        f.write(titulo.ljust(80, b"\0"))
        f.write(struct.pack("<I", len(tris)))
        for a, b, c in tris:
            u = [b[k] - a[k] for k in range(3)]
            w = [c[k] - a[k] for k in range(3)]
            n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
            m = math.sqrt(sum(x * x for x in n)) or 1.0
            f.write(struct.pack("<12fH", *(x / m for x in n), *a, *b, *c, 0))


def _malla_indexada(tris: list[Tri]) -> tuple[list[tuple], list[tuple[int, int, int]]]:
    idx: dict[tuple, int] = {}
    verts: list[tuple] = []
    caras = []
    for t in tris:
        ids = []
        for v in t:
            k = tuple(round(x, 5) for x in v)
            if k not in idx:
                idx[k] = len(verts)
                verts.append(k)
            ids.append(idx[k])
        if len(set(ids)) == 3:
            caras.append(tuple(ids))
    return verts, caras  # type: ignore[return-value]


def escribir_3mf(plan: Plan, ruta: Path) -> None:
    """3MF Core: un objeto por pieza distinta (con nombre) y un ítem de build por copia.
    Las coordenadas del build quedan centradas en el centro de la cama (origen del slicer en la esquina)."""
    cx, cy = plan.impresora["cama_mm"][0] / 2, plan.impresora["cama_mm"][1] / 2
    objetos: dict[str, int] = {}
    recursos, items = [], []
    for c in plan.colocadas:
        clave = c.pieza.etiqueta
        if clave not in objetos:
            objetos[clave] = len(objetos) + 1
            verts, caras = _malla_indexada(c.pieza.tris)
            v_xml = "".join(f'<vertex x="{x:.5f}" y="{y:.5f}" z="{z:.5f}"/>' for x, y, z in verts)
            t_xml = "".join(f'<triangle v1="{a}" v2="{b}" v3="{d}"/>' for a, b, d in caras)
            recursos.append(f'<object id="{objetos[clave]}" type="model" name="{escape(clave)}">'
                            f"<mesh><vertices>{v_xml}</vertices><triangles>{t_xml}</triangles></mesh></object>")
        m = "0 1 0 -1 0 0 0 0 1" if c.rotada else "1 0 0 0 1 0 0 0 1"
        items.append(f'<item objectid="{objetos[clave]}" transform="{m} {c.x + cx:.4f} {c.y + cy:.4f} 0"/>')
    o = plan.orden
    meta = (f'<metadata name="Title">{escape(o["id"])}-{escape(plan.cama["id"])} · {escape(o["titulo"])}</metadata>'
            f'<metadata name="Description">{escape(o["objetivo"])}</metadata>'
            f'<metadata name="Application">ai-cad-bootcamp scripts/orden.py</metadata>')
    modelo = ('<?xml version="1.0" encoding="UTF-8"?>'
              '<model unit="millimeter" xml:lang="es" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
              f'{meta}<resources>{"".join(recursos)}</resources><build>{"".join(items)}</build></model>')
    tipos = ('<?xml version="1.0" encoding="UTF-8"?>'
             '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
             '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
             '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
             '</Types>')
    rels = ('<?xml version="1.0" encoding="UTF-8"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
            'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')
    with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", tipos)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", modelo)


def escribir_preview(plan: Plan, ruta: Path) -> bool:
    """Render con OpenSCAD: cada pieza distinta se escribe normalizada (centrada, Zmin = 0) en un STL
    temporal y se importa en su posición, con un color por pieza."""
    import os
    import shutil
    import export  # reutiliza la búsqueda de OpenSCAD y la cámara del preview
    try:
        openscad = export.encontrar_openscad(None)
    except SystemExit:
        print("  ! OpenSCAD no encontrado: se omite el preview")
        return False
    with tempfile.TemporaryDirectory() as tmp:
        stl_tmp: dict[str, str] = {}
        lineas = []
        for c in plan.colocadas:
            etq = c.pieza.etiqueta
            if etq not in stl_tmp:
                ruta_tmp = Path(tmp) / f"p{len(stl_tmp)}.stl"
                escribir_stl(Plan(plan.orden, plan.cama, plan.impresora, plan.separacion,
                                  [Colocada(c.pieza, 0, 0, 0, False)]), ruta_tmp)
                stl_tmp[etq] = ruta_tmp.as_posix()
            color = COLORES[list(stl_tmp).index(etq) % len(COLORES)]
            rot = "rotate([0, 0, 90]) " if c.rotada else ""
            lineas.append(f'color("{color}") translate([{c.x:.4f}, {c.y:.4f}, 0]) {rot}import("{stl_tmp[etq]}");')
        scad = Path(tmp) / "preview.scad"
        scad.write_text("\n".join(lineas), encoding="utf-8")
        cmd = [openscad, f"--imgsize={export.TAMANO_PREVIEW}", "--autocenter", "--viewall",
               f"--camera={export.CAMARA_PREVIEW}", "--projection=p", "--colorscheme=Tomorrow",
               "-o", str(ruta), str(scad)]
        if sys.platform.startswith("linux") and not os.environ.get("DISPLAY") and shutil.which("xvfb-run"):
            cmd = ["xvfb-run", "-a"] + cmd
        r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(f"  ! preview falló: {r.stderr.strip()[-200:]}")
        return False
    return True


# --------------------------------------------------------------------------- CLI

def imprimir_plan(plan: Plan) -> None:
    imp = plan.impresora
    x0 = min(c.x - c.ancho / 2 for c in plan.colocadas)
    x1 = max(c.x + c.ancho / 2 for c in plan.colocadas)
    y0 = min(c.y - c.fondo / 2 for c in plan.colocadas)
    y1 = max(c.y + c.fondo / 2 for c in plan.colocadas)
    print(f"{plan.orden['id']}-{plan.cama['id']} · {imp['nombre']} · cama {imp['cama_mm'][0]}×{imp['cama_mm'][1]} mm "
          f"(útil {imp['cama_mm'][0] - 2 * imp['margen_cama_mm']}×{imp['cama_mm'][1] - 2 * imp['margen_cama_mm']}) · separación {plan.separacion} mm")
    print(f"  ocupado: {x1 - x0:.1f} × {y1 - y0:.1f} mm · {len(plan.colocadas)} piezas")
    for c in plan.colocadas:
        print(f"  {c.pieza.etiqueta:<38} #{c.copia + 1}  ({c.x:7.1f}, {c.y:7.1f})  {c.ancho:5.1f}×{c.fondo:5.1f}"
              + ("  rot 90°" if c.rotada else ""))


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    for nombre in ("generar", "plan"):
        s = sub.add_parser(nombre)
        s.add_argument("orden")
        s.add_argument("--cama", help="letra de la cama (por omisión, todas)")
        if nombre == "generar":
            s.add_argument("--salida", type=Path, help="carpeta de salida (por omisión, la de la orden)")
            s.add_argument("--sin-preview", action="store_true")
            s.add_argument("--forzar", action="store_true", help="sobrescribir una cama con intentos o STL existente")
    args = p.parse_args()

    cat = catalogo.cargar()
    orden = next((o for o in cat["ordenes"] if o["id"] == args.orden), None)
    if not orden:
        sys.exit(f"No existe la orden {args.orden}")
    camas = [c for c in orden["camas"] if not args.cama or c["id"] == args.cama]
    if not camas:
        sys.exit(f"La orden {args.orden} no tiene la cama {args.cama}")

    for cama in camas:
        plan = planificar(cat, orden, cama)
        imprimir_plan(plan)
        if args.cmd == "plan":
            continue
        carpeta = args.salida or (RAIZ / Path(orden["readme"]).parent if orden.get("readme") else None)
        if carpeta is None:
            sys.exit("La orden no tiene carpeta (readme); usar --salida")
        carpeta.mkdir(parents=True, exist_ok=True)
        base = carpeta / f"{orden['id']}-{cama['id']}"
        destino_es_registro = args.salida is None and (cama["intentos"] or cama.get("stl"))
        if destino_es_registro and not args.forzar:
            sys.exit(f"  ✗ {orden['id']}-{cama['id']} ya tiene STL o intentos (registro inmutable). Usar --salida u --forzar.")
        escribir_stl(plan, base.with_suffix(".stl"))
        escribir_3mf(plan, base.with_suffix(".3mf"))
        print(f"  ✎ {base.with_suffix('.stl')}\n  ✎ {base.with_suffix('.3mf')}")
        if not args.sin_preview and escribir_preview(plan, base.with_suffix(".png")):
            print(f"  ✎ {base.with_suffix('.png')}")
        if check_stl.cmd_check([base.with_suffix(".stl")]):
            return 1
    return 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
