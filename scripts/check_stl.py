#!/usr/bin/env python3
"""Verificación y regresión geométrica de archivos STL (solo biblioteca estándar).

Uso:
    python scripts/check_stl.py check <archivo.stl> [...]      # reglas de publicación (METODO.md §8)
    python scripts/check_stl.py compare <antes.stl> <despues.stl>  # regresión geométrica
    python scripts/check_stl.py info <archivo.stl> [--json]    # métricas sin juzgar

Reglas de `check` (falla con código de salida 1):
    - STL binario.
    - Malla estanca: cada arista compartida por exactamente 2 caras.
    - Caras degeneradas (área ~0): solo advertencia (CGAL las genera sin efecto
      geométrico); el problema real del slicer es la malla no estanca.
    - Toda componente conexa apoya en Zmin = 0.00 (± tolerancia).

`compare` (falla con código 1) exige igualdad, dentro de tolerancia, de:
    cantidad de componentes conexas, volumen total y por componente, bounding box
    y secciones horizontales (área y contorno XY) cada `--paso` mm en Z.
"""

from __future__ import annotations

import argparse
import json
import math
import struct
import sys
from collections import Counter
from dataclasses import asdict, dataclass, field
from pathlib import Path

# Tolerancias (mm / mm³). Documentadas en METODO.md §9.
TOL_Z = 0.01
TOL_BBOX = 0.05
TOL_VOL_REL = 0.005  # 0.5 % (distintos backends de OpenSCAD triangulan distinto)
TOL_AREA_DEGENERADA = 1e-6
TOL_SECCION_AREA_REL = 0.005  # 0.5 %
TOL_SECCION_AREA_ABS = 0.5    # mm² (secciones casi tangentes a una cara)
PASO_SECCION = 0.5            # mm
WELD_DECIMALES = 4


# --------------------------------------------------------------------------- lectura

def leer_stl(ruta: Path) -> tuple[list[tuple[tuple[float, float, float], ...]], bool]:
    """Devuelve (triángulos, es_binario)."""
    datos = ruta.read_bytes()
    if len(datos) >= 84:
        n = struct.unpack_from("<I", datos, 80)[0]
        if 84 + n * 50 == len(datos):
            tris = []
            for i in range(n):
                v = struct.unpack_from("<12f", datos, 84 + i * 50)
                tris.append((v[3:6], v[6:9], v[9:12]))
            return tris, True
    # ASCII
    tris, actual = [], []
    for linea in datos.decode("utf-8", errors="replace").splitlines():
        partes = linea.split()
        if partes and partes[0] == "vertex":
            actual.append(tuple(float(x) for x in partes[1:4]))
            if len(actual) == 3:
                tris.append(tuple(actual))
                actual = []
    return tris, False


# --------------------------------------------------------------------------- análisis

@dataclass
class Componente:
    caras: int
    volumen: float
    zmin: float
    bbox_min: list[float]
    bbox_max: list[float]


@dataclass
class Reporte:
    archivo: str
    binario: bool
    caras: int
    estanca: bool
    aristas_abiertas: int
    aristas_no_manifold: int
    caras_degeneradas: int
    volumen: float
    bbox_min: list[float]
    bbox_max: list[float]
    componentes: list[Componente] = field(default_factory=list)

    @property
    def flotantes(self) -> list[Componente]:
        return [c for c in self.componentes if abs(c.zmin) > TOL_Z]


def _area(a, b, c) -> float:
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    cx, cy, cz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    return 0.5 * math.sqrt(cx * cx + cy * cy + cz * cz)


