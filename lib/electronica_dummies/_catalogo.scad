// =============================================================================
// Catálogo Visual — Dummies Electrónicos y Fijaciones (Valores por Omisión)
// Abrir en OpenSCAD para inspeccionar toda la librería en un solo plato.
// =============================================================================

include <BOSL2/std.scad>
include <../perfiles.scad>
use <esp32_c3.scad>
use <lipo_402030.scad>
use <switch_6x6.scad>
use <fijaciones.scad>

$fn = 48;

translate([-36, 0, 0]) dummy_esp32_c3();
translate([0, 0, 0])   dummy_lipo_402030();
translate([28, 0, 0])  dummy_switch_6x6();
translate([46, 0, 0])  standoff_pcb();
translate([60, 0, 0])  poste_inserto_heatset();
