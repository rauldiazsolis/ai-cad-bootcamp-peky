// =============================================================================
// BATCH #3B (Módulo 3): Control Remoto Slim USB-C (Sin Batería) para Bicicleta
// Fase 1: Diseño ultradelgado (ESP32-C3 SuperMini por OTG) + keycaps centrados
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

// -----------------------------------------------------------------------------
// 1. INTERFAZ DE PARÁMETROS (Hardware + Ergonomía)
// -----------------------------------------------------------------------------
perfil_material = "PLA_04"; // [PLA_04, PETG_04, TPU_04]

// Electrónica (ESP32-C3 SuperMini alimentado directo por USB-C del celular)
pcb_largo  = 22.5;
pcb_ancho  = 18.0;
pcb_alto   = 4.5;

// Dimensiones de la carcasa (ultradelgada al eliminar la LiPo)
holgura_interna     = 2.0;  // Espacio libre por lado alrededor del PCB
largo_extra_botones = 20.0; // Largo interno total = 46.5 mm para 3 botones cómodos
espesor_pared       = 2.2;
espesor_piso        = 3.2;  // 1.8 mm canal cola de milano + 1.4 mm sólido

// Ergonomía: perfil slim inclinado hacia el pulgar
alto_frente     = 10.5; // Altura en Y- (lado hacia el ciclista)
alto_atras      = 15.0; // Altura en Y+ (lado hacia adelante / USB-C)
radio_borde     = 4.0;

// Puerto USB-C en pared trasera (Y+)
usbc_ancho      = 10.5;
usbc_alto       = 5.0;
usbc_radio      = 1.5;
usbc_offset_z   = 2.6;  // Centro del conector sobre la base del PCB

// Tapa y encastre snap-fit
espesor_tapa    = 2.0;
alto_labio      = 2.6;
espesor_labio   = 1.4;
snap_saliente   = 0.6;
snap_largo      = 8.0;

// Pulsadores táctiles (3 en fila), bandeja porta-switches y keycaps con rebaje
btn_lado            = 6.0;
btn_cuerpo_h        = 3.5;  // Altura del cuerpo del switch
btn_vastago_d       = 3.0;  // Diámetro del vástago del switch 6x6 mm
btn_paso_y          = 11.5;
btn_orificio_d      = 7.2;
keycap_saliente     = 1.2;
keycap_ala_h        = 1.4;  // Espesor del ala inferior (permite rebaje sin debilitar)
keycap_ala_d        = btn_orificio_d + 2.4;
keycap_rebaje_prof  = 0.8;  // Rebaje en Z=0 del keycap para centrar el vástago
keycap_luz_switch   = 0.5;  // Recorrido/luz libre entre brida del keycap y cuerpo switch
bandeja_piso_h      = 1.2;
bandeja_pared_h     = 2.0;
bandeja_largo       = 2 * btn_paso_y + btn_lado + 8.0;
bandeja_ancho       = 21.4; // Calza dentro de int_ancho (22.0 mm)

// Montura al manillar (compatible con cola de milano)
d_manillar      = 22.2; // 22.2 mm zona de puños | 31.8 mm cerca del stem
montura_largo   = 32.0;
dovetail_ancho  = 11.0;
dovetail_alto   = 1.8;
precinto_ancho  = 4.8;
precinto_alto   = 2.2;

// Modo de visualización y ayudas (en Fase 2 exportar en modo "impresion")
modo_vista                  = "impresion"; // [ensamblado, impresion]
// Pieza a exportar en modo impresion (placa = cama completa del batch)
pieza_export                = "placa"; // [placa, carcasa, tapa, bandeja, keycap, montura]
incluir_mockups_impresion   = true;
ver_corte_mitad             = false;
ver_tapa                    = true;
mostrar_electronica_ref     = false;

$fn = 48;

/* [Hidden] */
// Versiones (METODO.md §3). Producto = composición de piezas.
version          = "1.0.0";
version_carcasa  = "1.0.0";
version_tapa     = "1.0.0";
version_bandeja  = "1.0.0";
version_keycap   = "1.0.0";
version_montura  = "1.0.0";

// -----------------------------------------------------------------------------
// 2. CÁLCULOS DERIVADOS (Sin números mágicos)
// -----------------------------------------------------------------------------
int_ancho = pcb_ancho + 2 * holgura_interna;
int_largo = pcb_largo + largo_extra_botones + 2 * holgura_interna;

