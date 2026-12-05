// =============================================================================
// origen: lib/electronica/esp32_c3.scad@1.1.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// ESP32-C3 SuperMini — ficha técnica + dummy de ensamble
// La ficha es el dato (SPOT del componente); el dummy se dibuja desde ella.
// Uso en un proyecto: importar a comun/ (METODO.md §4) y `use <…/comun/esp32_c3.scad>`.
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview] */
// Mostrar el conector USB-C
con_usbc = true;

/* [Hidden] */
version = "1.1.0"; // Versión del componente (METODO.md §5)

// Ficha técnica (mm). Fuentes: huella 22.52 × 18 mm según la documentación
// pública del SuperMini (mischianti.org, espboards.dev). Se usa 22.5: la
// diferencia de 0.02 mm la absorben las holguras del alojamiento.
// A VERIFICAR CON CALIBRE: espesor del PCB (una fuente sin verificar indica
// 0.8 mm), alto y saliente del conector USB-C (receptáculo típico ≈ 8.94 × 7.35 × 3.26).
function esp32_c3_supermini_specs() = struct_set([], [
    "nombre",         "ESP32-C3 SuperMini",
    "largo",          22.5,  // eje Y; el USB-C mira hacia Y+
    "ancho",          18.0,  // eje X
    "alto",           4.5,   // envolvente total sobre la base del PCB (componentes incluidos)
    "pcb_espesor",    1.6,   // a verificar
    "usbc_ancho",     9.0,   // a verificar
    "usbc_largo",     7.5,   // a verificar
    "usbc_alto",      3.2,   // a verificar; apoyado sobre la cara superior del PCB
    "usbc_saliente",  1.75,  // cuánto sobresale del borde Y+ del PCB (a verificar)
    "usbc_radio",     1.2,
    "chip_margen_x",  4.0,   // envolvente de componentes: ancho - margen
    "chip_margen_y",  7.0,   // envolvente de componentes: largo - margen
    "chip_desfase_y", -1.5
]);

// Altura del centro del conector sobre la base del PCB (derivada de la ficha)
function esp32_c3_usbc_centro_z(s) = struct_val(s, "pcb_espesor") + struct_val(s, "usbc_alto") / 2;

module dummy_esp32_c3(specs = esp32_c3_supermini_specs(), con_usbc = true) {
    largo = struct_val(specs, "largo");
    ancho = struct_val(specs, "ancho");
    pcb_h = struct_val(specs, "pcb_espesor");
    color("#2E7D32")
    cuboid([ancho, largo, pcb_h], anchor = BOTTOM);

    color("#1B5E20")
    translate([0, struct_val(specs, "chip_desfase_y"), pcb_h - $profile_eps])
    cuboid([ancho - struct_val(specs, "chip_margen_x"), largo - struct_val(specs, "chip_margen_y"),
            struct_val(specs, "alto") - pcb_h + $profile_eps], anchor = BOTTOM);

    if (con_usbc) {
        usbc_largo = struct_val(specs, "usbc_largo");
        color("#B0BEC5")
        translate([0, largo / 2 + struct_val(specs, "usbc_saliente") - usbc_largo / 2, pcb_h - $profile_eps])
        cuboid([struct_val(specs, "usbc_ancho"), usbc_largo, struct_val(specs, "usbc_alto") + $profile_eps],
               rounding = struct_val(specs, "usbc_radio"), edges = "Y", anchor = BOTTOM);
    }
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_esp32_c3(con_usbc = con_usbc);
