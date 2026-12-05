// =============================================================================
// origen: lib/carcasas/carcasa_inclinada.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Carcasa inclinada con tapa snap-fit, bandeja porta-switches y keycaps
// Componente compartido por control-bici y control-bici-slim (METODO.md §9).
// Uso: include <BOSL2/std.scad>; include <.../proceso/perfiles.scad>;
//      use <.../comun/carcasa_inclinada.scad>
//
// Convenciones:
//   - Firma explícita: ningún módulo lee globales del archivo que lo importa.
//   - `g` es la geometría de la carcasa: un struct BOSL2 inmutable creado con
//     carcasa_geom(). Equivale a un objeto de configuración: una sola fuente
//     para las cotas que comparten carcasa, tapa, pilares y ensamble.
//   - Sistema de la carcasa: base en Z = 0, frente (lado del ciclista) en Y-.
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
// Pieza a previsualizar con valores por omisión
pieza_preview = "carcasa"; // [carcasa, tapa, bandeja, keycap]

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

// -----------------------------------------------------------------------------
// Geometría derivada (función pura → struct)
// -----------------------------------------------------------------------------
function carcasa_geom(int_ancho, int_largo, espesor_pared, espesor_piso, alto_frente, alto_atras, radio_borde) =
    let(
        ext_ancho = int_ancho + 2 * espesor_pared,
        ext_largo = int_largo + 2 * espesor_pared
    )
    struct_set([], [
        "int_ancho", int_ancho,
        "int_largo", int_largo,
        "ext_ancho", ext_ancho,
        "ext_largo", ext_largo,
        "espesor_pared", espesor_pared,
        "espesor_piso", espesor_piso,
        "alto_frente", alto_frente,
        "alto_atras", alto_atras,
        "radio_borde", radio_borde,
        // Pendiente ergonómica compartida entre exterior, interior y tapa
        "angulo", atan2(alto_atras - alto_frente, ext_largo),
        // Altura del plano superior en Y = 0 (pivote de la tapa)
        "z_media", (alto_frente + alto_atras) / 2
    ]);

// Coloca los hijos en el sistema del plano superior inclinado (origen en Y = 0, Z = z_media)
module en_plano_superior(g) {
    translate([0, 0, struct_val(g, "z_media")])
        rotate([struct_val(g, "angulo"), 0, 0])
            children();
}

// -----------------------------------------------------------------------------
// Cuerpo
// -----------------------------------------------------------------------------

// Bloque con esquinas verticales redondeadas, recortado por un plano inclinado.
// Base plana en Z = 0 para imprimir sin soportes.
module bloque_ergonomico(ancho, largo, h_frente, h_atras, radio, angulo, margen = 10.0) {
    h_media = (h_frente + h_atras) / 2;
    h_bruta = max(h_frente, h_atras) + margen;

    difference() {
        cuboid([ancho, largo, h_bruta], rounding = radio, edges = "Z", anchor = BOTTOM);
        translate([0, 0, h_media])
            rotate([angulo, 0, 0])
                cuboid([ancho + 2 * margen, largo + 2 * margen, h_bruta], anchor = BOTTOM);
    }
}

// Bañera hueca abierta arriba. `extra_corte` eleva el vaciado sobre el borde para abrir la boca limpia.
module carcasa_hueca(g, extra_corte = 2.0, radio_int_min = 1.0) {
    pared = struct_val(g, "espesor_pared");
    piso = struct_val(g, "espesor_piso");
    radio = struct_val(g, "radio_borde");
    angulo = struct_val(g, "angulo");

    difference() {
        bloque_ergonomico(struct_val(g, "ext_ancho"), struct_val(g, "ext_largo"),
                          struct_val(g, "alto_frente"), struct_val(g, "alto_atras"), radio, angulo);
        translate([0, 0, piso])
            bloque_ergonomico(struct_val(g, "int_ancho"), struct_val(g, "int_largo"),
                              struct_val(g, "alto_frente") - piso + extra_corte,
                              struct_val(g, "alto_atras") - piso + extra_corte,
                              max(radio_int_min, radio - pared), angulo);
    }
}

// Volumen de corte del puerto USB-C en la pared trasera (Y+)
module calado_usbc(g, z_centro, ancho, alto, radio) {
    pared = struct_val(g, "espesor_pared");
    translate([0, struct_val(g, "int_largo") / 2 + pared / 2, z_centro])
        rotate([90, 0, 0])
            cuboid([ancho, alto, pared + 2 * $profile_eps], rounding = radio, edges = "Z", anchor = CENTER);
}

