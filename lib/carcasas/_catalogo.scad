// =============================================================================
// Catálogo Visual — Carcasas (valores por omisión)
// Abrir en OpenSCAD para inspeccionar la categoría en un solo plato.
// =============================================================================

include <BOSL2/std.scad>
include <../perfiles.scad>
use <carcasa_inclinada.scad>

$fn = 48;

g = carcasa_geom(int_ancho = 24, int_largo = 46.5, espesor_pared = 2.2, espesor_piso = 3.2,
                 alto_frente = 16, alto_atras = 23, radio_borde = 4);

carcasa_hueca(g);
translate([40, 0, 0])
    tapa_inclinada(g, holgura_tapa = 0.2, espesor_tapa = 2.0, alto_labio = 3.0, espesor_labio = 1.4,
                   snap_saliente = 0.6, snap_largo = 8.0, snap_z_desde_borde = 1.1,
                   orificio_d = 7.2, paso_botones = 11.5, y_centro_botones = 3.0);
translate([-36, 0, 0])
    bandeja_switches(ancho = 23.4, largo = 37, piso_h = 1.2, pared_h = 2.0, lado_switch = 6.0, holgura = 0.2,
                     paso = 11.5, x_pernos = 10.2, y_pernos = 15.5);
translate([-36, 32, 0])
    keycap(d = 6.7, alto = 3.2, ala_d = 9.6, ala_h = 1.4, rebaje_d = 3.5, rebaje_prof = 0.8);
