// =============================================================================
// origen: lib/fijaciones/fijaciones.scad@1.0.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Fijaciones Mecánicas: Standoff PCB y Poste para Inserto Heat-Set (M2/M2.5)
// Uso en ensambles: use <.../lib/fijaciones/fijaciones.scad>
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Preview / Customizer] */
pieza_preview = "ambos"; // [ambos, standoff, inserto]
alto_poste    = 8.0;     // [4:0.5:20]
od_inserto    = 3.2;     // [2.5:0.1:5.0]
l_inserto     = 4.0;     // [2.0:0.5:8.0]

/* [Hidden] */
version = "1.0.0"; // Versión del componente (METODO.md §3)

// Standoff cilíndrico para apoyar/fijar PCB desde Z = 0
module standoff_pcb(
    h           = 3.0,
    od          = 5.0,
    id_tornillo = 2.0,
    con_agujero = true
) {
    difference() {
        cyl(h = h, d = od, chamfer2 = 0.3, anchor = BOTTOM);
        if (con_agujero) {
            translate([0, 0, -$profile_eps])
            cyl(h = h + 2 * $profile_eps, d = id_tornillo, anchor = BOTTOM);
        }
    }
}

// Poste receptor para inserto roscado metálico (heat-set M2 / M2.5)
// Regla DFM: od_poste >= 2 * od_inserto para evitar fisuras por expansión térmica
module poste_inserto_heatset(
    h            = 8.0,
    od_inserto   = 3.2,
    l_inserto    = 4.0,
    od_poste     = 0,
    chamfer_boca = 0.4
) {
    od_real = od_poste > 0 ? od_poste : max(6.4, od_inserto * 2.0);
    prof_hueco = min(h - 1.2, l_inserto + 0.8);

    difference() {
        cyl(h = h, d = od_real, anchor = BOTTOM);
        translate([0, 0, h - prof_hueco])
        cyl(
            h = prof_hueco + $profile_eps,
            d = od_inserto,
            chamfer2 = -chamfer_boca,
            anchor = BOTTOM
        );
    }
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
if (pieza_preview == "standoff") {
    standoff_pcb(h = alto_poste);
} else if (pieza_preview == "inserto") {
    poste_inserto_heatset(h = alto_poste, od_inserto = od_inserto, l_inserto = l_inserto);
} else {
    translate([-7, 0, 0]) standoff_pcb(h = alto_poste);
    translate([7, 0, 0]) poste_inserto_heatset(h = alto_poste, od_inserto = od_inserto, l_inserto = l_inserto);
}

