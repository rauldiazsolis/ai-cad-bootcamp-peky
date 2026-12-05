// =============================================================================
// BATCH #3 (Módulo 3): Control Remoto BLE para Manillar de Bicicleta
// Fase 1 — Paso 4: Keycaps + Bandeja porta-switches + Montura manillar
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

// -----------------------------------------------------------------------------
// 1. INTERFAZ DE PARÁMETROS (Hardware + Ergonomía)
// -----------------------------------------------------------------------------
perfil_material = "PLA_04"; // [PLA_04, PETG_04, TPU_04]

// Electrónica de referencia (ESP32-C3 SuperMini + LiPo 402030)
pcb_largo  = 22.5;
pcb_ancho  = 18.0;
pcb_alto   = 4.5;

bat_largo  = 30.0;
bat_ancho  = 20.0;
bat_alto   = 4.5;

// Dimensiones de la carcasa
holgura_interna = 2.0;  // Espacio libre por lado alrededor de batería/PCB
largo_extra_botones = 12.0; // Margen longitudinal extra para zona de 3 pulsadores
espesor_pared   = 2.2;  // >= 5 perímetros con boquilla 0.4 mm
espesor_piso    = 3.2;  // Incluye 1.8 mm para canal cola de milano + 1.4 mm sólido

// Ergonomía: plano superior inclinado hacia el pulgar (frente más bajo)
alto_frente     = 16.0; // Altura en Y- (lado hacia el ciclista)
alto_atras      = 23.0; // Altura en Y+ (lado hacia adelante)
radio_borde     = 4.0;  // Radio de esquinas verticales

// Puerto USB-C en pared trasera (Y+)
usbc_ancho      = 10.5;
usbc_alto       = 5.0;
usbc_radio      = 1.5;
usbc_offset_z   = 2.6;  // Centro del conector sobre la base del PCB

// Tapa y encastre snap-fit
espesor_tapa    = 2.0;
alto_labio      = 3.0;  // Profundidad del faldón guía que entra en la carcasa
espesor_labio   = 1.4;
snap_saliente   = 0.6;  // Diente del clip lateral (en mm)
snap_largo      = 8.0;

// Pulsadores táctiles (3 en fila), bandeja porta-switches y tapitas (keycaps)
btn_lado            = 6.0;
btn_cuerpo_h        = 3.5;  // Altura del cuerpo del switch (sin contar el vástago)
btn_vastago_d       = 3.0;  // Diámetro del vástago del switch 6x6 mm
btn_paso_y          = 11.5;
btn_orificio_d      = 7.2;  // Diámetro del hueco en la tapa
keycap_saliente     = 1.2;  // Cuánto sobresale la tapita por encima de la tapa
keycap_ala_h        = 1.4;  // Espesor del ala inferior anti-escape (permite rebaje)
keycap_ala_d        = btn_orificio_d + 2.4;
keycap_rebaje_prof  = 0.8;  // Rebaje en Z=0 del keycap para centrar el vástago
keycap_luz_switch   = 0.5;  // Luz libre entre brida del keycap y cuerpo del switch
bandeja_piso_h      = 1.2;  // Piso de la bandeja debajo de cada switch
bandeja_pared_h     = 2.0;  // Altura de bolsillo que abraza el cuerpo 6x6 mm
bandeja_largo       = 2 * btn_paso_y + btn_lado + 8.0;
bandeja_ancho       = 23.4; // Calza dentro de int_ancho (24 mm) con 0.3 mm/lado

// Montura al manillar (cola de milano desmontable + O-ring/precintos)
d_manillar      = 22.2; // 22.2 mm zona de puños | 31.8 mm cerca del stem
montura_largo   = 32.0;
dovetail_ancho  = 11.0; // Ancho superior del trapecio cola de milano
dovetail_alto   = 1.8;
precinto_ancho  = 4.8;
precinto_alto   = 2.2;

// Modo de visualización y ayudas (en Fase 2 exportar en modo "impresion")
modo_vista                  = "impresion";  // [ensamblado, impresion]
// Pieza a exportar en modo impresion (placa = cama completa del batch)
pieza_export                = "placa"; // [placa, carcasa, tapa, bandeja, keycap, montura]
incluir_mockups_impresion   = true;         // true = agrega dummies sólidos (LiPo, PCB, 3 switches) en modo "impresion"
ver_corte_mitad             = false;
ver_tapa                    = true;
mostrar_electronica_ref     = false;

