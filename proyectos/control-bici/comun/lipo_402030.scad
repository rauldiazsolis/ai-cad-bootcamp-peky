// =============================================================================
// origen: lib/electronica/lipo_402030.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Dummy Batería LiPo 402030
// Uso en ensambles: use <.../comun/lipo_402030.scad>
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
bat_largo = 30.0; // [15:0.5:50]
bat_ancho = 20.0; // [10:0.5:40]
bat_alto  = 4.5;  // [2:0.5:12]

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

module dummy_lipo_402030(
    largo = 30.0,
    ancho = 20.0,
    alto  = 4.5
) {
    color("#78909C")
    cuboid([ancho, largo, alto], rounding = 1.0, edges = "Z", anchor = BOTTOM);
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_lipo_402030(largo = bat_largo, ancho = bat_ancho, alto = bat_alto);

