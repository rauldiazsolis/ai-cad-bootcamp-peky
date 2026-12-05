// =============================================================================
// Módulo 0: Test de Entorno (OpenSCAD + BOSL2 + Customizer)
// Objetivo: Validar importación de BOSL2, hot-reload desde IDE y sliders.
// =============================================================================

include <BOSL2/std.scad>

/* [Dimensiones del Bloque] */
// Ancho de la base en mm
base_x = 65; // [20:1:80]
// Profundidad de la base en mm
base_y = 40; // [20:1:80]
// Altura total en mm
alto_z = 12; // [6:1:30]

/* [Detalles Paramétricos] */
// Radio de redondeo en aristas verticales
radio_esquina = 4; // [0:0.5:10]
// Diámetro del orificio central
diametro_eje = 10; // [4:0.5:20]

/* [Calidad de Render] */
$fn = 64; // [16:8:128]

/* [Hidden] */
// Chaflán inferior anti elephant's foot (constante derivada)
chaflan_base = 0.6;

/**
 * Genera el bloque de prueba usando primitivas BOSL2.
 * diff() + tag("remove") reemplaza difference() de forma declarativa.
 */
module bloque_prueba(sx, sy, sz, r_esq, d_eje) {
    diff() {
        cuboid([sx, sy, sz], rounding=r_esq, edges="Z", anchor=BOTTOM) {
            // Orificio pasante centrado en X/Y con chaflán superior/inferior
            tag("remove")
                cyl(h=sz + 0.2, d=d_eje, chamfer=-chaflan_base, anchor=BOTTOM);
        }
    }
}

// Instanciación principal
bloque_prueba(base_x, base_y, alto_z, radio_esquina, diametro_eje);

