// =============================================================================
// Módulo 2 - Batch #2: Ingeniería Inversa — Tapa de Salero ("Sombrerito")
// Impresora destino: Creality SPARKX i7
//
// Ejes y origen:
//   - Z = 0: plano de cama (base del ala apoyada boca abajo, impresión sin soportes).
//   - (0, 0) en X/Y: centro del conjunto de las 2 variantes (A y B) distribuidas en X.
//
// Contenido de la placa única (.STL):
//   - Variante A (Firme): calce ajustado sobre relieves del cuello (30.79 + 0.28 + holgura_presion).
//   - Variante B (Suave): calce deslizante estilo original (~31.5 mm).
// =============================================================================

include <BOSL2/std.scad>
include <../../lib/perfiles.scad>

/* [Perfil de Impresión] */
// Perfil calibrado desde lib/perfiles.scad
perfil_material = "PLA_04"; // [PLA_04:PLA 0.4mm (SPARKX i7), PETG_04:PETG 0.4mm, TPU_04:TPU 0.4mm]

/* [Medidas del Cuello (Salero)] */
// Diámetro exterior liso del cuello en mm
d_cuello = 30.79; // [20:0.1:45]
// Altura radial de cada relieve del cuello en mm
saliente_relieve = 0.14; // [0:0.02:0.5]
// Profundidad de la cavidad interior en mm
prof_cavidad = 18.0; // [10:0.5:25]

/* [Medidas Exteriores del Sombrero] */
// Diámetro exterior en la base del cuerpo (sin ala) en mm
d_ext_base = 37.20; // [25:0.1:50]
// Diámetro exterior superior antes del redondeo en mm
d_ext_top = 35.00; // [25:0.1:50]
// Altura total de la pieza en mm
altura_total = 22.0; // [15:0.5:35]
// Radio de redondeo de la cúpula superior en mm
radio_cupula = 3.5; // [1:0.5:8]

/* [Ala Perimetral] */
// Ancho del ala (vuelo desde el cuerpo) en mm
ancho_ala = 5.4; // [2:0.1:10]
// Espesor del ala en mm
espesor_ala = 1.7; // [1:0.1:4]
// Diámetro del cordón redondeado del borde del ala en mm
d_borde_ala = 2.0; // [1:0.1:4]

/* [Layout y Calidad] */
// Separación entre variantes en la cama en mm
espaciado_placa = 8.0; // [4:1:20]
$fn = 64; // [32:16:128]

/* [Hidden] */
d_cuello_efectivo = d_cuello + 2 * saliente_relieve; // 31.07 mm sobre relieves
d_int_var_a = d_cuello_efectivo + profile_holgura_presion(perfil_material);
d_int_var_b = d_cuello_efectivo + profile_holgura_deslizante(perfil_material) + 0.18; // ~31.50 mm
chaflan_base = profile_chaflan_elefante(perfil_material);
d_total_ala = d_ext_base + 2 * ancho_ala + d_borde_ala;

// -----------------------------------------------------------------------------
// MÓDULO PRINCIPAL: Tapa de salero por revolución (rotate_extrude)
// -----------------------------------------------------------------------------
module tapa_salero(d_int, etiqueta) {
    r_int = d_int / 2;
    r_ext_base = d_ext_base / 2;
    r_ext_top = d_ext_top / 2;
    r_ala_ext = r_ext_base + ancho_ala;
    r_borde = d_borde_ala / 2;

    difference() {
        union() {
            // 1. Cuerpo cónico con cúpula superior redondeada (solo esquina superior externa)
            rotate_extrude()
                polygon(round_corners([
                    [0, 0],
                    [r_ext_base, 0],
                    [r_ext_top, altura_total],
                    [0, altura_total]
                ], radius = [0, 0, radio_cupula, 0]));

            // 2. Ala plana + cordón redondeado exterior en Z = 0
            rotate_extrude() {
                // Ala plana desde el cuerpo hasta el borde
                translate([r_ext_base - 0.5, 0])
                    square([ancho_ala + 0.5, espesor_ala]);
                // Cordón redondo perimetral (apoyado en Z = 0)
                translate([r_ala_ext, r_borde])
                    circle(r = r_borde);
            }
        }

        // 3. Cavidad interior con chaflán de entrada y cierre superior cónico (imprime sin soportes)
        translate([0, 0, -$profile_eps])
            cyl(
                h = prof_cavidad - 2.0 + $profile_eps,
                d = d_int,
                chamfer1 = -chaflan_base,
                anchor = BOTTOM
            );
        translate([0, 0, prof_cavidad - 2.0 - $profile_eps])
            cyl(
                h = 2.0 + $profile_eps,
                d1 = d_int,
                d2 = d_int - 4.0,
                anchor = BOTTOM
            );

        // 4. Etiqueta ("A" o "B") grabada en el techo interior (oculta al usarse)
        translate([0, 0, prof_cavidad - $profile_prof_grabado])
            linear_extrude(height = $profile_prof_grabado + $profile_eps)
                mirror([1, 0, 0]) // Legible al mirar desde abajo
                    text(etiqueta, size = 6.0, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// -----------------------------------------------------------------------------
// ENSAMBLAJE DE PLACA ÚNICA (BATCH #2)
// -----------------------------------------------------------------------------
module batch_02() {
    xdistribute(spacing = espaciado_placa, sizes = [d_total_ala, d_total_ala]) {
        tapa_salero(d_int_var_a, "A");
        tapa_salero(d_int_var_b, "B");
    }
}

batch_02();
