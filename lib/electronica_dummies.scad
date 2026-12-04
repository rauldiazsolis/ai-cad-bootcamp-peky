// =============================================================================
// Biblioteca de Dummies Electrónicos y Fijaciones Mecánicas
// Uso: include <../../lib/electronica_dummies.scad>
//
// Provee envolventes paramétricas reales (ESP32-C3 SuperMini, LiPo 402030,
// switches táctiles 6x6 mm, conector USB-C) y fijaciones (standoffs PCB,
// postes para insertos heat-set M2/M2.5).
// =============================================================================

include <BOSL2/std.scad>
include <perfiles.scad>

// Dummy ESP32-C3 SuperMini apoyado en Z = 0, centrado en X/Y
module dummy_esp32_c3(
    largo = 22.5,
    ancho = 18.0,
    alto  = 4.5,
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

// Dummy batería LiPo 402030 apoyada en Z = 0, centrada en X/Y
module dummy_lipo_402030(
    largo = 30.0,
    ancho = 20.0,
    alto  = 4.5
) {
    color("#78909C")
    cuboid([ancho, largo, alto], rounding = 1.0, edges = "Z", anchor = BOTTOM);
}

// Dummy switch táctil 6x6 mm con vástago superior (apoyado en Z = 0)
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

// Standoff cilíndrico para apoyar/fijar PCB desde Z = 0
module standoff_pcb(
    h           = 3.0,
    od          = 5.0,
    id_tornillo = 2.0,
    con_agujero = true
) {
    difference() {
        cyl(h = h, d = od, chamfer2 = 0.3, anchor = BOTTOM);
        if (con_agujero) {
            translate([0, 0, -$profile_eps])
            cyl(h = h + 2 * $profile_eps, d = id_tornillo, anchor = BOTTOM);
        }
    }
}

// Poste receptor para inserto roscado metálico (heat-set M2 / M2.5)
// Regla DFM: od_poste >= 2 * od_inserto para evitar fisuras por expansión térmica
module poste_inserto_heatset(
    h            = 8.0,
    od_inserto   = 3.2,
    l_inserto    = 4.0,
    od_poste     = 0,
    chamfer_boca = 0.4
) {
    od_real = od_poste > 0 ? od_poste : max(6.4, od_inserto * 2.0);
    prof_hueco = min(h - 1.2, l_inserto + 0.8);

    difference() {
        cyl(h = h, d = od_real, anchor = BOTTOM);
        translate([0, 0, h - prof_hueco])
        cyl(
            h = prof_hueco + $profile_eps,
            d = od_inserto,
            chamfer2 = -chamfer_boca,
            anchor = BOTTOM
        );
    }
}
