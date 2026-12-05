// =============================================================================
// Catálogo Visual — Fijaciones mecánicas (valores por omisión)
// Abrir en OpenSCAD para inspeccionar toda la categoría en un solo plato.
// =============================================================================

include <BOSL2/std.scad>
include <../perfiles.scad>
use <fijaciones.scad>

$fn = 48;

translate([-7, 0, 0]) standoff_pcb();
translate([7, 0, 0])  poste_inserto_heatset();