// -----------------------------------------------------------------------------
// Tapa snap-fit
// -----------------------------------------------------------------------------

// Muescas en las paredes laterales donde encastran las pestañas de la tapa.
// La muesca excede el diente `holgura_muesca` hacia la pared y entra $profile_eps en la cavidad.
module muescas_snap(g, snap_saliente, snap_largo, holgura_tapa, alto_labio, snap_z_desde_borde,
                    alto_muesca = 1.4, holgura_muesca = 0.1) {
    int_ancho = struct_val(g, "int_ancho");
    ancho = snap_saliente + 2 * holgura_muesca + $profile_eps;
    x_centro = int_ancho / 2 + (snap_saliente - $profile_eps) / 2;

    en_plano_superior(g)
        for (sx = [-1, 1])
            translate([sx * x_centro, 0, -alto_labio + snap_z_desde_borde])
                cuboid([ancho, snap_largo + 2 * holgura_tapa, alto_muesca], anchor = CENTER);
}

// Tapa en su sistema local: Z = 0 es la cara exterior lisa, Z+ entra en la caja.
// El largo se proyecta sobre el plano inclinado (÷ cos) y el labio descuenta
// alto_labio·tan(ángulo) para no morder la pared al bajar inclinado.
module tapa_inclinada(g, holgura_tapa, espesor_tapa, alto_labio, espesor_labio,
                      snap_saliente, snap_largo, snap_z_desde_borde,
                      orificio_d, paso_botones, y_centro_botones, n_botones = 3,
                      snap_alto = 1.1, snap_chaflan = 0.4, radio_labio_min = 1.0, radio_hueco_min = 0.5) {
    angulo = struct_val(g, "angulo");
    radio = struct_val(g, "radio_borde");
    largo_plano = struct_val(g, "ext_largo") / cos(angulo);
    largo_labio = struct_val(g, "int_largo") / cos(angulo) - 2 * holgura_tapa - alto_labio * tan(angulo);
    ancho_labio = struct_val(g, "int_ancho") - 2 * holgura_tapa;
    radio_labio = max(radio_labio_min, radio - struct_val(g, "espesor_pared"));
    // La pestaña penetra en el labio $profile_eps + su chaflán: el bisel interior
    // queda dentro del labio y la unión no deja aristas coincidentes (regla 2).
    penetracion_snap = $profile_eps + snap_chaflan;

    difference() {
        union() {
            cuboid([struct_val(g, "ext_ancho"), largo_plano, espesor_tapa],
                   rounding = radio, edges = "Z", anchor = BOTTOM);

            // Labio perimetral hueco que guía la tapa dentro de la carcasa
            translate([0, 0, espesor_tapa - $profile_eps])
                difference() {
                    cuboid([ancho_labio, largo_labio, alto_labio + $profile_eps],
                           rounding = radio_labio, edges = "Z", anchor = BOTTOM);
                    translate([0, 0, -$profile_eps])
                        cuboid([ancho_labio - 2 * espesor_labio, largo_labio - 2 * espesor_labio,
                                alto_labio + 3 * $profile_eps],
                               rounding = max(radio_hueco_min, radio_labio - espesor_labio),
                               edges = "Z", anchor = BOTTOM);
                }

            // Pestañas snap-fit laterales con bisel de entrada
            for (sx = [-1, 1])
                translate([sx * (ancho_labio / 2 + (snap_saliente - penetracion_snap) / 2), 0,
                           espesor_tapa + alto_labio - snap_z_desde_borde])
                    cuboid([snap_saliente + penetracion_snap, snap_largo, snap_alto],
                           chamfer = snap_chaflan, edges = "Y", anchor = CENTER);
        }

        for (i = [0 : n_botones - 1])
            translate([0, y_centro_botones + (i - (n_botones - 1) / 2) * paso_botones, -$profile_eps])
                cyl(h = espesor_tapa + alto_labio + 2 * $profile_eps, d = orificio_d, anchor = BOTTOM);
    }
}

// Coloca la tapa cerrada sobre la carcasa (vista de ensamble)
module tapa_en_carcasa(g, espesor_tapa) {
    en_plano_superior(g)
        translate([0, 0, espesor_tapa])
            rotate([180, 0, 0])
                children();
}

// -----------------------------------------------------------------------------
// Botonera: pilares, bandeja porta-switches y keycaps
// -----------------------------------------------------------------------------