$fn = 48;

/* [Hidden] */
// Versiones (METODO.md §3). Producto = composición de piezas.
version          = "1.3.0";
version_carcasa  = "1.3.0";
version_tapa     = "1.3.0";
version_bandeja  = "1.3.0";
version_keycap   = "1.3.0";
version_montura  = "1.3.0";

// -----------------------------------------------------------------------------
// 2. CÁLCULOS DERIVADOS (Sin números mágicos)
// -----------------------------------------------------------------------------
int_ancho = max(pcb_ancho, bat_ancho) + 2 * holgura_interna;
int_largo = max(pcb_largo, bat_largo) + largo_extra_botones + 2 * holgura_interna;

ext_ancho = int_ancho + 2 * espesor_pared;
ext_largo = int_largo + 2 * espesor_pared;

// Pendiente ergonómica compartida entre exterior e interior
angulo_pendiente = atan2(alto_atras - alto_frente, ext_largo);

// Posiciones en Z e Y de la bahía electrónica
holgura_pcb     = profile_holgura_deslizante(perfil_material);
holgura_tapa    = profile_holgura_presion(perfil_material);
z_base_bat      = espesor_piso;
z_base_pcb      = z_base_bat + bat_alto + 1.0; // 1.0 mm de margen sobre la LiPo
y_centro_pcb    = int_largo / 2 - pcb_largo / 2 - holgura_pcb;
y_centro_bat    = -int_largo / 2 + bat_largo / 2 + 1.5;

// Centro Y de los 3 pulsadores (en coordenadas de la tapa; al rotar 180° queda en -y_centro_btns)
y_centro_btns   = 3.0;
keycap_d        = btn_orificio_d - 2 * holgura_pcb;
keycap_rebaje_d = btn_vastago_d + 2 * holgura_pcb;

// -----------------------------------------------------------------------------
// 3. MÓDULOS DE GEOMETRÍA
// -----------------------------------------------------------------------------

// Bloque redondeado en esquinas verticales (Z) recortado en plano inclinado superior.
// Mantiene la base plana apoyada en Z = 0 para impresión FDM sin soportes.
module bloque_ergonomico(ancho, largo, h_frente, h_atras, radio) {
    h_media = (h_frente + h_atras) / 2;
    h_bruta = max(h_frente, h_atras) + 10.0; // Margen sobrado antes del corte

    difference() {
        // edges="Z" redondea solo las 4 aristas verticales, dejando Z=0 plano
        cuboid([ancho, largo, h_bruta], rounding=radio, edges="Z", anchor=BOTTOM);

        // Cuña de corte superior inclinada: corta todo lo que queda arriba del plano
        translate([0, 0, h_media])
            rotate([angulo_pendiente, 0, 0])
                cuboid([ancho + 20, largo + 20, h_bruta], anchor=BOTTOM);
    }
}

// Paso 1: Bañera ergonómica hueca (abierta arriba para recibir la tapa)
module carcasa_base() {
    radio_int = max(1.0, radio_borde - espesor_pared);
    // Elevamos el techo del vaciado +$profile_eps respecto al exterior para abrir la boca limpia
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

// Topes bajos en el piso para centrar y retener la batería LiPo sin cables apretados
module topes_bateria() {
    altura_tope = 2.0;
    ancho_tope  = 1.6;
    dx = bat_ancho / 2 + holgura_pcb + ancho_tope / 2;

    for (sx = [-1, 1]) {
        translate([sx * dx, y_centro_bat, z_base_bat - $profile_eps])
            cuboid([ancho_tope, bat_largo * 0.65, altura_tope + $profile_eps], rounding=0.5, edges="Z", anchor=BOTTOM);
    }
    // Tope frontal (Y-)
    translate([0, y_centro_bat - bat_largo / 2 - holgura_pcb - ancho_tope / 2, z_base_bat - $profile_eps])
        cuboid([bat_ancho * 0.6, ancho_tope, altura_tope + $profile_eps], rounding=0.5, edges="Z", anchor=BOTTOM);
}

// Rieles laterales apoyados desde el piso hasta z_base_pcb para sostener el PCB
// Se imprimen verticalmente desde Z = espesor_piso sin necesidad de soportes.
module rieles_pcb() {
    ancho_canal_pcb = pcb_ancho + 2 * holgura_pcb;
    ancho_rieles    = (int_ancho - ancho_canal_pcb) / 2;
    solapa_apoyo    = 1.2; // Escalón que entra debajo del borde del PCB
    alto_guia       = 1.8; // Pared lateral para que el PCB no deslice en X

