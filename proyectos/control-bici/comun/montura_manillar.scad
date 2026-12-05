// =============================================================================
// origen: lib/fijaciones/montura_manillar.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Montura de manillar con riel cola de milano + canal hembra para la carcasa
// Las dos mitades del encastre viven juntas para que sus cotas no diverjan.
// Uso: include <BOSL2/std.scad>; include <../proceso/perfiles.scad>;
//      use <.../lib/fijaciones/montura_manillar.scad>
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
// Diámetro del manillar en mm (22.2 zona de puños · 31.8 cerca del stem)
d_manillar_preview = 22.2; // [22.2, 25.4, 31.8]

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

// Montura apoyada de costado (eje del manillar en Z) para imprimir sin soportes.
// Riel macho arriba (+Y local), arco que abraza el manillar abajo, ranuras para precintos u O-ring.
//   recorte_riel: cuánto se baja el techo del riel respecto de dovetail_alto (juego vertical).
//   desfase_riel: desplazamiento vertical del riel sobre la cresta (negativo = penetra en el cuerpo).
module montura_manillar(d_manillar, largo, ancho_silla, dovetail_ancho, dovetail_alto,
                        precinto_ancho, precinto_alto, recorte_riel, desfase_riel = 0,
                        espesor_cresta = 4.5, abrazadera_bajada = 4.5, pos_precintos = [0.25, 0.75]) {
    r_man = d_manillar / 2;
    alto_bloque = espesor_cresta + abrazadera_bajada;
    y_centro_bloque = r_man - abrazadera_bajada + alto_bloque / 2;
    w_boca = dovetail_ancho - 2 * dovetail_alto;

    difference() {
        linear_extrude(height = largo)
            difference() {
                union() {
                    translate([0, y_centro_bloque])
                        square([ancho_silla, alto_bloque], center = true);
                    translate([0, r_man + espesor_cresta + desfase_riel])
                        polygon([
                            [-w_boca / 2, 0],
                            [ w_boca / 2, 0],
                            [ dovetail_ancho / 2, dovetail_alto - recorte_riel],
                            [-dovetail_ancho / 2, dovetail_alto - recorte_riel]
                        ]);
                }
                circle(r = r_man);
            }

        for (f = pos_precintos)
            translate([0, r_man + espesor_cresta / 2, f * largo])
                cuboid([ancho_silla + 2 * $profile_eps, precinto_alto, precinto_ancho], anchor = CENTER);
    }
}

// Coloca la montura bajo la carcasa (vista de ensamble): riel alineado con el canal del frente.
module montura_bajo_carcasa(d_manillar, ext_largo, largo, espesor_cresta = 4.5) {
    translate([0, -ext_largo / 2 + largo, -(d_manillar / 2 + espesor_cresta)])
        rotate([90, 0, 0])
            children();
}

// Canal hembra cola de milano en la base de la carcasa, abierto hacia Y- (frente).
// Boca angosta abajo, techo ancho adentro; `holgura` por lado.
module canal_cola_milano(ext_largo, dovetail_ancho, dovetail_alto, holgura, fraccion_largo = 0.72) {
    w_boca = dovetail_ancho - 2 * dovetail_alto + 2 * holgura;
    w_techo = dovetail_ancho + 2 * holgura;
    l_canal = ext_largo * fraccion_largo;

    translate([0, -ext_largo / 2 + l_canal / 2 - $profile_eps, -$profile_eps])
        rotate([90, 0, 0])
            linear_extrude(height = l_canal, center = true)
                polygon([
                    [-w_boca / 2, 0],
                    [ w_boca / 2, 0],
                    [ w_techo / 2, dovetail_alto + $profile_eps],
                    [-w_techo / 2, dovetail_alto + $profile_eps]
                ]);
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
montura_manillar(d_manillar = d_manillar_preview, largo = 32, ancho_silla = 28.4, dovetail_ancho = 11,
                 dovetail_alto = 1.8, precinto_ancho = 4.8, precinto_alto = 2.2, recorte_riel = 0.15);
