// =============================================================================
// BATCH #3 (Módulo 3): Control Remoto BLE para Manillar de Bicicleta
// Fase 1 — Paso 2: Bahía electrónica (LiPo + PCB + USB-C + ref. botones)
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

// Pulsadores táctiles de referencia (3 en fila)
btn_lado        = 6.0;
btn_alto        = 4.5;
btn_paso_y      = 12.0;

// Ayudas visuales (solo preview F5, dejar en false antes de exportar)
ver_corte_mitad         = false;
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
z_base_bat      = espesor_piso;
z_base_pcb      = z_base_bat + bat_alto + 1.0; // 1.0 mm de margen sobre la LiPo
y_centro_pcb    = int_largo / 2 - pcb_largo / 2 - holgura_pcb;
y_centro_bat    = -int_largo / 2 + bat_largo / 2 + 1.5;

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

    // 3 pulsadores táctiles orientados según la pendiente superior (referencia para Paso 3)
    %color("Crimson", 0.75)
        translate([0, -2.0, (alto_frente + alto_atras) / 2 - 3.5])
            rotate([angulo_pendiente, 0, 0])
                for (i = [-1, 0, 1]) {
                    translate([0, i * btn_paso_y, 0])
                        cuboid([btn_lado, btn_lado, btn_alto], anchor=TOP);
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
    }
}

if (mostrar_electronica_ref) {
    electronica_referencia();
}

if (ver_corte_mitad) {
    difference() {
        carcasa_completa();
        translate([0, -ext_largo / 2 - $profile_eps, -$profile_eps])
            cube([ext_ancho, ext_largo + 2 * $profile_eps, alto_atras + 10]);
    }
} else {
    carcasa_completa();
}

