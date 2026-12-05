// =============================================================================
// Keycap tipo sombrero de copa para pulsador táctil
// Componente local del proyecto control-bici, separado de
// lib/carcasas/carcasa_inclinada.scad@1.0.0 (2026-12-05).
// CANDIDATO a lib/: el rebaje ciego que centra el vástago sirve a cualquier botonera.
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview] */
// Diámetro del vástago del keycap en mm
keycap_d_preview = 6.7; // [4:0.1:12]

/* [Hidden] */
version = "1.0.0"; // Versión del componente local (METODO.md §5)

// Ala anti-escape bajo la tapa (queda atrapada) y rebaje ciego en la base que centra el vástago del switch.
//   d, alto: vástago visible · ala_d, ala_h: ala · rebaje_d, rebaje_prof: rebaje · chaflan: bisel superior
module keycap(d, alto, ala_d, ala_h, rebaje_d, rebaje_prof, chaflan = 0.5) {
    difference() {
        union() {
            cyl(h = ala_h, d = ala_d, anchor = BOTTOM);
            translate([0, 0, ala_h - $profile_eps])
                cyl(h = alto + $profile_eps, d = d, chamfer2 = chaflan, anchor = BOTTOM);
        }
        translate([0, 0, -$profile_eps])
            cyl(h = rebaje_prof + $profile_eps, d = rebaje_d, anchor = BOTTOM);
    }
}

// Vista previa individual (ignorada al usar con `use`)
$fn = 48;
keycap(d = keycap_d_preview, alto = 3.2, ala_d = 9.6, ala_h = 1.4, rebaje_d = 3.5, rebaje_prof = 0.8);