    for (sx = [-1, 1]) {
        // Columna de apoyo debajo del PCB (penetra $profile_eps en el piso)
        translate([sx * (int_ancho / 2 - (ancho_rieles + solapa_apoyo) / 2), y_centro_pcb, z_base_bat - $profile_eps])
            cuboid([ancho_rieles + solapa_apoyo + 0.2, pcb_largo, z_base_pcb - z_base_bat + $profile_eps], anchor=BOTTOM);

        // Guía lateral por encima de z_base_pcb
        translate([sx * (int_ancho / 2 - ancho_rieles / 2), y_centro_pcb, z_base_pcb - $profile_eps])
            cuboid([ancho_rieles + 0.2, pcb_largo, alto_guia + $profile_eps], anchor=BOTTOM);
    }

    // Topes frontales en Y- integrados a los rieles laterales (encima de la LiPo, sin flotar)
    y_tope_frontal = y_centro_pcb - pcb_largo / 2 - holgura_pcb - 0.8;
    for (sx = [-1, 1]) {
        translate([sx * (int_ancho / 2 - (ancho_rieles + 1.5) / 2), y_tope_frontal, z_base_pcb - 0.8])
            cuboid([ancho_rieles + 1.7, 1.6, alto_guia + 0.8],
                   chamfer=0.8, edges=[BOTTOM + (sx > 0 ? LEFT : RIGHT)], anchor=BOTTOM);
    }
}

// Volumen de corte para el puerto USB-C en la pared trasera (Y+)
module calado_usbc() {
    z_centro_usbc = z_base_pcb + usbc_offset_z;
    translate([0, int_largo / 2 + espesor_pared / 2, z_centro_usbc])
        rotate([90, 0, 0])
            cuboid([usbc_ancho, usbc_alto, espesor_pared + 2 * $profile_eps],
                   rounding=usbc_radio, edges="Z", anchor=CENTER);
}

// Referencia visual (%) de batería, PCB y 3 pulsadores (no se exporta al STL)
module electronica_referencia() {
    // Batería LiPo
    %color("Silver", 0.7)
        translate([0, y_centro_bat, z_base_bat])
            cuboid([bat_ancho, bat_largo, bat_alto], rounding=1.0, anchor=BOTTOM);

    // PCB ESP32-C3 SuperMini
    %color("ForestGreen", 0.75)
        translate([0, y_centro_pcb, z_base_pcb])
            cuboid([pcb_ancho, pcb_largo, 1.6], anchor=BOTTOM);

    // Conector USB-C sobre el PCB
    %color("LightGrey", 0.9)
        translate([0, y_centro_pcb + pcb_largo / 2 - 3.5, z_base_pcb + 1.6])
            cuboid([9.0, 7.5, 3.2], rounding=1.0, edges="Y", anchor=BOTTOM);

    // 3 pulsadores táctiles alojados en la bandeja porta-switches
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

// Muescas internas en las paredes laterales de la carcasa donde encastran los clips
module muescas_snap_carcasa() {
    z_media = (alto_frente + alto_atras) / 2;
    translate([0, 0, z_media])
        rotate([angulo_pendiente, 0, 0])
            for (sx = [-1, 1]) {
                translate([sx * (int_ancho / 2 + snap_saliente / 2 - 0.1), 0, -alto_labio + 1.1])
                    cuboid([snap_saliente + 0.4, snap_largo + 2 * holgura_tapa, 1.4], anchor=CENTER);
            }
}

// Tapa superior inclinada (en su sistema local: Z=0 es la cara exterior lisa, Z+ entra en la caja)
module tapa_superior_local() {
    // El ancho/largo en el plano inclinado se compensa por cos(angulo_pendiente) en Y;
    // al faldón le restamos alto_labio*tan(angulo) para que no muerda la pared vertical al bajar inclinado.
    largo_plano = ext_largo / cos(angulo_pendiente);
    int_largo_plano = int_largo / cos(angulo_pendiente) - 2 * holgura_tapa - alto_labio * tan(angulo_pendiente);
    int_ancho_tapa  = int_ancho - 2 * holgura_tapa;
    radio_labio     = max(1.0, radio_borde - espesor_pared);

