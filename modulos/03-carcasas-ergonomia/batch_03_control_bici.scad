// =============================================================================
// BATCH #3 (Módulo 3): Control Remoto BLE para Manillar de Bicicleta
// Fase 1 — Paso 1: Cuerpo base ergonómico hueco con BOSL2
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

// Ayuda visual (solo preview F5, dejar en false antes de exportar)
ver_corte_mitad = false;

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

// -----------------------------------------------------------------------------
// 4. ENSAMBLAJE / PREVIEW
// -----------------------------------------------------------------------------
if (ver_corte_mitad) {
    difference() {
        carcasa_base();
        translate([0, -ext_largo / 2 - $profile_eps, -$profile_eps])
            cube([ext_ancho, ext_largo + 2 * $profile_eps, alto_atras + 10]);
    }
} else {
    carcasa_base();
}