// Pilares desde el piso con pernos guía que sostienen la bandeja bajo el plano inclinado.
// `descuento` = distancia vertical desde el plano superior hasta la base de la bandeja.
module pilares_bandeja(g, x_pernos, y_pernos, y_centro, descuento,
                       d_pilar = 2.6, d_perno = 1.8, alto_perno = 1.8, chaflan_perno = 0.4) {
    piso = struct_val(g, "espesor_piso");
    for (sy = [-1, 1]) {
        y_pilar = y_centro + sy * y_pernos;
        z_techo = struct_val(g, "z_media") + y_pilar * tan(struct_val(g, "angulo")) - descuento;
        for (sx = [-1, 1])
            translate([sx * x_pernos, y_pilar, piso - $profile_eps]) {
                cyl(h = z_techo - piso + $profile_eps, d = d_pilar, anchor = BOTTOM);
                translate([0, 0, z_techo - piso])
                    cyl(h = alto_perno + $profile_eps, d = d_perno, chamfer2 = chaflan_perno, anchor = BOTTOM);
            }
    }
}

// Bandeja imprimible plana (Z = 0) que aloja los switches a presión, con ranuras para patitas.
module bandeja_switches(ancho, largo, piso_h, pared_h, lado_switch, holgura, paso, x_pernos, y_pernos,
                        n_botones = 3, x_ranura = 3.3, ranura = [1.6, 5.2], d_agujero = 2.2, radio = 1.0) {
    h_total = piso_h + pared_h;
    bolsillo = lado_switch + 2 * holgura;

    difference() {
        cuboid([ancho, largo, h_total], rounding = radio, edges = "Z", anchor = BOTTOM);

        for (i = [0 : n_botones - 1]) {
            y_sw = (i - (n_botones - 1) / 2) * paso;
            translate([0, y_sw, piso_h])
                cuboid([bolsillo, bolsillo, pared_h + $profile_eps], anchor = BOTTOM);
            for (sx = [-1, 1])
                translate([sx * x_ranura, y_sw, -$profile_eps])
                    cuboid([ranura[0], ranura[1], piso_h + 2 * $profile_eps], anchor = BOTTOM);
        }

        for (sy = [-1, 1], sx = [-1, 1])
            translate([sx * x_pernos, sy * y_pernos, -$profile_eps])
                cyl(h = h_total + 2 * $profile_eps, d = d_agujero, anchor = BOTTOM);
    }
}

// Keycap tipo sombrero de copa: ala anti-escape bajo la tapa y rebaje ciego que centra el vástago.
module keycap(d, alto, ala_d, ala_h, rebaje_d, rebaje_prof, chaflan = 0.5) {
    difference() {
        union() {
            cyl(h = ala_h, d = ala_d, anchor = BOTTOM);
            translate([0, 0, ala_h - $profile_eps])
                cyl(h = alto + $profile_eps, d = d, chamfer2 = chaflan, anchor = BOTTOM);
        }
        translate([0, 0, -$profile_eps])
            cyl(h = rebaje_prof + $profile_eps, d = rebaje_d, anchor = BOTTOM);
    }
}

// -----------------------------------------------------------------------------
// Vista previa individual (ignorada al importar con `use`)
// -----------------------------------------------------------------------------
$fn = 48;
g_demo = carcasa_geom(int_ancho = 24, int_largo = 46.5, espesor_pared = 2.2, espesor_piso = 3.2,
                      alto_frente = 16, alto_atras = 23, radio_borde = 4);
if (pieza_preview == "carcasa") {
    carcasa_hueca(g_demo);
} else if (pieza_preview == "tapa") {
    tapa_inclinada(g_demo, holgura_tapa = 0.2, espesor_tapa = 2.0, alto_labio = 3.0, espesor_labio = 1.4,
                   snap_saliente = 0.6, snap_largo = 8.0, snap_z_desde_borde = 1.1,
                   orificio_d = 7.2, paso_botones = 11.5, y_centro_botones = 3.0);
} else if (pieza_preview == "bandeja") {
    bandeja_switches(ancho = 23.4, largo = 37, piso_h = 1.2, pared_h = 2.0, lado_switch = 6.0, holgura = 0.2,
                     paso = 11.5, x_pernos = 10.2, y_pernos = 15.5);
} else {
    keycap(d = 6.7, alto = 3.2, ala_d = 9.6, ala_h = 1.4, rebaje_d = 3.5, rebaje_prof = 0.8);
}
