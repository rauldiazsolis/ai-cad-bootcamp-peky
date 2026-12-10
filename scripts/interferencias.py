#!/usr/bin/env python3
"""Detecta interferencias (volumen compartido) entre los cuerpos de un ensamble.

Convención que debe cumplir el .scad del producto (METODO.md §9, §11):

    vista = "cuerpo";        // valor extra del desplegable de vista
    cuerpo = "";             // en /* [Hidden] */
    function cuerpos() = ["carcasa", "tapa", "esp32-c3", "switch-1", ...];
    // Pares que se tocan a propósito (encastre a presión, etc.): [a, b, motivo]
    function interferencias_permitidas() = [];
    module cuerpo(nombre) { ... }   // el cuerpo en su posición de ensamble
    // y en la vista:  else if (vista == "cuerpo") { echo(CUERPOS = cuerpos(),
    //                     PERMITIDAS = interferencias_permitidas()); cuerpo(cuerpo); }

`ensamble()` se arma con `cuerpo()` (SPOT): lo que se verifica es lo que se ve.

Pasos: 1) lee la lista de cuerpos, 2) exporta cada cuerpo a STL en su posición,
3) descarta pares cuyas cajas no se solapan, 4) calcula `intersection()` de cada
par restante con OpenSCAD y mide, por cada trozo, la penetración equivalente
2·V/A (espesor de la lámina compartida: V volumen, A superficie). Un apoyo deja
láminas de micras (ruido del STL); un choque, décimas o milímetros. La caja del
trozo se informa en coordenadas del ensamble (en piezas inclinadas exagera Z).

Ejemplos:
    python scripts/interferencias.py proyectos/control-bici/productos/control-bici/control_bici.scad
    python scripts/interferencias.py pieza.scad -D perfil_material=PETG_04 --salida tmp/interf

Sale con código 1 si hay alguna interferencia no permitida con penetración >= --tol.
Las intersecciones quedan como STL en --salida para verlas en OpenSCAD.
"""

from __future__ import annotations

import argparse
import itertools
import json
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_stl  # noqa: E402
from export import encontrar_openscad, soporta_manifold  # noqa: E402

TOL_PENETRACION = 0.01  # mm: por debajo es ruido numérico de un apoyo (caras coplanares)


def _defines(pares: list[str]) -> list[str]:
    out = []
    for d in pares:
        var, _, valor = d.partition("=")
        es_numero = valor.replace(".", "", 1).lstrip("-").isdigit() or valor in ("true", "false")
        out += ["-D", f"{var}={valor}" if es_numero else f'{var}="{valor}"']
    return out


def _correr(cmd: list[str]) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")


def leer_cuerpos(openscad: str, scad: Path, defines: list[str], tmp: Path) -> tuple[list[str], list[list[str]]]:
    eco = tmp / "cuerpos.echo"
    r = _correr([openscad, *defines, "-D", 'vista="cuerpo"', "-D", 'cuerpo=""', "-o", str(eco), str(scad)])
    texto = eco.read_text(encoding="utf-8", errors="replace") if eco.exists() else r.stdout + r.stderr
    m = re.search(r"CUERPOS = (\[.*?\])(?:, PERMITIDAS = (\[.*\]))?\s*$", texto, re.M)
    if not m:
        sys.exit(f"{scad}: no publica la lista de cuerpos (falta vista = \"cuerpo\"; ver la ayuda de este script).\n"
                 + (r.stderr[-800:] if r.returncode else ""))
    return json.loads(m.group(1)), json.loads(m.group(2) or "[]")


def exportar(openscad: str, backend: list[str], scad: Path, defines: list[str], nombre: str, destino: Path) -> Path:
    stl = destino / f"cuerpo_{nombre}.stl"
    r = _correr([openscad, *backend, "--export-format", "binstl", *defines,
                 "-D", 'vista="cuerpo"', "-D", f'cuerpo="{nombre}"', "-o", str(stl), str(scad)])
    if r.returncode != 0 or not stl.exists():
        sys.exit(f"No se pudo exportar el cuerpo '{nombre}':\n{r.stderr[-800:]}")
    return stl


def caja(stl: Path) -> tuple[list[float], list[float]]:
    tris, _ = check_stl.leer_stl(stl)
    xs = [v for t in tris for v in t]
    return [min(p[k] for p in xs) for k in range(3)], [max(p[k] for p in xs) for k in range(3)]


def solapan(a, b, margen: float = 0.001) -> bool:
    return all(a[0][k] < b[1][k] - margen and b[0][k] < a[1][k] - margen for k in range(3))


def penetracion(stl: Path) -> list[tuple[float, float, list[float], list[float]]]:
    """Por trozo conexo de la intersección: (penetración 2V/A, volumen, caja min, caja max)."""
    tris, _ = check_stl.leer_stl(stl)
    rep = check_stl.analizar(stl)
    out = []
    for c in rep.componentes:
        area = sum(check_stl._area(*t) for t in tris
                   if all(c.bbox_min[k] - 1e-4 <= v[k] <= c.bbox_max[k] + 1e-4 for v in t for k in range(3)))
        out.append((2 * c.volumen / area if area else 0.0, c.volumen, c.bbox_min, c.bbox_max))
    return sorted(out, key=lambda x: -x[0])