ext_ancho = int_ancho + 2 * espesor_pared;
ext_largo = int_largo + 2 * espesor_pared;

angulo_pendiente = atan2(alto_atras - alto_frente, ext_largo);

holgura_pcb     = profile_holgura_deslizante(perfil_material);
holgura_tapa    = profile_holgura_presion(perfil_material);
z_base_pcb      = espesor_piso + 0.6; // 0.6 mm de luz bajo el PCB para pines/soldaduras
y_centro_pcb    = int_largo / 2 - pcb_largo / 2 - holgura_pcb;

y_centro_btns   = 3.0;
keycap_d        = btn_orificio_d - 2 * holgura_pcb;
keycap_rebaje_d = btn_vastago_d + 2 * holgura_pcb;

// -----------------------------------------------------------------------------
// 3. MÓDULOS DE GEOMETRÍA
// -----------------------------------------------------------------------------

module bloque_ergonomico(ancho, largo, h_frente, h_atras, radio) {
    h_media = (h_frente + h_atras) / 2;
    h_bruta = max(h_frente, h_atras) + 10.0;

    difference() {
        cuboid([ancho, largo, h_bruta], rounding=radio, edges="Z", anchor=BOTTOM);

        translate([0, 0, h_media])
            rotate([angulo_pendiente, 0, 0])
                cuboid([ancho + 20, largo + 20, h_bruta], anchor=BOTTOM);
    }
}

module carcasa_base() {
    radio_int = max(1.0, radio_borde - espesor_pared);
    h_corte_extra = 2.0;

    difference() {
        bloque_ergonomico(ext_ancho, ext_largo, alto_frente, alto_atras, radio_borde);

        translate([0, 0, espesor_piso])
            bloque_ergonomico(
                int_ancho,
                int_largo,
                alto_frente - espesor_piso + h_corte_extra,
                alto_atras  - espesor_piso + h_corte_extra,
                radio_int
            );
    }
}

// Rieles bajos desde el piso para sostener y centrar el PCB + tope anti-empuje USB-C
module rieles_pcb() {
    ancho_canal_pcb = pcb_ancho + 2 * holgura_pcb;
    ancho_rieles    = (int_ancho - ancho_canal_pcb) / 2;
    solapa_apoyo    = 1.2;
    alto_guia       = 1.6;

    for (sx = [-1, 1]) {
        translate([sx * (int_ancho / 2 - (ancho_rieles + solapa_apoyo) / 2), y_centro_pcb, espesor_piso - $profile_eps])
            cuboid([ancho_rieles + solapa_apoyo + 0.2, pcb_largo, z_base_pcb - espesor_piso + $profile_eps], anchor=BOTTOM);

        translate([sx * (int_ancho / 2 - ancho_rieles / 2), y_centro_pcb, z_base_pcb - $profile_eps])
            cuboid([ancho_rieles + 0.2, pcb_largo, alto_guia + $profile_eps], anchor=BOTTOM);
    }

    // Tope frontal en Y- apoyado desde el piso (no hay LiPo debajo en el modelo slim)
    y_tope_frontal = y_centro_pcb - pcb_largo / 2 - holgura_pcb - 0.8;
    translate([0, y_tope_frontal, espesor_piso - $profile_eps])
        cuboid([pcb_ancho * 0.6, 1.6, (z_base_pcb - espesor_piso) + alto_guia + $profile_eps],
               rounding=0.4, edges="Z", anchor=BOTTOM);
}

module calado_usbc() {
    z_centro_usbc = z_base_pcb + usbc_offset_z;
    translate([0, int_largo / 2 + espesor_pared / 2, z_centro_usbc])
        rotate([90, 0, 0])
            cuboid([usbc_ancho, usbc_alto, espesor_pared + 2 * $profile_eps],
                   rounding=usbc_radio, edges="Z", anchor=CENTER);
}

module electronica_referencia() {
    // PCB ESP32-C3 SuperMini
    %color("ForestGreen", 0.75)
        translate([0, y_centro_pcb, z_base_pcb])
            cuboid([pcb_ancho, pcb_largo, 1.6], anchor=BOTTOM);

