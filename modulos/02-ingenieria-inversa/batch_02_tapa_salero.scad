// =============================================================================
// Módulo 2 - Batch #2: Tapa de Salero ("Sombrerito")
// Modelo paramétrico mínimo y acoplado (8 parámetros físicos + perfil):
//   - d_int_tapon = d_cuello + 2 * saliente_relieve + holgura_deslizante
//   - d_ext_base  = d_int_tapon + 6 * espesor_pared  (pared + aire + pared en Z = 0)
//   - d_ext_top   = d_int_tapon + 2 * espesor_pared  (se funde exacto en Z = alto_cuello)
//
// Ejes y origen:
//   - Z = 0: plano de cama (base del ala y boca del tapón).
//   - (0, 0) en X/Y: eje de simetría de revolución.
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

/* [Perfil de Impresión] */
perfil_material = "PLA_04"; // [PLA_04:PLA 0.4mm (SPARKX i7), PETG_04:PETG 0.4mm, TPU_04:TPU 0.4mm]

/* [1. Cuello del Salero] */
// Diámetro exterior liso del cuello en mm
d_cuello = 30.79; // [20:0.1:45]
// Altura útil del cuello (donde el cono se funde con el tapón) en mm
alto_cuello = 12.5; // [8:0.5:18]
// Saliente radial de cada uno de los 5 relieves en mm
saliente_relieve = 0.14; // [0:0.02:0.5]

/* [2. Geometría del Sombrero] */
// Espesor uniforme de pared (tapón, cámara de aire en base y carcasa) en mm
espesor_pared = 1.0; // [0.8:0.2:2.0]
// Altura total de la tapa terminada en mm
altura_total = 20.0; // [15:0.5:30]

/* [3. Ala Perimetral] */
// Ancho del ala (vuelo desde el cuerpo) en mm
ancho_ala = 5.4; // [2:0.1:10]
// Espesor del ala en mm
espesor_ala = 1.7; // [1:0.1:4]
// Diámetro del cordón redondeado del borde del ala en mm
d_borde_ala = 2.0; // [1:0.1:4]

/* [Ayudas Visuales (Solo Preview)] */
ver_corte_mitad = true;
mostrar_cuello_ref = true;

/* [Calidad de Malla] */
$fn = 64; // [32:16:128]

/* [Hidden] */
d_cuello_efectivo = d_cuello + 2 * saliente_relieve;
d_int_tapon = d_cuello_efectivo + profile_holgura_deslizante(perfil_material);
d_ext_tapon = d_int_tapon + 2 * espesor_pared;
d_ext_base  = d_int_tapon + 6 * espesor_pared;
d_ext_top   = d_int_tapon + 2 * espesor_pared;
chaflan_entrada = profile_chaflan_elefante(perfil_material);
// Factores de forma de la cúpula Bézier (0..1, sin números mágicos)
tension_cupula_base = 0.55; // Continuidad tangente (G1) desde la pendiente del cono
tension_cupula_cima = 0.55; // Amplitud horizontal al llegar a la cima

// -----------------------------------------------------------------------------
// COMPONENTE 1 (FUNCIONAL): Tubo cilíndrico abierto hasta Z = alto_cuello
// -----------------------------------------------------------------------------
module tapon_funcional() {
    color("DodgerBlue")
    difference() {
        cyl(
            h = alto_cuello,
            d = d_ext_tapon,
            chamfer1 = chaflan_entrada,
            anchor = BOTTOM
        );

        translate([0, 0, -$profile_eps])
            cyl(
                h = alto_cuello + 2 * $profile_eps,
                d = d_int_tapon,
                chamfer1 = -chaflan_entrada,
                anchor = BOTTOM
            );
    }
}

// -----------------------------------------------------------------------------
// COMPONENTE 2 (ESTÉTICO): Cono (Z=0..alto_cuello) + Cúpula Bézier + Ala
// -----------------------------------------------------------------------------
module carcasa_estetica() {
    r_ext_base = d_ext_base / 2;
    r_ext_top  = d_ext_top / 2;
    r_ala_ext  = r_ext_base + ancho_ala;
    r_borde    = d_borde_ala / 2;
    z_cima     = max(altura_total, alto_cuello + 3.0);
    h_cupula   = z_cima - alto_cuello;
    pendiente_r = (r_ext_base - r_ext_top) / alto_cuello;

    // Curva Bézier cúbica con tangente exacta (G1) igual a pendiente_r en Z = alto_cuello
    curva_ext = bezpath_curve([
        [r_ext_top, alto_cuello],
        [r_ext_top - pendiente_r * h_cupula * tension_cupula_base, alto_cuello + h_cupula * tension_cupula_base],
        [r_ext_top * tension_cupula_cima, z_cima],
        [0, z_cima]
    ], splinesteps = 28);

    r_int_base   = r_ext_base - espesor_pared;
    r_int_top    = r_ext_top - espesor_pared; // == d_int_tapon / 2 (empalme exacto)
    z_cima_int   = z_cima - espesor_pared;
    h_cupula_int = z_cima_int - alto_cuello;

    curva_int = bezpath_curve([
        [r_int_top, alto_cuello],
        [r_int_top - pendiente_r * h_cupula_int * tension_cupula_base, alto_cuello + h_cupula_int * tension_cupula_base],
        [r_int_top * tension_cupula_cima, z_cima_int],
        [0, z_cima_int]
    ], splinesteps = 28);

    perfil_pared_ext = concat(
        [[r_ext_base, 0]],
        curva_ext,
        reverse(curva_int),
        [[r_int_base, 0]]
    );

    color("Gold")
    rotate_extrude() {
        polygon(perfil_pared_ext);

        translate([r_ext_base - 0.5, 0])
            square([ancho_ala + 0.5, espesor_ala]);
        translate([r_ala_ext, r_borde])
            circle(r = r_borde);
    }
}

// -----------------------------------------------------------------------------
// REFERENCIA VISUAL (%): Cuello del salero (no forma parte del STL final)
// -----------------------------------------------------------------------------
module cuello_referencia() {
    %color("Ivory", 0.5)
    union() {
        cyl(h = alto_cuello, d = d_cuello, anchor = BOTTOM);
        for (i = [0 : 4]) {
            rotate([0, 0, i * 72])
                translate([d_cuello / 2, 0, alto_cuello / 2])
                    cuboid([saliente_relieve * 2, 1.0, 8.0]);
        }
    }
}

// -----------------------------------------------------------------------------
// ENSAMBLAJE COMPLETO
// -----------------------------------------------------------------------------
module pieza_completa() {
    union() {
        tapon_funcional();
        carcasa_estetica();
    }
}

if (mostrar_cuello_ref) {
    cuello_referencia();
}

if (ver_corte_mitad) {
    difference() {
        pieza_completa();
        translate([-50, -50, -$profile_eps])
            cube([100, 50, max(alto_cuello, altura_total) + 2 * $profile_eps]);
    }
} else {
    pieza_completa();
}