def intersectar(openscad: str, backend: list[str], a: Path, b: Path, destino: Path) -> list | None:
    """Trozos de la intersección (ver `penetracion`), o None si no comparten volumen."""
    nombre = f"interf_{a.stem[7:]}__{b.stem[7:]}"
    wrapper = destino / f"{nombre}.scad"
    wrapper.write_text(f'intersection() {{ import("{a.as_posix()}"); import("{b.as_posix()}"); }}\n', encoding="utf-8")
    stl = destino / f"{nombre}.stl"
    stl.unlink(missing_ok=True)
    r = _correr([openscad, *backend, "--export-format", "binstl", "-o", str(stl), str(wrapper)])
    wrapper.unlink(missing_ok=True)
    if r.returncode != 0 or not stl.exists() or stl.stat().st_size <= 84:
        stl.unlink(missing_ok=True)
        if "empty" in (r.stdout + r.stderr).lower() or r.returncode == 0:
            return None
        sys.exit(f"OpenSCAD falló al intersectar {a.name} y {b.name}:\n{r.stderr[-800:]}")
    return penetracion(stl)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("scad", type=Path)
    p.add_argument("-D", dest="defines", action="append", default=[], metavar="VAR=VALOR",
                   help="sobrescribir una variable (repetible), como en export.py")
    p.add_argument("--tol", type=float, default=TOL_PENETRACION,
                   help=f"penetración mínima en mm para contar como interferencia (por omisión {TOL_PENETRACION})")
    p.add_argument("--salida", type=Path, help="carpeta para los STL de cuerpos e intersecciones (por omisión, temporal)")
    p.add_argument("--openscad", help="ruta al ejecutable de OpenSCAD")
    p.add_argument("-j", "--procesos", type=int, default=4, help="exportaciones en paralelo")
    args = p.parse_args()

    if not args.scad.exists():
        sys.exit(f"No existe {args.scad}")
    openscad = encontrar_openscad(args.openscad)
    backend = ["--backend=manifold"] if soporta_manifold(openscad) else []
    defines = _defines(args.defines)
    destino = args.salida or Path(tempfile.mkdtemp(prefix="interferencias_"))
    destino.mkdir(parents=True, exist_ok=True)
    scad = args.scad.resolve()

    nombres, permitidas = leer_cuerpos(openscad, scad, defines, destino)
    if len(set(nombres)) != len(nombres):
        sys.exit(f"Nombres de cuerpo repetidos: {nombres}")
    motivo_ok = {frozenset(x[:2]): (x[2] if len(x) > 2 else "") for x in permitidas}
    print(f"{args.scad.name}: {len(nombres)} cuerpos → {', '.join(nombres)}")

    with ThreadPoolExecutor(args.procesos) as ex:
        stls = dict(zip(nombres, ex.map(lambda n: exportar(openscad, backend, scad, defines, n, destino), nombres)))
    cajas = {n: caja(s) for n, s in stls.items()}

    pares = [(a, b) for a, b in itertools.combinations(nombres, 2) if solapan(cajas[a], cajas[b])]
    print(f"{len(pares)} de {len(nombres) * (len(nombres) - 1) // 2} pares con cajas solapadas → intersección\n")
    with ThreadPoolExecutor(args.procesos) as ex:
        resultados = list(ex.map(lambda ab: intersectar(openscad, backend, stls[ab[0]], stls[ab[1]], destino), pares))

    errores = 0
    filas = []
    interfieren = set()
    for (a, b), res in zip(pares, resultados):
        trozos = [t for t in (res or []) if t[0] >= args.tol]
        if not trozos:
            continue
        clave = frozenset((a, b))
        interfieren.add(clave)
        if clave in motivo_ok:
            estado = f"permitida ({motivo_ok[clave]})"
        else:
            estado = "INTERFERENCIA"
            errores += 1
        lineas = [f"  {a} × {b}: {estado} · {len(trozos)} trozo(s), {sum(t[1] for t in trozos):.2f} mm³"]
        for pen, vol, lo, hi in trozos:
            lineas.append(f"      penetración ≈ {pen:.2f} mm  ({vol:.2f} mm³)  en X {lo[0]:.1f}…{hi[0]:.1f}"
                          f"  Y {lo[1]:.1f}…{hi[1]:.1f}  Z {lo[2]:.1f}…{hi[2]:.1f}")
        filas.append((max(t[0] for t in trozos), "\n".join(lineas)))
    for _, f in sorted(filas, key=lambda x: -x[0]):
        print(f)

    no_usadas = [sorted(k) for k in motivo_ok if k not in interfieren]
    for k in no_usadas:
        print(f"  aviso: permitida {k} pero no interfiere (¿sobra la excepción?)")

    print(f"\nSTL de cuerpos e intersecciones en {destino}")
    print("OK: sin interferencias." if not errores else f"FALLA: {errores} interferencia(s) no permitida(s).")
    return 1 if errores else 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