    // Conector USB-C sobre el PCB
    %color("LightGrey", 0.9)
        translate([0, y_centro_pcb + pcb_largo / 2 - 3.5, z_base_pcb + 1.6])
            cuboid([9.0, 7.5, 3.2], rounding=1.0, edges="Y", anchor=BOTTOM);

    // 3 pulsadores 6x6 mm con su vástago entrando en el rebaje de cada keycap
    z_media = (alto_frente + alto_atras) / 2;
    z_techo_sw = -(keycap_ala_h + keycap_luz_switch);
    translate([0, 0, z_media])
        rotate([angulo_pendiente, 0, 0]) {
            %color("Crimson", 0.8)
                for (i = [-1, 0, 1]) {
                    translate([0, -y_centro_btns + i * btn_paso_y, z_techo_sw]) {
                        cuboid([btn_lado, btn_lado, btn_cuerpo_h], anchor=TOP);
                        cyl(h=1.2, d=btn_vastago_d, anchor=BOTTOM);
                    }
                }
        }
}

module muescas_snap_carcasa() {
    z_media = (alto_frente + alto_atras) / 2;
    translate([0, 0, z_media])
        rotate([angulo_pendiente, 0, 0])
            for (sx = [-1, 1]) {
                translate([sx * (int_ancho / 2 + snap_saliente / 2 - 0.1), 0, -alto_labio + 1.0])
                    cuboid([snap_saliente + 0.4, snap_largo + 2 * holgura_tapa, 1.4], anchor=CENTER);
            }
}

module tapa_superior_local() {
    largo_plano     = ext_largo / cos(angulo_pendiente);
    int_largo_plano = int_largo / cos(angulo_pendiente) - 2 * holgura_tapa - alto_labio * tan(angulo_pendiente);
    int_ancho_tapa  = int_ancho - 2 * holgura_tapa;
    radio_labio     = max(1.0, radio_borde - espesor_pared);

    difference() {
        union() {
            cuboid([ext_ancho, largo_plano, espesor_tapa],
                   rounding=radio_borde, edges="Z", anchor=BOTTOM);

            translate([0, 0, espesor_tapa - $profile_eps])
                difference() {
                    cuboid([int_ancho_tapa, int_largo_plano, alto_labio + $profile_eps],
                           rounding=radio_labio, edges="Z", anchor=BOTTOM);
                    translate([0, 0, -$profile_eps])
                        cuboid([int_ancho_tapa - 2 * espesor_labio,
                                int_largo_plano - 2 * espesor_labio,
                                alto_labio + 3 * $profile_eps],
                               rounding=max(0.5, radio_labio - espesor_labio), edges="Z", anchor=BOTTOM);
                }

            for (sx = [-1, 1]) {
                translate([sx * (int_ancho_tapa / 2 + snap_saliente / 2 - 0.1), 0, espesor_tapa + alto_labio - 1.0])
                    cuboid([snap_saliente + 0.2, snap_largo, 1.1],
                           chamfer=0.4, edges="Y", anchor=CENTER);
            }
        }

        for (i = [-1, 0, 1]) {
            translate([0, y_centro_btns + i * btn_paso_y, -$profile_eps])
                cyl(h=espesor_tapa + alto_labio + 2 * $profile_eps, d=btn_orificio_d, anchor=BOTTOM);
        }
    }
}

module pilares_botones() {
    z_media = (alto_frente + alto_atras) / 2;
    descuento_stack = keycap_ala_h + keycap_luz_switch + btn_cuerpo_h + bandeja_piso_h;

    for (sy = [-1, 1]) {
        y_pilar = -y_centro_btns + sy * (bandeja_largo / 2 - 3.0);
        z_techo_pilar = z_media + y_pilar * tan(angulo_pendiente) - descuento_stack;
        for (sx = [-1, 1]) {
            x_pilar = sx * (int_ancho / 2 - 1.8);
            translate([x_pilar, y_pilar, espesor_piso - $profile_eps]) {
                cyl(h=z_techo_pilar - espesor_piso + $profile_eps, d=2.6, anchor=BOTTOM);
                translate([0, 0, z_techo_pilar - espesor_piso])
                    cyl(h=1.8 + $profile_eps, d=1.8, chamfer2=0.4, anchor=BOTTOM);
            }
        }
    }
}

