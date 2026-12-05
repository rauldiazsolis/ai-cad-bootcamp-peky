// =============================================================================
// origen: lib/electronica/switch_6x6.scad@1.1.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Pulsador táctil 6×6 mm — ficha técnica + dummy de ensamble
// Uso en un proyecto: importar a comun/ (METODO.md §4).
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Hidden] */
version = "1.1.0"; // Versión del componente (METODO.md §5)

// Ficha técnica (mm). Pulsador táctil THT de 6 × 6 mm; existen variantes de
// altura de cuerpo y de vástago. A VERIFICAR CON CALIBRE en el modelo comprado:
// alto del cuerpo, diámetro y alto del vástago.
function switch_6x6_specs() = struct_set([], [
    "nombre",     "Pulsador táctil 6×6",
    "lado",       6.0,
    "cuerpo_h",   3.5,  // a verificar
    "vastago_d",  3.0,  // a verificar
    "vastago_h",  1.5   // a verificar
]);

module dummy_switch_6x6(specs = switch_6x6_specs()) {
    lado = struct_val(specs, "lado");
    cuerpo_h = struct_val(specs, "cuerpo_h");
    color("#37474F")
    cuboid([lado, lado, cuerpo_h], anchor = BOTTOM);

    color("#D32F2F")
    translate([0, 0, cuerpo_h - $profile_eps])
    cyl(h = struct_val(specs, "vastago_h") + $profile_eps, d = struct_val(specs, "vastago_d"), anchor = BOTTOM);
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_switch_6x6();
