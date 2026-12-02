// =============================================================================
// Módulo 2 - Batch #2: Tapa de Salero ("Sombrerito")
// Paso 1: Parte Funcional (Tapón cilíndrico interior)
//
// Ejes y origen:
//   - Z = 0: plano de cama (boca del tapón apoyada hacia abajo).
//   - (0, 0) en X/Y: eje de simetría del cilindro.
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

/* [Perfil de Impresión] */
perfil_material = "PLA_04"; // [PLA_04:PLA 0.4mm (SPARKX i7), PETG_04:PETG 0.4mm, TPU_04:TPU 0.4mm]

/* [1. Tapón Funcional (Medidas del Cuello)] */
// Diámetro exterior liso del cuello del salero en mm
d_cuello = 30.79; // [20:0.1:45]
// Saliente radial de cada uno de los 5 relieves del cuello en mm
saliente_relieve = 0.14; // [0:0.02:0.5]
// Profundidad de la cavidad interior en mm
alto_cavidad = 13.5; // [8:0.5:25]
// Espesor de pared del tapón (múltiplo de 0.4 mm = 3 perímetros)
espesor_pared_tapon = 1.2; // [0.8:0.4:2.4]
// Espesor del techo superior del tapón en mm
espesor_techo = 1.2; // [1.2:0.2:5.0]

/* [Ayudas Visuales (Solo Preview)] */
// Corte transversal a la mitad para inspeccionar paredes e interior
ver_corte_mitad = true;
// Mostrar cuello del salero de referencia (transparente, no se exporta)
mostrar_cuello_ref = true;

/* [Calidad de Malla] */
$fn = 64; // [32:16:128]

/* [Hidden] */
d_cuello_efectivo = d_cuello + 2 * saliente_relieve; // 31.07 mm sobre relieves
d_int_tapon = d_cuello_efectivo + profile_holgura_deslizante(perfil_material);
d_ext_tapon = d_int_tapon + 2 * espesor_pared_tapon;
alto_total_tapon = alto_cavidad + espesor_techo;
chaflan_entrada = profile_chaflan_elefante(perfil_material);

// -----------------------------------------------------------------------------
// COMPONENTE FUNCIONAL: Tapón cilíndrico (calza sobre el cuello del salero)
// -----------------------------------------------------------------------------
module tapon_funcional() {
    color("DodgerBlue")
    difference() {
        // Cuerpo cilíndrico exterior del tapón
        cyl(
            h = alto_total_tapon,
            d = d_ext_tapon,
            chamfer1 = chaflan_entrada,
            anchor = BOTTOM
        );

        // Cavidad cilíndrica interior con chaflán de entrada en Z = 0
        translate([0, 0, -$profile_eps])
            cyl(
                h = alto_cavidad + $profile_eps,
                d = d_int_tapon,
                chamfer1 = -chaflan_entrada,
                anchor = BOTTOM
            );
    }
}

// -----------------------------------------------------------------------------
// REFERENCIA VISUAL (%): Cuello del salero (no forma parte del STL final)
// -----------------------------------------------------------------------------
module cuello_referencia() {
    %color("Ivory", 0.5)
    union() {
        cyl(h = alto_cavidad - 1.0, d = d_cuello, anchor = BOTTOM);
        // 5 relieves verticales centrados en altura
        for (i = [0 : 4]) {
            rotate([0, 0, i * 72])
                translate([d_cuello / 2, 0, (alto_cavidad - 1.0) / 2])
                    cuboid([saliente_relieve * 2, 1.0, 8.0]);
        }
    }
}

// -----------------------------------------------------------------------------
// ENSAMBLAJE DE INSPECCIÓN (Paso 1)
// -----------------------------------------------------------------------------
if (mostrar_cuello_ref) {
    cuello_referencia();
}

if (ver_corte_mitad) {
    // Corte en X/Y para ver la sección transversal igual que tu boceto
    difference() {
        tapon_funcional();
        translate([-50, -50, -$profile_eps])
            cube([100, 50, alto_total_tapon + 2 * $profile_eps]);
    }
} else {
    tapon_funcional();
}