module bandeja_switches_local() {
    h_total = bandeja_piso_h + bandeja_pared_h;
    lado_bolsillo = btn_lado + 2 * holgura_tapa;

    difference() {
        cuboid([bandeja_ancho, bandeja_largo, h_total], rounding=1.0, edges="Z", anchor=BOTTOM);

        for (i = [-1, 0, 1]) {
            y_sw = i * btn_paso_y;
            translate([0, y_sw, bandeja_piso_h])
                cuboid([lado_bolsillo, lado_bolsillo, bandeja_pared_h + $profile_eps], anchor=BOTTOM);

            for (sx = [-1, 1]) {
                translate([sx * 3.3, y_sw, -$profile_eps])
                    cuboid([1.6, 5.2, bandeja_piso_h + 2 * $profile_eps], anchor=BOTTOM);
            }
        }

        for (sy = [-1, 1], sx = [-1, 1]) {
            translate([sx * (int_ancho / 2 - 1.8), sy * (bandeja_largo / 2 - 3.0), -$profile_eps])
                cyl(h=h_total + 2 * $profile_eps, d=2.2, anchor=BOTTOM);
        }
    }
}

module canal_montura() {
    w_boca  = dovetail_ancho - 2 * dovetail_alto + 2 * holgura_pcb;
    w_techo = dovetail_ancho + 2 * holgura_pcb;
    l_canal = ext_largo * 0.72;

    translate([0, -ext_largo / 2 + l_canal / 2 - $profile_eps, -$profile_eps])
        rotate([90, 0, 0])
            linear_extrude(height=l_canal, center=true)
                polygon([
                    [-w_boca / 2, 0],
                    [ w_boca / 2, 0],
                    [ w_techo / 2, dovetail_alto + $profile_eps],
                    [-w_techo / 2, dovetail_alto + $profile_eps]
                ]);
}

// Tapita (keycap) con rebaje centrado en Z=0 para alojar el vástago del switch
module keycap_boton() {
    alto_cil = espesor_tapa + keycap_saliente;
    difference() {
        union() {
            cyl(h=keycap_ala_h, d=keycap_ala_d, anchor=BOTTOM);
            translate([0, 0, keycap_ala_h - $profile_eps])
                cyl(h=alto_cil + $profile_eps, d=keycap_d, chamfer2=0.5, anchor=BOTTOM);
        }

        // Rebaje ciego en la base (Z = 0) para centrar el keycap sobre el vástago del switch
        translate([0, 0, -$profile_eps])
            cyl(h=keycap_rebaje_prof + $profile_eps, d=keycap_rebaje_d, anchor=BOTTOM);
    }
}

module montura_manillar_local() {
    r_man             = d_manillar / 2;
    espesor_cresta    = 4.5;
    abrazadera_bajada = 4.5;
    alto_bloque       = espesor_cresta + abrazadera_bajada;
    y_centro_bloque   = r_man - abrazadera_bajada + alto_bloque / 2;
    ancho_silla       = ext_ancho;
    w_boca            = dovetail_ancho - 2 * dovetail_alto;
    w_techo           = dovetail_ancho;

    difference() {
        linear_extrude(height=montura_largo) {
            difference() {
                union() {
                    translate([0, y_centro_bloque])
                        square([ancho_silla, alto_bloque], center=true);

                    translate([0, r_man + espesor_cresta - 0.1])
                        polygon([
                            [-w_boca / 2, 0],
                            [ w_boca / 2, 0],
                            [ w_techo / 2, dovetail_alto - 0.05],
                            [-w_techo / 2, dovetail_alto - 0.05]
                        ]);
                }
                circle(r=r_man);
            }
        }

        for (sz = [montura_largo * 0.25, montura_largo * 0.75]) {
            translate([0, r_man + espesor_cresta / 2, sz])
                cuboid([ancho_silla + 2 * $profile_eps, precinto_alto, precinto_ancho], anchor=CENTER);
        }
    }
}

// -----------------------------------------------------------------------------
// 4. ENSAMBLAJE / PREVIEW
// -----------------------------------------------------------------------------
module carcasa_completa() {
    difference() {
        union() {
            carcasa_base();
            rieles_pcb();
            pilares_botones();
        }
        calado_usbc();
        muescas_snap_carcasa();
        canal_montura();
    }
}

