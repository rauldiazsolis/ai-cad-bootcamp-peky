// =============================================================================
// Catálogo Visual — Dummies Electrónicos (valores por omisión)
// Abrir en OpenSCAD para inspeccionar toda la librería en un solo plato.
// =============================================================================

include <BOSL2/std.scad>
include <../perfiles.scad>
use <esp32_c3.scad>
use <lipo_402030.scad>
use <switch_6x6.scad>

$fn = 48;

translate([-36, 0, 0]) dummy_esp32_c3();
translate([0, 0, 0])   dummy_lipo_402030();
translate([28, 0, 0])  dummy_switch_6x6();
