// =============================================================================
// Catálogo Visual — Fijaciones mecánicas (valores por omisión)
// Abrir en OpenSCAD para inspeccionar toda la categoría en un solo plato.
// =============================================================================

include <BOSL2/std.scad>
include <../perfiles.scad>
use <fijaciones.scad>
use <montura_manillar.scad>

$fn = 48;

translate([-7, 0, 0]) standoff_pcb();
translate([7, 0, 0])  poste_inserto_heatset();
translate([0, -30, 0]) montura_manillar(d_manillar = 22.2, largo = 32, ancho_silla = 28.4, dovetail_ancho = 11,
                                          dovetail_alto = 1.8, precinto_ancho = 4.8, precinto_alto = 2.2, recorte_riel = 0.15);