module tapa_ensamblada() {
    z_media = (alto_frente + alto_atras) / 2;
    color("SteelBlue")
        translate([0, 0, z_media])
            rotate([angulo_pendiente, 0, 0])
                translate([0, 0, espesor_tapa])
                    rotate([180, 0, 0])
                        tapa_superior_local();
}

module keycaps_ensamblados() {
    z_media = (alto_frente + alto_atras) / 2;
    color("OrangeRed")
        translate([0, 0, z_media])
            rotate([angulo_pendiente, 0, 0])
                for (i = [-1, 0, 1]) {
                    translate([0, -y_centro_btns + i * btn_paso_y, -keycap_ala_h])
                        keycap_boton();
                }
}

module bandeja_ensamblada() {
    z_media = (alto_frente + alto_atras) / 2;
    z_base_bandeja = -(keycap_ala_h + keycap_luz_switch + btn_cuerpo_h + bandeja_piso_h);
    color("OliveDrab")
        translate([0, 0, z_media])
            rotate([angulo_pendiente, 0, 0])
                translate([0, -y_centro_btns, z_base_bandeja])
                    bandeja_switches_local();
}

module montura_ensamblada() {
    r_man = d_manillar / 2;
    espesor_cresta = 4.5;
    color("DimGray")
        translate([0, -ext_largo / 2 + montura_largo, -(r_man + espesor_cresta)])
            rotate([90, 0, 0])
                montura_manillar_local();
}

// Pieza individual centrada en (0, 0) y apoyada en Z = 0 (STL <pieza>_vX.Y.stl)
module pieza_individual(nombre) {
    if (nombre == "carcasa") carcasa_completa();
    else if (nombre == "tapa") tapa_superior_local();
    else if (nombre == "bandeja") bandeja_switches_local();
    else if (nombre == "keycap") keycap_boton();
    else if (nombre == "montura") montura_manillar_local();
}

module escena_completa() {
    if (modo_vista == "impresion" && pieza_export != "placa") {
        pieza_individual(pieza_export);
    } else if (modo_vista == "impresion") {
        carcasa_completa();

        color("SteelBlue")
            translate([ext_ancho + 8.0, 0, 0])
                tapa_superior_local();

        color("DimGray")
            translate([-ext_ancho - 10.0, -28.0, 0])
                montura_manillar_local();

        color("OliveDrab")
            translate([-ext_ancho - 10.0, 14.0, 0])
                bandeja_switches_local();

        color("OrangeRed")
            for (i = [-1, 0, 1]) {
                translate([ext_ancho + 8.0, ext_largo / 2 + 12.0, 0])
                    translate([i * (keycap_ala_d + 3.0), 0, 0])
                        keycap_boton();
            }

        if (incluir_mockups_impresion) {
            color("ForestGreen")
                translate([0, ext_largo / 2 + pcb_largo / 2 + 8.0, 0]) {
                    cuboid([pcb_ancho, pcb_largo, 1.6], anchor=BOTTOM);
                    translate([0, pcb_largo / 2 - 3.75, 1.6])
                        cuboid([9.0, 7.5, 3.2], rounding=1.0, edges="Y", anchor=BOTTOM);
                }

            color("Crimson")
                for (i = [-1, 0, 1]) {
                    translate([ext_ancho + 8.0 + i * (btn_lado + 4.0), -ext_largo / 2 - 12.0, 0]) {
                        cuboid([btn_lado, btn_lado, btn_cuerpo_h], anchor=BOTTOM);
                        translate([0, 0, btn_cuerpo_h - $profile_eps])
                            cyl(h=1.2 + $profile_eps, d=btn_vastago_d, anchor=BOTTOM);
                    }
                }
        }
    } else {
        carcasa_completa();
        bandeja_ensamblada();
        if (ver_tapa) {
            tapa_ensamblada();
            keycaps_ensamblados();
        }
        montura_ensamblada();
    }
}

if (mostrar_electronica_ref && modo_vista == "ensamblado") {
    electronica_referencia();
}

if (ver_corte_mitad) {
    z_corte_min = -(d_manillar + 15);
    difference() {
        escena_completa();
        translate([0, -ext_largo, z_corte_min])
            cube([ext_ancho * 2, ext_largo * 2, alto_atras - z_corte_min + 20]);
    }
} else {
    escena_completa();
}