    difference() {
        union() {
            // Placa exterior de la tapa (cara externa en Z = 0..espesor_tapa)
            cuboid([ext_ancho, largo_plano, espesor_tapa],
                   rounding=radio_borde, edges="Z", anchor=BOTTOM);

            // Faldón/labio perimetral hueco que guía la tapa dentro de la carcasa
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

            // 2 pestañas snap-fit laterales con bisel de entrada (chamfer)
            for (sx = [-1, 1]) {
                translate([sx * (int_ancho_tapa / 2 + snap_saliente / 2 - 0.1), 0, espesor_tapa + alto_labio - 1.1])
                    cuboid([snap_saliente + 0.2, snap_largo, 1.1],
                           chamfer=0.4, edges="Y", anchor=CENTER);
            }
        }

        // 3 orificios circulares para los botones
        for (i = [-1, 0, 1]) {
            translate([0, y_centro_btns + i * btn_paso_y, -$profile_eps])
                cyl(h=espesor_tapa + alto_labio + 2 * $profile_eps, d=btn_orificio_d, anchor=BOTTOM);
        }
    }
}

// Pilares internos con pernos guía para sostener la bandeja porta-switches
module pilares_botones() {
    z_media = (alto_frente + alto_atras) / 2;
    descuento_stack = keycap_ala_h + keycap_luz_switch + btn_cuerpo_h + bandeja_piso_h;

    for (sy = [-1, 1]) {
        y_pilar = -y_centro_btns + sy * (bandeja_largo / 2 - 3.0);
        z_techo_pilar = z_media + y_pilar * tan(angulo_pendiente) - descuento_stack;
        for (sx = [-1, 1]) {
            x_pilar = sx * (int_ancho / 2 - 1.8);
            translate([x_pilar, y_pilar, z_base_bat - $profile_eps]) {
                // Pilar de apoyo (penetra $profile_eps en el piso sólido para fusionar la malla)
                cyl(h=z_techo_pilar - z_base_bat + $profile_eps, d=2.6, anchor=BOTTOM);
                // Perno guía superior que encastra en la bandeja
                translate([0, 0, z_techo_pilar - z_base_bat])
                    cyl(h=1.8 + $profile_eps, d=1.8, chamfer2=0.4, anchor=BOTTOM);
            }
        }
    }
}

// Bandeja porta-switches imprimible (reemplaza la plaqueta perforada).
// En local apoya plana en Z = 0; aloja los 3 pulsadores 6x6 a presión con ranuras para patitas/cables.
module bandeja_switches_local() {
    h_total = bandeja_piso_h + bandeja_pared_h;
    lado_bolsillo = btn_lado + 2 * holgura_tapa;

