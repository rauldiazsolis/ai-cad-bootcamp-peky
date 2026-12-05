// =============================================================================
// origen: lib/electronica/switch_6x6.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Dummy Switch Táctil 6x6 mm
// Uso en ensambles: use <.../comun/switch_6x6.scad>
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
btn_lado      = 6.0; // [4:0.5:10]
btn_cuerpo_h  = 3.5; // [2:0.5:8]
btn_vastago_d = 3.0; // [1.5:0.5:5]
btn_vastago_h = 1.5; // [0.5:0.5:5]

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

module dummy_switch_6x6(
    lado      = 6.0,
    cuerpo_h  = 3.5,
    vastago_d = 3.0,
    vastago_h = 1.5
) {
    color("#37474F")
    cuboid([lado, lado, cuerpo_h], anchor = BOTTOM);

    color("#D32F2F")
    translate([0, 0, cuerpo_h - $profile_eps])
    cyl(h = vastago_h + $profile_eps, d = vastago_d, anchor = BOTTOM);
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_switch_6x6(
    lado = btn_lado,
    cuerpo_h = btn_cuerpo_h,
    vastago_d = btn_vastago_d,
    vastago_h = btn_vastago_h
);

