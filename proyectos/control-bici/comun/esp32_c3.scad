// =============================================================================
// origen: lib/electronica/esp32_c3.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Dummy ESP32-C3 SuperMini
// Uso en ensambles: use <.../comun/esp32_c3.scad>
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
pcb_largo = 22.5; // [15:0.5:40]
pcb_ancho = 18.0; // [12:0.5:30]
pcb_alto  = 4.5;  // [2:0.5:10]
con_usbc  = true;

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

module dummy_esp32_c3(
    largo    = 22.5,
    ancho    = 18.0,
    alto     = 4.5,
    con_usbc = true
) {
    pcb_h = 1.6;
    color("#2E7D32")
    cuboid([ancho, largo, pcb_h], anchor = BOTTOM);

    // Chip / antena / componentes superiores
    color("#1B5E20")
    translate([0, -1.5, pcb_h - $profile_eps])
    cuboid([ancho - 4.0, largo - 7.0, alto - pcb_h + $profile_eps], anchor = BOTTOM);

    if (con_usbc) {
        // Conector USB-C sobresaliendo en Y+
        color("#B0BEC5")
        translate([0, largo / 2 - 2.0, pcb_h - $profile_eps])
        cuboid([9.0, 7.5, 3.2 + $profile_eps], rounding = 1.2, edges = "Y", anchor = BOTTOM);
    }
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_esp32_c3(largo = pcb_largo, ancho = pcb_ancho, alto = pcb_alto, con_usbc = con_usbc);