def _vol_signado(a, b, c) -> float:
    return (a[0] * (b[1] * c[2] - b[2] * c[1])
            - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0


def analizar(ruta: Path) -> Reporte:
    tris, binario = leer_stl(ruta)

    # Soldar vértices
    indice: dict[tuple, int] = {}
    coords: list[tuple] = []
    caras: list[tuple[int, int, int]] = []
    degeneradas = 0
    for t in tris:
        if _area(*t) < TOL_AREA_DEGENERADA:
            degeneradas += 1
        ids = []
        for v in t:
            k = tuple(round(x, WELD_DECIMALES) for x in v)
            if k not in indice:
                indice[k] = len(coords)
                coords.append(v)
            ids.append(indice[k])
        caras.append(tuple(ids))

    # Aristas
    aristas = Counter()
    for a, b, c in caras:
        for u, v in ((a, b), (b, c), (c, a)):
            aristas[(min(u, v), max(u, v))] += 1
    abiertas = sum(1 for n in aristas.values() if n == 1)
    no_manifold = sum(1 for n in aristas.values() if n > 2)

    # Componentes conexas (union-find por vértices compartidos)
    padre = list(range(len(coords)))

    def raiz(x: int) -> int:
        while padre[x] != x:
            padre[x] = padre[padre[x]]
            x = padre[x]
        return x

    for a, b, c in caras:
        ra, rb, rc = raiz(a), raiz(b), raiz(c)
        padre[rb] = ra
        padre[raiz(rc)] = ra

    grupos: dict[int, list[int]] = {}
    for i, (a, _, _) in enumerate(caras):
        grupos.setdefault(raiz(a), []).append(i)

    componentes = []
    for idx in grupos.values():
        vol = 0.0
        lo = [math.inf] * 3
        hi = [-math.inf] * 3
        for i in idx:
            t = tris[i]
            vol += _vol_signado(*t)
            for v in t:
                for k in range(3):
                    lo[k] = min(lo[k], v[k])
                    hi[k] = max(hi[k], v[k])
        componentes.append(Componente(len(idx), abs(vol), lo[2], lo, hi))
    componentes.sort(key=lambda c: (round(c.bbox_min[0], 2), round(c.bbox_min[1], 2), round(c.zmin, 2)))

    lo = [min(c.bbox_min[k] for c in componentes) for k in range(3)] if componentes else [0, 0, 0]
    hi = [max(c.bbox_max[k] for c in componentes) for k in range(3)] if componentes else [0, 0, 0]

    return Reporte(
        archivo=str(ruta), binario=binario, caras=len(caras),
        estanca=(abiertas == 0 and no_manifold == 0),
        aristas_abiertas=abiertas, aristas_no_manifold=no_manifold,
        caras_degeneradas=degeneradas,
        volumen=sum(c.volumen for c in componentes),
        bbox_min=lo, bbox_max=hi, componentes=componentes,
    )


def secciones(tris, zs: list[float]) -> list[tuple[float, list[float] | None]]:
    """Área y bbox XY de la sección z = cte (teorema de Green, sin armar contornos).

    Cada triángulo cortado aporta un segmento orientado según su normal exterior
    (interior a la izquierda), por lo que la suma del área con signo es exacta
    en mallas cerradas.
    """
    salida = []
    for z in zs:
        # Desplazamiento ínfimo: un corte que pasa exactamente por vértices (p. ej. el borde
        # de un chaflán) haría depender el resultado de cómo está triangulada la cara.
        z = z + 1.234e-6
        area = 0.0
        lo = [math.inf, math.inf]
        hi = [-math.inf, -math.inf]
        for a, b, c in tris:
            pts = []
            for p, q in ((a, b), (b, c), (c, a)):
                if (p[2] - z) * (q[2] - z) < 0:
                    t = (z - p[2]) / (q[2] - p[2])
                    pts.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
            if len(pts) != 2:
                continue
            ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
            vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
            nx, ny = uy * vz - uz * vy, uz * vx - ux * vz
            (x1, y1), (x2, y2) = pts
            if (x2 - x1) * (-ny) + (y2 - y1) * nx < 0:
                x1, y1, x2, y2 = x2, y2, x1, y1
            area += 0.5 * (x1 * y2 - x2 * y1)
            for x, y in pts:
                lo = [min(lo[0], x), min(lo[1], y)]
                hi = [max(hi[0], x), max(hi[1], y)]
        salida.append((area, lo + hi if area else None))
    return salida


# --------------------------------------------------------------------------- comandos

def _fmt3(v) -> str:
    return " × ".join(f"{x:.2f}" for x in v)


def imprimir_info(r: Reporte) -> None:
    dims = [r.bbox_max[k] - r.bbox_min[k] for k in range(3)]
    print(f"{r.archivo}")
    print(f"  formato      : {'binario' if r.binario else 'ASCII'} · {r.caras} caras")
    print(f"  dimensiones  : {_fmt3(dims)} mm · Zmin {r.bbox_min[2]:.2f}")
    print(f"  volumen      : {r.volumen:.1f} mm³ ({r.volumen / 1000:.2f} cm³)")
    print(f"  componentes  : {len(r.componentes)}")
    print(f"  estanca      : {'sí' if r.estanca else 'NO'}"
          f" (abiertas {r.aristas_abiertas}, no-manifold {r.aristas_no_manifold})")
    print(f"  degeneradas  : {r.caras_degeneradas}")


def cmd_check(rutas: list[Path]) -> int:
    fallas_total = 0
    for ruta in rutas:
        r = analizar(ruta)
        imprimir_info(r)
        fallas = []
        if not r.binario:
            fallas.append("no es STL binario")
        if not r.estanca:
            fallas.append("malla no estanca")
        if r.caras_degeneradas:
            print(f"  ! advertencia: {r.caras_degeneradas} caras degeneradas")
        flot = r.flotantes
        if flot:
            zs = sorted({round(c.zmin, 2) for c in flot})
            fallas.append(f"{len(flot)} componentes no apoyan en Z=0 (Zmin: {zs[:8]}{' …' if len(zs) > 8 else ''})")
        for f in fallas:
            print(f"  ✗ {f}")
        if not fallas:
            print("  ✓ OK")
        fallas_total += bool(fallas)
    return 1 if fallas_total else 0


def cmd_compare(a: Path, b: Path, paso: float = PASO_SECCION, tol_xy: float = TOL_BBOX) -> int:
    ra, rb = analizar(a), analizar(b)
    fallas = []
    z0 = min(ra.bbox_min[2], rb.bbox_min[2])
    z1 = max(ra.bbox_max[2], rb.bbox_max[2])
    # Niveles desfasados medio paso para no caer sobre caras horizontales.
    zs = [z0 + paso * (i + 0.5) for i in range(int((z1 - z0) / paso))]
    # Tolerancia vertical TOL_Z: cerca de caras casi horizontales (cima de una cúpula)
    # una diferencia de milésimas en Z se ve como décimas en XY. La sección nueva debe
    # coincidir con alguna sección vieja en z ± TOL_Z.
    tris_a, tris_b = leer_stl(a)[0], leer_stl(b)[0]
    sa = {d: secciones(tris_a, [z + d for z in zs]) for d in (-TOL_Z, 0.0, TOL_Z)}
    sb = secciones(tris_b, zs)
    peor = 0.0

    def difs(i):
        ab, bb = sb[i]
        mejor_area, mejor_cont = math.inf, math.inf
        for d in sa:
            aa, ba = sa[d][i]
            mejor_area = min(mejor_area, abs(aa - ab))
            if ba and bb:
                mejor_cont = min(mejor_cont, max(abs(x - y) for x, y in zip(ba, bb)))
            elif not ba and not bb:
                mejor_cont = 0.0
        return sa[0.0][i][0], ab, mejor_area, mejor_cont

    for i, z in enumerate(zs):
        aa, ab, dif, cont = difs(i)
        if aa > TOL_SECCION_AREA_ABS:
            peor = max(peor, dif / aa)
        if dif > max(TOL_SECCION_AREA_REL * aa, TOL_SECCION_AREA_ABS):
            fallas.append(f"sección z={z:.2f}: área {aa:.2f} → {ab:.2f} mm²")
        elif cont > tol_xy:
            fallas.append(f"sección z={z:.2f}: contorno XY cambia {cont:.3f} mm")
    if len(ra.componentes) != len(rb.componentes):
        fallas.append(f"componentes: {len(ra.componentes)} → {len(rb.componentes)}")
    for k, eje in enumerate("XYZ"):
        for nombre, va, vb in (("min", ra.bbox_min[k], rb.bbox_min[k]), ("max", ra.bbox_max[k], rb.bbox_max[k])):
            if abs(va - vb) > TOL_BBOX:
                fallas.append(f"bbox {eje}{nombre}: {va:.3f} → {vb:.3f}")

    def rel(x, y):
        return abs(x - y) / max(abs(x), 1e-9)

    if rel(ra.volumen, rb.volumen) > TOL_VOL_REL:
        fallas.append(f"volumen total: {ra.volumen:.1f} → {rb.volumen:.1f} mm³ ({rel(ra.volumen, rb.volumen):.2%})")
    if len(ra.componentes) == len(rb.componentes):
        for i, (ca, cb) in enumerate(zip(ra.componentes, rb.componentes)):
            if rel(ca.volumen, cb.volumen) > TOL_VOL_REL:
                fallas.append(f"componente {i} (origen {_fmt3(ca.bbox_min)}): volumen {ca.volumen:.1f} → {cb.volumen:.1f}")
    print(f"antes  : {a}  ({len(ra.componentes)} comp., {ra.volumen:.1f} mm³)")
    print(f"después: {b}  ({len(rb.componentes)} comp., {rb.volumen:.1f} mm³)")
    print(f"secciones: {len(zs)} cortes cada {paso} mm · máxima diferencia de área {peor:.3%}")
    for f in fallas:
        print(f"  ✗ {f}")
    if not fallas:
        print("  ✓ Geometría equivalente (dentro de tolerancia)")
    return 1 if fallas else 0


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pc = sub.add_parser("check", help="verificar reglas de publicación")
    pc.add_argument("stl", nargs="+", type=Path)
    pk = sub.add_parser("compare", help="regresión geométrica entre dos STL")
    pk.add_argument("antes", type=Path)
    pk.add_argument("despues", type=Path)
    pk.add_argument("--paso", type=float, default=PASO_SECCION, help="separación entre secciones en mm")
    pk.add_argument("--tol-xy", type=float, default=TOL_BBOX,
                    help="tolerancia de contorno por sección en mm (aceptar explícitamente una diferencia conocida y registrarla)")
    pi = sub.add_parser("info", help="métricas del STL")
    pi.add_argument("stl", nargs="+", type=Path)
    pi.add_argument("--json", action="store_true")
    args = p.parse_args(argv)

    if args.cmd == "check":
        return cmd_check(args.stl)
    if args.cmd == "compare":
        return cmd_compare(args.antes, args.despues, args.paso, args.tol_xy)
    for ruta in args.stl:
        r = analizar(ruta)
        if args.json:
            print(json.dumps(asdict(r), ensure_ascii=False, indent=2))
        else:
            imprimir_info(r)
    return 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