    difference() {
        cuboid([bandeja_ancho, bandeja_largo, h_total], rounding=1.0, edges="Z", anchor=BOTTOM);

        // 3 alojamientos con ranuras pasantes para patitas y cables
        for (i = [-1, 0, 1]) {
            y_sw = i * btn_paso_y;
            // Cavidad superior para el cuerpo 6x6 mm
            translate([0, y_sw, bandeja_piso_h])
                cuboid([lado_bolsillo, lado_bolsillo, bandeja_pared_h + $profile_eps], anchor=BOTTOM);

            // 2 ranuras pasantes laterales para bajar patitas y soldar cables por debajo
            for (sx = [-1, 1]) {
                translate([sx * 3.3, y_sw, -$profile_eps])
                    cuboid([1.6, 5.2, bandeja_piso_h + 2 * $profile_eps], anchor=BOTTOM);
            }
        }

        // 4 orificios en las esquinas para encastrar en los pernos de los pilares
        for (sy = [-1, 1], sx = [-1, 1]) {
            translate([sx * (int_ancho / 2 - 1.8), sy * (bandeja_largo / 2 - 3.0), -$profile_eps])
                cyl(h=h_total + 2 * $profile_eps, d=2.2, anchor=BOTTOM);
        }
    }
}

// Canal hembra cola de milano en la base (Z=0..dovetail_alto) abierto hacia Y- (frente)
// Permite deslizar y retirar el control remoto de la montura fija en el manillar.
module canal_montura() {
    w_boca = dovetail_ancho - 2 * dovetail_alto + 2 * holgura_pcb; // Boca más angosta abajo
    w_techo = dovetail_ancho + 2 * holgura_pcb;                     // Techo más ancho adentro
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

// Tapita (keycap) tipo "sombrero de copa": ala atrapada bajo la tapa y rebaje centrado para el vástago
module keycap_boton() {
    alto_cil = espesor_tapa + keycap_saliente;
    difference() {
        union() {
            // Ala inferior anti-escape (apoya en Z = 0 cuando se imprime)
            cyl(h=keycap_ala_h, d=keycap_ala_d, anchor=BOTTOM);

            // Vástago superior con bisel cómodo para el pulgar
            translate([0, 0, keycap_ala_h - $profile_eps])
                cyl(h=alto_cil + $profile_eps, d=keycap_d, chamfer2=0.5, anchor=BOTTOM);
        }

        // Rebaje ciego en la base (Z = 0) para centrar el keycap sobre el vástago del switch
        translate([0, 0, -$profile_eps])
            cyl(h=keycap_rebaje_prof + $profile_eps, d=keycap_rebaje_d, anchor=BOTTOM);
    }
}

// Montura curva al manillar con riel cola de milano arriba y ranuras para precintos/O-ring.
// En su sistema local está apoyada de costado (eje del manillar en Z) para imprimir sin soportes.
module montura_manillar_local() {
    r_man = d_manillar / 2;
    espesor_cresta    = 4.5; // Espesor mínimo sobre la cresta del manillar
    abrazadera_bajada = 4.5; // Cuánto baja abrazando los costados del tubo
    alto_bloque       = espesor_cresta + abrazadera_bajada;
    y_centro_bloque   = r_man - abrazadera_bajada + alto_bloque / 2;
    ancho_silla       = ext_ancho;
    w_boca            = dovetail_ancho - 2 * dovetail_alto;
    w_techo           = dovetail_ancho;

    difference() {
        linear_extrude(height=montura_largo) {
            difference() {
                union() {
                    // Cuerpo curvo que abraza el manillar
                    translate([0, y_centro_bloque])
                        square([ancho_silla, alto_bloque], center=true);

                    // Riel macho cola de milano en la parte superior (+Y local)
                    translate([0, r_man + espesor_cresta])
                        polygon([
                            [-w_boca / 2, 0],
                            [ w_boca / 2, 0],
                            [ w_techo / 2, dovetail_alto - 0.15],
                            [-w_techo / 2, dovetail_alto - 0.15]
                        ]);
                }

                // Arco inferior que abraza el manillar
                circle(r=r_man);
            }
        }

        // 2 ranuras transversales para pasar precintos u O-ring de goma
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
            topes_bateria();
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
                    // tapa_ensamblada() rota 180° en X, lo que invierte el signo de Y
                    translate([0, -y_centro_btns + i * btn_paso_y, -keycap_ala_h])
                        keycap_boton();
                }
}

module montura_ensamblada() {
    r_man = d_manillar / 2;
    espesor_cresta = 4.5;
    color("DimGray")
        translate([0, -ext_largo / 2 + montura_largo, -(r_man + espesor_cresta)])
            rotate([90, 0, 0])
                montura_manillar_local();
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
        // 1. Carcasa boca arriba en Z=0
        carcasa_completa();

        // 2. Tapa boca abajo en Z=0
        color("SteelBlue")
            translate([ext_ancho + 8.0, 0, 0])
                tapa_superior_local();

        // 3. Montura de costado en Z=0 (cero soportes)
        color("DimGray")
            translate([-ext_ancho - 10.0, -28.0, 0])
                montura_manillar_local();

        // 4. Bandeja porta-switches plana en Z=0
        color("OliveDrab")
            translate([-ext_ancho - 10.0, 14.0, 0])
                bandeja_switches_local();

        // 5. 3 keycaps en Z=0
        color("OrangeRed")
            for (i = [-1, 0, 1]) {
                translate([ext_ancho + 8.0, ext_largo / 2 + 12.0, 0])
                    translate([i * (keycap_ala_d + 3.0), 0, 0])
                        keycap_boton();
            }

        // 6. Dummies sólidos de electrónica para prueba de ensamble (fit-check)
        if (incluir_mockups_impresion) {
            color("Silver")
                translate([0, -ext_largo / 2 - bat_largo / 2 - 8.0, 0])
                    cuboid([bat_ancho, bat_largo, bat_alto], rounding=1.0, anchor=BOTTOM);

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

