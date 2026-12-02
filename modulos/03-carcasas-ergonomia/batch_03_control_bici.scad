// =============================================================================
// BATCH #3 (Módulo 3): Control Remoto BLE para Manillar de Bicicleta
// Fase 1 — Paso 3: Fijación anti-empuje + Tapa snap-fit + Orificios de botones
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

// -----------------------------------------------------------------------------
// 1. INTERFAZ DE PARÁMETROS (Hardware + Ergonomía)
// -----------------------------------------------------------------------------
perfil_material = "PLA_04";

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
espesor_piso    = 2.0;

// Ergonomía: plano superior inclinado hacia el pulgar (frente más bajo)
alto_frente     = 14.0; // Altura en Y- (lado hacia el ciclista)
alto_atras      = 21.0; // Altura en Y+ (lado hacia adelante)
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

// Pulsadores táctiles (3 en fila) y orificios de tapa
btn_lado        = 6.0;
btn_alto        = 4.5;
btn_paso_y      = 12.0;
btn_orificio_d  = 7.2;  // Diámetro del hueco para que asome la tapita (keycap)

// Modo de visualización y ayudas (en Fase 2 exportar en modo "impresion")
modo_vista              = "ensamblado"; // "ensamblado" | "impresion"
ver_corte_mitad         = false;
ver_tapa                = true;
mostrar_electronica_ref = true;

$fn = 48;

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

// Centro Y de los 3 pulsadores (en coordenadas de la tapa inclinada)
y_centro_btns   = -2.0;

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
        translate([sx * dx, y_centro_bat, z_base_bat])
            cuboid([ancho_tope, bat_largo * 0.65, altura_tope], rounding=0.5, edges="Z", anchor=BOTTOM);
    }
    // Tope frontal (Y-)
    translate([0, y_centro_bat - bat_largo / 2 - holgura_pcb - ancho_tope / 2, z_base_bat])
        cuboid([bat_ancho * 0.6, ancho_tope, altura_tope], rounding=0.5, edges="Z", anchor=BOTTOM);
}

// Rieles laterales apoyados desde el piso hasta z_base_pcb para sostener el PCB
// Se imprimen verticalmente desde Z = espesor_piso sin necesidad de soportes.
module rieles_pcb() {
    ancho_canal_pcb = pcb_ancho + 2 * holgura_pcb;
    ancho_rieles    = (int_ancho - ancho_canal_pcb) / 2;
    solapa_apoyo    = 1.2; // Escalón que entra debajo del borde del PCB
    alto_guia       = 1.8; // Pared lateral para que el PCB no deslice en X

    for (sx = [-1, 1]) {
        // Columna de apoyo debajo del PCB
        translate([sx * (int_ancho / 2 - (ancho_rieles + solapa_apoyo) / 2), y_centro_pcb, z_base_bat])
            cuboid([ancho_rieles + solapa_apoyo + 0.2, pcb_largo, z_base_pcb - z_base_bat], anchor=BOTTOM);

        // Guía lateral por encima de z_base_pcb
        translate([sx * (int_ancho / 2 - ancho_rieles / 2), y_centro_pcb, z_base_pcb])
            cuboid([ancho_rieles + 0.2, pcb_largo, alto_guia], anchor=BOTTOM);
    }

    // Tope frontal en Y- para que al enchufar el USB-C el PCB no se deslice hacia adentro
    y_tope_frontal = y_centro_pcb - pcb_largo / 2 - holgura_pcb - 0.8;
    translate([0, y_tope_frontal, z_base_pcb])
        cuboid([pcb_ancho * 0.6, 1.6, alto_guia], rounding=0.4, edges="Z", anchor=BOTTOM);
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

    // 3 pulsadores táctiles orientados según la pendiente superior
    %color("Crimson", 0.75)
        translate([0, y_centro_btns, (alto_frente + alto_atras) / 2 - 3.5])
            rotate([angulo_pendiente, 0, 0])
                for (i = [-1, 0, 1]) {
                    translate([0, i * btn_paso_y, 0])
                        cuboid([btn_lado, btn_lado, btn_alto], anchor=TOP);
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
            translate([0, 0, espesor_tapa])
                difference() {
                    cuboid([int_ancho_tapa, int_largo_plano, alto_labio],
                           rounding=radio_labio, edges="Z", anchor=BOTTOM);
                    translate([0, 0, -$profile_eps])
                        cuboid([int_ancho_tapa - 2 * espesor_labio,
                                int_largo_plano - 2 * espesor_labio,
                                alto_labio + 2 * $profile_eps],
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

// -----------------------------------------------------------------------------
// 4. ENSAMBLAJE / PREVIEW
// -----------------------------------------------------------------------------
module carcasa_completa() {
    difference() {
        union() {
            carcasa_base();
            topes_bateria();
            rieles_pcb();
        }
        calado_usbc();
        muescas_snap_carcasa();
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

module escena_completa() {
    if (modo_vista == "impresion") {
        carcasa_completa();
        color("SteelBlue")
            translate([ext_ancho + 8.0, 0, 0])
                tapa_superior_local();
    } else {
        carcasa_completa();
        if (ver_tapa) {
            tapa_ensamblada();
        }
    }
}

if (mostrar_electronica_ref && modo_vista == "ensamblado") {
    electronica_referencia();
}

if (ver_corte_mitad) {
    difference() {
        escena_completa();
        translate([0, -ext_largo, -$profile_eps])
            cube([ext_ancho * 2, ext_largo * 2, alto_atras + 20]);
    }
} else {
    escena_completa();
}

